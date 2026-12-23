// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
// Scope: in-scope
// Fixtures used: none.
// Probe (al-runner issue 10437): Record.ModifyAll with several field and value pairs (BC 30).
// NO CI LEG OF THIS REPOSITORY RUNS BC 30. Everything is behind #if BC30PLUS, so no leg compiles or runs this file today.
// S1_ to S8_: the expected values are the reporter's measurement on real BC sandbox nl 30.0.59494.0 (issue 10437, comment of
//   2026-12-07), written as assertions.
// X1_ to X3_: the expected values were predicted from the S shapes, then confirmed by the run below.
// All 11 tests pass on a local container, BC 30.0.60403.0.
// BC versions: 30

#if BC30PLUS
table 96053 "LT MA Pairs Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; "Field One"; Text[10]) { }
        field(3; "Field Two"; Integer) { }
        field(4; "Field Three"; Decimal) { }
        field(5; "Field Four"; Boolean) { }
        field(6; "Field Five"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "LT MA Pairs Log";
    begin
        Log.Add('M' + Log.Values(Rec) + 'x' + Log.Values(xRec) + ' ');
    end;
}

codeunit 96053 "LT MA Pairs Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry;
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Values(Row: Record "LT MA Pairs Row"): Text
    begin
        exit(Format(Row."No.") + ':' + Row."Field One" + '/' + Format(Row."Field Two") + '/' + Format(Row."Field Three", 0, 9));
    end;

    procedure Bit(Value: Boolean): Text
    begin
        if Value then
            exit('1');
        exit('0');
    end;
}

codeunit 96054 "LT MA Pairs Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT MA Pairs Row", OnBeforeModifyEvent, '', false, false)]
    local procedure Before(var Rec: Record "LT MA Pairs Row"; var xRec: Record "LT MA Pairs Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT MA Pairs Log";
    begin
        Log.Add('B' + Log.Values(Rec) + 'x' + Log.Values(xRec) + 't' + Log.Bit(RunTrigger) + ' ');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MA Pairs Row", OnAfterModifyEvent, '', false, false)]
    local procedure After(var Rec: Record "LT MA Pairs Row"; var xRec: Record "LT MA Pairs Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT MA Pairs Log";
    begin
        Log.Add('A' + Log.Values(Rec) + 'x' + Log.Values(xRec) + 't' + Log.Bit(RunTrigger) + ' ');
    end;
}

codeunit 96055 "LT MA Pairs Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "LT MA Pairs Log";

    local procedure Setup()
    var
        Row: Record "LT MA Pairs Row";
    begin
        Row.DeleteAll();
        Row."No." := 1;
        Row."Field One" := 'R1';
        Row."Field Two" := 1;
        Row."Field Three" := 1.1;
        Row.Insert();
        Row."No." := 2;
        Row."Field One" := 'R2';
        Row."Field Two" := 2;
        Row."Field Three" := 2.2;
        Row.Insert();
        Log.Take();
    end;

    // The calls' trigger and event log, then '|', then the rows left in the table.
    local procedure Expect(Expected: Text)
    var
        Row: Record "LT MA Pairs Row";
        Actual: Text;
    begin
        Actual := Log.Take() + '|';
        if Row.FindSet() then
            repeat
                Actual += Log.Values(Row) + ';';
            until Row.Next() = 0;
        if Actual <> Expected then
            Error('expected %1, got %2', Expected, Actual);
    end;

    [Test]
    procedure S1_TwoPairsRunTriggerTrue()
    var
        Row: Record "LT MA Pairs Row";
    begin
        Setup();
        Row.ModifyAll("Field One", 'A', "Field Two", 10, true);
        Expect('M1:A/10/1.1x1:A/10/1.1 M2:A/10/2.2x2:A/10/2.2 |1:A/10/1.1;2:A/10/2.2;');
    end;

    [Test]
    procedure S2_TwoPairsRunTriggerFalse()
    var
        Row: Record "LT MA Pairs Row";
    begin
        Setup();
        Row.ModifyAll("Field One", 'B', "Field Two", 20, false);
        Expect('|1:B/20/1.1;2:B/20/2.2;');
    end;

    [Test]
    procedure S3_TwoPairsNoRunTrigger()
    var
        Row: Record "LT MA Pairs Row";
    begin
        Setup();
        Row.ModifyAll("Field One", 'C', "Field Two", 30);
        Expect('|1:C/30/1.1;2:C/30/2.2;');
    end;

    [Test]
    procedure S4_TwoOnePairCallsRunTheTriggerTwice()
    var
        Row: Record "LT MA Pairs Row";
    begin
        Setup();
        Row.ModifyAll("Field One", 'D', true);
        Row.ModifyAll("Field Two", 40, true);
        Expect('M1:D/1/1.1x1:D/1/1.1 M2:D/2/2.2x2:D/2/2.2 M1:D/40/1.1x1:D/40/1.1 M2:D/40/2.2x2:D/40/2.2 |1:D/40/1.1;2:D/40/2.2;');
    end;

    [Test]
    procedure S5_EventsRunTriggerTrue()
    var
        Row: Record "LT MA Pairs Row";
        Subscriber: Codeunit "LT MA Pairs Subscriber";
    begin
        Setup();
        BindSubscription(Subscriber);
        Row.ModifyAll("Field One", 'E', "Field Two", 50, true);
        Expect('B1:E/50/1.1x1:E/50/1.1t1 M1:E/50/1.1x1:E/50/1.1 A1:E/50/1.1x1:E/50/1.1t1 B2:E/50/2.2x2:E/50/2.2t1 M2:E/50/2.2x2:E/50/2.2 A2:E/50/2.2x2:E/50/2.2t1 |1:E/50/1.1;2:E/50/2.2;');
    end;

    [Test]
    procedure S6_EventsRunTriggerFalse()
    var
        Row: Record "LT MA Pairs Row";
        Subscriber: Codeunit "LT MA Pairs Subscriber";
    begin
        Setup();
        BindSubscription(Subscriber);
        Row.ModifyAll("Field One", 'F', "Field Two", 60, false);
        Expect('B1:F/60/1.1x1:F/60/1.1t0 A1:F/60/1.1x1:F/60/1.1t0 B2:F/60/2.2x2:F/60/2.2t0 A2:F/60/2.2x2:F/60/2.2t0 |1:F/60/1.1;2:F/60/2.2;');
    end;

    [Test]
    procedure S7_WrittenFilterFieldDropsNoRow()
    var
        Row: Record "LT MA Pairs Row";
    begin
        Setup();
        Row.SetRange("Field Two", 1, 2);
        Row.ModifyAll("Field Two", 70, "Field One", 'G', true);
        Expect('M1:G/70/1.1x1:G/70/1.1 M2:G/70/2.2x2:G/70/2.2 |1:G/70/1.1;2:G/70/2.2;');
    end;

    [Test]
    procedure S8_ThreePairs()
    var
        Row: Record "LT MA Pairs Row";
    begin
        Setup();
        Row.ModifyAll("Field One", 'H', "Field Two", 80, "Field Three", 8.5, true);
        Expect('M1:H/80/8.5x1:H/80/8.5 M2:H/80/8.5x2:H/80/8.5 |1:H/80/8.5;2:H/80/8.5;');
    end;

    [Test]
    procedure X1_TemporaryRecordTwoPairs()
    var
        TempRow: Record "LT MA Pairs Row" temporary;
    begin
        Setup();
        TempRow."No." := 1;
        TempRow.Insert();
        Log.Take();
        TempRow.ModifyAll("Field One", 'T', "Field Two", 9, true);
        TempRow.Get(1);
        if (TempRow."Field One" <> 'T') or (TempRow."Field Two" <> 9) then
            Error('temporary row: %1', Log.Values(TempRow));
        Expect('M1:T/9/0x1:T/9/0 |1:R1/1/1.1;2:R2/2/2.2;');
    end;

    [Test]
    procedure X2_FivePairs()
    var
        Row: Record "LT MA Pairs Row";
    begin
        Setup();
        Row.ModifyAll("Field One", 'I', "Field Two", 5, "Field Three", 5.5, "Field Four", true, "Field Five", 2);
        Row.Get(2);
        if not Row."Field Four" or (Row."Field Five" <> 2) then
            Error('fourth and fifth pair not written');
        Expect('|1:I/5/5.5;2:I/5/5.5;');
    end;

    [Test]
    procedure X3_BooleanLastValueOfTwoPairsIsNoRunTrigger()
    var
        Row: Record "LT MA Pairs Row";
    begin
        Setup();
        Row.ModifyAll("Field One", 'J', "Field Four", true);
        Row.Get(2);
        if not Row."Field Four" then
            Error('the second pair was not written');
        Expect('|1:J/1/1.1;2:J/2/2.2;');
    end;
}
#endif
