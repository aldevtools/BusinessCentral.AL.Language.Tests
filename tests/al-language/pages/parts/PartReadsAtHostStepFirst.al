// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: the LT PRZ objects (PartReadsAtHostStepFirstObjects.al), Assert
// Measures which triggers run, and which row each part shows, at a TestPage First() after the host page or a part moved.
// Every shape has a _move test and a _ctl test (the same page and data without the move).
// The text holds: open[triggers of the open] move[triggers of the move] ret[answers of the move calls and of First]
// first[triggers of First] shown[values read after First] reads[triggers of those reads].
// H. = host trigger, L. = lines part, S. = info part; AGR = OnAfterGetRecord, AGCR = OnAfterGetCurrRecord, then the key.
// Every expected text is the answer of BC 28.5; other versions are checked by the corpus CI.
// BC versions: 28.5 local; 27 and 29 by the corpus CI.

codeunit 70978 "LT PRZ Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRZ Log";
        Data: Codeunit "LT PRZ Data";

    [Test]
    procedure S01_Doc_EditPartBack_move()
    var
        Host: TestPage "LT PRZ Document";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenEdit();
        OpenLog := Log.Take();
        Ret += Format(Host.Lines.Next(), 0, 9) + ',';
        Ret += Format(Host.Lines.Previous(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[L.AGR12;L.AGR12;L.AGCR12;L.AGR11;L.AGR11;L.AGCR11;] ret[true,true,F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S01_Doc_EditPartBack_move');
    end;

    [Test]
    procedure S01_Doc_EditPartBack_ctl()
    var
        Host: TestPage "LT PRZ Document";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenEdit();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S01_Doc_EditPartBack_ctl');
    end;

    [Test]
    procedure S02_Doc_EditPartMoved_move()
    var
        Host: TestPage "LT PRZ Document";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenEdit();
        OpenLog := Log.Take();
        Ret += Format(Host.Lines.Next(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[L.AGR12;L.AGR12;L.AGCR12;] ret[true,F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=12] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S02_Doc_EditPartMoved_move');
    end;

    [Test]
    procedure S02_Doc_EditPartMoved_ctl()
    var
        Host: TestPage "LT PRZ Document";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenEdit();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S02_Doc_EditPartMoved_ctl');
    end;

    [Test]
    procedure S03_Doc_NextPrev_move()
    var
        Host: TestPage "LT PRZ Document";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        Ret += Format(Host.Next(), 0, 9) + ',';
        Ret += Format(Host.Previous(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;] ret[true,true,F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=12] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S03_Doc_NextPrev_move');
    end;

    [Test]
    procedure S03_Doc_NextPrev_ctl()
    var
        Host: TestPage "LT PRZ Document";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S03_Doc_NextPrev_ctl');
    end;

    [Test]
    procedure S04_List_Previous_move()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        Ret += Format(Host.Previous(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[false,F=true] first[] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S04_List_Previous_move');
    end;

    [Test]
    procedure S04_List_Previous_ctl()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S04_List_Previous_ctl');
    end;

    [Test]
    procedure S05_Card_GoToRecord_move()
    var
        Parent: Record "LT PRZ Parent";
        Host: TestPage "LT PRZ Card";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Parent.Get(1);
        Host.OpenView();
        OpenLog := Log.Take();
        Ret += Format(Host.GoToRecord(Parent), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;S.AGCR;] move[H.AGR1;H.AGCR1;] ret[true,F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S05_Card_GoToRecord_move');
    end;

    [Test]
    procedure S05_Card_GoToRecord_ctl()
    var
        Host: TestPage "LT PRZ Card";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;S.AGCR;] move[] ret[F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S05_Card_GoToRecord_ctl');
    end;

    [Test]
    procedure S06_LastCard_FirstFirst_move()
    var
        Host: TestPage "LT PRZ Last Card";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        Ret += Format(Host.First(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + '-';
        Assert.AreEqual(
            'open[H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;] move[H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;] ret[true,F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=-] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S06_LastCard_FirstFirst_move');
    end;

    [Test]
    procedure S06_LastCard_FirstFirst_ctl()
    var
        Host: TestPage "LT PRZ Last Card";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + '-';
        Assert.AreEqual(
            'open[H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;] move[] ret[F=true] first[H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;] shown[host=1 part=-] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S06_LastCard_FirstFirst_ctl');
    end;

    [Test]
    procedure S07_List_OneRowNextPrev_move()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Data.KeepFirstParent();
        Host.OpenView();
        OpenLog := Log.Take();
        Ret += Format(Host.Next(), 0, 9) + ',';
        Ret += Format(Host.Previous(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[false,false,F=true] first[] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S07_List_OneRowNextPrev_move');
    end;

    [Test]
    procedure S07_List_OneRowNextPrev_ctl()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Data.KeepFirstParent();
        Host.OpenView();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S07_List_OneRowNextPrev_ctl');
    end;

    [Test]
    procedure S08_List_OneRowNextFirst_move()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Data.KeepFirstParent();
        Host.OpenView();
        OpenLog := Log.Take();
        Ret += Format(Host.Next(), 0, 9) + ',';
        Ret += Format(Host.First(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[false,true,F=true] first[] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S08_List_OneRowNextFirst_move');
    end;

    [Test]
    procedure S08_List_OneRowNextFirst_ctl()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Data.KeepFirstParent();
        Host.OpenView();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S08_List_OneRowNextFirst_ctl');
    end;

    [Test]
    procedure S09_Doc_PartLast_move()
    var
        Host: TestPage "LT PRZ Document";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        Ret += Format(Host.Lines.Last(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[L.AGR12;L.AGR12;L.AGCR12;] ret[true,F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=12] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S09_Doc_PartLast_move');
    end;

    [Test]
    procedure S09_Doc_PartLast_ctl()
    var
        Host: TestPage "LT PRZ Document";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[H.AGR1;H.AGCR1;] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S09_Doc_PartLast_ctl');
    end;

    [Test]
    procedure S10_List_EditPartLast_move()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenEdit();
        OpenLog := Log.Take();
        Ret += Format(Host.Lines.Last(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[L.AGR12;L.AGR12;L.AGCR12;] ret[true,F=true] first[] shown[host=1 part=12] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S10_List_EditPartLast_move');
    end;

    [Test]
    procedure S10_List_EditPartLast_ctl()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenEdit();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S10_List_EditPartLast_ctl');
    end;

    [Test]
    procedure S11_List_PartLastPrev_move()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        Ret += Format(Host.Lines.Last(), 0, 9) + ',';
        Ret += Format(Host.Lines.Previous(), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[L.AGR12;L.AGR12;L.AGCR12;L.AGR11;L.AGR11;L.AGCR11;] ret[true,true,F=true] first[] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S11_List_PartLastPrev_move');
    end;

    [Test]
    procedure S11_List_PartLastPrev_ctl()
    var
        Host: TestPage "LT PRZ List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value();
        Assert.AreEqual(
            'open[H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[] shown[host=1 part=11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S11_List_PartLastPrev_ctl');
    end;

    [Test]
    procedure S12_TwoParts_LastKey_move()
    var
        Host: TestPage "LT PRZ Two Lines List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        Ret += Format(Host.Lines.Last(), 0, 9) + ',';
        Ret += Format(Host.Free.GoToKey(12), 0, 9) + ',';
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value() + ',' + Host.Free.ChildNo.Value();
        Assert.AreEqual(
            'open[L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;L.AGR11;L.AGR12;L.AGR21;L.AGR22;L.AGR31;L.AGR32;L.AGR11;L.AGR11;L.AGCR11;] move[L.AGR12;L.AGR12;L.AGCR12;L.AGR12;L.AGR12;L.AGCR12;] ret[true,true,F=true] first[] shown[host=1 part=12,12] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S12_TwoParts_LastKey_move');
    end;

    [Test]
    procedure S12_TwoParts_LastKey_ctl()
    var
        Host: TestPage "LT PRZ Two Lines List";
        OpenLog: Text;
        MoveLog: Text;
        Ret: Text;
        FirstLog: Text;
        Shown: Text;
    begin
        Data.Seed();
        Host.OpenView();
        OpenLog := Log.Take();
        MoveLog := Log.Take();
        Ret += 'F=' + Format(Host.First(), 0, 9);
        FirstLog := Log.Take();
        Shown := 'host=' + Host.ParentNo.Value() + ' part=' + Host.Lines.ChildNo.Value() + ',' + Host.Free.ChildNo.Value();
        Assert.AreEqual(
            'open[L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;L.AGR11;L.AGR12;L.AGR21;L.AGR22;L.AGR31;L.AGR32;L.AGR11;L.AGR11;L.AGCR11;] move[] ret[F=true] first[] shown[host=1 part=11,11] reads[]',
            StrSubstNo('open[%1] move[%2] ret[%3] first[%4] shown[%5] reads[%6]', OpenLog, MoveLog, Ret, FirstLog, Shown, Log.Take()),
            'S12_TwoParts_LastKey_ctl');
    end;

}
