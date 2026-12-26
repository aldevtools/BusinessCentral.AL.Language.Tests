// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
// Scope: in-scope (Cloud)
// local object: the objects in PartLandingOrderPages.al; the page shapes and their triggers are what is under test.
// Fixtures used: Assert (60021); own tables 61802 and 61803, log codeunit 61800, pages 61800 to 61812, 61815 and 61816.
//
// Which triggers run, how often and in which order on a page part that shows NO row of its host's current record, and
// after the part's own action wrote one. Every test asserts the whole trigger log.
//
// Measured:
//   * a part in the Content area against a part in the FactBoxes area, on a list and a card, OpenEdit and OpenView;
//   * two parts on one list: one in each area, two FactBox parts, two Content parts;
//   * a part page with OnNewRecord/OnAfterGetRecord/OnAfterGetCurrRecord against one without any, both with a
//     control whose source is a function, and the value a test reads from that control;
//   * an action of the part that inserts one or two lines, and a line the test inserts itself;
//   * a list host with a control whose source is a function that calls into the part.
//
// Log entries: new/agr/cur = OnNewRecord/OnAfterGetRecord/OnAfterGetCurrRecord of the part, fn = the function of
// the part's control, act/ins = an action of the part, hx = the function of the host's control, host = a procedure
// of the part called by that function; each with Rec."No."/Rec."Line No.". The prefix t1/t2 names the part page.
//
// Measured on BC 28.5. From al-runner#11746 and al-runner#11777.
codeunit 61801 "PLO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PLO Log";

    [Test]
    procedure ListEditFactBoxPartWithoutRowLandsOncePerRowAndShowsEmptyValue()
    var
        P: TestPage "PLO List Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | new=C/0 | cur=C/0 | fn=C/0 | gone | val= | act=C/0 | fn=C/0 | new=C/0 | cur=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewFactBoxPartWithoutRowLandsOncePerRowAndShowsEmptyValue()
    var
        P: TestPage "PLO List Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | new=C/0 | cur=C/0 | fn=C/0 | gone | val= | act=C/0 | fn=C/0 | new=C/0 | cur=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditPartReadsTheLineItsOwnActionWrote()
    var
        P: TestPage "PLO List Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | gone | ins | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewPartReadsTheLineItsOwnActionWrote()
    var
        P: TestPage "PLO List Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | gone | ins | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditContentPartWithoutRowLandsTwiceAndShowsEmptyValue()
    var
        P: TestPage "PLO Card Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | new=B/0 | cur=B/0 | fn=B/0 | new=C/0 | cur=C/0 | fn=C/0 | new=C/0 | cur=C/0 | fn=C/0 | gone | val= | act=C/0 | fn=C/0 | new=C/0 | cur=C/0 | fn=C/0 | new=C/0 | cur=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardViewContentPartWithoutRowLandsOnceAndShowsEmptyValue()
    var
        P: TestPage "PLO Card Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | new=C/0 | cur=C/0 | fn=C/0 | gone | val= | act=C/0 | fn=C/0 | new=C/0 | cur=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditContentPartReadsTheLineItsOwnActionWrote()
    var
        P: TestPage "PLO Card Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | new=B/0 | cur=B/0 | fn=B/0 | gone | ins | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardViewContentPartReadsTheLineItsOwnActionWrote()
    var
        P: TestPage "PLO Card Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | gone | ins | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditPartWithoutRowTriggersRunsNoFunctionBeforeItsAction()
    var
        P: TestPage "PLO List Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | val= | act=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewPartWithoutRowTriggersRunsNoFunctionBeforeItsAction()
    var
        P: TestPage "PLO List Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | val= | act=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditPartWithoutRowTriggersRunsFunctionForTheWrittenLine()
    var
        P: TestPage "PLO List Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | ins | fn=B/0 | fn=B/1 | done | act=B/1 | fn=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewPartWithoutRowTriggersRunsFunctionForTheWrittenLine()
    var
        P: TestPage "PLO List Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | ins | fn=B/0 | fn=B/1 | done | act=B/1 | fn=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditPartWithoutRowTriggersRunsNoFunctionBeforeItsAction()
    var
        P: TestPage "PLO Card Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | val= | act=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardViewPartWithoutRowTriggersRunsNoFunctionBeforeItsAction()
    var
        P: TestPage "PLO Card Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | val= | act=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditPartWithoutRowTriggersRunsFunctionForTheWrittenLine()
    var
        P: TestPage "PLO Card Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | ins | fn=B/0 | fn=B/1 | done | act=B/1 | fn=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardViewPartWithoutRowTriggersRunsFunctionForTheWrittenLine()
    var
        P: TestPage "PLO Card Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | ins | fn=B/0 | fn=B/1 | done | act=B/1 | fn=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditPartReadsBothLinesItsActionWroteAndStaysOnTheFirst()
    var
        P: TestPage "PLO List Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsTwo.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | gone | ins2 | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/2 | fn=B/2 | agr=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/2 | fn=B/2 | agr=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditPartActionRunsBeforeThePartReadsALineTheTestWrote()
    var
        P: TestPage "PLO List Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        AddLine('B');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | gone | agr=B/0 | act=B/0 | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditContentPartWithoutRowLandsTwice()
    var
        P: TestPage "PLO List Content";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | t1new=A/0 | t1cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t1new=B/0 | t1cur=B/0 | gone | act=B/0 | t1new=B/0 | t1cur=B/0 | t1new=B/0 | t1cur=B/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewContentPartWithoutRowLandsOnce()
    var
        P: TestPage "PLO List Content";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | open | t1new=B/0 | t1cur=B/0 | gone | act=B/0 | t1new=B/0 | t1cur=B/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditContentPartLandsTwiceAndFactBoxPartOnce()
    var
        P: TestPage "PLO List Both";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | t1new=A/0 | t1cur=A/0 | t2new=A/0 | t2cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t1new=B/0 | t1cur=B/0 | t2new=B/0 | t2cur=B/0 | gone | act=B/0 | t2new=B/0 | t2cur=B/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewContentAndFactBoxPartEachLandOnce()
    var
        P: TestPage "PLO List Both";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | t2new=A/0 | t2cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t2new=B/0 | t2cur=B/0 | gone | act=B/0 | t2new=B/0 | t2cur=B/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditTwoFactBoxPartsEachLandOnce()
    var
        P: TestPage "PLO List Two FactBox";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | t2new=A/0 | t2cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t2new=B/0 | t2cur=B/0 | gone | act=B/0 | t2new=B/0 | t2cur=B/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewTwoFactBoxPartsEachLandOnce()
    var
        P: TestPage "PLO List Two FactBox";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | t2new=A/0 | t2cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t2new=B/0 | t2cur=B/0 | gone | act=B/0 | t2new=B/0 | t2cur=B/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditTwoContentPartsEachLandTwice()
    var
        P: TestPage "PLO List Two Content";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | t1new=A/0 | t1cur=A/0 | t2new=A/0 | t2cur=A/0 | t2new=A/0 | t2cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t1new=B/0 | t1cur=B/0 | t2new=B/0 | t2cur=B/0 | t2new=B/0 | t2cur=B/0 | gone | act=B/0 | t2new=B/0 | t2cur=B/0 | t2new=B/0 | t2cur=B/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewTwoContentPartsEachLandOnce()
    var
        P: TestPage "PLO List Two Content";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | t2new=A/0 | t2cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t2new=B/0 | t2cur=B/0 | gone | act=B/0 | t2new=B/0 | t2cur=B/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditContentPartLandsTwiceAtEveryRowGoToRecordPasses()
    var
        P: TestPage "PLO List Content";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | t1new=A/0 | t1cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t1new=B/0 | t1cur=B/0 | t1new=C/0 | t1cur=C/0 | t1new=C/0 | t1cur=C/0 | gone', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditEachPartFollowsItsOwnAreaAtEveryPassedRow()
    var
        P: TestPage "PLO List Both";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Assert.AreEqual('t1new=A/0 | t1cur=A/0 | t1new=A/0 | t1cur=A/0 | t2new=A/0 | t2cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t1new=B/0 | t1cur=B/0 | t2new=B/0 | t2cur=B/0 | t1new=C/0 | t1cur=C/0 | t1new=C/0 | t1cur=C/0 | t2new=C/0 | t2cur=C/0 | gone', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListEditHostFunctionRunsPerRowAtOpenAndNotAtGoToRecord()
    var
        P: TestPage "PLO List Host Expr";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('hx=A | host=/0 | hx=B | host=/0 | hx=C | host=/0 | t1new=A/0 | t1cur=A/0 | open | t1new=B/0 | t1cur=B/0 | t1new=C/0 | t1cur=C/0 | gone | act=C/0 | t1new=C/0 | t1cur=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewHostFunctionRunsPerRowBeforeThePartLands()
    var
        P: TestPage "PLO List Host Expr";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('hx=A | host=/0 | hx=B | host=/0 | hx=C | host=/0 | t1new=A/0 | t1cur=A/0 | open | act=A/0 | t1new=A/0 | t1cur=A/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListViewHostFunctionRunsOnceForASingleRow()
    var
        P: TestPage "PLO List Host Expr";
    begin
        Init(1);
        P.OpenView();
        Log.Add('open');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('hx=A | host=/0 | t1new=A/0 | t1cur=A/0 | open | act=A/0 | t1new=A/0 | t1cur=A/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ReadingAListHostFunctionValueRunsNothing()
    var
        P: TestPage "PLO List Host Expr";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        Log.Add('hv=' + P.ExprH.Value());
        Assert.AreEqual('hx=A | host=/0 | hx=B | host=/0 | hx=C | host=/0 | t1new=A/0 | t1cur=A/0 | open | hv=xA', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure ListNextRunsNoHostFunctionAndShowsTheNextRowsValue()
    var
        P: TestPage "PLO List Host Expr";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        P.Next();
        Log.Add('next');
        Log.Add('hv=' + P.ExprH.Value());
        Assert.AreEqual('hx=A | host=/0 | hx=B | host=/0 | hx=C | host=/0 | t1new=A/0 | t1cur=A/0 | open | t1new=B/0 | t1cur=B/0 | next | hv=xB', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditFactBoxPartWithoutRowLandsAndShowsEmptyValue()
    var
        P: TestPage "PLO Card FactBox Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | new=C/0 | cur=C/0 | fn=C/0 | gone | val= | act=C/0 | fn=C/0 | new=C/0 | cur=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardViewFactBoxPartWithoutRowLandsAndShowsEmptyValue()
    var
        P: TestPage "PLO Card FactBox Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | new=C/0 | cur=C/0 | fn=C/0 | gone | val= | act=C/0 | fn=C/0 | new=C/0 | cur=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditFactBoxPartReadsTheLineItsOwnActionWrote()
    var
        P: TestPage "PLO Card FactBox Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | gone | ins | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardViewFactBoxPartReadsTheLineItsOwnActionWrote()
    var
        P: TestPage "PLO Card FactBox Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | gone | ins | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditFactBoxPartWithoutRowTriggersRunsNoFunctionBeforeItsAction()
    var
        P: TestPage "PLO Card FactBox Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | val= | act=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardViewFactBoxPartWithoutRowTriggersRunsNoFunctionBeforeItsAction()
    var
        P: TestPage "PLO Card FactBox Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('C');
        P.GoToRecord(H);
        Log.Add('gone');
        Log.Add('val=' + P.Box.ExprCtl.Value());
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | val= | act=C/0 | fn=C/0 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditFactBoxPartWithoutRowTriggersRunsFunctionForTheWrittenLine()
    var
        P: TestPage "PLO Card FactBox Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | ins | fn=B/0 | fn=B/1 | done | act=B/1 | fn=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardViewFactBoxPartWithoutRowTriggersRunsFunctionForTheWrittenLine()
    var
        P: TestPage "PLO Card FactBox Bare";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenView();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsLine.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('open | gone | ins | fn=B/0 | fn=B/1 | done | act=B/1 | fn=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditFactBoxPartReadsBothLinesItsActionWroteAndStaysOnTheFirst()
    var
        P: TestPage "PLO Card FactBox Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        P.Box.InsTwo.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | gone | ins2 | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/2 | fn=B/2 | agr=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/2 | fn=B/2 | agr=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    [Test]
    procedure CardEditFactBoxPartActionRunsBeforeThePartReadsALineTheTestWrote()
    var
        P: TestPage "PLO Card FactBox Trace";
        H: Record "PLO Head";
    begin
        Init(3);
        P.OpenEdit();
        Log.Add('open');
        H.Get('B');
        P.GoToRecord(H);
        Log.Add('gone');
        AddLine('B');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        P.Box.ReadRec.Invoke();
        Log.Add('done');
        Assert.AreEqual('new=A/0 | cur=A/0 | fn=A/0 | open | new=B/0 | cur=B/0 | fn=B/0 | gone | agr=B/0 | act=B/0 | fn=B/0 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done | agr=B/1 | act=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | agr=B/1 | fn=B/1 | cur=B/1 | fn=B/1 | done', Log.Get(), 'trigger log');
    end;

    local procedure Init(Rows: Integer)
    var
        H: Record "PLO Head";
        L: Record "PLO Line";
    begin
        H.DeleteAll();
        L.DeleteAll();
        H."No." := 'A';
        H.Insert();
        if Rows > 1 then begin
            H."No." := 'B';
            H.Insert();
        end;
        if Rows > 2 then begin
            H."No." := 'C';
            H.Insert();
        end;
        Log.Reset();
    end;

    local procedure AddLine(No: Code[20])
    var
        L: Record "PLO Line";
    begin
        L."Table ID" := 61802;
        L."No." := No;
        L."Line No." := 1;
        L.Insert();
    end;
}
