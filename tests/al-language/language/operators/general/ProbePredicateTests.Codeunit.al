// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-al-operators
// Scope: in-scope (Cloud-compatible)
// Fixtures used: behavior-defining local objects
// BC versions: 27.5+

// local object: this fixture defines the table or report shape under test.
table 52024 "Probe Predicate Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Approved; Boolean) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 52025 "Probe Predicate Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecordFieldFollowedByBoolean()
    var
        Row: Record "Probe Predicate Row";
        Observed: Text;
        Hits: Integer;
        N: Integer;
    begin
        Initialize();
        for N := 0 to 3 do begin
            Row.Id := N;
            Row.Approved := false;
            Observed += Format(Row.Id in [1, 2] and Row.Approved) + '/';
            Observed += Format(Row.Id in [1, 2] and Right(Hits, false)) + '/';
            Row.Approved := true;
            Observed += Format(Row.Id in [1, 2] and Row.Approved) + '/';
            Observed += Format(Row.Id in [1, 2] and Right(Hits, true)) + '|';
        end;
        if (Observed <> 'No/No/No/No|No/No/Yes/Yes|No/No/Yes/Yes|No/No/No/No|') or (Hits <> 8) then
            Error('Membership observation %1, RHS calls %2', Observed, Hits);
    end;

    local procedure Right(var Hits: Integer; Value: Boolean): Boolean
    begin
        Hits += 1;
        exit(Value);
    end;
    local procedure Initialize()
    var
        Row: Record "Probe Predicate Row";
        Source: Record "LNG Membership Source";
    begin
        Row.DeleteAll();
        Source.DeleteAll();
    end;

    [Test]
    procedure IntegerIn_FirstBlank_Matches()
    begin
        Initialize();
        CheckTarget(Database::"LNG Membership First", false, true);
    end;

    [Test]
    procedure IntegerIn_FirstSelected_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(Database::"LNG Membership First", true, false);
    end;

    [Test]
    procedure IntegerIn_SecondBlank_Matches()
    begin
        Initialize();
        CheckTarget(Database::"LNG Membership Second", false, true);
    end;

    [Test]
    procedure IntegerIn_SecondSelected_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(Database::"LNG Membership Second", true, false);
    end;

    [Test]
    procedure IntegerIn_OutsideBlank_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(Database::"LNG Membership Source", false, false);
    end;

    [Test]
    procedure IntegerIn_OutsideSelected_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(Database::"LNG Membership Source", true, false);
    end;

    local procedure CheckTarget(TargetId: Integer; UseSelected: Boolean; Expected: Boolean)
    var
        Row: Record "LNG Membership Source";
        Grouped: Boolean;
    begin
        Row."Target ID" := TargetId;
        if UseSelected then
            Row.Choice := Row.Choice::Selected;
        // Keep the control explicitly grouped. Only the subscriber exercises the ungrouped expression.
        Grouped := (Row."Target ID" in [Database::"LNG Membership First", Database::"LNG Membership Second"]) and (Row.Choice = Row.Choice::" ");
        if Grouped <> Expected then
            Error('Explicit grouping returned %1, expected %2.', Grouped, Expected);
        Row.EvaluateTarget();
        if not Row.Visited then
            Error('Subscriber did not run.');
        if Row.Matched <> Expected then
            Error('Subscriber returned %1, expected %2.', Row.Matched, Expected);
    end;
}

// local object: compare the blank zero ordinal with a selected value.
enum 69985 "LNG Membership Choice"
{
    Extensible = true;
    value(0; " ") { }
    value(1; Selected) { }
}

// local object: the publisher carries an integer field through a table event.
table 69985 "LNG Membership Source"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Target ID"; Integer) { }
        field(2; Matched; Boolean) { }
        field(3; Visited; Boolean) { }
    }
    keys { key(PK; "Target ID") { Clustered = true; } }

    procedure EvaluateTarget()
    var
        Ref: RecordRef;
    begin
        OnCheckTarget(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCheckTarget(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;
}

// local object: the compared enum field is supplied by a table extension.
tableextension 69985 "LNG Membership Choice Field" extends "LNG Membership Source"
{
    fields
    {
        field(69985; Choice; Enum "LNG Membership Choice") { DataClassification = SystemMetadata; }
    }
}

// local object: the first table ID in the set.
table 68537 "LNG Membership First"
{
    DataClassification = SystemMetadata;
    fields { field(1; Entry; Integer) { } }
    keys { key(PK; Entry) { Clustered = true; } }
}

// local object: the second table ID in the set.
table 68538 "LNG Membership Second"
{
    DataClassification = SystemMetadata;
    fields { field(1; Entry; Integer) { } }
    keys { key(PK; Entry) { Clustered = true; } }
}

// local object: the predicate is evaluated inside an automatic table subscriber.
codeunit 68539 "LNG Membership Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", OnCheckTarget, '', false, false)]
    local procedure OnCheckTarget(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row."Target ID" in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.Choice = Row.Choice::" ") then
            Row.Matched := true;
    end;
}
