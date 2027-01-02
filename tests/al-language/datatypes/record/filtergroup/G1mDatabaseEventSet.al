// Writes on a table with a filter in filter group 1 (the global group) and the table's global database triggers on
// (GetDatabaseTableTriggerSetup). Each OnDatabase* event is logged as: event letter (i, m, d, r, x = xRecRef) and key
// value, the filters of each filter group of the RecordRef, n = Count(), k = CurrentKeyIndex() (D = descending,
// M = MarkedOnly). "post" is the RecordRef of the first event, read again after the subscriber acted. set=[..] is the
// group 1 filter afterwards, rows=No.:Qty:Note the table afterwards.
// Measured as a standalone extension on BC 27.5, 28.5 and 29.0: 540 cells, the same result on the three versions.
// R1 An event's RecordRef is in group 0. Group 1 is the set as it is when read: one live set, also on a RecordRef
//    that was already handed over.
// R2 The other groups, key, direction and marks are the writing variable's own.
// R3 Count() counts the rows that match all of them at that moment.
// R4 DeleteAll and ModifyAll keep the own filters they started with. They read the set again for each next row.
// R5 The RecordRef of ModifyAll is on key 1 (descending stays). The others show the writer's key.
// R6 Insert, Modify, Delete and Rename show the writer's filters live: a group 2 filter that the subscriber adds to the
//    writer shows. After Rename it is gone again.
// R7 A nested Delete through a second variable shows that variable's filters and the set, nothing of the outer write.
// R8 A renamed row keeps its mark.
// The first-write tests cover Insert only: the other writes need rows from install code.
table 93880 "LT G1M Item"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 93881 "LT G1M First 1"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 93882 "LT G1M First 2"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 93883 "LT G1M First 3"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 93884 "LT G1M First 4"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 93885 "LT G1M First 5"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 93886 "LT G1M First 6"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Qty) { }
    }
}

codeunit 93880 "LT G1M Ctx"
{
    SingleInstance = true;

    var
        W: Record "LT G1M Item";
        S: Record "LT G1M Item";
        WR: RecordRef;
        T: Text;
        Action: Text;
        SetOwner: Text;
        Kind: Text;
        Armed: Boolean;

    procedure Add(X: Text)
    begin
        T += X + '|';
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := T;
        T := '';
        exit(R);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if not Mine(TableId) then
            exit;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
        OnDatabaseRename := true;
    end;

    local procedure Mine(TableId: Integer): Boolean
    begin
        exit((TableId >= 93880) and (TableId <= 93886));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnIns(RecRef: RecordRef)
    begin
        See('i', RecRef);
        First(RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure OnMod(RecRef: RecordRef)
    begin
        See('m', RecRef);
        First(RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDel(RecRef: RecordRef)
    begin
        See('d', RecRef);
        First(RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseRename', '', false, false)]
    local procedure OnRen(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        See('r', RecRef);
        See('x', xRecRef);
        First(RecRef);
    end;

    local procedure See(Ev: Text; var RecRef: RecordRef)
    var
        G: Integer;
        I: Integer;
        F: Text;
        X: Text;
    begin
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
        X += ' n' + Format(RecRef.Count()) + ' k' + Format(RecRef.CurrentKeyIndex());
        if not RecRef.Ascending() then
            X += 'D';
        if RecRef.MarkedOnly() then
            X += 'M';
        Add(X);
    end;

    // What the subscriber does while the first row of the statement is written.
    local procedure First(var RecRef: RecordRef)
    var
        O: Record "LT G1M Item";
        N: Record "LT G1M Item";
        G: Integer;
    begin
        if not Armed then
            exit;
        Armed := false;
        if Action = 'nothing' then
            exit;
        case Action of
            'replace':
                begin
                    O.FilterGroup(1);
                    O.SetRange(Qty, 4, 9);
                    O.FilterGroup(0);
                end;
            'setterback':
                begin
                    S.FilterGroup(1);
                    S.SetRange(Qty);
                    S.FilterGroup(0);
                end;
            'freshback':
                begin
                    O.FilterGroup(1);
                    O.SetRange(Qty);
                    O.FilterGroup(0);
                end;
            'holderback':
                if Kind = 'Ref' then begin
                    G := WR.FilterGroup();
                    WR.FilterGroup(1);
                    WR.Field(2).SetRange();
                    WR.FilterGroup(G);
                end else begin
                    G := W.FilterGroup();
                    W.FilterGroup(1);
                    W.SetRange(Qty);
                    W.FilterGroup(G);
                end;
            'group2':
                if SetOwner = 'other' then begin
                    S.FilterGroup(2);
                    S.SetFilter(Note, '0');
                    S.FilterGroup(0);
                end else
                    if Kind = 'Ref' then begin
                        G := WR.FilterGroup();
                        WR.FilterGroup(2);
                        WR.Field(3).SetFilter('0');
                        WR.FilterGroup(G);
                    end else begin
                        G := W.FilterGroup();
                        W.FilterGroup(2);
                        W.SetFilter(Note, '0');
                        W.FilterGroup(G);
                    end;
            'nest':
                if N.Get('9') then
                    N.Delete()
                else
                    Add('noget');
            'nestf':
                begin
                    N.SetFilter(Qty, '<=9');
                    if N.Get('9') then
                        N.Delete()
                    else
                        Add('noget');
                end;
        end;
        See('post ', RecRef);
    end;

    local procedure ClearSet()
    var
        C: Record "LT G1M Item";
    begin
        C.FilterGroup(1);
        C.SetRange(Qty);
        C.FilterGroup(0);
    end;

    local procedure Seed()
    var
        R: Record "LT G1M Item";
        I: Integer;
    begin
        R.DeleteAll();
        for I := 1 to 6 do begin
            R.Init();
            R."No." := Format(I);
            R.Qty := I;
            R.Insert();
        end;
        R.Init();
        R."No." := '9';
        R.Qty := 9;
        R.Insert();
    end;

    local procedure Rows(): Text
    var
        R: Record "LT G1M Item";
        X: Text;
    begin
        if R.FindSet() then
            repeat
                X += R."No." + ':' + Format(R.Qty) + ':' + Format(R.Note) + ' ';
            until R.Next() = 0;
        exit(X);
    end;

    local procedure SetNow(): Text
    var
        C: Record "LT G1M Item";
    begin
        C.FilterGroup(1);
        exit(C.GetFilters());
    end;

    local procedure Key1(No: Text): RecordId
    var
        R: Record "LT G1M Item";
    begin
        R."No." := CopyStr(No, 1, 20);
        exit(R.RecordId());
    end;

    local procedure Prepare(State: Text)
    var
        R: Record "LT G1M Item";
        No: Text;
    begin
        if Kind = 'Rec' then begin
            if SetOwner = 'holder' then begin
                W.FilterGroup(1);
                W.SetFilter(Qty, '2..6');
                W.FilterGroup(0);
            end;
            case State of
                'f0':
                    W.SetFilter(Qty, '<=5');
                'f02':
                    begin
                        W.SetFilter(Qty, '<=5');
                        W.FilterGroup(2);
                        W.SetFilter("No.", '<>5');
                        W.FilterGroup(0);
                    end;
                'key':
                    begin
                        W.SetCurrentKey(Qty);
                        W.Ascending(false);
                    end;
                'mark':
                    begin
                        foreach No in Marks() do begin
                            W.Get(No);
                            W.Mark(true);
                        end;
                        W.MarkedOnly(true);
                    end;
            end;
        end else begin
            WR.Open(Database::"LT G1M Item");
            if SetOwner = 'holder' then begin
                WR.FilterGroup(1);
                WR.Field(2).SetFilter('2..6');
                WR.FilterGroup(0);
            end;
            case State of
                'f0':
                    WR.Field(2).SetFilter('<=5');
                'f02':
                    begin
                        WR.Field(2).SetFilter('<=5');
                        WR.FilterGroup(2);
                        WR.Field(1).SetFilter('<>5');
                        WR.FilterGroup(0);
                    end;
                'key':
                    begin
                        WR.CurrentKeyIndex(2);
                        WR.Ascending(false);
                    end;
                'mark':
                    begin
                        foreach No in Marks() do begin
                            WR.Get(Key1(No));
                            WR.Mark(true);
                        end;
                        WR.MarkedOnly(true);
                    end;
            end;
        end;
    end;

    local procedure Marks() L: List of [Text]
    begin
        L.Add('1');
        L.Add('2');
        L.Add('3');
        L.Add('4');
    end;

    local procedure RecStatement(Stmt: Text; Trg: Boolean)
    var
        I: Integer;
        No: Code[20];
    begin
        case Stmt of
            'DeleteAll':
                if Trg then
                    W.DeleteAll(true)
                else
                    W.DeleteAll();
            'ModifyAll':
                W.ModifyAll(Note, 5);
            'Insert':
                for I := 1 to 3 do begin
                    W.Init();
                    W."No." := SelectStr(I, '7,8,0');
                    W.Qty := SelectInt(I);
                    W.Insert();
                end;
            else
                for I := 2 to 4 do begin
                    No := CopyStr(Format(I), 1, 20);
                    if not W.Get(No) then
                        Add('noget ' + No)
                    else
                        case Stmt of
                            'Modify':
                                begin
                                    W.Note := 7;
                                    W.Modify();
                                end;
                            'Rename':
                                W.Rename('1' + No);
                            'Delete':
                                if Trg then
                                    W.Delete(true)
                                else
                                    W.Delete();
                        end;
                end;
        end;
    end;

    local procedure SelectInt(I: Integer): Integer
    begin
        case I of
            1:
                exit(3);
            2:
                exit(8);
        end;
        exit(0);
    end;

    local procedure RefStatement(Stmt: Text; Trg: Boolean)
    var
        I: Integer;
        No: Text;
    begin
        case Stmt of
            'DeleteAll':
                if Trg then
                    WR.DeleteAll(true)
                else
                    WR.DeleteAll();
            'Insert':
                for I := 1 to 3 do begin
                    WR.Init();
                    WR.Field(1).Value(SelectStr(I, '7,8,0'));
                    WR.Field(2).Value(SelectInt(I));
                    WR.Field(3).Value(0);
                    WR.Insert();
                end;
            else
                for I := 2 to 4 do begin
                    No := Format(I);
                    if not WR.Get(Key1(No)) then
                        Add('noget ' + No)
                    else
                        case Stmt of
                            'Modify':
                                begin
                                    WR.Field(3).Value(7);
                                    WR.Modify();
                                end;
                            'Rename':
                                WR.Rename('1' + No);
                            'Delete':
                                if Trg then
                                    WR.Delete(true)
                                else
                                    WR.Delete();
                        end;
                end;
        end;
    end;

    procedure Cell(Stmt: Text; NewKind: Text; NewSet: Text; State: Text; NewAction: Text; Trg: Boolean): Text
    var
        Events: Text;
        After: Text;
    begin
        Armed := false;
        Clear(W);
        Clear(S);
        Clear(WR);
        ClearSet();
        Seed();
        Kind := NewKind;
        SetOwner := NewSet;
        Action := NewAction;
        if SetOwner = 'other' then begin
            S.FilterGroup(1);
            S.SetFilter(Qty, '2..6');
            S.FilterGroup(0);
        end;
        Prepare(State);
        Take();
        Armed := true;
        if Kind = 'Rec' then
            RecStatement(Stmt, Trg)
        else
            RefStatement(Stmt, Trg);
        Armed := false;
        Events := Take();
        After := '[' + SetNow() + ']';
        ClearSet();
        exit(Events + ' set=' + After + ' rows=' + Rows() + '#');
    end;
}

codeunit 93881 "LT G1M Event Set Tests"
{
    Subtype = Test;

    var
        C: Codeunit "LT G1M Ctx";
        Assert: Codeunit Assert;

    // R1, R4: the set is replaced on the first row. Later events show and delete by the new set.
    // Cells (BC 27.5, 28.5, 29.0): ABD_DeleteAll_Rec_other_plain_replace, ABD_DeleteAll_Rec_none_plain_replace, ABD_DeleteAll_Ref_holder_plain_replace.
    [Test]
    procedure SetReplaced_DeleteAll()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 4..9] n4 k1|d4 1[Qty: 4..9] n4 k1|d5 1[Qty: 4..9] n3 k1|d6 1[Qty: 4..9] n2 k1|d9 1[Qty: 4..9] n1 k1| set=[Qty: 4..9] rows=1:1:0 3:3:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'plain', 'replace', false), 'ABD_DeleteAll_Rec_other_plain_replace');
        Assert.AreEqual('d1 n7 k1|post 1 1[Qty: 4..9] n4 k1|d4 1[Qty: 4..9] n4 k1|d5 1[Qty: 4..9] n3 k1|d6 1[Qty: 4..9] n2 k1|d9 1[Qty: 4..9] n1 k1| set=[Qty: 4..9] rows=2:2:0 3:3:0 #',
            C.Cell('DeleteAll', 'Rec', 'none', 'plain', 'replace', false), 'ABD_DeleteAll_Rec_none_plain_replace');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 4..9] n4 k1|d4 1[Qty: 4..9] n4 k1|d5 1[Qty: 4..9] n3 k1|d6 1[Qty: 4..9] n2 k1|d9 1[Qty: 4..9] n1 k1| set=[Qty: 4..9] rows=1:1:0 3:3:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'plain', 'replace', false), 'ABD_DeleteAll_Ref_holder_plain_replace');
    end;

    // R1, R4: the set is replaced on the first row. Later rows are those of the new set.
    // Cells (BC 27.5, 28.5, 29.0): ABD_ModifyAll_Rec_other_plain_replace, ABD_ModifyAll_Rec_holder_plain_replace, ABD_ModifyAll_Rec_none_plain_replace.
    [Test]
    procedure SetReplaced_ModifyAll()
    begin
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 4..9] n4 k1|m4 1[Qty: 4..9] n4 k1|m5 1[Qty: 4..9] n4 k1|m6 1[Qty: 4..9] n4 k1|m9 1[Qty: 4..9] n4 k1| set=[Qty: 4..9] rows=1:1:0 2:2:5 3:3:0 4:4:5 5:5:5 6:6:5 9:9:5 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'plain', 'replace', false), 'ABD_ModifyAll_Rec_other_plain_replace');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 4..9] n4 k1|m4 1[Qty: 4..9] n4 k1|m5 1[Qty: 4..9] n4 k1|m6 1[Qty: 4..9] n4 k1|m9 1[Qty: 4..9] n4 k1| set=[Qty: 4..9] rows=1:1:0 2:2:5 3:3:0 4:4:5 5:5:5 6:6:5 9:9:5 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'plain', 'replace', false), 'ABD_ModifyAll_Rec_holder_plain_replace');
        Assert.AreEqual('m1 n7 k1|post 1 1[Qty: 4..9] n4 k1|m4 1[Qty: 4..9] n4 k1|m5 1[Qty: 4..9] n4 k1|m6 1[Qty: 4..9] n4 k1|m9 1[Qty: 4..9] n4 k1| set=[Qty: 4..9] rows=1:1:5 2:2:0 3:3:0 4:4:5 5:5:5 6:6:5 9:9:5 #',
            C.Cell('ModifyAll', 'Rec', 'none', 'plain', 'replace', false), 'ABD_ModifyAll_Rec_none_plain_replace');
    end;

    // R1: the RecordRef already handed over and later events show the new set.
    // Cells (BC 27.5, 28.5, 29.0): ABD_Delete_Rec_other_plain_replace, ABD_Insert_Ref_other_plain_replace, ABD_Modify_Rec_holder_plain_replace, ABD_Rename_Rec_none_plain_replace.
    [Test]
    procedure SetReplaced_OneRowWrites()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 4..9] n4 k1|d3 1[Qty: 4..9] n4 k1|d4 1[Qty: 4..9] n4 k1| set=[Qty: 4..9] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Delete', 'Rec', 'other', 'plain', 'replace', false), 'ABD_Delete_Rec_other_plain_replace');
        Assert.AreEqual('i7 1[Qty: 2..6] n5 k1|post 7 1[Qty: 4..9] n4 k1|i8 1[Qty: 4..9] n4 k1|i0 1[Qty: 4..9] n5 k1| set=[Qty: 4..9] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 9:9:0 #',
            C.Cell('Insert', 'Ref', 'other', 'plain', 'replace', false), 'ABD_Insert_Ref_other_plain_replace');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 4..9] n4 k1|m3 1[Qty: 4..9] n4 k1|m4 1[Qty: 4..9] n4 k1| set=[Qty: 4..9] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Modify', 'Rec', 'holder', 'plain', 'replace', false), 'ABD_Modify_Rec_holder_plain_replace');
        Assert.AreEqual('r12 n7 k1|x2 n7 k1|post 12 1[Qty: 4..9] n4 k1|r13 1[Qty: 4..9] n4 k1|x3 1[Qty: 4..9] n4 k1|r14 1[Qty: 4..9] n4 k1|x4 1[Qty: 4..9] n4 k1| set=[Qty: 4..9] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Rec', 'none', 'plain', 'replace', false), 'ABD_Rename_Rec_none_plain_replace');
    end;

    // R1, R4: another variable takes the set back. DeleteAll goes on over all rows.
    // Cells (BC 27.5, 28.5, 29.0): ABD_DeleteAll_Rec_other_plain_freshback, ABD_DeleteAll_Ref_holder_plain_freshback.
    [Test]
    procedure SetTakenBackByFreshVariable_DeleteAll()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 n7 k1|d3 n6 k1|d4 n5 k1|d5 n4 k1|d6 n3 k1|d9 n2 k1| set=[] rows=1:1:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'plain', 'freshback', false), 'ABD_DeleteAll_Rec_other_plain_freshback');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 n7 k1|d3 n6 k1|d4 n5 k1|d5 n4 k1|d6 n3 k1|d9 n2 k1| set=[] rows=1:1:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'plain', 'freshback', false), 'ABD_DeleteAll_Ref_holder_plain_freshback');
    end;

    // R1, R4: another variable takes the set back. ModifyAll goes on over all rows.
    // Cells (BC 27.5, 28.5, 29.0): ABD_ModifyAll_Rec_other_plain_freshback, ABD_ModifyAll_Rec_holder_plain_freshback.
    [Test]
    procedure SetTakenBackByFreshVariable_ModifyAll()
    begin
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 n7 k1|m3 n7 k1|m4 n7 k1|m5 n7 k1|m6 n7 k1|m9 n7 k1| set=[] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:5 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'plain', 'freshback', false), 'ABD_ModifyAll_Rec_other_plain_freshback');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 n7 k1|m3 n7 k1|m4 n7 k1|m5 n7 k1|m6 n7 k1|m9 n7 k1| set=[] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:5 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'plain', 'freshback', false), 'ABD_ModifyAll_Rec_holder_plain_freshback');
    end;

    // R1: no set is shown after another variable took it back.
    // Cells (BC 27.5, 28.5, 29.0): ABD_Delete_Rec_other_plain_freshback, ABD_Modify_Ref_holder_plain_freshback, ABD_Insert_Rec_other_plain_freshback, ABD_Rename_Ref_other_plain_freshback.
    [Test]
    procedure SetTakenBackByFreshVariable_OneRowWrites()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 n7 k1|d3 n6 k1|d4 n5 k1| set=[] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Delete', 'Rec', 'other', 'plain', 'freshback', false), 'ABD_Delete_Rec_other_plain_freshback');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 n7 k1|m3 n7 k1|m4 n7 k1| set=[] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Modify', 'Ref', 'holder', 'plain', 'freshback', false), 'ABD_Modify_Ref_holder_plain_freshback');
        Assert.AreEqual('i7 1[Qty: 2..6] n5 k1|post 7 n7 k1|i8 n8 k1|i0 n9 k1| set=[] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 9:9:0 #',
            C.Cell('Insert', 'Rec', 'other', 'plain', 'freshback', false), 'ABD_Insert_Rec_other_plain_freshback');
        Assert.AreEqual('r12 1[Qty: 2..6] n5 k1|x2 1[Qty: 2..6] n5 k1|post 12 n7 k1|r13 n7 k1|x3 n7 k1|r14 n7 k1|x4 n7 k1| set=[] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Ref', 'other', 'plain', 'freshback', false), 'ABD_Rename_Ref_other_plain_freshback');
    end;

    // R1, R4: the variable that set the set takes it back.
    // Cells (BC 27.5, 28.5, 29.0): ABD_DeleteAll_Rec_other_plain_setterback, ABD_ModifyAll_Rec_other_plain_setterback, ABD_Modify_Ref_other_plain_setterback.
    [Test]
    procedure SetTakenBackBySetter()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 n7 k1|d3 n6 k1|d4 n5 k1|d5 n4 k1|d6 n3 k1|d9 n2 k1| set=[] rows=1:1:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'plain', 'setterback', false), 'ABD_DeleteAll_Rec_other_plain_setterback');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 n7 k1|m3 n7 k1|m4 n7 k1|m5 n7 k1|m6 n7 k1|m9 n7 k1| set=[] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:5 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'plain', 'setterback', false), 'ABD_ModifyAll_Rec_other_plain_setterback');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 n7 k1|m3 n7 k1|m4 n7 k1| set=[] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Modify', 'Ref', 'other', 'plain', 'setterback', false), 'ABD_Modify_Ref_other_plain_setterback');
    end;

    // R1, R4: the writing variable set the set and it is taken back on that variable.
    // Cells (BC 27.5, 28.5, 29.0): ABD_DeleteAll_Rec_holder_plain_holderback, ABD_DeleteAll_Ref_holder_plain_holderback.
    [Test]
    procedure SetTakenBackOnHolder_DeleteAll()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 n7 k1|d3 n6 k1|d4 n5 k1|d5 n4 k1|d6 n3 k1|d9 n2 k1| set=[] rows=1:1:0 #',
            C.Cell('DeleteAll', 'Rec', 'holder', 'plain', 'holderback', false), 'ABD_DeleteAll_Rec_holder_plain_holderback');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 n7 k1|d3 n6 k1|d4 n5 k1|d5 n4 k1|d6 n3 k1|d9 n2 k1| set=[] rows=1:1:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'plain', 'holderback', false), 'ABD_DeleteAll_Ref_holder_plain_holderback');
    end;

    // R1, R4: the writing variable set the set and it is taken back on that variable.
    // Cells (BC 27.5, 28.5, 29.0): ABD_ModifyAll_Rec_holder_plain_holderback, ABD_ModifyAll_Rec_holder_f0_holderback.
    [Test]
    procedure SetTakenBackOnHolder_ModifyAll()
    begin
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 n7 k1|m3 n7 k1|m4 n7 k1|m5 n7 k1|m6 n7 k1|m9 n7 k1| set=[] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:5 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'plain', 'holderback', false), 'ABD_ModifyAll_Rec_holder_plain_holderback');
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|post 2 0[Qty: <=5] n5 k1|m3 0[Qty: <=5] n5 k1|m4 0[Qty: <=5] n5 k1|m5 0[Qty: <=5] n5 k1| set=[] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'f0', 'holderback', false), 'ABD_ModifyAll_Rec_holder_f0_holderback');
    end;

    // R1: taken back on the holder, later events show no set.
    // Cells (BC 27.5, 28.5, 29.0): ABD_Modify_Rec_holder_plain_holderback, ABD_Delete_Ref_holder_plain_holderback, ABD_Insert_Rec_holder_plain_holderback, ABD_Rename_Ref_holder_plain_holderback.
    [Test]
    procedure SetTakenBackOnHolder_OneRowWrites()
    begin
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 n7 k1|m3 n7 k1|m4 n7 k1| set=[] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Modify', 'Rec', 'holder', 'plain', 'holderback', false), 'ABD_Modify_Rec_holder_plain_holderback');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 n7 k1|d3 n6 k1|d4 n5 k1| set=[] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Delete', 'Ref', 'holder', 'plain', 'holderback', false), 'ABD_Delete_Ref_holder_plain_holderback');
        Assert.AreEqual('i7 1[Qty: 2..6] n5 k1|post 7 n7 k1|i8 n8 k1|i0 n9 k1| set=[] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 9:9:0 #',
            C.Cell('Insert', 'Rec', 'holder', 'plain', 'holderback', false), 'ABD_Insert_Rec_holder_plain_holderback');
        Assert.AreEqual('r12 1[Qty: 2..6] n5 k1|x2 1[Qty: 2..6] n5 k1|post 12 n7 k1|r13 n7 k1|x3 n7 k1|r14 n7 k1|x4 n7 k1| set=[] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Ref', 'holder', 'plain', 'holderback', false), 'ABD_Rename_Ref_holder_plain_holderback');
    end;

    // R2, R4: groups 0 and 2, key, direction and marks are those of the writing variable.
    // Cells (BC 27.5, 28.5, 29.0): ABC_DeleteAll_Rec_other_f02_nothing, ABC_DeleteAll_Ref_holder_f02_nothing, ABC_DeleteAll_Rec_other_key_nothing, ABC_DeleteAll_Ref_other_mark_nothing.
    [Test]
    procedure OwnGroupsKeyMarks_DeleteAll()
    begin
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1|d3 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n2 k1|d4 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n1 k1| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'f02', 'nothing', false), 'ABC_DeleteAll_Rec_other_f02_nothing');
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1|d3 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n2 k1|d4 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n1 k1| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'f02', 'nothing', false), 'ABC_DeleteAll_Ref_holder_f02_nothing');
        Assert.AreEqual('d6 1[Qty: 2..6] n5 k2D|d5 1[Qty: 2..6] n4 k2D|d4 1[Qty: 2..6] n3 k2D|d3 1[Qty: 2..6] n2 k2D|d2 1[Qty: 2..6] n1 k2D| set=[Qty: 2..6] rows=1:1:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'key', 'nothing', false), 'ABC_DeleteAll_Rec_other_key_nothing');
        Assert.AreEqual('d2 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|d3 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n2 k1M|d4 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n1 k1M| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('DeleteAll', 'Ref', 'other', 'mark', 'nothing', false), 'ABC_DeleteAll_Ref_other_mark_nothing');
    end;

    // R2, R4: groups 0 and 2 and marks are those of the writing variable.
    // Cells (BC 27.5, 28.5, 29.0): ABC_ModifyAll_Rec_other_f02_nothing, ABC_ModifyAll_Rec_holder_f02_nothing, ABC_ModifyAll_Rec_other_mark_nothing.
    [Test]
    procedure OwnGroupsMarks_ModifyAll()
    begin
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1|m3 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1|m4 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:0 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'f02', 'nothing', false), 'ABC_ModifyAll_Rec_other_f02_nothing');
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1|m3 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1|m4 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:0 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'f02', 'nothing', false), 'ABC_ModifyAll_Rec_holder_f02_nothing');
        Assert.AreEqual('m2 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|m3 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|m4 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:0 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'mark', 'nothing', false), 'ABC_ModifyAll_Rec_other_mark_nothing');
    end;

    // R2: groups 0 and 2, key, direction and marks are those of the writing variable.
    // Cells (BC 27.5, 28.5, 29.0): ABC_Modify_Rec_other_f02_nothing, ABC_Delete_Ref_holder_mark_nothing, ABC_Insert_Rec_other_key_nothing, ABC_Rename_Ref_none_f02_nothing.
    [Test]
    procedure OwnGroupsKeyMarks_OneRowWrites()
    begin
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1|m3 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1|m4 0[Qty: <=5] 1[Qty: 2..6] 2[No.: <>5] n3 k1| set=[Qty: 2..6] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Modify', 'Rec', 'other', 'f02', 'nothing', false), 'ABC_Modify_Rec_other_f02_nothing');
        Assert.AreEqual('d2 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|d3 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n2 k1M|d4 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n1 k1M| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Delete', 'Ref', 'holder', 'mark', 'nothing', false), 'ABC_Delete_Ref_holder_mark_nothing');
        Assert.AreEqual('i7 1[Qty: 2..6] n5 k2D|i8 1[Qty: 2..6] n6 k2D|i0 1[Qty: 2..6] n6 k2D| set=[Qty: 2..6] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 9:9:0 #',
            C.Cell('Insert', 'Rec', 'other', 'key', 'nothing', false), 'ABC_Insert_Rec_other_key_nothing');
        Assert.AreEqual('r12 0[Qty: <=5] 2[No.: <>5] n4 k1|x2 0[Qty: <=5] 2[No.: <>5] n4 k1|r13 0[Qty: <=5] 2[No.: <>5] n4 k1|x3 0[Qty: <=5] 2[No.: <>5] n4 k1|r14 0[Qty: <=5] 2[No.: <>5] n4 k1|x4 0[Qty: <=5] 2[No.: <>5] n4 k1| set=[] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Ref', 'none', 'f02', 'nothing', false), 'ABC_Rename_Ref_none_f02_nothing');
    end;

    // R3: Count() matches the set and the own filters at the moment of the event.
    // Cells (BC 27.5, 28.5, 29.0): ABC_DeleteAll_Rec_none_f0_nothing, ABC_DeleteAll_Rec_other_f0_nothing, ABC_DeleteAll_Rec_other_plain_nothing.
    [Test]
    procedure Count_DeleteAll()
    begin
        Assert.AreEqual('d1 0[Qty: <=5] n5 k1|d2 0[Qty: <=5] n4 k1|d3 0[Qty: <=5] n3 k1|d4 0[Qty: <=5] n2 k1|d5 0[Qty: <=5] n1 k1| set=[] rows=6:6:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'none', 'f0', 'nothing', false), 'ABC_DeleteAll_Rec_none_f0_nothing');
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d3 0[Qty: <=5] 1[Qty: 2..6] n3 k1|d4 0[Qty: <=5] 1[Qty: 2..6] n2 k1|d5 0[Qty: <=5] 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 6:6:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'f0', 'nothing', false), 'ABC_DeleteAll_Rec_other_f0_nothing');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1|d5 1[Qty: 2..6] n2 k1|d6 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'plain', 'nothing', false), 'ABC_DeleteAll_Rec_other_plain_nothing');
    end;

    // R3: Count() matches the set and the own filters at the moment of the event.
    // Cells (BC 27.5, 28.5, 29.0): ABC_ModifyAll_Rec_none_f0_nothing, ABC_ModifyAll_Rec_other_f0_nothing, ABC_ModifyAll_Rec_other_plain_nothing.
    [Test]
    procedure Count_ModifyAll()
    begin
        Assert.AreEqual('m1 0[Qty: <=5] n5 k1|m2 0[Qty: <=5] n5 k1|m3 0[Qty: <=5] n5 k1|m4 0[Qty: <=5] n5 k1|m5 0[Qty: <=5] n5 k1| set=[] rows=1:1:5 2:2:5 3:3:5 4:4:5 5:5:5 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'none', 'f0', 'nothing', false), 'ABC_ModifyAll_Rec_none_f0_nothing');
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m3 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m4 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m5 0[Qty: <=5] 1[Qty: 2..6] n4 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'f0', 'nothing', false), 'ABC_ModifyAll_Rec_other_f0_nothing');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|m3 1[Qty: 2..6] n5 k1|m4 1[Qty: 2..6] n5 k1|m5 1[Qty: 2..6] n5 k1|m6 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'plain', 'nothing', false), 'ABC_ModifyAll_Rec_other_plain_nothing');
    end;

    // R3: Count() matches the set and the own filters before each row is inserted.
    // Cells (BC 27.5, 28.5, 29.0): ABC_Insert_Rec_none_f0_nothing, ABC_Insert_Ref_other_plain_nothing, ABC_Insert_Rec_holder_f0_nothing.
    [Test]
    procedure Count_Insert()
    begin
        Assert.AreEqual('i7 0[Qty: <=5] n5 k1|i8 0[Qty: <=5] n6 k1|i0 0[Qty: <=5] n6 k1| set=[] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 9:9:0 #',
            C.Cell('Insert', 'Rec', 'none', 'f0', 'nothing', false), 'ABC_Insert_Rec_none_f0_nothing');
        Assert.AreEqual('i7 1[Qty: 2..6] n5 k1|i8 1[Qty: 2..6] n6 k1|i0 1[Qty: 2..6] n6 k1| set=[Qty: 2..6] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 9:9:0 #',
            C.Cell('Insert', 'Ref', 'other', 'plain', 'nothing', false), 'ABC_Insert_Ref_other_plain_nothing');
        Assert.AreEqual('i7 0[Qty: <=5] 1[Qty: 2..6] n4 k1|i8 0[Qty: <=5] 1[Qty: 2..6] n5 k1|i0 0[Qty: <=5] 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 9:9:0 #',
            C.Cell('Insert', 'Rec', 'holder', 'f0', 'nothing', false), 'ABC_Insert_Rec_holder_f0_nothing');
    end;

    // R4: DeleteAll keeps its own filter and reads the set again for each next row.
    // Cells (BC 27.5, 28.5, 29.0): ABD_DeleteAll_Rec_other_f0_replace, ABD_DeleteAll_Ref_holder_f0_replace, ABD_DeleteAll_Rec_other_f0_freshback.
    [Test]
    procedure DeleteAllKeepsOwnFilter_ReadsSetPerRow()
    begin
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|post 2 0[Qty: <=5] 1[Qty: 4..9] n2 k1|d4 0[Qty: <=5] 1[Qty: 4..9] n2 k1|d5 0[Qty: <=5] 1[Qty: 4..9] n1 k1| set=[Qty: 4..9] rows=1:1:0 3:3:0 6:6:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'f0', 'replace', false), 'ABD_DeleteAll_Rec_other_f0_replace');
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|post 2 0[Qty: <=5] 1[Qty: 4..9] n2 k1|d4 0[Qty: <=5] 1[Qty: 4..9] n2 k1|d5 0[Qty: <=5] 1[Qty: 4..9] n1 k1| set=[Qty: 4..9] rows=1:1:0 3:3:0 6:6:0 9:9:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'f0', 'replace', false), 'ABD_DeleteAll_Ref_holder_f0_replace');
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|post 2 0[Qty: <=5] n5 k1|d3 0[Qty: <=5] n4 k1|d4 0[Qty: <=5] n3 k1|d5 0[Qty: <=5] n2 k1| set=[] rows=1:1:0 6:6:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'f0', 'freshback', false), 'ABD_DeleteAll_Rec_other_f0_freshback');
    end;

    // R4: ModifyAll keeps its own filter and reads the set again for each next row.
    // Cells (BC 27.5, 28.5, 29.0): ABD_ModifyAll_Rec_other_f0_replace, ABD_ModifyAll_Rec_holder_f0_replace, ABD_ModifyAll_Rec_other_f0_freshback.
    [Test]
    procedure ModifyAllKeepsOwnFilter_ReadsSetPerRow()
    begin
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|post 2 0[Qty: <=5] 1[Qty: 4..9] n2 k1|m4 0[Qty: <=5] 1[Qty: 4..9] n2 k1|m5 0[Qty: <=5] 1[Qty: 4..9] n2 k1| set=[Qty: 4..9] rows=1:1:0 2:2:5 3:3:0 4:4:5 5:5:5 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'f0', 'replace', false), 'ABD_ModifyAll_Rec_other_f0_replace');
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|post 2 0[Qty: <=5] 1[Qty: 4..9] n2 k1|m4 0[Qty: <=5] 1[Qty: 4..9] n2 k1|m5 0[Qty: <=5] 1[Qty: 4..9] n2 k1| set=[Qty: 4..9] rows=1:1:0 2:2:5 3:3:0 4:4:5 5:5:5 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'f0', 'replace', false), 'ABD_ModifyAll_Rec_holder_f0_replace');
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|post 2 0[Qty: <=5] n5 k1|m3 0[Qty: <=5] n5 k1|m4 0[Qty: <=5] n5 k1|m5 0[Qty: <=5] n5 k1| set=[] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'f0', 'freshback', false), 'ABD_ModifyAll_Rec_other_f0_freshback');
    end;

    // R5: the RecordRef of ModifyAll is on key 1; a descending direction stays.
    // Cells (BC 27.5, 28.5, 29.0): ABC_ModifyAll_Rec_none_key_nothing, ABC_ModifyAll_Rec_other_key_nothing, ABC_ModifyAll_Rec_holder_key_nothing.
    [Test]
    procedure ModifyAll_RecordRefOnFirstKey()
    begin
        Assert.AreEqual('m9 n7 k1D|m6 n7 k1D|m5 n7 k1D|m4 n7 k1D|m3 n7 k1D|m2 n7 k1D|m1 n7 k1D| set=[] rows=1:1:5 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:5 #',
            C.Cell('ModifyAll', 'Rec', 'none', 'key', 'nothing', false), 'ABC_ModifyAll_Rec_none_key_nothing');
        Assert.AreEqual('m6 1[Qty: 2..6] n5 k1D|m5 1[Qty: 2..6] n5 k1D|m4 1[Qty: 2..6] n5 k1D|m3 1[Qty: 2..6] n5 k1D|m2 1[Qty: 2..6] n5 k1D| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'key', 'nothing', false), 'ABC_ModifyAll_Rec_other_key_nothing');
        Assert.AreEqual('m6 1[Qty: 2..6] n5 k1D|m5 1[Qty: 2..6] n5 k1D|m4 1[Qty: 2..6] n5 k1D|m3 1[Qty: 2..6] n5 k1D|m2 1[Qty: 2..6] n5 k1D| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'key', 'nothing', false), 'ABC_ModifyAll_Rec_holder_key_nothing');
    end;

    // R5: DeleteAll shows the writer's key.
    // Cells (BC 27.5, 28.5, 29.0): ABC_DeleteAll_Rec_none_key_nothing, ABC_DeleteAll_Ref_holder_key_nothing.
    [Test]
    procedure DeleteAll_RecordRefOnWritersKey()
    begin
        Assert.AreEqual('d9 n7 k2D|d6 n6 k2D|d5 n5 k2D|d4 n4 k2D|d3 n3 k2D|d2 n2 k2D|d1 n1 k2D| set=[] rows=#',
            C.Cell('DeleteAll', 'Rec', 'none', 'key', 'nothing', false), 'ABC_DeleteAll_Rec_none_key_nothing');
        Assert.AreEqual('d6 1[Qty: 2..6] n5 k2D|d5 1[Qty: 2..6] n4 k2D|d4 1[Qty: 2..6] n3 k2D|d3 1[Qty: 2..6] n2 k2D|d2 1[Qty: 2..6] n1 k2D| set=[Qty: 2..6] rows=1:1:0 9:9:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'key', 'nothing', false), 'ABC_DeleteAll_Ref_holder_key_nothing');
    end;

    // R5: a one-row write shows the writer's key.
    // Cells (BC 27.5, 28.5, 29.0): ABC_Modify_Ref_other_key_nothing, ABC_Delete_Rec_holder_key_nothing, ABC_Rename_Rec_none_key_nothing.
    [Test]
    procedure OneRowWrites_RecordRefOnWritersKey()
    begin
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k2D|m3 1[Qty: 2..6] n5 k2D|m4 1[Qty: 2..6] n5 k2D| set=[Qty: 2..6] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Modify', 'Ref', 'other', 'key', 'nothing', false), 'ABC_Modify_Ref_other_key_nothing');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k2D|d3 1[Qty: 2..6] n4 k2D|d4 1[Qty: 2..6] n3 k2D| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Delete', 'Rec', 'holder', 'key', 'nothing', false), 'ABC_Delete_Rec_holder_key_nothing');
        Assert.AreEqual('r12 n7 k2D|x2 n7 k2D|r13 n7 k2D|x3 n7 k2D|r14 n7 k2D|x4 n7 k2D| set=[] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Rec', 'none', 'key', 'nothing', false), 'ABC_Rename_Rec_none_key_nothing');
    end;

    // R4: a group 2 filter added to the writer does not show in DeleteAll.
    // Cells (BC 27.5, 28.5, 29.0): ABD_DeleteAll_Rec_holder_plain_group2, ABD_DeleteAll_Ref_holder_plain_group2.
    [Test]
    procedure Group2AddedOnHolder_DeleteAll()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1|d5 1[Qty: 2..6] n2 k1|d6 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'holder', 'plain', 'group2', false), 'ABD_DeleteAll_Rec_holder_plain_group2');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1|d5 1[Qty: 2..6] n2 k1|d6 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 9:9:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'plain', 'group2', false), 'ABD_DeleteAll_Ref_holder_plain_group2');
    end;

    // R4: a group 2 filter added to the writer does not show in ModifyAll.
    // Cells (BC 27.5, 28.5, 29.0): ABD_ModifyAll_Rec_holder_plain_group2, ABD_ModifyAll_Rec_holder_f0_group2.
    [Test]
    procedure Group2AddedOnHolder_ModifyAll()
    begin
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|m3 1[Qty: 2..6] n5 k1|m4 1[Qty: 2..6] n5 k1|m5 1[Qty: 2..6] n5 k1|m6 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'plain', 'group2', false), 'ABD_ModifyAll_Rec_holder_plain_group2');
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|post 2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m3 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m4 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m5 0[Qty: <=5] 1[Qty: 2..6] n4 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:0 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'f0', 'group2', false), 'ABD_ModifyAll_Rec_holder_f0_group2');
    end;

    // R6: the filter shows in the handed-over RecordRef and on later rows.
    // Cells (BC 27.5, 28.5, 29.0): ABD_Insert_Rec_holder_plain_group2, ABD_Insert_Ref_holder_plain_group2.
    [Test]
    procedure Group2AddedOnHolder_Insert()
    begin
        Assert.AreEqual('i7 1[Qty: 2..6] n5 k1|post 7 1[Qty: 2..6] 2[Note: 0] n5 k1|i8 1[Qty: 2..6] 2[Note: 0] n6 k1|i0 1[Qty: 2..6] 2[Note: 0] n6 k1| set=[Qty: 2..6] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 9:9:0 #',
            C.Cell('Insert', 'Rec', 'holder', 'plain', 'group2', false), 'ABD_Insert_Rec_holder_plain_group2');
        Assert.AreEqual('i7 1[Qty: 2..6] n5 k1|post 7 1[Qty: 2..6] 2[Note: 0] n5 k1|i8 1[Qty: 2..6] 2[Note: 0] n6 k1|i0 1[Qty: 2..6] 2[Note: 0] n6 k1| set=[Qty: 2..6] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 9:9:0 #',
            C.Cell('Insert', 'Ref', 'holder', 'plain', 'group2', false), 'ABD_Insert_Ref_holder_plain_group2');
    end;

    // R6: the filter shows in the handed-over RecordRef and on later rows.
    // Cells (BC 27.5, 28.5, 29.0): ABD_Modify_Rec_holder_plain_group2, ABD_Modify_Ref_holder_plain_group2, ABD_Delete_Rec_holder_plain_group2, ABD_Delete_Ref_holder_f0_group2.
    [Test]
    procedure Group2AddedOnHolder_ModifyDelete()
    begin
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] 2[Note: 0] n5 k1|m3 1[Qty: 2..6] 2[Note: 0] n4 k1|m4 1[Qty: 2..6] 2[Note: 0] n3 k1| set=[Qty: 2..6] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Modify', 'Rec', 'holder', 'plain', 'group2', false), 'ABD_Modify_Rec_holder_plain_group2');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] 2[Note: 0] n5 k1|m3 1[Qty: 2..6] 2[Note: 0] n4 k1|m4 1[Qty: 2..6] 2[Note: 0] n3 k1| set=[Qty: 2..6] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Modify', 'Ref', 'holder', 'plain', 'group2', false), 'ABD_Modify_Ref_holder_plain_group2');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] 2[Note: 0] n5 k1|d3 1[Qty: 2..6] 2[Note: 0] n4 k1|d4 1[Qty: 2..6] 2[Note: 0] n3 k1| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Delete', 'Rec', 'holder', 'plain', 'group2', false), 'ABD_Delete_Rec_holder_plain_group2');
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|post 2 0[Qty: <=5] 1[Qty: 2..6] 2[Note: 0] n4 k1|d3 0[Qty: <=5] 1[Qty: 2..6] 2[Note: 0] n3 k1|d4 0[Qty: <=5] 1[Qty: 2..6] 2[Note: 0] n2 k1| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Delete', 'Ref', 'holder', 'f0', 'group2', false), 'ABD_Delete_Ref_holder_f0_group2');
    end;

    // R6: after Rename the added filter is gone again.
    // Cells (BC 27.5, 28.5, 29.0): ABD_Rename_Rec_holder_plain_group2, ABD_Rename_Ref_holder_plain_group2.
    [Test]
    procedure Group2AddedOnHolder_Rename()
    begin
        Assert.AreEqual('r12 1[Qty: 2..6] n5 k1|x2 1[Qty: 2..6] n5 k1|post 12 1[Qty: 2..6] 2[Note: 0] n5 k1|r13 1[Qty: 2..6] n5 k1|x3 1[Qty: 2..6] n5 k1|r14 1[Qty: 2..6] n5 k1|x4 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Rec', 'holder', 'plain', 'group2', false), 'ABD_Rename_Rec_holder_plain_group2');
        Assert.AreEqual('r12 1[Qty: 2..6] n5 k1|x2 1[Qty: 2..6] n5 k1|post 12 1[Qty: 2..6] 2[Note: 0] n5 k1|r13 1[Qty: 2..6] n5 k1|x3 1[Qty: 2..6] n5 k1|r14 1[Qty: 2..6] n5 k1|x4 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Ref', 'holder', 'plain', 'group2', false), 'ABD_Rename_Ref_holder_plain_group2');
    end;

    // R2: a group 2 filter on the variable that set the set does not show in another variable's writes.
    // Cells (BC 27.5, 28.5, 29.0): ABD_DeleteAll_Rec_other_plain_group2, ABD_ModifyAll_Rec_other_plain_group2, ABD_Modify_Rec_other_plain_group2.
    [Test]
    procedure Group2AddedOnSetter()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1|d5 1[Qty: 2..6] n2 k1|d6 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'plain', 'group2', false), 'ABD_DeleteAll_Rec_other_plain_group2');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|m3 1[Qty: 2..6] n5 k1|m4 1[Qty: 2..6] n5 k1|m5 1[Qty: 2..6] n5 k1|m6 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 9:9:0 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'plain', 'group2', false), 'ABD_ModifyAll_Rec_other_plain_group2');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|m3 1[Qty: 2..6] n5 k1|m4 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Modify', 'Rec', 'other', 'plain', 'group2', false), 'ABD_Modify_Rec_other_plain_group2');
    end;

    // R7: a second variable deletes row 9. Its event shows its own filters and the set, nothing of the DeleteAll.
    // Cells (BC 27.5, 28.5, 29.0): ABD_DeleteAll_Rec_other_plain_nest, ABD_DeleteAll_Rec_none_plain_nest, ABD_DeleteAll_Ref_holder_f0_nest.
    [Test]
    procedure NestedDelete_DeleteAll()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|d9 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1|d5 1[Qty: 2..6] n2 k1|d6 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'plain', 'nest', false), 'ABD_DeleteAll_Rec_other_plain_nest');
        Assert.AreEqual('d1 n7 k1|d9 n7 k1|post 1 n6 k1|d2 n5 k1|d3 n4 k1|d4 n3 k1|d5 n2 k1|d6 n1 k1| set=[] rows=#',
            C.Cell('DeleteAll', 'Rec', 'none', 'plain', 'nest', false), 'ABD_DeleteAll_Rec_none_plain_nest');
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d9 1[Qty: 2..6] n5 k1|post 2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d3 0[Qty: <=5] 1[Qty: 2..6] n3 k1|d4 0[Qty: <=5] 1[Qty: 2..6] n2 k1|d5 0[Qty: <=5] 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 6:6:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'f0', 'nest', false), 'ABD_DeleteAll_Ref_holder_f0_nest');
    end;

    // R7: a second variable deletes row 9. Its event shows its own filters and the set, nothing of the ModifyAll.
    // Cells (BC 27.5, 28.5, 29.0): ABD_ModifyAll_Rec_other_plain_nest, ABD_ModifyAll_Rec_holder_f0_nest.
    [Test]
    procedure NestedDelete_ModifyAll()
    begin
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|d9 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|m3 1[Qty: 2..6] n5 k1|m4 1[Qty: 2..6] n5 k1|m5 1[Qty: 2..6] n5 k1|m6 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'plain', 'nest', false), 'ABD_ModifyAll_Rec_other_plain_nest');
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d9 1[Qty: 2..6] n5 k1|post 2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m3 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m4 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m5 0[Qty: <=5] 1[Qty: 2..6] n4 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:0 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'f0', 'nest', false), 'ABD_ModifyAll_Rec_holder_f0_nest');
    end;

    // R7: a second variable deletes row 9. Its event shows its own filters and the set, nothing of the outer write.
    // Cells (BC 27.5, 28.5, 29.0): ABD_Delete_Rec_other_f0_nest, ABD_Modify_Ref_holder_plain_nest, ABD_Insert_Rec_none_f0_nest, ABD_Rename_Rec_holder_plain_nest.
    [Test]
    procedure NestedDelete_OneRowWrites()
    begin
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d9 1[Qty: 2..6] n5 k1|post 2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d3 0[Qty: <=5] 1[Qty: 2..6] n3 k1|d4 0[Qty: <=5] 1[Qty: 2..6] n2 k1| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 #',
            C.Cell('Delete', 'Rec', 'other', 'f0', 'nest', false), 'ABD_Delete_Rec_other_f0_nest');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|d9 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|m3 1[Qty: 2..6] n5 k1|m4 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 #',
            C.Cell('Modify', 'Ref', 'holder', 'plain', 'nest', false), 'ABD_Modify_Ref_holder_plain_nest');
        Assert.AreEqual('i7 0[Qty: <=5] n5 k1|d9 n7 k1|post 7 0[Qty: <=5] n5 k1|i8 0[Qty: <=5] n6 k1|i0 0[Qty: <=5] n6 k1| set=[] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 #',
            C.Cell('Insert', 'Rec', 'none', 'f0', 'nest', false), 'ABD_Insert_Rec_none_f0_nest');
        Assert.AreEqual('r12 1[Qty: 2..6] n5 k1|x2 1[Qty: 2..6] n5 k1|d9 1[Qty: 2..6] n5 k1|post 12 1[Qty: 2..6] n5 k1|r13 1[Qty: 2..6] n5 k1|x3 1[Qty: 2..6] n5 k1|r14 1[Qty: 2..6] n5 k1|x4 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 #',
            C.Cell('Rename', 'Rec', 'holder', 'plain', 'nest', false), 'ABD_Rename_Rec_holder_plain_nest');
    end;

    // R7: a second variable with its own filter deletes row 9. Its event shows its own filters and the set, nothing of the DeleteAll.
    // Cells (BC 27.5, 28.5, 29.0): ABD_DeleteAll_Rec_other_plain_nestf, ABD_DeleteAll_Rec_none_plain_nestf, ABD_DeleteAll_Ref_holder_f0_nestf.
    [Test]
    procedure NestedDeleteOwnFilter_DeleteAll()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|d9 0[Qty: <=9] 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1|d5 1[Qty: 2..6] n2 k1|d6 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'plain', 'nestf', false), 'ABD_DeleteAll_Rec_other_plain_nestf');
        Assert.AreEqual('d1 n7 k1|d9 0[Qty: <=9] n7 k1|post 1 n6 k1|d2 n5 k1|d3 n4 k1|d4 n3 k1|d5 n2 k1|d6 n1 k1| set=[] rows=#',
            C.Cell('DeleteAll', 'Rec', 'none', 'plain', 'nestf', false), 'ABD_DeleteAll_Rec_none_plain_nestf');
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d9 0[Qty: <=9] 1[Qty: 2..6] n5 k1|post 2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d3 0[Qty: <=5] 1[Qty: 2..6] n3 k1|d4 0[Qty: <=5] 1[Qty: 2..6] n2 k1|d5 0[Qty: <=5] 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 6:6:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'f0', 'nestf', false), 'ABD_DeleteAll_Ref_holder_f0_nestf');
    end;

    // R7: a second variable with its own filter deletes row 9. Its event shows its own filters and the set, nothing of the ModifyAll.
    // Cells (BC 27.5, 28.5, 29.0): ABD_ModifyAll_Rec_other_plain_nestf, ABD_ModifyAll_Rec_holder_f0_nestf.
    [Test]
    procedure NestedDeleteOwnFilter_ModifyAll()
    begin
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|d9 0[Qty: <=9] 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|m3 1[Qty: 2..6] n5 k1|m4 1[Qty: 2..6] n5 k1|m5 1[Qty: 2..6] n5 k1|m6 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:5 #',
            C.Cell('ModifyAll', 'Rec', 'other', 'plain', 'nestf', false), 'ABD_ModifyAll_Rec_other_plain_nestf');
        Assert.AreEqual('m2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d9 0[Qty: <=9] 1[Qty: 2..6] n5 k1|post 2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m3 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m4 0[Qty: <=5] 1[Qty: 2..6] n4 k1|m5 0[Qty: <=5] 1[Qty: 2..6] n4 k1| set=[Qty: 2..6] rows=1:1:0 2:2:5 3:3:5 4:4:5 5:5:5 6:6:0 #',
            C.Cell('ModifyAll', 'Rec', 'holder', 'f0', 'nestf', false), 'ABD_ModifyAll_Rec_holder_f0_nestf');
    end;

    // R7: a second variable with its own filter deletes row 9. Its event shows its own filters and the set, nothing of the outer write.
    // Cells (BC 27.5, 28.5, 29.0): ABD_Delete_Rec_other_f0_nestf, ABD_Modify_Ref_holder_plain_nestf, ABD_Insert_Rec_none_f0_nestf, ABD_Rename_Rec_holder_plain_nestf.
    [Test]
    procedure NestedDeleteOwnFilter_OneRowWrites()
    begin
        Assert.AreEqual('d2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d9 0[Qty: <=9] 1[Qty: 2..6] n5 k1|post 2 0[Qty: <=5] 1[Qty: 2..6] n4 k1|d3 0[Qty: <=5] 1[Qty: 2..6] n3 k1|d4 0[Qty: <=5] 1[Qty: 2..6] n2 k1| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 #',
            C.Cell('Delete', 'Rec', 'other', 'f0', 'nestf', false), 'ABD_Delete_Rec_other_f0_nestf');
        Assert.AreEqual('m2 1[Qty: 2..6] n5 k1|d9 0[Qty: <=9] 1[Qty: 2..6] n5 k1|post 2 1[Qty: 2..6] n5 k1|m3 1[Qty: 2..6] n5 k1|m4 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 2:2:7 3:3:7 4:4:7 5:5:0 6:6:0 #',
            C.Cell('Modify', 'Ref', 'holder', 'plain', 'nestf', false), 'ABD_Modify_Ref_holder_plain_nestf');
        Assert.AreEqual('i7 0[Qty: <=5] n5 k1|d9 0[Qty: <=9] n7 k1|post 7 0[Qty: <=5] n5 k1|i8 0[Qty: <=5] n6 k1|i0 0[Qty: <=5] n6 k1| set=[] rows=0:0:0 1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:3:0 8:8:0 #',
            C.Cell('Insert', 'Rec', 'none', 'f0', 'nestf', false), 'ABD_Insert_Rec_none_f0_nestf');
        Assert.AreEqual('r12 1[Qty: 2..6] n5 k1|x2 1[Qty: 2..6] n5 k1|d9 0[Qty: <=9] 1[Qty: 2..6] n5 k1|post 12 1[Qty: 2..6] n5 k1|r13 1[Qty: 2..6] n5 k1|x3 1[Qty: 2..6] n5 k1|r14 1[Qty: 2..6] n5 k1|x4 1[Qty: 2..6] n5 k1| set=[Qty: 2..6] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 #',
            C.Cell('Rename', 'Rec', 'holder', 'plain', 'nestf', false), 'ABD_Rename_Rec_holder_plain_nestf');
    end;

    // R8: a renamed row keeps its mark, so Count() stays.
    // Cells (BC 27.5, 28.5, 29.0): ABC_Rename_Rec_none_mark_nothing, ABC_Rename_Rec_other_mark_nothing, ABC_Rename_Ref_holder_mark_nothing.
    [Test]
    procedure Rename_MarkedRowKeepsItsMark()
    begin
        Assert.AreEqual('r12 0[Marked: Yes] 1[Marked: Yes] 2[Marked: Yes] 3[Marked: Yes] n4 k1M|x2 0[Marked: Yes] 1[Marked: Yes] 2[Marked: Yes] 3[Marked: Yes] n4 k1M|r13 0[Marked: Yes] 1[Marked: Yes] 2[Marked: Yes] 3[Marked: Yes] n4 k1M|x3 0[Marked: Yes] 1[Marked: Yes] 2[Marked: Yes] 3[Marked: Yes] n4 k1M|r14 0[Marked: Yes] 1[Marked: Yes] 2[Marked: Yes] 3[Marked: Yes] n4 k1M|x4 0[Marked: Yes] 1[Marked: Yes] 2[Marked: Yes] 3[Marked: Yes] n4 k1M| set=[] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Rec', 'none', 'mark', 'nothing', false), 'ABC_Rename_Rec_none_mark_nothing');
        Assert.AreEqual('r12 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|x2 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|r13 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|x3 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|r14 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|x4 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M| set=[Qty: 2..6] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Rec', 'other', 'mark', 'nothing', false), 'ABC_Rename_Rec_other_mark_nothing');
        Assert.AreEqual('r12 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|x2 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|r13 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|x3 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|r14 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M|x4 0[Marked: Yes] 1[Marked: Yes, Qty: 2..6] 2[Marked: Yes] 3[Marked: Yes] n3 k1M| set=[Qty: 2..6] rows=1:1:0 12:2:0 13:3:0 14:4:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Rename', 'Ref', 'holder', 'mark', 'nothing', false), 'ABC_Rename_Ref_holder_mark_nothing');
    end;

    // R1: DeleteAll(true) and Delete(true) give the events of the calls without RunTrigger.
    // Cells (BC 27.5, 28.5, 29.0): E_DeleteAll_Rec_other_plain_nothing_trg, E_DeleteAll_Ref_holder_plain_nothing_trg, E_Delete_Rec_holder_plain_nothing_trg, E_Delete_Ref_other_plain_nothing_trg.
    [Test]
    procedure RunTrigger_SameAsWithout()
    begin
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1|d5 1[Qty: 2..6] n2 k1|d6 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 9:9:0 #',
            C.Cell('DeleteAll', 'Rec', 'other', 'plain', 'nothing', true), 'E_DeleteAll_Rec_other_plain_nothing_trg');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1|d5 1[Qty: 2..6] n2 k1|d6 1[Qty: 2..6] n1 k1| set=[Qty: 2..6] rows=1:1:0 9:9:0 #',
            C.Cell('DeleteAll', 'Ref', 'holder', 'plain', 'nothing', true), 'E_DeleteAll_Ref_holder_plain_nothing_trg');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Delete', 'Rec', 'holder', 'plain', 'nothing', true), 'E_Delete_Rec_holder_plain_nothing_trg');
        Assert.AreEqual('d2 1[Qty: 2..6] n5 k1|d3 1[Qty: 2..6] n4 k1|d4 1[Qty: 2..6] n3 k1| set=[Qty: 2..6] rows=1:1:0 5:5:0 6:6:0 9:9:0 #',
            C.Cell('Delete', 'Ref', 'other', 'plain', 'nothing', true), 'E_Delete_Ref_other_plain_nothing_trg');
    end;

    // R1, R3: the first write of the session on a table no other code uses. Empty table, so the values follow
    // the cells F_Insert_Rec_none_plain_nothing and F_Insert_Ref_none_plain_nothing (BC 27.5, 28.5, 29.0, seeded rows)
    // without their seeded rows.
    [Test]
    procedure FirstWrite_Insert_NoSet()
    var
        WRec: Record "LT G1M First 1";
        SRec: Record "LT G1M First 1";
        XRec: Record "LT G1M First 1";
        WRef: Record "LT G1M First 2";
        SRef: Record "LT G1M First 2";
        XRef: Record "LT G1M First 2";
        WR: RecordRef;
    begin
        C.Take();
        WRec.Init();
        WRec."No." := '7';
        WRec.Qty := 3;
        WRec.Insert();
        WRec.Init();
        WRec."No." := '8';
        WRec.Qty := 8;
        WRec.Insert();
        WRec.Init();
        WRec."No." := '0';
        WRec.Qty := 0;
        WRec.Insert();
        Assert.AreEqual('i7 n0 k1|i8 n1 k1|i0 n2 k1|', C.Take(), 'events Rec');
        XRec.FilterGroup(1);
        Assert.AreEqual('', XRec.GetFilters(), 'set Rec');
        XRec.SetRange(Qty);
        XRec.FilterGroup(0);
        Assert.AreEqual('0:0:0 7:3:0 8:8:0 ', RowsOf(Database::"LT G1M First 1"), 'rows Rec');
        C.Take();
        WR.Open(Database::"LT G1M First 2");
        WR.Init();
        WR.Field(1).Value('7');
        WR.Field(2).Value(3);
        WR.Field(3).Value(0);
        WR.Insert();
        WR.Init();
        WR.Field(1).Value('8');
        WR.Field(2).Value(8);
        WR.Field(3).Value(0);
        WR.Insert();
        WR.Init();
        WR.Field(1).Value('0');
        WR.Field(2).Value(0);
        WR.Field(3).Value(0);
        WR.Insert();
        Assert.AreEqual('i7 n0 k1|i8 n1 k1|i0 n2 k1|', C.Take(), 'events Ref');
        XRef.FilterGroup(1);
        Assert.AreEqual('', XRef.GetFilters(), 'set Ref');
        XRef.SetRange(Qty);
        XRef.FilterGroup(0);
        Assert.AreEqual('0:0:0 7:3:0 8:8:0 ', RowsOf(Database::"LT G1M First 2"), 'rows Ref');
    end;

    // R1, R3: the first write of the session on a table no other code uses. Empty table, so the values follow
    // the cells F_Insert_Rec_other_plain_nothing and F_Insert_Ref_other_plain_nothing (BC 27.5, 28.5, 29.0, seeded rows)
    // without their seeded rows.
    [Test]
    procedure FirstWrite_Insert_SetByAnotherVariable()
    var
        WRec: Record "LT G1M First 3";
        SRec: Record "LT G1M First 3";
        XRec: Record "LT G1M First 3";
        WRef: Record "LT G1M First 4";
        SRef: Record "LT G1M First 4";
        XRef: Record "LT G1M First 4";
        WR: RecordRef;
    begin
        C.Take();
        SRec.FilterGroup(1);
        SRec.SetFilter(Qty, '2..6');
        SRec.FilterGroup(0);
        WRec.Init();
        WRec."No." := '7';
        WRec.Qty := 3;
        WRec.Insert();
        WRec.Init();
        WRec."No." := '8';
        WRec.Qty := 8;
        WRec.Insert();
        WRec.Init();
        WRec."No." := '0';
        WRec.Qty := 0;
        WRec.Insert();
        Assert.AreEqual('i7 1[Qty: 2..6] n0 k1|i8 1[Qty: 2..6] n1 k1|i0 1[Qty: 2..6] n1 k1|', C.Take(), 'events Rec');
        XRec.FilterGroup(1);
        Assert.AreEqual('Qty: 2..6', XRec.GetFilters(), 'set Rec');
        XRec.SetRange(Qty);
        XRec.FilterGroup(0);
        Assert.AreEqual('0:0:0 7:3:0 8:8:0 ', RowsOf(Database::"LT G1M First 3"), 'rows Rec');
        C.Take();
        SRef.FilterGroup(1);
        SRef.SetFilter(Qty, '2..6');
        SRef.FilterGroup(0);
        WR.Open(Database::"LT G1M First 4");
        WR.Init();
        WR.Field(1).Value('7');
        WR.Field(2).Value(3);
        WR.Field(3).Value(0);
        WR.Insert();
        WR.Init();
        WR.Field(1).Value('8');
        WR.Field(2).Value(8);
        WR.Field(3).Value(0);
        WR.Insert();
        WR.Init();
        WR.Field(1).Value('0');
        WR.Field(2).Value(0);
        WR.Field(3).Value(0);
        WR.Insert();
        Assert.AreEqual('i7 1[Qty: 2..6] n0 k1|i8 1[Qty: 2..6] n1 k1|i0 1[Qty: 2..6] n1 k1|', C.Take(), 'events Ref');
        XRef.FilterGroup(1);
        Assert.AreEqual('Qty: 2..6', XRef.GetFilters(), 'set Ref');
        XRef.SetRange(Qty);
        XRef.FilterGroup(0);
        Assert.AreEqual('0:0:0 7:3:0 8:8:0 ', RowsOf(Database::"LT G1M First 4"), 'rows Ref');
    end;

    // R1, R3: the first write of the session on a table no other code uses. Empty table, so the values follow
    // the cells F_Insert_Rec_holder_plain_nothing and F_Insert_Ref_holder_plain_nothing (BC 27.5, 28.5, 29.0, seeded rows)
    // without their seeded rows.
    [Test]
    procedure FirstWrite_Insert_SetByTheWriter()
    var
        WRec: Record "LT G1M First 5";
        SRec: Record "LT G1M First 5";
        XRec: Record "LT G1M First 5";
        WRef: Record "LT G1M First 6";
        SRef: Record "LT G1M First 6";
        XRef: Record "LT G1M First 6";
        WR: RecordRef;
    begin
        C.Take();
        WRec.FilterGroup(1);
        WRec.SetFilter(Qty, '2..6');
        WRec.FilterGroup(0);
        WRec.Init();
        WRec."No." := '7';
        WRec.Qty := 3;
        WRec.Insert();
        WRec.Init();
        WRec."No." := '8';
        WRec.Qty := 8;
        WRec.Insert();
        WRec.Init();
        WRec."No." := '0';
        WRec.Qty := 0;
        WRec.Insert();
        Assert.AreEqual('i7 1[Qty: 2..6] n0 k1|i8 1[Qty: 2..6] n1 k1|i0 1[Qty: 2..6] n1 k1|', C.Take(), 'events Rec');
        XRec.FilterGroup(1);
        Assert.AreEqual('Qty: 2..6', XRec.GetFilters(), 'set Rec');
        XRec.SetRange(Qty);
        XRec.FilterGroup(0);
        Assert.AreEqual('0:0:0 7:3:0 8:8:0 ', RowsOf(Database::"LT G1M First 5"), 'rows Rec');
        C.Take();
        WR.Open(Database::"LT G1M First 6");
        WR.FilterGroup(1);
        WR.Field(2).SetFilter('2..6');
        WR.FilterGroup(0);
        WR.Init();
        WR.Field(1).Value('7');
        WR.Field(2).Value(3);
        WR.Field(3).Value(0);
        WR.Insert();
        WR.Init();
        WR.Field(1).Value('8');
        WR.Field(2).Value(8);
        WR.Field(3).Value(0);
        WR.Insert();
        WR.Init();
        WR.Field(1).Value('0');
        WR.Field(2).Value(0);
        WR.Field(3).Value(0);
        WR.Insert();
        Assert.AreEqual('i7 1[Qty: 2..6] n0 k1|i8 1[Qty: 2..6] n1 k1|i0 1[Qty: 2..6] n1 k1|', C.Take(), 'events Ref');
        XRef.FilterGroup(1);
        Assert.AreEqual('Qty: 2..6', XRef.GetFilters(), 'set Ref');
        XRef.SetRange(Qty);
        XRef.FilterGroup(0);
        Assert.AreEqual('0:0:0 7:3:0 8:8:0 ', RowsOf(Database::"LT G1M First 6"), 'rows Ref');
    end;

    local procedure RowsOf(TableId: Integer): Text
    var
        RecRef: RecordRef;
        Result: Text;
    begin
        RecRef.Open(TableId);
        if RecRef.FindSet() then
            repeat
                Result += Format(RecRef.Field(1).Value) + ':' + Format(RecRef.Field(2).Value) + ':' + Format(RecRef.Field(3).Value) + ' ';
            until RecRef.Next() = 0;
        exit(Result);
    end;
}
