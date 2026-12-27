// Database event writes while filter group 1 (the global group) of the table holds more than one filter, set by another
// variable (Record or RecordRef). The table's global database triggers are on (GetDatabaseTableTriggerSetup). The writer
// is a Record variable with its own filters Grp = A (group 0) and Note <= 999 (group 2). Each OnDatabase* event is logged
// as: event letter (i, m, d, r, x = xRecRef) and "No.", the filters of each filter group of the RecordRef, n = Count(),
// k = CurrentKeyIndex(). "post" is the same RecordRef read again after the subscriber set the filters. w=[..] are the
// writer's filters afterwards, set=[..] the group 1 filters, rows=No.:Qty:Amt:Note the table.
// "before": the filters are set before the write. "row1": all of them in the first event. "rows12": the first part in
// the first event, the rest in the second event.
// Measured as a standalone extension on BC 28.5 and 29.0: 264 cells, the same result on both.
// Setter kind and RunTrigger give the same result.
// R1 The set is one live set of the session: all its filters show in group 1 of every event RecordRef, also on one
//    that was already handed over. A second filter on a field replaces the first; SetRange without value removes it.
// R2 DeleteAll and ModifyAll read the set again for each next row. One-row writes are not limited by it.
// R3 Count() counts the rows that match the set and the writer's own filters at that moment.
table 93887 "LT G1N Item"
{
    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "No."; Code[20]) { }
        field(3; Qty; Integer) { }
        field(4; Amt; Integer) { }
        field(5; Note; Integer) { }
    }
    keys
    {
        key(PK; Grp, "No.") { Clustered = true; }
    }
}

codeunit 93887 "LT G1N Ctx"
{
    SingleInstance = true;

    var
        W: Record "LT G1N Item";
        S: Record "LT G1N Item";
        SR: RecordRef;
        T: Text;
        First: Text;
        Second: Text;
        SetterKind: Text;
        EventNo: Integer;
        Armed: Boolean;

    local procedure Add(X: Text)
    begin
        T += X + '|';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId <> Database::"LT G1N Item" then
            exit;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
        OnDatabaseRename := true;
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
        if RecRef.Number = Database::"LT G1N Item" then
            if Armed then
                See('x', xRecRef);
        Seen('r', RecRef);
    end;

    local procedure Seen(Ev: Text; var RecRef: RecordRef)
    var
        Ops: Text;
    begin
        if not Armed then
            exit;
        if RecRef.Number <> Database::"LT G1N Item" then
            exit;
        EventNo += 1;
        See(Ev, RecRef);
        if EventNo = 1 then
            Ops := First;
        if EventNo = 2 then
            Ops := Second;
        if Ops = '' then
            exit;
        Apply(Ops);
        See('post ' + Ev, RecRef);
    end;

    local procedure Groups(var RecRef: RecordRef) X: Text
    var
        G: Integer;
        I: Integer;
        F: Text;
    begin
        G := RecRef.FilterGroup();
        for I := 0 to 3 do begin
            RecRef.FilterGroup(I);
            F := RecRef.GetFilters();
            if F <> '' then
                X += ' ' + Format(I) + '[' + F + ']';
        end;
        RecRef.FilterGroup(G);
    end;

    local procedure See(Ev: Text; var RecRef: RecordRef)
    var
        X: Text;
    begin
        X := Ev + Format(RecRef.Field(2).Value);
        if RecRef.FilterGroup() <> 0 then
            X += ' g' + Format(RecRef.FilterGroup());
        X += Groups(RecRef);
        X += ' n' + Format(RecRef.Count()) + ' k' + Format(RecRef.CurrentKeyIndex());
        if not RecRef.Ascending() then
            X += 'D';
        Add(X);
    end;

    local procedure Apply(Ops: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Ops) do
            if SetterKind = 'Rec' then
                ApplyRec(CopyStr(Ops, I, 1))
            else
                ApplyRef(CopyStr(Ops, I, 1));
    end;

    local procedure ApplyRec(Op: Text)
    begin
        S.FilterGroup(1);
        case Op of
            'Q':
                S.SetFilter(Qty, '2..6');
            'A':
                S.SetFilter(Amt, '<>30');
            'N':
                S.SetFilter("No.", '<>5');
            'R':
                S.SetRange(Qty, 4, 6);
            'X':
                S.SetRange(Qty);
        end;
        S.FilterGroup(0);
    end;

    local procedure ApplyRef(Op: Text)
    begin
        if SR.Number = 0 then
            SR.Open(Database::"LT G1N Item");
        SR.FilterGroup(1);
        case Op of
            'Q':
                SR.Field(3).SetFilter('2..6');
            'A':
                SR.Field(4).SetFilter('<>30');
            'N':
                SR.Field(2).SetFilter('<>5');
            'R':
                SR.Field(3).SetRange(4, 6);
            'X':
                SR.Field(3).SetRange();
        end;
        SR.FilterGroup(0);
    end;

    local procedure ClearSet()
    var
        C: Record "LT G1N Item";
    begin
        C.FilterGroup(1);
        C.SetRange("No.");
        C.SetRange(Qty);
        C.SetRange(Amt);
        C.FilterGroup(0);
    end;

    local procedure Seed()
    var
        R: Record "LT G1N Item";
        I: Integer;
    begin
        R.DeleteAll();
        for I := 1 to 6 do begin
            R.Init();
            R.Grp := 'A';
            R."No." := Format(I);
            R.Qty := I;
            R.Amt := I * 10;
            R.Insert();
        end;
    end;

    local procedure Rows() X: Text
    var
        R: Record "LT G1N Item";
    begin
        if R.FindSet() then
            repeat
                X += R."No." + ':' + Format(R.Qty) + ':' + Format(R.Amt) + ':' + Format(R.Note) + ' ';
            until R.Next() = 0;
    end;

    local procedure SetNow(): Text
    var
        C: Record "LT G1N Item";
    begin
        C.FilterGroup(1);
        exit(C.GetFilters());
    end;

    local procedure WriterFilters() X: Text
    var
        G: Integer;
        I: Integer;
        F: Text;
    begin
        G := W.FilterGroup();
        for I := 0 to 2 do begin
            W.FilterGroup(I);
            F := W.GetFilters();
            if F <> '' then
                X += ' ' + Format(I) + '[' + F + ']';
        end;
        W.FilterGroup(G);
    end;

    local procedure Statement(Stmt: Text; Trg: Boolean; Hit: Boolean)
    var
        I: Integer;
        No: Code[20];
    begin
        case Stmt of
            'DeleteAll':
                W.DeleteAll(Trg);
            'ModifyAll':
                if Hit then
                    W.ModifyAll(Amt, 30, Trg)
                else
                    W.ModifyAll(Note, 30, Trg);
            'Insert':
                for I := 1 to 3 do begin
                    W.Init();
                    W.Grp := 'A';
                    case I of
                        1:
                            begin
                                W."No." := '7';
                                W.Qty := 3;
                                W.Amt := 30;
                            end;
                        2:
                            begin
                                W."No." := '8';
                                W.Qty := 8;
                                W.Amt := 80;
                            end;
                        3:
                            begin
                                W."No." := '0';
                                W.Qty := 0;
                                W.Amt := 0;
                            end;
                    end;
                    W.Insert(true);
                end;
            else
                for I := 1 to 4 do begin
                    No := CopyStr(Format(I), 1, 20);
                    if not W.Get('A', No) then
                        Add('noget ' + No)
                    else
                        case Stmt of
                            'Modify':
                                begin
                                    if Hit then
                                        W.Amt := 30
                                    else
                                        W.Note := 30;
                                    W.Modify(true);
                                end;
                            'Rename':
                                W.Rename('A', '1' + No);
                            'Delete':
                                W.Delete(true);
                        end;
                end;
        end;
    end;

    procedure Cell(Stmt: Text; Place: Text; Part1: Text; Part2: Text; Setter: Text; Trg: Boolean; Hit: Boolean): Text
    var
        Events: Text;
        After: Text;
        Writer: Text;
        LastErr: Text;
    begin
        Armed := false;
        Clear(W);
        Clear(S);
        Clear(SR);
        ClearSet();
        Seed();
        SetterKind := Setter;
        First := '';
        Second := '';
        case Place of
            'before':
                Apply(Part1 + Part2);
            'row1':
                First := Part1 + Part2;
            'rows12':
                begin
                    First := Part1;
                    Second := Part2;
                end;
        end;
        W.SetRange(Grp, 'A');
        W.FilterGroup(2);
        W.SetFilter(Note, '<=999');
        W.FilterGroup(0);
        EventNo := 0;
        T := '';
        ClearLastError();
        Armed := true;
        Statement(Stmt, Trg, Hit);
        Armed := false;
        Events := T;
        LastErr := GetLastErrorText();
        Writer := WriterFilters();
        After := '[' + SetNow() + ']';
        ClearSet();
        exit(Events + ' w=' + Writer + ' set=' + After + ' err=[' + LastErr + '] rows=' + Rows() + '#');
    end;
}

codeunit 93888 "LT G1N Multi Filter Tests"
{
    Subtype = Test;

    var
        C: Codeunit "LT G1N Ctx";
        Assert: Codeunit Assert;

    // Two filters: Qty 2..6, then Amt <>30.
    [Test]
    procedure TwoFilters_DeleteAll()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'd2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d5 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:0 3:3:30:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'Q', 'A', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'Q', 'A', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'Q', 'A', 'Rec', false, false), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'Q', 'A', 'Ref', false, false), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d5 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=3:3:30:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'Q', 'A', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'Q', 'A', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'Q', 'A', 'Rec', false, false), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'Q', 'A', 'Ref', false, false), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|d2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post d2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d5 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=3:3:30:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'Q', 'A', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'Q', 'A', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'Q', 'A', 'Rec', false, false), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'Q', 'A', 'Ref', false, false), 'rows12, setter Ref, RunTrigger false');
    end;

    // Two filters: Qty 2..6, then Amt <>30.
    [Test]
    procedure TwoFilters_ModifyAll()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m5 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m6 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:0 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:30 6:6:60:30 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'A', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'A', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'A', 'Rec', false, false), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'A', 'Ref', false, false), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m5 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m6 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:30 6:6:60:30 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'A', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'A', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'A', 'Rec', false, false), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'A', 'Ref', false, false), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m5 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m6 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:30 6:6:60:30 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'A', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'A', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'A', 'Rec', false, false), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'A', 'Ref', false, false), 'rows12, setter Ref, RunTrigger false');
    end;

    // Two filters: Qty 2..6, then Amt <>30.
    [Test]
    procedure TwoFilters_ModifyAllOnFilterField()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:30:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'A', 'Rec', true, true), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'A', 'Ref', true, true), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'A', 'Rec', false, true), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'A', 'Ref', false, true), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:30:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'A', 'Rec', true, true), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'A', 'Ref', true, true), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'A', 'Rec', false, true), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'A', 'Ref', false, true), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:30:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'A', 'Rec', true, true), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'A', 'Ref', true, true), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'A', 'Rec', false, true), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'A', 'Ref', false, true), 'rows12, setter Ref, RunTrigger false');
    end;

    // Two filters: Qty 2..6, then Amt <>30.
    [Test]
    procedure TwoFilters_Delete()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'd1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Delete', 'before', 'Q', 'A', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Delete', 'before', 'Q', 'A', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Delete', 'row1', 'Q', 'A', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Delete', 'row1', 'Q', 'A', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|d2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post d2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Delete', 'rows12', 'Q', 'A', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Delete', 'rows12', 'Q', 'A', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Two filters: Qty 2..6, then Amt <>30.
    [Test]
    procedure TwoFilters_Modify()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'Q', 'A', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'Q', 'A', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'Q', 'A', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'Q', 'A', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'Q', 'A', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'Q', 'A', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Two filters: Qty 2..6, then Amt <>30.
    [Test]
    procedure TwoFilters_ModifyOnFilterField()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'Q', 'A', 'Rec', true, true), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'Q', 'A', 'Ref', true, true), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'Q', 'A', 'Rec', true, true), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'Q', 'A', 'Ref', true, true), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'Q', 'A', 'Rec', true, true), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'Q', 'A', 'Ref', true, true), 'rows12, setter Ref, RunTrigger true');
    end;

    // Two filters: Qty 2..6, then Amt <>30.
    [Test]
    procedure TwoFilters_Insert()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'i7 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|i8 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|i0 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Insert', 'before', 'Q', 'A', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Insert', 'before', 'Q', 'A', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'i7 0[Grp: A] 2[Note: <=999] n6 k1|post i7 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|i8 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|i0 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Insert', 'row1', 'Q', 'A', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Insert', 'row1', 'Q', 'A', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'i7 0[Grp: A] 2[Note: <=999] n6 k1|post i7 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|i8 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n6 k1|post i8 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|i0 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Insert', 'rows12', 'Q', 'A', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Insert', 'rows12', 'Q', 'A', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Two filters: Qty 2..6, then Amt <>30.
    [Test]
    procedure TwoFilters_Rename()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'x1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r11 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r12 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r13 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r14 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Rename', 'before', 'Q', 'A', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Rename', 'before', 'Q', 'A', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'x1 0[Grp: A] 2[Note: <=999] n6 k1|r11 0[Grp: A] 2[Note: <=999] n6 k1|post r11 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r12 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r13 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r14 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Rename', 'row1', 'Q', 'A', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Rename', 'row1', 'Q', 'A', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'x1 0[Grp: A] 2[Note: <=999] n6 k1|r11 0[Grp: A] 2[Note: <=999] n6 k1|post r11 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|x2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|r12 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post r12 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x3 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r13 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x4 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r14 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1| w= 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[Qty: 2..6, Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Rename', 'rows12', 'Q', 'A', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Rename', 'rows12', 'Q', 'A', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Three filters: Qty 2..6, then Amt <>30 and "No." <>5.
    [Test]
    procedure ThreeFilters_DeleteAll()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'd2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:0 3:3:30:0 5:5:50:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'Q', 'AN', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'Q', 'AN', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'Q', 'AN', 'Rec', false, false), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'Q', 'AN', 'Ref', false, false), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=3:3:30:0 5:5:50:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'Q', 'AN', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'Q', 'AN', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'Q', 'AN', 'Rec', false, false), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'Q', 'AN', 'Ref', false, false), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|d2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post d2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=3:3:30:0 5:5:50:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'Q', 'AN', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'Q', 'AN', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'Q', 'AN', 'Rec', false, false), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'Q', 'AN', 'Ref', false, false), 'rows12, setter Ref, RunTrigger false');
    end;

    // Three filters: Qty 2..6, then Amt <>30 and "No." <>5.
    [Test]
    procedure ThreeFilters_ModifyAll()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m6 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:0 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:0 6:6:60:30 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'AN', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'AN', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'AN', 'Rec', false, false), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'AN', 'Ref', false, false), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m6 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:0 6:6:60:30 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'AN', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'AN', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'AN', 'Rec', false, false), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'AN', 'Ref', false, false), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m6 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:0 6:6:60:30 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'AN', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'AN', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'AN', 'Rec', false, false), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'AN', 'Ref', false, false), 'rows12, setter Ref, RunTrigger false');
    end;

    // Three filters: Qty 2..6, then Amt <>30 and "No." <>5.
    [Test]
    procedure ThreeFilters_ModifyAllOnFilterField()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'AN', 'Rec', true, true), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'AN', 'Ref', true, true), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'AN', 'Rec', false, true), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'Q', 'AN', 'Ref', false, true), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'AN', 'Rec', true, true), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'AN', 'Ref', true, true), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'AN', 'Rec', false, true), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'Q', 'AN', 'Ref', false, true), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'AN', 'Rec', true, true), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'AN', 'Ref', true, true), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'AN', 'Rec', false, true), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'Q', 'AN', 'Ref', false, true), 'rows12, setter Ref, RunTrigger false');
    end;

    // Three filters: Qty 2..6, then Amt <>30 and "No." <>5.
    [Test]
    procedure ThreeFilters_Delete()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'd1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|d4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Delete', 'before', 'Q', 'AN', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Delete', 'before', 'Q', 'AN', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|d4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Delete', 'row1', 'Q', 'AN', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Delete', 'row1', 'Q', 'AN', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|d2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post d2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|d3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|d4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Delete', 'rows12', 'Q', 'AN', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Delete', 'rows12', 'Q', 'AN', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Three filters: Qty 2..6, then Amt <>30 and "No." <>5.
    [Test]
    procedure ThreeFilters_Modify()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'Q', 'AN', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'Q', 'AN', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'Q', 'AN', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'Q', 'AN', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'Q', 'AN', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'Q', 'AN', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Three filters: Qty 2..6, then Amt <>30 and "No." <>5.
    [Test]
    procedure ThreeFilters_ModifyOnFilterField()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'Q', 'AN', 'Rec', true, true), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'Q', 'AN', 'Ref', true, true), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'Q', 'AN', 'Rec', true, true), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'Q', 'AN', 'Ref', true, true), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post m2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1|m4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n2 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'Q', 'AN', 'Rec', true, true), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'Q', 'AN', 'Ref', true, true), 'rows12, setter Ref, RunTrigger true');
    end;

    // Three filters: Qty 2..6, then Amt <>30 and "No." <>5.
    [Test]
    procedure ThreeFilters_Insert()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'i7 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|i8 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|i0 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Insert', 'before', 'Q', 'AN', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Insert', 'before', 'Q', 'AN', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'i7 0[Grp: A] 2[Note: <=999] n6 k1|post i7 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|i8 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|i0 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Insert', 'row1', 'Q', 'AN', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Insert', 'row1', 'Q', 'AN', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'i7 0[Grp: A] 2[Note: <=999] n6 k1|post i7 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|i8 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n6 k1|post i8 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|i0 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Insert', 'rows12', 'Q', 'AN', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Insert', 'rows12', 'Q', 'AN', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Three filters: Qty 2..6, then Amt <>30 and "No." <>5.
    [Test]
    procedure ThreeFilters_Rename()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'x1 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|r11 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|x2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|r12 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|x3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|r13 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|x4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|r14 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Rename', 'before', 'Q', 'AN', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Rename', 'before', 'Q', 'AN', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'x1 0[Grp: A] 2[Note: <=999] n6 k1|r11 0[Grp: A] 2[Note: <=999] n6 k1|post r11 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|x2 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|r12 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|x3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|r13 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|x4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|r14 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Rename', 'row1', 'Q', 'AN', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Rename', 'row1', 'Q', 'AN', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'x1 0[Grp: A] 2[Note: <=999] n6 k1|r11 0[Grp: A] 2[Note: <=999] n6 k1|post r11 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|x2 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|r12 0[Grp: A] 1[Qty: 2..6] 2[Note: <=999] n5 k1|post r12 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|x3 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|r13 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|x4 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1|r14 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[No.: <>5, Qty: 2..6, Amt: <>30] 2[Note: <=999] set=[No.: <>5, Qty: 2..6, Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Rename', 'rows12', 'Q', 'AN', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Rename', 'rows12', 'Q', 'AN', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then a second filter on Qty (4..6) that replaces the first.
    [Test]
    procedure SameFieldReplaced_DeleteAll()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'd4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d5 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:10:0 2:2:20:0 3:3:30:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'QA', 'R', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'QA', 'R', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'QA', 'R', 'Rec', false, false), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'QA', 'R', 'Ref', false, false), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d5 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=2:2:20:0 3:3:30:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'QA', 'R', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'QA', 'R', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'QA', 'R', 'Rec', false, false), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'QA', 'R', 'Ref', false, false), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post d2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d5 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=3:3:30:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'QA', 'R', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'QA', 'R', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'QA', 'R', 'Rec', false, false), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'QA', 'R', 'Ref', false, false), 'rows12, setter Ref, RunTrigger false');
    end;

    // Qty 2..6 and Amt <>30, then a second filter on Qty (4..6) that replaces the first.
    [Test]
    procedure SameFieldReplaced_ModifyAll()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m6 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:30 5:5:50:30 6:6:60:30 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'R', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'R', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'R', 'Rec', false, false), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'R', 'Ref', false, false), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m6 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:0 3:3:30:0 4:4:40:30 5:5:50:30 6:6:60:30 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'R', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'R', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'R', 'Rec', false, false), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'R', 'Ref', false, false), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post m2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m6 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:30 6:6:60:30 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'R', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'R', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'R', 'Rec', false, false), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'R', 'Ref', false, false), 'rows12, setter Ref, RunTrigger false');
    end;

    // Qty 2..6 and Amt <>30, then a second filter on Qty (4..6) that replaces the first.
    [Test]
    procedure SameFieldReplaced_ModifyAllOnFilterField()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:10:0 2:2:20:0 3:3:30:0 4:4:30:0 5:5:30:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'R', 'Rec', true, true), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'R', 'Ref', true, true), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'R', 'Rec', false, true), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'R', 'Ref', false, true), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:20:0 3:3:30:0 4:4:30:0 5:5:30:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'R', 'Rec', true, true), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'R', 'Ref', true, true), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'R', 'Rec', false, true), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'R', 'Ref', false, true), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post m2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:30:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'R', 'Rec', true, true), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'R', 'Ref', true, true), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'R', 'Rec', false, true), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'R', 'Ref', false, true), 'rows12, setter Ref, RunTrigger false');
    end;

    // Qty 2..6 and Amt <>30, then a second filter on Qty (4..6) that replaces the first.
    [Test]
    procedure SameFieldReplaced_Delete()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'd1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Delete', 'before', 'QA', 'R', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Delete', 'before', 'QA', 'R', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Delete', 'row1', 'QA', 'R', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Delete', 'row1', 'QA', 'R', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post d2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Delete', 'rows12', 'QA', 'R', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Delete', 'rows12', 'QA', 'R', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then a second filter on Qty (4..6) that replaces the first.
    [Test]
    procedure SameFieldReplaced_Modify()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'QA', 'R', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'QA', 'R', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'QA', 'R', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'QA', 'R', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post m2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'QA', 'R', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'QA', 'R', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then a second filter on Qty (4..6) that replaces the first.
    [Test]
    procedure SameFieldReplaced_ModifyOnFilterField()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'QA', 'R', 'Rec', true, true), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'QA', 'R', 'Ref', true, true), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'QA', 'R', 'Rec', true, true), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'QA', 'R', 'Ref', true, true), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post m2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'QA', 'R', 'Rec', true, true), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'QA', 'R', 'Ref', true, true), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then a second filter on Qty (4..6) that replaces the first.
    [Test]
    procedure SameFieldReplaced_Insert()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'i7 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|i8 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|i0 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Insert', 'before', 'QA', 'R', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Insert', 'before', 'QA', 'R', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'i7 0[Grp: A] 2[Note: <=999] n6 k1|post i7 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|i8 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|i0 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Insert', 'row1', 'QA', 'R', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Insert', 'row1', 'QA', 'R', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'i7 0[Grp: A] 2[Note: <=999] n6 k1|post i7 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|i8 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post i8 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|i0 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Insert', 'rows12', 'QA', 'R', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Insert', 'rows12', 'QA', 'R', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then a second filter on Qty (4..6) that replaces the first.
    [Test]
    procedure SameFieldReplaced_Rename()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'x1 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|r11 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|x2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|r12 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|x3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|r13 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|x4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|r14 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Rename', 'before', 'QA', 'R', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Rename', 'before', 'QA', 'R', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'x1 0[Grp: A] 2[Note: <=999] n6 k1|r11 0[Grp: A] 2[Note: <=999] n6 k1|post r11 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|x2 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|r12 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|x3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|r13 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|x4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|r14 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Rename', 'row1', 'QA', 'R', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Rename', 'row1', 'QA', 'R', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'x1 0[Grp: A] 2[Note: <=999] n6 k1|r11 0[Grp: A] 2[Note: <=999] n6 k1|post r11 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r12 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post r12 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|x3 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|r13 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|x4 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1|r14 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Qty: 4..6, Amt: <>30] 2[Note: <=999] set=[Qty: 4..6, Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Rename', 'rows12', 'QA', 'R', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Rename', 'rows12', 'QA', 'R', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then SetRange(Qty) without value removes the Qty filter.
    [Test]
    procedure OneFilterRemoved_DeleteAll()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'd1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|d2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|d4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|d5 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=3:3:30:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'QA', 'X', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'QA', 'X', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'QA', 'X', 'Rec', false, false), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('DeleteAll', 'before', 'QA', 'X', 'Ref', false, false), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|d2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|d4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|d5 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=3:3:30:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'QA', 'X', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'QA', 'X', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'QA', 'X', 'Rec', false, false), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('DeleteAll', 'row1', 'QA', 'X', 'Ref', false, false), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post d2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|d4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|d5 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n2 k1|d6 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=3:3:30:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'QA', 'X', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'QA', 'X', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'QA', 'X', 'Rec', false, false), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('DeleteAll', 'rows12', 'QA', 'X', 'Ref', false, false), 'rows12, setter Ref, RunTrigger false');
    end;

    // Qty 2..6 and Amt <>30, then SetRange(Qty) without value removes the Qty filter.
    [Test]
    procedure OneFilterRemoved_ModifyAll()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m5 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m6 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:30 6:6:60:30 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'X', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'X', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'X', 'Rec', false, false), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'X', 'Ref', false, false), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m5 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m6 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:30 6:6:60:30 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'X', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'X', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'X', 'Rec', false, false), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'X', 'Ref', false, false), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m5 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m6 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:0 4:4:40:30 5:5:50:30 6:6:60:30 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'X', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'X', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'X', 'Rec', false, false), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'X', 'Ref', false, false), 'rows12, setter Ref, RunTrigger false');
    end;

    // Qty 2..6 and Amt <>30, then SetRange(Qty) without value removes the Qty filter.
    [Test]
    procedure OneFilterRemoved_ModifyAllOnFilterField()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:30:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'X', 'Rec', true, true), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'X', 'Ref', true, true), 'before, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'X', 'Rec', false, true), 'before, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedBefore, C.Cell('ModifyAll', 'before', 'QA', 'X', 'Ref', false, true), 'before, setter Ref, RunTrigger false');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:30:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'X', 'Rec', true, true), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'X', 'Ref', true, true), 'row1, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'X', 'Rec', false, true), 'row1, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRow1, C.Cell('ModifyAll', 'row1', 'QA', 'X', 'Ref', false, true), 'row1, setter Ref, RunTrigger false');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|m5 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n2 k1|m6 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n1 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:30:0 6:6:30:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'X', 'Rec', true, true), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'X', 'Ref', true, true), 'rows12, setter Ref, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'X', 'Rec', false, true), 'rows12, setter Rec, RunTrigger false');
        Assert.AreEqual(ExpectedRows12, C.Cell('ModifyAll', 'rows12', 'QA', 'X', 'Ref', false, true), 'rows12, setter Ref, RunTrigger false');
    end;

    // Qty 2..6 and Amt <>30, then SetRange(Qty) without value removes the Qty filter.
    [Test]
    procedure OneFilterRemoved_Delete()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'd1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|d2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|d3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Delete', 'before', 'QA', 'X', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Delete', 'before', 'QA', 'X', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|d2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|d3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Delete', 'row1', 'QA', 'X', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Delete', 'row1', 'QA', 'X', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'd1 0[Grp: A] 2[Note: <=999] n6 k1|post d1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|d2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post d2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|d3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|d4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Delete', 'rows12', 'QA', 'X', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Delete', 'rows12', 'QA', 'X', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then SetRange(Qty) without value removes the Qty filter.
    [Test]
    procedure OneFilterRemoved_Modify()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'QA', 'X', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'QA', 'X', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'QA', 'X', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'QA', 'X', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:10:30 2:2:20:30 3:3:30:30 4:4:40:30 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'QA', 'X', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'QA', 'X', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then SetRange(Qty) without value removes the Qty filter.
    [Test]
    procedure OneFilterRemoved_ModifyOnFilterField()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'm1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|m3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'QA', 'X', 'Rec', true, true), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Modify', 'before', 'QA', 'X', 'Ref', true, true), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|m3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'QA', 'X', 'Rec', true, true), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Modify', 'row1', 'QA', 'X', 'Ref', true, true), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'm1 0[Grp: A] 2[Note: <=999] n6 k1|post m1 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|m2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post m2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n4 k1|m3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1|m4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n3 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=1:1:30:0 2:2:30:0 3:3:30:0 4:4:30:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'QA', 'X', 'Rec', true, true), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Modify', 'rows12', 'QA', 'X', 'Ref', true, true), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then SetRange(Qty) without value removes the Qty filter.
    [Test]
    procedure OneFilterRemoved_Insert()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'i7 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|i8 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|i0 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n6 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Insert', 'before', 'QA', 'X', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Insert', 'before', 'QA', 'X', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'i7 0[Grp: A] 2[Note: <=999] n6 k1|post i7 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|i8 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|i0 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n6 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Insert', 'row1', 'QA', 'X', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Insert', 'row1', 'QA', 'X', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'i7 0[Grp: A] 2[Note: <=999] n6 k1|post i7 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|i8 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post i8 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|i0 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n6 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=0:0:0:0 1:1:10:0 2:2:20:0 3:3:30:0 4:4:40:0 5:5:50:0 6:6:60:0 7:3:30:0 8:8:80:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Insert', 'rows12', 'QA', 'X', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Insert', 'rows12', 'QA', 'X', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;

    // Qty 2..6 and Amt <>30, then SetRange(Qty) without value removes the Qty filter.
    [Test]
    procedure OneFilterRemoved_Rename()
    var
        ExpectedBefore: Text;
        ExpectedRow1: Text;
        ExpectedRows12: Text;
    begin
        ExpectedBefore := 'x1 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|r11 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|x2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|r12 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|x3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|r13 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|x4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|r14 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedBefore, C.Cell('Rename', 'before', 'QA', 'X', 'Rec', true, false), 'before, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedBefore, C.Cell('Rename', 'before', 'QA', 'X', 'Ref', true, false), 'before, setter Ref, RunTrigger true');
        ExpectedRow1 := 'x1 0[Grp: A] 2[Note: <=999] n6 k1|r11 0[Grp: A] 2[Note: <=999] n6 k1|post r11 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|x2 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|r12 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|x3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|r13 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|x4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|r14 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRow1, C.Cell('Rename', 'row1', 'QA', 'X', 'Rec', true, false), 'row1, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRow1, C.Cell('Rename', 'row1', 'QA', 'X', 'Ref', true, false), 'row1, setter Ref, RunTrigger true');
        ExpectedRows12 := 'x1 0[Grp: A] 2[Note: <=999] n6 k1|r11 0[Grp: A] 2[Note: <=999] n6 k1|post r11 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|x2 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|r12 0[Grp: A] 1[Qty: 2..6, Amt: <>30] 2[Note: <=999] n4 k1|post r12 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|x3 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|r13 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|x4 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1|r14 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] n5 k1| w= 0[Grp: A] 1[Amt: <>30] 2[Note: <=999] set=[Amt: <>30] err=[] rows=11:1:10:0 12:2:20:0 13:3:30:0 14:4:40:0 5:5:50:0 6:6:60:0 #';
        Assert.AreEqual(ExpectedRows12, C.Cell('Rename', 'rows12', 'QA', 'X', 'Rec', true, false), 'rows12, setter Rec, RunTrigger true');
        Assert.AreEqual(ExpectedRows12, C.Cell('Rename', 'rows12', 'QA', 'X', 'Ref', true, false), 'rows12, setter Ref, RunTrigger true');
    end;
}
