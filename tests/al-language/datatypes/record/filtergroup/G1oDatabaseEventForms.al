// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Database event writes over a set in filter group 1 (the global group): the forms of the set, one database event on, and a set
// the first event changes. The writer is a Record variable. The holder of the set is another RecordRef ("other") or an
// OnAfterLogin subscriber ("login"). Table "LT G1O Item" has all four global database triggers on. Rows 3, 5, 7 and 8 match
// every form; Qty 2..6 matches rows 2 to 6.
// A result is: pre = the set before the write; the event log (event letter and "No.", the RecordRef's filters per group,
// n = Count(), s = the FlowField sum where the set has a FlowFilter, "post" = the same RecordRef after the subscriber changed
// the set); w = the writer's filters afterwards; set = the set afterwards; rows = No.:Qty:Note of the table without the set.
// Measured as a standalone extension on BC 28.5.
// R1 Every form of the set (wildcard, OR, FlowFilter, Boolean, Option, Enum, Date, equal ends) is treated alike. DeleteAll and
//    ModifyAll change the rows inside the set only. Insert, Modify, Delete and Rename also write rows outside it.
// R2 With only one database event on, only that event fires, with the set on its RecordRef.
// R3 A set the first event changes: the first row is still written, all later rows follow the new set.
enum 93889 "LT G1O Kind"
{
    value(0; V0) { }
    value(1; V1) { }
}

table 93895 "LT G1O Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Val; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 93889 "LT G1O Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
        field(4; Cd; Code[10]) { }
        field(5; Txt; Text[20]) { }
        field(6; Num; Integer) { }
        field(7; OptA; Option) { OptionMembers = O0,O1,O2,O3; }
        field(8; OptB; Option) { OptionMembers = O0,O1,O2; }
        field(9; Flag; Boolean) { }
        field(10; En; Enum "LT G1O Kind") { }
        field(11; Dt; Date) { }
        field(12; Same; Integer) { }
        field(13; Cd2; Code[10]) { }
        field(14; FF; Integer) { FieldClass = FlowFilter; }
        field(15; Flow; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT G1O Line".Val where("No." = field("No."), Val = field(FF)));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// The one-event tables: GetDatabaseTableTriggerSetup turns one global database trigger on for each.
table 93890 "LT G1O Ins"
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

table 93891 "LT G1O Mod"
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

table 93892 "LT G1O Del"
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

table 93893 "LT G1O Ren"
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

// The set of this table is set by the OnAfterLogin subscriber.
table 93894 "LT G1O Login"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
        field(9; Flag; Boolean) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 93894 "LT G1O Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        RR: RecordRef;
    begin
        if Session.GetExecutionContext() <> ExecutionContext::Normal then
            exit;
        RR.Open(Database::"LT G1O Login");
        RR.FilterGroup(1);
        RR.Field(9).SetRange(true);
        RR.FilterGroup(0);
    end;
}

codeunit 93889 "LT G1O Ctx"
{
    SingleInstance = true;

    var
        SR: RecordRef;
        CR: RecordRef;
        T: Text;
        Change: Text;
        How: Text;
        Armed: Boolean;
        FlowSeen: Boolean;

    local procedure Arm(NewChange: Text; NewHow: Text; NewFlow: Boolean)
    begin
        T := '';
        Change := NewChange;
        How := NewHow;
        FlowSeen := NewFlow;
        Armed := true;
    end;

    local procedure Disarm(): Text
    begin
        Armed := false;
        exit(T);
    end;

    local procedure Mine(TableId: Integer): Boolean
    begin
        exit(TableId in [Database::"LT G1O Item", Database::"LT G1O Ins", Database::"LT G1O Mod", Database::"LT G1O Del", Database::"LT G1O Ren", Database::"LT G1O Login"]);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if not Mine(TableId) then
            exit;
        case TableId of
            Database::"LT G1O Ins":
                OnDatabaseInsert := true;
            Database::"LT G1O Mod":
                OnDatabaseModify := true;
            Database::"LT G1O Del":
                OnDatabaseDelete := true;
            Database::"LT G1O Ren":
                OnDatabaseRename := true;
            else begin
                OnDatabaseInsert := true;
                OnDatabaseModify := true;
                OnDatabaseDelete := true;
                OnDatabaseRename := true;
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnIns(RecRef: RecordRef)
    begin
        Seen('i', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure OnMod(RecRef: RecordRef)
    begin
        Seen('m', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDel(RecRef: RecordRef)
    begin
        Seen('d', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseRename', '', false, false)]
    local procedure OnRen(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        Seen('r', RecRef);
        Seen('x', xRecRef);
    end;

    local procedure Seen(Ev: Text; var RecRef: RecordRef)
    begin
        if not Armed then
            exit;
        if not Mine(RecRef.Number) then
            exit;
        See(Ev, RecRef);
        if Change <> '' then begin
            Act(RecRef.Number);
            See('post ' + Ev, RecRef);
        end;
    end;

    local procedure See(Ev: Text; var RecRef: RecordRef)
    var
        G: Integer;
        I: Integer;
        F: Text;
        X: Text;
    begin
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
        X += ' n' + Format(RecRef.Count());
        if FlowSeen then
            if RecRef.Field(15).CalcField() then
                X += ' s' + Format(RecRef.Field(15).Value);
        T += X + '|';
    end;

    // The first database event of the statement changes the set: 'replace' takes Qty 2..6 back first, 'gain' keeps it.
    local procedure Act(TableId: Integer)
    var
        Form: Text;
    begin
        Form := Change;
        Change := '';
        Clear(CR);
        CR.Open(TableId);
        CR.FilterGroup(1);
        if How = 'replace' then
            CR.Field(2).SetRange();
        CR.FilterGroup(0);
        Apply(TableId, Form);
    end;

    local procedure Apply(TableId: Integer; Form: Text)
    var
        RR: RecordRef;
    begin
        RR.Open(TableId);
        RR.FilterGroup(1);
        case Form of
            'Range26':
                RR.Field(2).SetFilter('2..6');
            'CodeWild':
                RR.Field(4).SetFilter('A*');
            'TextWild':
                RR.Field(5).SetFilter('x*');
            'OrOpt':
                RR.Field(7).SetFilter('O1|O2');
            'OrInt':
                RR.Field(6).SetFilter('3|5|7|8');
            'OrCode':
                RR.Field(4).SetFilter('A3|A5|A7|A8');
            'FlowFlt':
                RR.Field(14).SetRange(30, 50);
            'Bool':
                RR.Field(9).SetRange(true);
            'Opt':
                RR.Field(8).SetRange(1);
            'Enum':
                RR.Field(10).SetRange(Enum::"LT G1O Kind"::V1);
            'Date':
                RR.Field(11).SetRange(DMY2Date(1, 1, 2026), DMY2Date(31, 12, 2026));
            'EqInt':
                RR.Field(12).SetRange(5, 5);
            'EqCode':
                RR.Field(13).SetRange('Q', 'Q');
        end;
        RR.FilterGroup(0);
    end;

    local procedure SetNow(TableId: Integer): Text
    var
        RR: RecordRef;
    begin
        RR.Open(TableId);
        RR.FilterGroup(1);
        exit('[' + RR.GetFilters() + ']');
    end;

    local procedure TakeBack(TableId: Integer)
    var
        RR: RecordRef;
        I: Integer;
    begin
        RR.Open(TableId);
        RR.FilterGroup(1);
        for I := 2 to 14 do
            if RR.FieldExist(I) then
                RR.Field(I).SetRange();
        RR.FilterGroup(0);
    end;

    // Takes the set back and lists every row.
    local procedure Rows(TableId: Integer) X: Text
    var
        RR: RecordRef;
    begin
        TakeBack(TableId);
        RR.Open(TableId);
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

    local procedure Result(Pre: Text; Events: Text; var WR: RecordRef; TableId: Integer): Text
    var
        Writer: Text;
        Now: Text;
    begin
        Writer := Filters(WR);
        Now := SetNow(TableId);
        exit('pre=' + Pre + ' ' + Events + ' w=' + Writer + ' set=' + Now + ' rows=' + Rows(TableId));
    end;

    local procedure Seed()
    var
        R: Record "LT G1O Item";
        L: Record "LT G1O Line";
        I: Integer;
        M: Boolean;
    begin
        TakeBack(Database::"LT G1O Item");
        R.DeleteAll();
        L.DeleteAll();
        for I := 1 to 8 do begin
            L."No." := Format(I);
            L.Val := I * 10;
            L.Insert();
            M := I in [3, 5, 7, 8];
            R.Init();
            R."No." := Format(I);
            R.Qty := I;
            if M then begin
                R.Cd := 'A' + Format(I);
                R.Txt := 'x' + Format(I);
                if I in [3, 7] then
                    R.OptA := R.OptA::O1
                else
                    R.OptA := R.OptA::O2;
                R.OptB := R.OptB::O1;
                R.Flag := true;
                R.En := R.En::V1;
                R.Dt := DMY2Date(I, 2, 2026);
                R.Same := 5;
                R.Cd2 := 'Q';
            end else begin
                R.Cd := 'B' + Format(I);
                R.Txt := 'y' + Format(I);
                R.OptA := R.OptA::O0;
                R.OptB := R.OptB::O0;
                R.Flag := false;
                R.En := R.En::V0;
                R.Dt := DMY2Date(I, 2, 2025);
                R.Same := I;
                R.Cd2 := 'P';
            end;
            R.Num := I;
            R.Insert();
        end;
    end;

    // Holder "other": a RecordRef sets Form in group 1. Change and NewHow: what the first event does to the set.
    procedure Cell(Form: Text; Stmt: Text; NewChange: Text; NewHow: Text): Text
    var
        W: Record "LT G1O Item";
        WR: RecordRef;
        Pre: Text;
        Events: Text;
        Matches: Boolean;
        I: Integer;
        No: Code[20];
    begin
        Armed := false;
        Clear(SR);
        Seed();
        // A first write and delete of a row, so that the statement is not the session's first write of the table.
        W."No." := '0';
        W.Insert();
        W.Delete();
        Clear(W);
        SR.Open(Database::"LT G1O Item");
        SR.FilterGroup(1);
        case Form of
            'Range26':
                SR.Field(2).SetFilter('2..6');
            'CodeWild':
                SR.Field(4).SetFilter('A*');
            'TextWild':
                SR.Field(5).SetFilter('x*');
            'OrOpt':
                SR.Field(7).SetFilter('O1|O2');
            'OrInt':
                SR.Field(6).SetFilter('3|5|7|8');
            'OrCode':
                SR.Field(4).SetFilter('A3|A5|A7|A8');
            'FlowFlt':
                SR.Field(14).SetRange(30, 50);
            'Bool':
                SR.Field(9).SetRange(true);
            'Opt':
                SR.Field(8).SetRange(1);
            'Enum':
                SR.Field(10).SetRange(Enum::"LT G1O Kind"::V1);
            'Date':
                SR.Field(11).SetRange(DMY2Date(1, 1, 2026), DMY2Date(31, 12, 2026));
            'EqInt':
                SR.Field(12).SetRange(5, 5);
            'EqCode':
                SR.Field(13).SetRange('Q', 'Q');
        end;
        SR.FilterGroup(0);
        Pre := SetNow(Database::"LT G1O Item");
        Arm(NewChange, NewHow, (Form = 'FlowFlt') or (NewChange = 'FlowFlt'));
        case Stmt of
            'DeleteAll':
                W.DeleteAll(true);
            'ModifyAll':
                W.ModifyAll(Note, 30, true);
            'Insert':
                for I := 1 to 2 do begin
                    Matches := I = 1;
                    W.Init();
                    if Matches then begin
                        W."No." := '9a';
                        W.Qty := 3;
                        W.Cd := 'A9';
                        W.Txt := 'x9';
                        W.Num := 3;
                        W.OptA := W.OptA::O1;
                        W.OptB := W.OptB::O1;
                        W.En := W.En::V1;
                        W.Dt := DMY2Date(9, 2, 2026);
                        W.Same := 5;
                        W.Cd2 := 'Q';
                    end else begin
                        W."No." := '9b';
                        W.Qty := 9;
                        W.Cd := 'B9';
                        W.Txt := 'y9';
                        W.Num := 9;
                        W.OptA := W.OptA::O0;
                        W.OptB := W.OptB::O0;
                        W.En := W.En::V0;
                        W.Dt := DMY2Date(9, 2, 2025);
                        W.Same := 9;
                        W.Cd2 := 'P';
                    end;
                    W.Flag := Matches;
                    W.Insert(true);
                end;
            else
                for I := 2 to 3 do begin
                    No := Format(I);
                    if W.Get(No) then
                        case Stmt of
                            'Modify':
                                begin
                                    W.Note := 7;
                                    W.Modify(true);
                                end;
                            'Delete':
                                W.Delete(true);
                            'Rename':
                                W.Rename('1' + No);
                        end;
                end;
        end;
        Events := Disarm();
        WR.GetTable(W);
        exit(Result(Pre, Events, WR, Database::"LT G1O Item"));
    end;

    procedure LoginCell(): Text
    var
        W: Record "LT G1O Login";
        WR: RecordRef;
        Pre: Text;
        Events: Text;
        I: Integer;
    begin
        Armed := false;
        for I := 1 to 8 do begin
            W.Init();
            W."No." := Format(I);
            W.Qty := I;
            W.Flag := I in [3, 5, 7, 8];
            W.Insert();
        end;
        W."No." := '0';
        W.Insert();
        W.Delete();
        Clear(W);
        Pre := SetNow(Database::"LT G1O Login");
        Arm('', '', false);
        W.DeleteAll(true);
        Events := Disarm();
        WR.GetTable(W);
        exit(Result(Pre, Events, WR, Database::"LT G1O Login"));
    end;

    procedure InsCell(): Text
    var
        W: Record "LT G1O Ins";
        WR: RecordRef;
        Pre: Text;
        Events: Text;
        I: Integer;
    begin
        Armed := false;
        Clear(SR);
        TakeBack(Database::"LT G1O Ins");
        W.DeleteAll();
        for I := 1 to 8 do begin
            W."No." := Format(I);
            W.Qty := I;
            W.Insert();
        end;
        Clear(W);
        SR.Open(Database::"LT G1O Ins");
        SR.FilterGroup(1);
        SR.Field(2).SetFilter('2..6');
        SR.FilterGroup(0);
        Pre := SetNow(Database::"LT G1O Ins");
        Arm('', '', false);
        W.Init();
        W."No." := '9a';
        W.Qty := 3;
        W.Insert(true);
        W.Init();
        W."No." := '9b';
        W.Qty := 9;
        W.Insert(true);
        Events := Disarm();
        WR.GetTable(W);
        exit(Result(Pre, Events, WR, Database::"LT G1O Ins"));
    end;

    procedure ModCell(): Text
    var
        W: Record "LT G1O Mod";
        WR: RecordRef;
        Pre: Text;
        Events: Text;
        I: Integer;
    begin
        Armed := false;
        Clear(SR);
        TakeBack(Database::"LT G1O Mod");
        W.DeleteAll();
        for I := 1 to 8 do begin
            W."No." := Format(I);
            W.Qty := I;
            W.Insert();
        end;
        Clear(W);
        SR.Open(Database::"LT G1O Mod");
        SR.FilterGroup(1);
        SR.Field(2).SetFilter('2..6');
        SR.FilterGroup(0);
        Pre := SetNow(Database::"LT G1O Mod");
        Arm('', '', false);
        W.ModifyAll(Note, 30, true);
        Events := Disarm();
        WR.GetTable(W);
        exit(Result(Pre, Events, WR, Database::"LT G1O Mod"));
    end;

    procedure DelCell(): Text
    var
        W: Record "LT G1O Del";
        WR: RecordRef;
        Pre: Text;
        Events: Text;
        I: Integer;
    begin
        Armed := false;
        Clear(SR);
        TakeBack(Database::"LT G1O Del");
        W.DeleteAll();
        for I := 1 to 8 do begin
            W."No." := Format(I);
            W.Qty := I;
            W.Insert();
        end;
        Clear(W);
        SR.Open(Database::"LT G1O Del");
        SR.FilterGroup(1);
        SR.Field(2).SetFilter('2..6');
        SR.FilterGroup(0);
        Pre := SetNow(Database::"LT G1O Del");
        Arm('', '', false);
        W.DeleteAll(true);
        Events := Disarm();
        WR.GetTable(W);
        exit(Result(Pre, Events, WR, Database::"LT G1O Del"));
    end;

    procedure RenCell(): Text
    var
        W: Record "LT G1O Ren";
        WR: RecordRef;
        Pre: Text;
        Events: Text;
        I: Integer;
        No: Code[20];
    begin
        Armed := false;
        Clear(SR);
        TakeBack(Database::"LT G1O Ren");
        W.DeleteAll();
        for I := 1 to 8 do begin
            W."No." := Format(I);
            W.Qty := I;
            W.Insert();
        end;
        Clear(W);
        SR.Open(Database::"LT G1O Ren");
        SR.FilterGroup(1);
        SR.Field(2).SetFilter('2..6');
        SR.FilterGroup(0);
        Pre := SetNow(Database::"LT G1O Ren");
        Arm('', '', false);
        for I := 2 to 3 do begin
            No := Format(I);
            if W.Get(No) then
                W.Rename('1' + No);
        end;
        Events := Disarm();
        WR.GetTable(W);
        exit(Result(Pre, Events, WR, Database::"LT G1O Ren"));
    end;
}

codeunit 93890 "LT G1O Event Forms Tests"
{
    Subtype = Test;

    var
        C: Codeunit "LT G1O Ctx";
        Assert: Codeunit Assert;

    // R1: the forms of the set, DeleteAll(true).
    [Test]
    procedure Form_CodeWildcard_DeleteAll()
    begin
        Assert.AreEqual('pre=[Cd: A*] d3 1[Cd: A*] n4|d5 1[Cd: A*] n3|d7 1[Cd: A*] n2|d8 1[Cd: A*] n1| w=0[]1[Cd: A*]2[] set=[Cd: A*] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('CodeWild', 'DeleteAll', '', ''), 'B1_CodeWild_DeleteAll_other');
    end;

    [Test]
    procedure Form_TextWildcard_DeleteAll()
    begin
        Assert.AreEqual('pre=[Txt: x*] d3 1[Txt: x*] n4|d5 1[Txt: x*] n3|d7 1[Txt: x*] n2|d8 1[Txt: x*] n1| w=0[]1[Txt: x*]2[] set=[Txt: x*] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('TextWild', 'DeleteAll', '', ''), 'B1_TextWild_DeleteAll_other');
    end;

    [Test]
    procedure Form_OrOption_DeleteAll()
    begin
        Assert.AreEqual('pre=[OptA: O1|O2] d3 1[OptA: O1|O2] n4|d5 1[OptA: O1|O2] n3|d7 1[OptA: O1|O2] n2|d8 1[OptA: O1|O2] n1| w=0[]1[OptA: O1|O2]2[] set=[OptA: O1|O2] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('OrOpt', 'DeleteAll', '', ''), 'B1_OrOpt_DeleteAll_other');
    end;

    [Test]
    procedure Form_OrInteger_DeleteAll()
    begin
        Assert.AreEqual('pre=[Num: 3|5|7|8] d3 1[Num: 3|5|7|8] n4|d5 1[Num: 3|5|7|8] n3|d7 1[Num: 3|5|7|8] n2|d8 1[Num: 3|5|7|8] n1| w=0[]1[Num: 3|5|7|8]2[] set=[Num: 3|5|7|8] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('OrInt', 'DeleteAll', '', ''), 'B1_OrInt_DeleteAll_other');
    end;

    [Test]
    procedure Form_OrCode_DeleteAll()
    begin
        Assert.AreEqual('pre=[Cd: A3|A5|A7|A8] d3 1[Cd: A3|A5|A7|A8] n4|d5 1[Cd: A3|A5|A7|A8] n3|d7 1[Cd: A3|A5|A7|A8] n2|d8 1[Cd: A3|A5|A7|A8] n1| w=0[]1[Cd: A3|A5|A7|A8]2[] set=[Cd: A3|A5|A7|A8] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('OrCode', 'DeleteAll', '', ''), 'B1_OrCode_DeleteAll_other');
    end;

    [Test]
    procedure Form_FlowFilter_DeleteAll()
    begin
        Assert.AreEqual('pre=[FF: 30..50] d1 1[FF: 30..50] n8 s0|d2 1[FF: 30..50] n7 s0|d3 1[FF: 30..50] n6 s30|d4 1[FF: 30..50] n5 s40|d5 1[FF: 30..50] n4 s50|d6 1[FF: 30..50] n3 s0|d7 1[FF: 30..50] n2 s0|d8 1[FF: 30..50] n1 s0| w=0[]1[FF: 30..50]2[] set=[FF: 30..50] rows=', C.Cell('FlowFlt', 'DeleteAll', '', ''), 'B1_FlowFlt_DeleteAll_other');
    end;

    [Test]
    procedure Form_Boolean_DeleteAll()
    begin
        Assert.AreEqual('pre=[Flag: Yes] d3 1[Flag: Yes] n4|d5 1[Flag: Yes] n3|d7 1[Flag: Yes] n2|d8 1[Flag: Yes] n1| w=0[]1[Flag: Yes]2[] set=[Flag: Yes] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('Bool', 'DeleteAll', '', ''), 'B1_Bool_DeleteAll_other');
    end;

    [Test]
    procedure Form_Option_DeleteAll()
    begin
        Assert.AreEqual('pre=[OptB: O1] d3 1[OptB: O1] n4|d5 1[OptB: O1] n3|d7 1[OptB: O1] n2|d8 1[OptB: O1] n1| w=0[]1[OptB: O1]2[] set=[OptB: O1] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('Opt', 'DeleteAll', '', ''), 'B1_Opt_DeleteAll_other');
    end;

    [Test]
    procedure Form_Enum_DeleteAll()
    begin
        Assert.AreEqual('pre=[En: V1] d3 1[En: V1] n4|d5 1[En: V1] n3|d7 1[En: V1] n2|d8 1[En: V1] n1| w=0[]1[En: V1]2[] set=[En: V1] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('Enum', 'DeleteAll', '', ''), 'B1_Enum_DeleteAll_other');
    end;

    [Test]
    procedure Form_Date_DeleteAll()
    begin
        Assert.AreEqual('pre=[Dt: 01/01/26..12/31/26] d3 1[Dt: 01/01/26..12/31/26] n4|d5 1[Dt: 01/01/26..12/31/26] n3|d7 1[Dt: 01/01/26..12/31/26] n2|d8 1[Dt: 01/01/26..12/31/26] n1| w=0[]1[Dt: 01/01/26..12/31/26]2[] set=[Dt: 01/01/26..12/31/26] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('Date', 'DeleteAll', '', ''), 'B1_Date_DeleteAll_other');
    end;

    [Test]
    procedure Form_EqualEndsInteger_DeleteAll()
    begin
        Assert.AreEqual('pre=[Same: 5] d3 1[Same: 5] n4|d5 1[Same: 5] n3|d7 1[Same: 5] n2|d8 1[Same: 5] n1| w=0[]1[Same: 5]2[] set=[Same: 5] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('EqInt', 'DeleteAll', '', ''), 'B1_EqInt_DeleteAll_other');
    end;

    [Test]
    procedure Form_EqualEndsCode_DeleteAll()
    begin
        Assert.AreEqual('pre=[Cd2: Q] d3 1[Cd2: Q] n4|d5 1[Cd2: Q] n3|d7 1[Cd2: Q] n2|d8 1[Cd2: Q] n1| w=0[]1[Cd2: Q]2[] set=[Cd2: Q] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.Cell('EqCode', 'DeleteAll', '', ''), 'B1_EqCode_DeleteAll_other');
    end;

    // R1: the one-row writes also write rows outside the set; ModifyAll does not.
    [Test]
    procedure Write_Insert_InAndOutsideTheSet()
    begin
        Assert.AreEqual('pre=[Flag: Yes] i9A 1[Flag: Yes] n4|i9B 1[Flag: Yes] n5| w=0[]1[Flag: Yes]2[] set=[Flag: Yes] rows=1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 9A:3:0 9B:9:0', C.Cell('Bool', 'Insert', '', ''), 'B1_Bool_Insert_other');
    end;

    [Test]
    procedure Write_Modify_InAndOutsideTheSet()
    begin
        Assert.AreEqual('pre=[Flag: Yes] m2 1[Flag: Yes] n4|m3 1[Flag: Yes] n4| w=0[]1[Flag: Yes]2[] set=[Flag: Yes] rows=1:1:0 2:2:7 3:3:7 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0', C.Cell('Bool', 'Modify', '', ''), 'B1_Bool_Modify_other');
    end;

    [Test]
    procedure Write_Delete_InAndOutsideTheSet()
    begin
        Assert.AreEqual('pre=[Flag: Yes] d2 1[Flag: Yes] n4|d3 1[Flag: Yes] n4| w=0[]1[Flag: Yes]2[] set=[Flag: Yes] rows=1:1:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0', C.Cell('Bool', 'Delete', '', ''), 'B1_Bool_Delete_other');
    end;

    [Test]
    procedure Write_Rename_InAndOutsideTheSet()
    begin
        Assert.AreEqual('pre=[Flag: Yes] r12 1[Flag: Yes] n4|x2 1[Flag: Yes] n4|r13 1[Flag: Yes] n4|x3 1[Flag: Yes] n4| w=0[]1[Flag: Yes]2[] set=[Flag: Yes] rows=1:1:0 12:2:0 13:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0', C.Cell('Bool', 'Rename', '', ''), 'B1_Bool_Rename_other');
    end;

    [Test]
    procedure Write_ModifyAll_RowsInTheSetOnly()
    begin
        Assert.AreEqual('pre=[Flag: Yes] m3 1[Flag: Yes] n4|m5 1[Flag: Yes] n4|m7 1[Flag: Yes] n4|m8 1[Flag: Yes] n4| w=0[]1[Flag: Yes]2[] set=[Flag: Yes] rows=1:1:0 2:2:0 3:3:30 4:4:0 5:5:30 6:6:0 7:7:30 8:8:30', C.Cell('Bool', 'ModifyAll', '', ''), 'B1_Bool_ModifyAll_other');
    end;

    [Test]
    procedure SetByLoginSubscriber_DeleteAll()
    begin
        Assert.AreEqual('pre=[Flag: Yes] d3 1[Flag: Yes] n4|d5 1[Flag: Yes] n3|d7 1[Flag: Yes] n2|d8 1[Flag: Yes] n1| w=0[]1[Flag: Yes]2[] set=[Flag: Yes] rows=1:1:0 2:2:0 4:4:0 6:6:0', C.LoginCell(), 'B1_Bool_DeleteAll_login');
    end;

    // R2: one database event on.
    [Test]
    procedure OnlyInsertEvent_Insert()
    begin
        Assert.AreEqual('pre=[Qty: 2..6] i9A 1[Qty: 2..6] n5|i9B 1[Qty: 2..6] n6| w=0[]1[Qty: 2..6]2[] set=[Qty: 2..6] rows=1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 9A:3:0 9B:9:0', C.InsCell(), 'B2_ins_Insert_other');
    end;

    [Test]
    procedure OnlyModifyEvent_ModifyAll()
    begin
        Assert.AreEqual('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|m3 1[Qty: 2..6] n5|m4 1[Qty: 2..6] n5|m5 1[Qty: 2..6] n5|m6 1[Qty: 2..6] n5| w=0[]1[Qty: 2..6]2[] set=[Qty: 2..6] rows=1:1:0 2:2:30 3:3:30 4:4:30 5:5:30 6:6:30 7:7:0 8:8:0', C.ModCell(), 'B2_mod_ModifyAll_other');
    end;

    [Test]
    procedure OnlyDeleteEvent_DeleteAll()
    begin
        Assert.AreEqual('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|d3 1[Qty: 2..6] n4|d4 1[Qty: 2..6] n3|d5 1[Qty: 2..6] n2|d6 1[Qty: 2..6] n1| w=0[]1[Qty: 2..6]2[] set=[Qty: 2..6] rows=1:1:0 7:7:0 8:8:0', C.DelCell(), 'B2_del_DeleteAll_other');
    end;

    [Test]
    procedure OnlyRenameEvent_Rename()
    begin
        Assert.AreEqual('pre=[Qty: 2..6] r12 1[Qty: 2..6] n5|x2 1[Qty: 2..6] n5|r13 1[Qty: 2..6] n5|x3 1[Qty: 2..6] n5| w=0[]1[Qty: 2..6]2[] set=[Qty: 2..6] rows=1:1:0 12:2:0 13:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0', C.RenCell(), 'B2_ren_Rename_other');
    end;

    // R3: the first event changes the set.
    [Test]
    procedure FirstEventReplacesWithBoolean_DeleteAll()
    begin
        Assert.AreEqual('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Flag: Yes] n4|d3 1[Flag: Yes] n4|d5 1[Flag: Yes] n3|d7 1[Flag: Yes] n2|d8 1[Flag: Yes] n1| w=0[]1[Flag: Yes]2[] set=[Flag: Yes] rows=1:1:0 4:4:0 6:6:0', C.Cell('Range26', 'DeleteAll', 'Bool', 'replace'), 'B3_Bool_DeleteAll_replace_other');
    end;

    [Test]
    procedure FirstEventAddsBoolean_DeleteAll()
    begin
        Assert.AreEqual('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Qty: 2..6, Flag: Yes] n2|d3 1[Qty: 2..6, Flag: Yes] n2|d5 1[Qty: 2..6, Flag: Yes] n1| w=0[]1[Qty: 2..6, Flag: Yes]2[] set=[Qty: 2..6, Flag: Yes] rows=1:1:0 4:4:0 6:6:0 7:7:0 8:8:0', C.Cell('Range26', 'DeleteAll', 'Bool', 'gain'), 'B3_Bool_DeleteAll_gain_other');
    end;

    [Test]
    procedure FirstEventReplacesWithBoolean_ModifyAll()
    begin
        Assert.AreEqual('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Flag: Yes] n4|m3 1[Flag: Yes] n4|m5 1[Flag: Yes] n4|m7 1[Flag: Yes] n4|m8 1[Flag: Yes] n4| w=0[]1[Flag: Yes]2[] set=[Flag: Yes] rows=1:1:0 2:2:30 3:3:30 4:4:0 5:5:30 6:6:0 7:7:30 8:8:30', C.Cell('Range26', 'ModifyAll', 'Bool', 'replace'), 'B3_Bool_ModifyAll_replace_other');
    end;

    [Test]
    procedure FirstEventAddsBoolean_ModifyAll()
    begin
        Assert.AreEqual('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Qty: 2..6, Flag: Yes] n2|m3 1[Qty: 2..6, Flag: Yes] n2|m5 1[Qty: 2..6, Flag: Yes] n2| w=0[]1[Qty: 2..6, Flag: Yes]2[] set=[Qty: 2..6, Flag: Yes] rows=1:1:0 2:2:30 3:3:30 4:4:0 5:5:30 6:6:0 7:7:0 8:8:0', C.Cell('Range26', 'ModifyAll', 'Bool', 'gain'), 'B3_Bool_ModifyAll_gain_other');
    end;

    [Test]
    procedure FirstEventReplacesWithFlowFilter_DeleteAll()
    begin
        Assert.AreEqual('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5 s20|post d2 1[FF: 30..50] n8 s0|d3 1[FF: 30..50] n7 s30|d4 1[FF: 30..50] n6 s40|d5 1[FF: 30..50] n5 s50|d6 1[FF: 30..50] n4 s0|d7 1[FF: 30..50] n3 s0|d8 1[FF: 30..50] n2 s0| w=0[]1[FF: 30..50]2[] set=[FF: 30..50] rows=1:1:0', C.Cell('Range26', 'DeleteAll', 'FlowFlt', 'replace'), 'B3_FlowFlt_DeleteAll_replace_other');
    end;
}
