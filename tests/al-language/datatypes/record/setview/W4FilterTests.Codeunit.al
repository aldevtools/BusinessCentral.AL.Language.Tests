// Probe (observe only): blank-only filter values in GetFilters / GetView, SetFilter %1 with > " and wildcard-with-operator texts, a text filter on a DateFormula field,
// CopyFilter between a Code and a Text field and inside FilterGroup(2), RecordRef.FilterGroup, TestField of a Blob.
// Settles docs/probes-needed.md rows 371, 402, 932, 961, 979, 981 (batch 4). Object ids 68057 - 68063.

table 68057 "W4 Flt Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Cd; Code[20]) { }
        field(3; Txt; Text[30]) { }
        field(4; Df; DateFormula) { }
        field(5; Dt; Date) { }
        field(6; Num; Integer) { }
        field(7; Bl; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 68058 "W4 Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Ids(var R: Record "W4 Flt Row"): Text
    var
        Result: Text;
    begin
        if R.FindSet() then
            repeat
                Result += Format(R.Id) + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure BqAdd(Id: Integer; Cd: Code[20]; Txt: Text[30]; Num: Integer)
    var
        R: Record "W4 Flt Row";
    begin
        R.Init();
        R.Id := Id;
        R.Cd := Cd;
        R.Txt := Txt;
        R.Num := Num;
        R.Insert();
    end;

    // Writer UN (2026-10-29): '@' inside a SetView filter value, at the start and in the middle.
    local procedure UnSeedAt()
    var
        R: Record "W4 Flt Row";
    begin
        R.DeleteAll();
        BqAdd(1, 'ABC', 'abc', 0);
        BqAdd(2, 'ABCD', 'ABCD', 0);
        BqAdd(3, 'XABC', 'xabc', 0);
        BqAdd(4, 'AT1', 'a@b.dk', 0);
        BqAdd(5, 'AT2', 'A@B.DK', 0);
        BqAdd(6, 'AT3', '@abc', 0);
        BqAdd(7, 'AT4', 'ab@', 0);
        BqAdd(8, 'AT5', 'b@a.dk', 0);
    end;

    [TryFunction]
    local procedure UnTryView(View: Text; var Outcome: Text)
    var
        R: Record "W4 Flt Row";
    begin
        R.SetView(View);
        Outcome := 'ids=' + Ids(R) + '|txt=' + R.GetFilter(Txt) + '|cd=' + R.GetFilter(Cd) + '|view=' + R.GetView();
    end;

    local procedure UnViewProbe(var Observer: Codeunit "Probe Observer"; View: Text)
    var
        O: Text;
    begin
        ClearLastError();
        if UnTryView(View, O) then
            Observer.Observe(View, O)
        else
            Observer.ObserveError(View);
    end;

    [Test]
    procedure UN_SetView_AtSignInValue_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        UnSeedAt();
        UnViewProbe(Observer, 'WHERE(Txt=FILTER(@abc*))');
        UnViewProbe(Observer, 'WHERE(Txt=FILTER(@ABC))');
        UnViewProbe(Observer, 'WHERE(Txt=FILTER(a@b.dk))');
        Observer.Expect('WHERE(Txt=FILTER(@abc*))', 'ids=1,2,|txt=@abc*|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(@abc*))');
        Observer.Expect('WHERE(Txt=FILTER(@ABC))', 'ids=1,|txt=@ABC|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(@ABC))');
        Observer.Expect('WHERE(Txt=FILTER(a@b.dk))', 'ids=4,|txt=a@b.dk|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(a@b.dk))');
        Observer.Verify();
    end;

    [Test]
    procedure UN_SetView_AtSignInValue_Text_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        UnSeedAt();
        UnViewProbe(Observer, 'WHERE(Txt=FILTER(@a@b.dk))');
        UnViewProbe(Observer, 'WHERE(Txt=FILTER(*@b*))');
        UnViewProbe(Observer, 'WHERE(Txt=FILTER(ab@))');
        Observer.Expect('WHERE(Txt=FILTER(@a@b.dk))', 'ids=4,5,|txt=@a@b.dk|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(@a@b.dk))');
        Observer.Expect('WHERE(Txt=FILTER(*@b*))', 'ids=4,|txt=*@b*|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(*@b*))');
        Observer.Expect('WHERE(Txt=FILTER(ab@))', 'ids=7,|txt=ab@|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(ab@))');
        Observer.Verify();
    end;

    [Test]
    procedure UN_SetView_AtSignInValue_TextMore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        UnSeedAt();
        UnViewProbe(Observer, 'WHERE(Txt=FILTER(@@abc))');
        UnViewProbe(Observer, 'WHERE(Txt=CONST(@abc))');
        UnViewProbe(Observer, 'WHERE(Txt=FILTER(''@abc''))');
        Observer.Expect('WHERE(Txt=FILTER(@@abc))', 'ids=1,|txt=@@abc|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(@@abc))');
        Observer.Expect('WHERE(Txt=CONST(@abc))', 'ids=6,|txt=''@abc''|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(''@abc''))');
        Observer.Expect('WHERE(Txt=FILTER(''@abc''))', 'ids=1,|txt=@abc|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(@abc))');
        Observer.Verify();
    end;

    [Test]
    procedure UN_SetView_AtSignInValue_TextMore_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        UnSeedAt();
        UnViewProbe(Observer, 'WHERE(Txt=FILTER(@abc|@xabc))');
        UnViewProbe(Observer, 'WHERE(Cd=FILTER(@abc*))');
        UnViewProbe(Observer, 'WHERE(Cd=FILTER(@at*))');
        Observer.Expect('WHERE(Txt=FILTER(@abc|@xabc))', 'ids=1,3,|txt=@abc|@xabc|cd=|view=VERSION(1) SORTING(Id) WHERE(Txt=FILTER(@abc|@xabc))');
        Observer.Expect('WHERE(Cd=FILTER(@abc*))', 'ids=1,2,|txt=|cd=@ABC*|view=VERSION(1) SORTING(Id) WHERE(Cd=FILTER(@ABC*))');
        Observer.Expect('WHERE(Cd=FILTER(@at*))', 'ids=4,5,6,7,8,|txt=|cd=@AT*|view=VERSION(1) SORTING(Id) WHERE(Cd=FILTER(@AT*))');
        Observer.Verify();
    end;

    [Test]
    procedure UN_SetView_AtSignInValue_TextMore_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        UnSeedAt();
        UnViewProbe(Observer, 'WHERE(Cd=FILTER(AT1@))');
        Observer.Expect('WHERE(Cd=FILTER(AT1@))', 'ids=|txt=|cd=AT1@|view=VERSION(1) SORTING(Id) WHERE(Cd=FILTER(AT1@))');
        Observer.Verify();
    end;
}
