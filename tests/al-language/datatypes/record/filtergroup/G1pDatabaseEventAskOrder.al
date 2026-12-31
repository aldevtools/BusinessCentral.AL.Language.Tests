// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// When a first ModifyAll / DeleteAll asks "Global Triggers".GetDatabaseTableTriggerSetup, with and without a set in filter
// group 1. BC asks once per table and session, so every test has its own table, and the rows are written and committed by a
// second session (StartSession): the test session has not asked for the table before the statement. StartSession needs
// RequiredTestIsolation = Disabled, so the tests with rows run from BC 28.
// A result is: pre = the set before the statement; the log (table triggers, table events, "ask", the database event with the
// RecordRef's filters and n = Count()); err = the error the test sees ("E-none" = the statement ran through); w = the
// writer's filters; set = the set afterwards; rows = No.:Qty:Note after the rollback.
// Measured as a standalone extension on BC 28.5, there with rows written by install code.
// R1 The ask comes first, before any table code, also with no row to change.
// R2 Exception: RunTrigger true and the table has the statement's trigger (OnModify / OnDelete): OnBefore...Event, the
//    trigger, the ask, the database event, OnAfter...Event, all for the first row. With no row there is no ask.
// R3 Event subscribers alone do not move the ask, RunTrigger false does not move it, and a set does not change the order.
// R4 The error the test sees is the first raiser in that order.
table 93896 "LT G1P Seed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Table Id"; Integer) { }
        field(2; "Rows"; Integer) { }
        field(3; Outside; Boolean) { }
    }
    keys
    {
        key(PK; "Table Id") { Clustered = true; }
    }
}

table 93844 "LT G1P A01"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        C: Codeunit "LT G1P Ctx";
    begin
        C.Trg('OnModify', "No.");
    end;
}

table 93845 "LT G1P A02"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        C: Codeunit "LT G1P Ctx";
    begin
        C.Trg('OnModify', "No.");
    end;
}

table 93846 "LT G1P A03"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 93847 "LT G1P A04"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        C: Codeunit "LT G1P Ctx";
    begin
        C.Trg('OnModify', "No.");
    end;
}

table 93848 "LT G1P A05"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 93849 "LT G1P A06"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        C: Codeunit "LT G1P Ctx";
    begin
        C.Trg('OnModify', "No.");
    end;
}

table 93869 "LT G1P A07"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        C: Codeunit "LT G1P Ctx";
    begin
        C.Trg('OnDelete', "No.");
    end;
}

table 93877 "LT G1P A08"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        C: Codeunit "LT G1P Ctx";
    begin
        C.Trg('OnDelete', "No.");
    end;
}

table 93878 "LT G1P A09"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 93879 "LT G1P A10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        C: Codeunit "LT G1P Ctx";
    begin
        C.Trg('OnModify', "No.");
    end;
}

table 93842 "LT G1P A11"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        C: Codeunit "LT G1P Ctx";
    begin
        C.Trg('OnModify', "No.");
    end;
}

table 93843 "LT G1P A12"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        C: Codeunit "LT G1P Ctx";
    begin
        C.Trg('OnDelete', "No.");
    end;
}

codeunit 93893 "LT G1P Seeder"
{
    TableNo = "LT G1P Seed";

    trigger OnRun()
    var
        R: RecordRef;
        I: Integer;
    begin
        R.Open(Rec."Table Id");
        R.DeleteAll();
        for I := 1 to Rec."Rows" do begin
            R.Init();
            R.Field(1).Value(Format(I));
            R.Field(2).Value(I + 1);
            R.Insert();
        end;
        if Rec.Outside then begin
            R.Init();
            R.Field(1).Value('9');
            R.Field(2).Value(9);
            R.Insert();
        end;
        Commit();
    end;
}

codeunit 93891 "LT G1P Ctx"
{
    SingleInstance = true;

    var
        SR: RecordRef;
        T: Text;
        AskError: Boolean;
        TriggerError: Boolean;
        SubscriberError: Boolean;
        Armed: Boolean;

    procedure Trg(Name: Text; No: Code[20])
    begin
        if not Armed then
            exit;
        T += Name + ' ' + No + '|';
        if TriggerError then
            Error('E-trg');
    end;

    procedure Trace(Name: Text; No: Code[20])
    begin
        if Armed then
            T += Name + ' ' + No + '|';
    end;

    procedure Before(Name: Text; No: Code[20])
    begin
        if not Armed then
            exit;
        T += Name + ' ' + No + '|';
        if SubscriberError then
            Error('E-sub');
    end;

    local procedure Mine(TableId: Integer): Boolean
    begin
        exit(TableId in [Database::"LT G1P A01", Database::"LT G1P A02", Database::"LT G1P A03", Database::"LT G1P A04",
            Database::"LT G1P A05", Database::"LT G1P A06", Database::"LT G1P A07", Database::"LT G1P A08",
            Database::"LT G1P A09", Database::"LT G1P A10", Database::"LT G1P A11", Database::"LT G1P A12"]);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if not Mine(TableId) then
            exit;
        if Armed then begin
            T += 'ask|';
            if AskError then
                Error('E-ask');
        end;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
        OnDatabaseRename := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure OnMod(RecRef: RecordRef)
    begin
        See('m', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDel(RecRef: RecordRef)
    begin
        See('d', RecRef);
    end;

    local procedure See(Ev: Text; var RecRef: RecordRef)
    var
        G: Integer;
        I: Integer;
        F: Text;
        X: Text;
    begin
        if not Armed then
            exit;
        if not Mine(RecRef.Number) then
            exit;
        G := RecRef.FilterGroup();
        X := Ev + Format(RecRef.Field(1).Value);
        if G <> 0 then
            X += ' g' + Format(G);
        for I := 0 to 3 do begin
            RecRef.FilterGroup(I);
            F := RecRef.GetFilters();
            if F <> '' then
                X += ' ' + Format(I) + '[' + F + ']';
        end;
        RecRef.FilterGroup(G);
        T += X + ' n' + Format(RecRef.Count()) + '|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A02", 'OnBeforeModifyEvent', '', false, false)]
    local procedure Before02(var Rec: Record "LT G1P A02")
    begin
        Before('OnBeforeModifyEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A02", 'OnAfterModifyEvent', '', false, false)]
    local procedure After02(var Rec: Record "LT G1P A02")
    begin
        Trace('OnAfterModifyEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A03", 'OnBeforeModifyEvent', '', false, false)]
    local procedure Before03(var Rec: Record "LT G1P A03")
    begin
        Before('OnBeforeModifyEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A03", 'OnAfterModifyEvent', '', false, false)]
    local procedure After03(var Rec: Record "LT G1P A03")
    begin
        Trace('OnAfterModifyEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A06", 'OnBeforeModifyEvent', '', false, false)]
    local procedure Before06(var Rec: Record "LT G1P A06")
    begin
        Before('OnBeforeModifyEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A06", 'OnAfterModifyEvent', '', false, false)]
    local procedure After06(var Rec: Record "LT G1P A06")
    begin
        Trace('OnAfterModifyEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A09", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure Before09(var Rec: Record "LT G1P A09")
    begin
        Before('OnBeforeDeleteEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A09", 'OnAfterDeleteEvent', '', false, false)]
    local procedure After09(var Rec: Record "LT G1P A09")
    begin
        Trace('OnAfterDeleteEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A10", 'OnBeforeModifyEvent', '', false, false)]
    local procedure Before10(var Rec: Record "LT G1P A10")
    begin
        Before('OnBeforeModifyEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A11", 'OnBeforeModifyEvent', '', false, false)]
    local procedure Before11(var Rec: Record "LT G1P A11")
    begin
        Before('OnBeforeModifyEvent', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT G1P A12", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure Before12(var Rec: Record "LT G1P A12")
    begin
        Before('OnBeforeDeleteEvent', Rec."No.");
    end;

    local procedure SetNow(TableId: Integer): Text
    var
        RR: RecordRef;
    begin
        RR.Open(TableId);
        RR.FilterGroup(1);
        exit('[' + RR.GetFilters() + ']');
    end;

    // Takes the set back and lists every row.
    local procedure Rows(TableId: Integer) X: Text
    var
        RR: RecordRef;
    begin
        RR.Open(TableId);
        RR.FilterGroup(1);
        RR.Field(2).SetRange();
        RR.FilterGroup(0);
        if RR.FindSet() then
            repeat
                X += Format(RR.Field(1).Value) + ':' + Format(RR.Field(2).Value) + ':' + Format(RR.Field(3).Value) + ' ';
            until RR.Next() = 0;
        X := DelChr(X, '>', ' ');
    end;

    local procedure Filters(var RR: RecordRef) X: Text
    var
        I: Integer;
        G: Integer;
    begin
        G := RR.FilterGroup();
        for I := 0 to 2 do begin
            RR.FilterGroup(I);
            X += Format(I) + '[' + RR.GetFilters() + ']';
        end;
        RR.FilterGroup(G);
    end;

    // Writes and commits the rows in a second session, so that this session has not asked for the table.
    procedure SeedInOtherSession(TableId: Integer; RowCount: Integer; Outside: Boolean)
    var
        Request: Record "LT G1P Seed";
        SessionId: Integer;
        Tries: Integer;
    begin
        Armed := false;
        Request."Table Id" := TableId;
        Request."Rows" := RowCount;
        Request.Outside := Outside;
        if not Session.StartSession(SessionId, Codeunit::"LT G1P Seeder", CompanyName(), Request) then
            Error('The seeding session did not start.');
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
    end;

    // Table N: the statement of its test. Holder "other": a RecordRef holds Qty 2..6 in group 1.
    // Mode names the raisers: 'ask', 'trg', 'sub'.
    procedure Cell(N: Integer; TableId: Integer; Holder: Text; Mode: Text): Text
    var
        A01: Record "LT G1P A01";
        A02: Record "LT G1P A02";
        A03: Record "LT G1P A03";
        A04: Record "LT G1P A04";
        A05: Record "LT G1P A05";
        A06: Record "LT G1P A06";
        A07: Record "LT G1P A07";
        A08: Record "LT G1P A08";
        A09: Record "LT G1P A09";
        A10: Record "LT G1P A10";
        A11: Record "LT G1P A11";
        A12: Record "LT G1P A12";
        WR: RecordRef;
        Pre: Text;
        Events: Text;
        Writer: Text;
        Now: Text;
    begin
        Armed := false;
        Clear(SR);
        if Holder = 'other' then begin
            SR.Open(TableId);
            SR.FilterGroup(1);
            SR.Field(2).SetFilter('2..6');
            SR.FilterGroup(0);
        end;
        Pre := SetNow(TableId);
        AskError := StrPos(Mode, 'ask') > 0;
        TriggerError := StrPos(Mode, 'trg') > 0;
        SubscriberError := StrPos(Mode, 'sub') > 0;
        T := '';
        Armed := true;
        asserterror begin
            case N of
                1:
                    A01.ModifyAll(Note, 30, true);
                2:
                    A02.ModifyAll(Note, 30, true);
                3:
                    A03.ModifyAll(Note, 30, true);
                4:
                    A04.ModifyAll(Note, 30, true);
                5:
                    A05.ModifyAll(Note, 30, true);
                6:
                    A06.ModifyAll(Note, 30, false);
                7:
                    A07.DeleteAll(true);
                8:
                    A08.DeleteAll(true);
                9:
                    A09.DeleteAll(true);
                10:
                    A10.ModifyAll(Note, 30, true);
                11:
                    A11.ModifyAll(Note, 30, false);
                12:
                    A12.DeleteAll(true);
            end;
            Error('E-none');
        end;
        Armed := false;
        Events := T + ' err=' + GetLastErrorText();
        case N of
            1:
                WR.GetTable(A01);
            2:
                WR.GetTable(A02);
            3:
                WR.GetTable(A03);
            4:
                WR.GetTable(A04);
            5:
                WR.GetTable(A05);
            6:
                WR.GetTable(A06);
            7:
                WR.GetTable(A07);
            8:
                WR.GetTable(A08);
            9:
                WR.GetTable(A09);
            10:
                WR.GetTable(A10);
            11:
                WR.GetTable(A11);
            12:
                WR.GetTable(A12);
        end;
        Writer := Filters(WR);
        Now := SetNow(TableId);
        exit('pre=' + Pre + ' ' + Events + ' w=' + Writer + ' set=' + Now + ' rows=' + Rows(TableId));
    end;
}

codeunit 93892 "LT G1P Ask Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        C: Codeunit "LT G1P Ctx";
        Assert: Codeunit Assert;

    // No rows.
    [Test]
    procedure NoRow_ModifyAll_WithTrigger_NoAsk()
    begin
        Assert.AreEqual('pre=[]  err=E-none w=0[]1[]2[] set=[] rows=', C.Cell(4, Database::"LT G1P A04", 'none', ''), 'B4_ModifyAll_t_trg_none_r0');
    end;

    [Test]
    procedure NoRow_ModifyAll_NoTrigger_Asks()
    begin
        Assert.AreEqual('pre=[] ask| err=E-none w=0[]1[]2[] set=[] rows=', C.Cell(5, Database::"LT G1P A05", 'none', ''), 'B4_ModifyAll_t_none_none_r0');
    end;

    [Test]
    procedure NoRow_DeleteAll_WithTrigger_NoAsk()
    begin
        Assert.AreEqual('pre=[]  err=E-none w=0[]1[]2[] set=[] rows=', C.Cell(8, Database::"LT G1P A08", 'none', ''), 'B4_DeleteAll_t_trg_none_r0');
    end;

#if BC28PLUS
    [Test]
    procedure ModifyAll_WithTrigger_AsksAfterTheTrigger()
    begin
        C.SeedInOtherSession(Database::"LT G1P A01", 1, false);
        Assert.AreEqual('pre=[] OnModify 1|ask|m1 n1| err=E-none w=0[]1[]2[] set=[] rows=1:2:0', C.Cell(1, Database::"LT G1P A01", 'none', ''), 'B4_ModifyAll_t_trg_none_r1');
    end;

    [Test]
    procedure ModifyAll_WithTriggerAndSubscribers_Set_ThreeRows()
    begin
        C.SeedInOtherSession(Database::"LT G1P A02", 3, true);
        Assert.AreEqual('pre=[Qty: 2..6] OnBeforeModifyEvent 1|OnModify 1|ask|m1 1[Qty: 2..6] n3|OnAfterModifyEvent 1|OnBeforeModifyEvent 2|OnModify 2|m2 1[Qty: 2..6] n3|OnAfterModifyEvent 2|OnBeforeModifyEvent 3|OnModify 3|m3 1[Qty: 2..6] n3|OnAfterModifyEvent 3| err=E-none w=0[]1[Qty: 2..6]2[] set=[Qty: 2..6] rows=1:2:0 2:3:0 3:4:0 9:9:0', C.Cell(2, Database::"LT G1P A02", 'other', ''), 'B4_ModifyAll_t_both_other_r3');
    end;

    [Test]
    procedure ModifyAll_SubscribersOnly_AsksFirst()
    begin
        C.SeedInOtherSession(Database::"LT G1P A03", 1, false);
        Assert.AreEqual('pre=[] ask|OnBeforeModifyEvent 1|m1 n1|OnAfterModifyEvent 1| err=E-none w=0[]1[]2[] set=[] rows=1:2:0', C.Cell(3, Database::"LT G1P A03", 'none', ''), 'B4_ModifyAll_t_sub_none_r1');
    end;

    [Test]
    procedure ModifyAll_RunTriggerFalse_AsksFirst()
    begin
        C.SeedInOtherSession(Database::"LT G1P A06", 1, false);
        Assert.AreEqual('pre=[] ask|OnBeforeModifyEvent 1|m1 n1|OnAfterModifyEvent 1| err=E-none w=0[]1[]2[] set=[] rows=1:2:0', C.Cell(6, Database::"LT G1P A06", 'none', ''), 'B4_ModifyAll_f_both_none_r1');
    end;

    [Test]
    procedure DeleteAll_WithTrigger_Set_ThreeRows()
    begin
        C.SeedInOtherSession(Database::"LT G1P A07", 3, true);
        Assert.AreEqual('pre=[Qty: 2..6] OnDelete 1|ask|d1 1[Qty: 2..6] n3|OnDelete 2|d2 1[Qty: 2..6] n2|OnDelete 3|d3 1[Qty: 2..6] n1| err=E-none w=0[]1[Qty: 2..6]2[] set=[Qty: 2..6] rows=1:2:0 2:3:0 3:4:0 9:9:0', C.Cell(7, Database::"LT G1P A07", 'other', ''), 'B4_DeleteAll_t_trg_other_r3');
    end;

    [Test]
    procedure DeleteAll_SubscribersOnly_Set_AsksFirst()
    begin
        C.SeedInOtherSession(Database::"LT G1P A09", 1, true);
        Assert.AreEqual('pre=[Qty: 2..6] ask|OnBeforeDeleteEvent 1|d1 1[Qty: 2..6] n1|OnAfterDeleteEvent 1| err=E-none w=0[]1[Qty: 2..6]2[] set=[Qty: 2..6] rows=1:2:0 9:9:0', C.Cell(9, Database::"LT G1P A09", 'other', ''), 'B4_DeleteAll_t_sub_other_r1');
    end;

    [Test]
    procedure Error_ModifyAll_TriggerBeforeAsk()
    begin
        C.SeedInOtherSession(Database::"LT G1P A10", 1, true);
        Assert.AreEqual('pre=[Qty: 2..6] OnBeforeModifyEvent 1|OnModify 1| err=E-trg w=0[]1[Qty: 2..6]2[] set=[Qty: 2..6] rows=1:2:0 9:9:0', C.Cell(10, Database::"LT G1P A10", 'other', 'ask,trg'), 'B5_ModifyAll_t_asktrg_other_r1');
    end;

    [Test]
    procedure Error_ModifyAll_RunTriggerFalse_AskFirst()
    begin
        C.SeedInOtherSession(Database::"LT G1P A11", 1, false);
        Assert.AreEqual('pre=[] ask| err=E-ask w=0[]1[]2[] set=[] rows=1:2:0', C.Cell(11, Database::"LT G1P A11", 'none', 'ask,trg'), 'B5_ModifyAll_f_asktrg_none_r1');
    end;

    [Test]
    procedure Error_DeleteAll_OnBeforeBeforeAsk()
    begin
        C.SeedInOtherSession(Database::"LT G1P A12", 1, true);
        Assert.AreEqual('pre=[Qty: 2..6] OnBeforeDeleteEvent 1| err=E-sub w=0[]1[Qty: 2..6]2[] set=[Qty: 2..6] rows=1:2:0 9:9:0', C.Cell(12, Database::"LT G1P A12", 'other', 'ask,sub'), 'B5_DeleteAll_t_asksub_other_r1');
    end;
#endif
}
