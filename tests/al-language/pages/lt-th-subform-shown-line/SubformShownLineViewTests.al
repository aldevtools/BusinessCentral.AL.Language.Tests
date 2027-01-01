// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: SubformShownLineViewFixture.al (LT SL View *, 80810-80821, 80823), "LT SL Doc" of SubformShownLineFixture.al
// Probe for al-runner issue 12617: the line a linked ListPart with a view or filter of its own shows.
// Measured: after a host record move the part is where Find('=><') with the primary key it held lands, in the view's key and direction.
// After an action that deleted the shown line: the line before it in the view, else the next one. After an action that renamed the line
// or filtered it out: in an ascending view the next one, else the one before; in a descending view the one before, else the next.
// A filter set or removed on the part by the test shows the first line of the view.
// Lines of order D1, as line(sort number): 10(3) 20(5) 30(1) 40(4, group 9) 50(2) 60(7). Order D2: 15(4) 25(0) 35(2).
// Trace: R/C host OnAfterGetRecord/OnAfterGetCurrRecord (+ header), r/c part (+ line), A/E action start and end, =n shown line.
// BC versions: 27+ (tested by the corpus CI matrix)

codeunit 80822 "LT SL View Line Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT SL View Log";

    [Test]
    procedure DescView_Action_KeepsLine()
    var
        Host: TestPage "LT SL View Desc Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=40 RD1 A E RD1 RD1 CD1 r40 r40 r10 r50 r30 r40 r20 r60 r40 r40 r40 c40 =40 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure DescView_DeletedLine_ShowsLineBeforeInView()
    var
        Host: TestPage "LT SL View Desc Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.Del.Invoke();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=40 RD1 A E RD1 r20 r20 r20 c20 RD1 CD1 r20 r20 r10 r50 r30 r20 r60 r20 r20 r20 c20 =20 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure DescView_RenamedOutOfView_ShowsLineBeforeInView()
    var
        Host: TestPage "LT SL View Desc Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.ToQuote.Invoke();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=40 RD1 A E RD1 RD1 CD1 r20 r10 r50 r30 r20 r60 r20 r20 r20 c20 =20 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure DescView_HostMove_LandsByHeldKey()
    var
        Host: TestPage "LT SL View Desc Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.GoToKey('D2');
        Shown(Host.Lines."Line No.".Value());
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual(
          'on=40 RD1 CD1 RD2 CD2 r25 r35 r15 r25 r25 r25 c25 =25 | RD1 CD1 r60 r20 r40 r10 r50 r30 r60 r60 r60 c60 =60 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure SubPageView_HostMove_LandsByHeldKey()
    var
        Host: TestPage "LT SL View Part Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.GoToKey('D2');
        Shown(Host.Lines."Line No.".Value());
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual(
          'on=40 RD1 CD1 RD2 CD2 r25 r35 r15 r25 r25 r25 c25 =25 | RD1 CD1 r60 r20 r40 r10 r50 r30 r60 r60 r60 c60 =60 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure SortedView_DeletedLine_ShowsLineBeforeInView()
    var
        Host: TestPage "LT SL View Sorted Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.Del.Invoke();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=10 RD1 A E RD1 r50 r50 r50 c50 RD1 CD1 r50 r50 r40 r20 r60 r50 r30 r50 r50 r50 c50 =50 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure SortedView_HostMove_LandsByHeldKey()
    var
        Host: TestPage "LT SL View Sorted Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.Next();
        Shown(Host.Lines."Line No.".Value());
        Host.Previous();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual(
          'on=10 RD2 CD2 r25 r35 r15 r25 r25 r25 c25 =25 | RD1 CD1 r60 r20 r40 r10 r50 r30 r60 r60 r60 c60 =60 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure WhereView_DeletedLine_ShowsLineBefore()
    var
        Host: TestPage "LT SL View Where Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.Del.Invoke();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=30 RD1 A E RD1 r20 r20 c20 RD1 CD1 r20 r40 r50 r60 r20 r10 r20 r20 c20 =20 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure WhereView_RenamedOutOfView_ShowsNextLine()
    var
        Host: TestPage "LT SL View Where Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.ToQuote.Invoke();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=30 RD1 A E RD1 RD1 CD1 r40 r50 r60 r40 r20 r10 r40 r40 c40 =40 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure WhereView_LastLineRenamed_ShowsLineBefore()
    var
        Host: TestPage "LT SL View Where Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Last();
        Mark(Host.Lines."Line No.".Value());
        Host.ToQuote.Invoke();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=60 RD1 A E RD1 RD1 CD1 r50 r40 r30 r20 r10 r50 r50 c50 =50 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure NoView_RenamedLineStillListed_ShowsNextLine()
    var
        Host: TestPage "LT SL View Plain Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.ToQuote.Invoke();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=20 RD1 A E RD1 RD1 CD1 r30 r40 r50 r60 r30 r10 r20 r30 r30 c30 =30 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure TestFilter_Set_ShowsFirstLine()
    var
        Host: TestPage "LT SL View Plain Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.Lines.Filter.SetFilter(Grp, '<>9');
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=30 r10 r20 r30 r50 r60 r10 r10 c10 =10 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure TestFilter_Removed_ShowsFirstLine()
    var
        Host: TestPage "LT SL View Plain Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Filter.SetFilter(Grp, '<>9');
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.Lines.Filter.SetFilter(Grp, '');
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=30 r10 r20 r30 r40 r50 r60 r10 r10 c10 =10 |', Log.Get(), 'trace');
    end;

    [Test]
    procedure OpenPageFilter_LineFilteredOut_ShowsNextLine()
    var
        Host: TestPage "LT SL View Open2 Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Mark(Host.Lines."Line No.".Value());
        Host.LeaveGroup.Invoke();
        Shown(Host.Lines."Line No.".Value());
        Assert.AreEqual('on=20 RD1 A E RD1 RD1 CD1 r30 r50 r60 r30 r10 r30 r30 c30 =30 |', Log.Get(), 'trace');
    end;

    local procedure Mark(LineNo: Text)
    var
        No: Integer;
    begin
        Evaluate(No, LineNo);
        Log.SetTarget(No);
        Log.Reset();
        Log.Add('on=' + LineNo);
    end;

    local procedure Shown(LineNo: Text)
    begin
        Log.Add('=' + LineNo);
        Log.Add('|');
    end;

    local procedure Initialize()
    var
        Doc: Record "LT SL Doc";
        Line: Record "LT SL View Line";
    begin
        Doc.DeleteAll();
        Line.DeleteAll();
        Doc."No." := 'D1';
        Doc.Insert();
        Doc."No." := 'D2';
        Doc.Insert();
        AddLine('D1', 10, 3, 0);
        AddLine('D1', 20, 5, 0);
        AddLine('D1', 30, 1, 0);
        AddLine('D1', 40, 4, 9);
        AddLine('D1', 50, 2, 0);
        AddLine('D1', 60, 7, 0);
        AddLine('D2', 15, 4, 0);
        AddLine('D2', 25, 0, 0);
        AddLine('D2', 35, 2, 0);
        Log.Reset();
    end;

    local procedure AddLine(DocNo: Code[10]; LineNo: Integer; SortNo: Integer; Grp: Integer)
    var
        Line: Record "LT SL View Line";
    begin
        Line."Doc Type" := Line."Doc Type"::Order;
        Line."Doc No." := DocNo;
        Line."Line No." := LineNo;
        Line."Sort No." := SortNo;
        Line.Grp := Grp;
        Line.Insert();
    end;
}
