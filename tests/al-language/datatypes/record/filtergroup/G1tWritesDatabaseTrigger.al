// A write on a table whose filter group 1 (the global group) a record set, with the table's global database triggers on
// (GetDatabaseTableTriggerSetup). Each OnDatabase* event's RecordRef is logged: filter group, filters of groups 0 and 1, and
// Count. Measured first as a standalone extension on a local BC 28.5 and 29.0, with the same values on both.
table 76006 "LT G1T Item"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 76029 "LT G1T Log"
{
    SingleInstance = true;

    var
        T: Text;

    procedure Add(S: Text)
    begin
        T += S + '|';
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := T;
        T := '';
        exit(R);
    end;
}

codeunit 76030 "LT G1T Subscribers"
{
    var
        L: Codeunit "LT G1T Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId <> Database::"LT G1T Item" then
            exit;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
        OnDatabaseRename := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnIns(RecRef: RecordRef)
    begin
        See('ins', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure OnMod(RecRef: RecordRef)
    begin
        See('mod', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDel(RecRef: RecordRef)
    begin
        See('del', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseRename', '', false, false)]
    local procedure OnRen(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        See('ren', RecRef);
        See('xren', xRecRef);
    end;

    local procedure See(Kind: Text; var RecRef: RecordRef)
    var
        G: Integer;
        F0: Text;
        F1: Text;
    begin
        if RecRef.Number <> Database::"LT G1T Item" then
            exit;
        G := RecRef.FilterGroup();
        F0 := RecRef.GetFilters();
        RecRef.FilterGroup(1);
        F1 := RecRef.GetFilters();
        RecRef.FilterGroup(G);
        L.Add(StrSubstNo('%1 no=%2 g=%3 f0=[%4] f1=[%5] n=%6', Kind, RecRef.Field(1).Value, G, F0, F1, RecRef.Count()));
    end;
}

codeunit 76034 "LT G1T Writes Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT G1T Log";
        Assert: Codeunit Assert;

    // The setter's filter Qty >= 3 is in group 1; it stays for the session, so each test takes it back at its start.
    local procedure SetGroup1(var S: Record "LT G1T Item"; On: Boolean)
    begin
        S.FilterGroup(1);
        if On then
            S.SetFilter(Qty, '>=3')
        else
            S.SetRange(Qty);
        S.FilterGroup(0);
    end;

    local procedure Seed(N: Integer)
    var
        R: Record "LT G1T Item";
        I: Integer;
    begin
        R.DeleteAll();
        for I := 1 to N do begin
            R.Init();
            R."No." := Format(I);
            R.Qty := I;
            R.Insert();
        end;
    end;

    local procedure Rows(): Text
    var
        R: Record "LT G1T Item";
        S: Record "LT G1T Item";
        T: Text;
    begin
        SetGroup1(S, false);
        if R.FindSet() then
            repeat
                T += R."No." + ':' + Format(R.Qty) + ':' + Format(R.Note) + ' ';
            until R.Next() = 0;
        exit(T);
    end;

    local procedure Outcome(): Text
    var
        T: Text;
    begin
        T := L.Take();
        exit(StrSubstNo('%1 rows=%2', T, Rows()).TrimEnd());
    end;

    // The table is empty here, and the inserts run over the set.
    [Test]
    procedure Insert_ByAnotherVariable_InAndOutsideTheSet()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        R.DeleteAll();
        SetGroup1(S, true);
        L.Take();
        Seed(4);
        Assert.AreEqual('ins no=1 g=0 f0=[] f1=[Qty: >=3] n=0|ins no=2 g=0 f0=[] f1=[Qty: >=3] n=0|ins no=3 g=0 f0=[] f1=[Qty: >=3] n=0|ins no=4 g=0 f0=[] f1=[Qty: >=3] n=1| rows=1:1:0 2:2:0 3:3:0 4:4:0', Outcome(), '');
    end;

    [Test]
    procedure Insert_NoSet_Control()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        R.DeleteAll();
        L.Take();
        Seed(4);
        Assert.AreEqual('ins no=1 g=0 f0=[] f1=[] n=0|ins no=2 g=0 f0=[] f1=[] n=1|ins no=3 g=0 f0=[] f1=[] n=2|ins no=4 g=0 f0=[] f1=[] n=3| rows=1:1:0 2:2:0 3:3:0 4:4:0', Outcome(), '');
    end;

    [Test]
    procedure Insert_OwnFilter_EventHoldsBoth()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.SetFilter(Qty, '<=5');
        R."No." := '9';
        R.Qty := 1;
        R.Insert();
        L.Add('after n=' + Format(R.Count()));
        Assert.AreEqual('ins no=9 g=0 f0=[Qty: <=5] f1=[Qty: >=3] n=2|after n=2| rows=1:1:0 2:2:0 3:3:0 4:4:0 9:1:0', Outcome(), '');
    end;

    [Test]
    procedure Modify_InAndOutsideTheSet()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.Get('1');
        R.Note := 7;
        R.Modify();
        R.Get('4');
        R.Note := 8;
        R.Modify();
        Assert.AreEqual('mod no=1 g=0 f0=[] f1=[Qty: >=3] n=2|mod no=4 g=0 f0=[] f1=[Qty: >=3] n=2| rows=1:1:7 2:2:0 3:3:0 4:4:8', Outcome(), '');
    end;

    [Test]
    procedure Delete_InAndOutsideTheSet()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.Get('1');
        R.Delete();
        R.Get('4');
        R.Delete();
        Assert.AreEqual('del no=1 g=0 f0=[] f1=[Qty: >=3] n=2|del no=4 g=0 f0=[] f1=[Qty: >=3] n=2| rows=2:2:0 3:3:0', Outcome(), '');
    end;

    [Test]
    procedure DeleteAll_RowsInTheSetOnly()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.DeleteAll();
        Assert.AreEqual('del no=3 g=0 f0=[] f1=[Qty: >=3] n=2|del no=4 g=0 f0=[] f1=[Qty: >=3] n=1| rows=1:1:0 2:2:0', Outcome(), '');
    end;

    [Test]
    procedure ModifyAll_RowsInTheSetOnly()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.ModifyAll(Note, 5);
        Assert.AreEqual('mod no=3 g=0 f0=[] f1=[Qty: >=3] n=2|mod no=4 g=0 f0=[] f1=[Qty: >=3] n=2| rows=1:1:0 2:2:0 3:3:5 4:4:5', Outcome(), '');
    end;

    [Test]
    procedure Rename_InAndOutsideTheSet()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.Get('1');
        R.Rename('11');
        R.Get('4');
        R.Rename('14');
        Assert.AreEqual('ren no=11 g=0 f0=[] f1=[Qty: >=3] n=2|xren no=1 g=0 f0=[] f1=[Qty: >=3] n=2|ren no=14 g=0 f0=[] f1=[Qty: >=3] n=2|xren no=4 g=0 f0=[] f1=[Qty: >=3] n=2| rows=11:1:0 14:4:0 2:2:0 3:3:0', Outcome(), '');
    end;

    [Test]
    procedure RecordRef_DeleteAll()
    var
        S: Record "LT G1T Item";
        RecRef: RecordRef;
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        RecRef.Open(Database::"LT G1T Item");
        RecRef.DeleteAll();
        Assert.AreEqual('del no=3 g=0 f0=[] f1=[Qty: >=3] n=2|del no=4 g=0 f0=[] f1=[Qty: >=3] n=1| rows=1:1:0 2:2:0', Outcome(), '');
    end;

    [Test]
    procedure RecordRef_InsertModifyDelete()
    var
        S: Record "LT G1T Item";
        RecRef: RecordRef;
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        RecRef.Open(Database::"LT G1T Item");
        RecRef.Field(1).Value('8');
        RecRef.Field(2).Value(1);
        RecRef.Insert();
        RecRef.Field(3).Value(6);
        RecRef.Modify();
        RecRef.Delete();
        Assert.AreEqual('ins no=8 g=0 f0=[] f1=[Qty: >=3] n=2|mod no=8 g=0 f0=[] f1=[Qty: >=3] n=2|del no=8 g=0 f0=[] f1=[Qty: >=3] n=2| rows=1:1:0 2:2:0 3:3:0 4:4:0', Outcome(), '');
    end;

    // The setter itself writes.
    [Test]
    procedure Setter_Insert()
    var
        S: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        S."No." := '9';
        S.Qty := 1;
        S.Insert();
        Assert.AreEqual('ins no=9 g=0 f0=[] f1=[Qty: >=3] n=2| rows=1:1:0 2:2:0 3:3:0 4:4:0 9:1:0', Outcome(), '');
    end;

    [Test]
    procedure DeleteAll_OwnFilter_EachEventHoldsBoth()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.SetFilter(Qty, '<=3');
        R.DeleteAll();
        L.Add('after [' + R.GetFilters() + '] n=' + Format(R.Count()));
        Assert.AreEqual('del no=3 g=0 f0=[Qty: <=3] f1=[Qty: >=3] n=1|after [Qty: <=3] n=0| rows=1:1:0 2:2:0 4:4:0', Outcome(), '');
    end;

    [Test]
    procedure ModifyAll_OwnFilter_EachEventHoldsBoth()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.SetFilter(Qty, '<=3');
        R.ModifyAll(Note, 5);
        L.Add('after [' + R.GetFilters() + '] n=' + Format(R.Count()));
        Assert.AreEqual('mod no=3 g=0 f0=[Qty: <=3] f1=[Qty: >=3] n=1|after [Qty: <=3] n=1| rows=1:1:0 2:2:0 3:3:5 4:4:0', Outcome(), '');
    end;

    [Test]
    procedure ModifyDeleteRename_OwnFilter()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.SetFilter(Qty, '<=3');
        R.Get('1');
        R.Note := 7;
        R.Modify();
        R.Get('2');
        R.Delete();
        R.Get('4');
        R.Rename('14');
        L.Add('after [' + R.GetFilters() + '] n=' + Format(R.Count()));
        Assert.AreEqual('mod no=1 g=0 f0=[Qty: <=3] f1=[Qty: >=3] n=1|del no=2 g=0 f0=[Qty: <=3] f1=[Qty: >=3] n=1|ren no=14 g=0 f0=[Qty: <=3] f1=[Qty: >=3] n=1|xren no=4 g=0 f0=[Qty: <=3] f1=[Qty: >=3] n=1|after [Qty: <=3] n=1| rows=1:1:7 14:4:0 3:3:0', Outcome(), '');
    end;

    [Test]
    procedure Setter_DeleteAll()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        S.DeleteAll();
        Assert.AreEqual('del no=3 g=0 f0=[] f1=[Qty: >=3] n=2|del no=4 g=0 f0=[] f1=[Qty: >=3] n=1| rows=1:1:0 2:2:0', Outcome(), '');
    end;

    [Test]
    procedure Setter_ModifyModifyAllDeleteRename()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        S.Get('1');
        S.Note := 7;
        S.Modify();
        S.ModifyAll(Note, 5);
        S.Get('2');
        S.Delete();
        S.Get('1');
        S.Rename('11');
        Assert.AreEqual('mod no=1 g=0 f0=[] f1=[Qty: >=3] n=2|mod no=3 g=0 f0=[] f1=[Qty: >=3] n=2|mod no=4 g=0 f0=[] f1=[Qty: >=3] n=2|del no=2 g=0 f0=[] f1=[Qty: >=3] n=2|ren no=11 g=0 f0=[] f1=[Qty: >=3] n=2|xren no=1 g=0 f0=[] f1=[Qty: >=3] n=2| rows=11:1:7 3:3:5 4:4:5', Outcome(), '');
    end;

    [Test]
    procedure Writes_WithRunTrigger()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R."No." := '9';
        R.Qty := 1;
        R.Insert(true);
        R.Note := 2;
        R.Modify(true);
        R.ModifyAll(Note, 5, true);
        R.Delete(true);
        R.DeleteAll(true);
        Assert.AreEqual('ins no=9 g=0 f0=[] f1=[Qty: >=3] n=2|mod no=9 g=0 f0=[] f1=[Qty: >=3] n=2|mod no=3 g=0 f0=[] f1=[Qty: >=3] n=2|mod no=4 g=0 f0=[] f1=[Qty: >=3] n=2|del no=9 g=0 f0=[] f1=[Qty: >=3] n=2|del no=3 g=0 f0=[] f1=[Qty: >=3] n=2|del no=4 g=0 f0=[] f1=[Qty: >=3] n=1| rows=1:1:0 2:2:0', Outcome(), '');
    end;

    [Test]
    procedure DeleteAll_NoRowLeftInTheSet()
    var
        S: Record "LT G1T Item";
        R: Record "LT G1T Item";
    begin
        SetGroup1(S, false);
        Seed(4);
        SetGroup1(S, true);
        L.Take();
        R.DeleteAll();
        L.Add('second');
        R.DeleteAll();
        R.ModifyAll(Note, 5);
        Assert.AreEqual('del no=3 g=0 f0=[] f1=[Qty: >=3] n=2|del no=4 g=0 f0=[] f1=[Qty: >=3] n=1|second| rows=1:1:0 2:2:0', Outcome(), '');
    end;
}
