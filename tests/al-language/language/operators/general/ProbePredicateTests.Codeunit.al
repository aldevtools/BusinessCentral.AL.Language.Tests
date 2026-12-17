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

    [Test]
    procedure IntegerIn_ZeroBlank_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(0, false, false);
    end;

    [Test]
    procedure IntegerIn_ZeroSelected_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(0, true, false);
    end;

    [Test]
    procedure IntegerIn_OneBlank_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(1, false, false);
    end;

    [Test]
    procedure IntegerIn_OneSelected_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(1, true, false);
    end;

    [Test]
    procedure IntegerIn_MemberPlusOneBlank_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(Database::"LNG Membership Second" + 1, false, false);
    end;

    [Test]
    procedure IntegerIn_MemberPlusOneSelected_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(Database::"LNG Membership Second" + 1, true, false);
    end;

    [Test]
    procedure IntegerIn_OtherAppBlank_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(Database::Customer, false, false);
    end;

    [Test]
    procedure IntegerIn_OtherAppSelected_DoesNotMatch()
    begin
        Initialize();
        CheckTarget(Database::Customer, true, false);
    end;

    [Test]
    procedure IntegerIn_BaseEnum_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row."Target ID" := Database::"LNG Membership First";
        Row.RunBaseEnum();
        if not Row.Visited or not Row.Matched then
            Error('Unexpected BaseEnum predicate result.');
    end;

    [Test]
    procedure IntegerIn_NonKey_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row.OtherId := Database::"LNG Membership First";
        Row.RunNonKey();
        if not Row.Visited or not Row.Matched then
            Error('Unexpected NonKey predicate result.');
    end;

    [Test]
    procedure IntegerIn_Validated_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row.ValidatedId := Database::"LNG Membership First";
        Row.RunValidated();
        if not Row.Visited or not Row.Matched then
            Error('Unexpected Validated predicate result.');
    end;

    [Test]
    procedure IntegerIn_FlowField_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row.CalcFields(CountId);
        Row.RunFlowField();
        if not Row.Visited or Row.Matched then
            Error('Unexpected FlowField predicate result.');
    end;

    [Test]
    procedure IntegerIn_ClosedEnum_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row."Target ID" := Database::"LNG Membership First";
        Row.RunClosedEnum();
        if not Row.Visited or not Row.Matched then
            Error('Unexpected ClosedEnum predicate result.');
    end;

    [Test]
    procedure IntegerIn_ExtraEnum_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row."Target ID" := Database::"LNG Membership First";
        Row.RunExtraEnum();
        if not Row.Visited or not Row.Matched then
            Error('Unexpected ExtraEnum predicate result.');
    end;

    [Test]
    procedure IntegerIn_PublisherBody_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row."Target ID" := Database::"LNG Membership First";
        Row.RunPublisherBody();
        if not Row.Visited or not Row.Matched then
            Error('Unexpected PublisherBody predicate result.');
    end;

    [Test]
    procedure IntegerIn_SubscriberBody_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row."Target ID" := Database::"LNG Membership First";
        Row.RunSubscriberBody();
        if not Row.Visited or not Row.Matched then
            Error('Unexpected SubscriberBody predicate result.');
    end;

    [Test]
    procedure IntegerIn_SingleInstance_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row."Target ID" := Database::"LNG Membership First";
        Row.RunSingleInstance();
        if not Row.Visited or not Row.Matched then
            Error('Unexpected SingleInstance predicate result.');
    end;

    [Test]
    procedure IntegerIn_Internal_ChecksPredicate()
    var
        Row: Record "LNG Membership Source";
    begin
        Initialize();
        Row."Target ID" := Database::"LNG Membership First";
        Row.RunInternal();
        if not Row.Visited or not Row.Matched then
            Error('Unexpected Internal predicate result.');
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
        field(4; NativeChoice; Enum "LNG Membership Choice") { }
        field(5; OtherId; Integer) { }
        field(6; ValidatedId; Integer)
        {
            trigger OnValidate()
            begin
                Visited := true;
            end;
        }
        field(7; CountId; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LNG Membership Source");
        }
    }
    keys { key(PK; "Target ID") { Clustered = true; } }

    procedure RunBaseEnum()
    var
        Ref: RecordRef;
    begin
        OnBaseEnum(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBaseEnum(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;

    procedure RunNonKey()
    var
        Ref: RecordRef;
    begin
        OnNonKey(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnNonKey(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;

    procedure RunValidated()
    var
        Ref: RecordRef;
    begin
        OnValidated(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnValidated(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;

    procedure RunFlowField()
    var
        Ref: RecordRef;
    begin
        OnFlowField(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnFlowField(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;

    procedure RunClosedEnum()
    var
        Ref: RecordRef;
    begin
        OnClosedEnum(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnClosedEnum(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;

    procedure RunExtraEnum()
    var
        Ref: RecordRef;
    begin
        OnExtraEnum(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnExtraEnum(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;

    procedure RunPublisherBody()
    var
        Ref: RecordRef;
    begin
        OnPublisherBody(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPublisherBody(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Matched := false;
    end;

    procedure RunSubscriberBody()
    var
        Ref: RecordRef;
    begin
        OnSubscriberBody(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSubscriberBody(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;

    procedure RunSingleInstance()
    var
        Ref: RecordRef;
    begin
        OnSingleInstance(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSingleInstance(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;

    procedure RunInternal()
    var
        Ref: RecordRef;
    begin
        OnInternal(Rec, Ref);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnInternal(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
    end;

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
        field(68549; ClosedChoice; Enum "LNG Membership Closed") { DataClassification = SystemMetadata; }
        field(68550; ExtraChoice; Enum "LNG Membership Extra") { DataClassification = SystemMetadata; }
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

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnBaseEnum', '', false, false)]
    local procedure HandleBaseEnum(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row."Target ID" in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.NativeChoice = Row.NativeChoice::" ") then
            Row.Matched := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnNonKey', '', false, false)]
    local procedure HandleNonKey(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row.OtherId in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.Choice = Row.Choice::" ") then
            Row.Matched := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnValidated', '', false, false)]
    local procedure HandleValidated(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row.ValidatedId in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.Choice = Row.Choice::" ") then
            Row.Matched := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnFlowField', '', false, false)]
    local procedure HandleFlowField(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row.CountId in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.Choice = Row.Choice::" ") then
            Row.Matched := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnClosedEnum', '', false, false)]
    local procedure HandleClosedEnum(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row."Target ID" in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.ClosedChoice = Row.ClosedChoice::" ") then
            Row.Matched := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnExtraEnum', '', false, false)]
    local procedure HandleExtraEnum(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row."Target ID" in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.ExtraChoice = Row.ExtraChoice::" ") then
            Row.Matched := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnPublisherBody', '', false, false)]
    local procedure HandlePublisherBody(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row."Target ID" in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.Choice = Row.Choice::" ") then
            Row.Matched := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnSubscriberBody', '', false, false)]
    local procedure HandleSubscriberBody(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Matched := false;
        Row.Visited := true;
        if Row."Target ID" in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.Choice = Row.Choice::" ") then
            Row.Matched := true;
    end;
}

// local object: change only enum extensibility.
enum 68549 "LNG Membership Closed"
{
    Extensible = false;
    value(0; " ") { }
    value(1; Selected) { }
}

// local object: change only the number of values.
enum 68550 "LNG Membership Extra"
{
    Extensible = true;
    value(0; " ") { }
    value(1; Selected) { }
    value(2; Extra) { }
}

// local object: vary the subscriber codeunit property.
codeunit 68551 "LNG SingleInstance Receiver"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnSingleInstance', '', false, false)]
    local procedure HandleSingleInstance(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row."Target ID" in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.Choice = Row.Choice::" ") then
            Row.Matched := true;
    end;
}

// local object: vary the subscriber codeunit property.
codeunit 68557 "LNG Internal Receiver"
{
    Access = Internal;

    [EventSubscriber(ObjectType::Table, Database::"LNG Membership Source", 'OnInternal', '', false, false)]
    local procedure HandleInternal(var Row: Record "LNG Membership Source"; var Ref: RecordRef)
    begin
        Row.Visited := true;
        if Row."Target ID" in [Database::"LNG Membership First", Database::"LNG Membership Second"] and (Row.Choice = Row.Choice::" ") then
            Row.Matched := true;
    end;
}
