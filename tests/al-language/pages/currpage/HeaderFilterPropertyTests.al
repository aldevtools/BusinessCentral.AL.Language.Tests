// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-visible-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterPropertyObjects.al
// Probe (al-runner issue 6924): a TestPage sets a header control of a List. Its OnValidate sets a filter in filter group 2 and calls
//   CurrPage.Update(false), so the page stands on the blank new line. Then the test reads a PROPERTY (Visible, Enabled, Editable) of an action or
//   control, or invokes an action that inserts a row which sorts first in the view. Which row triggers does that run, and what does the page show?
// Cells: the test name is Page_Target_Step_Outcome. Page: RecNew (OnNewRecord, OnAfterGetRecord), Both (those and OnAfterGetCurrRecord). Target: the
//   rows of the view that the header control sets. Every test opens with OpenEdit on a view without rows.
// Observed: open, s1 and s2 give the row the page shows (its No. and Batch) and the triggers since the previous step; 'read' the answer of the
//   property, 'read triggers' the triggers it ran; 'close' the triggers of Close().
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no> = OnAfterGetRecord, C:<no> = OnAfterGetCurrRecord, V / v = start / end of the control's
//   OnValidate, A:<no> / a:<no> = start / end of the action with the No. and Batch of Rec.
// Results (27.5, 28.5 and 29.0 alike): reading a property runs no trigger, moves nothing and gives the value the page variable has after OnValidate,
//   also as the first call after SetValue. An action runs with Rec on the blank line: its No. is blank, its Batch is the value
//   OnNewRecord gave it. After it the view is read again, with the new row, and the page
//   still shows the blank new line, with or without CurrPage.Update(false) in the action. Where the view had rows, one OnAfterGetRecord with a blank
//   No. runs before OnAction. Close runs no trigger.
// Measured elsewhere: the filter itself (list-order/AiListOrderTests.al), Close, Next, First and rows that sort last (open PR 2850).
// Not measured: a page read of Caption, OpenView, a start from a row, other page types.
// BC versions: 27.5, 28.5, 29.0

codeunit 83939 "HFP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HFP Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure RecNew_ThreeRows_ActionVisible_TrueNoTrigger()
    // CLAIM: Visible() of an action whose Visible is a page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_ActionEnabled_TrueNoTrigger()
    // CLAIM: Enabled() of an action whose Enabled is a page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.Shown.Enabled(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_OtherActionVisible_TrueNoTrigger()
    // CLAIM: Visible() of an action without the property is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.AddFirst.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_RowFieldEditable_TrueNoTrigger()
    // CLAIM: Editable() of a repeater control that reads the page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_RowFieldVisible_TrueNoTrigger()
    // CLAIM: Visible() of a repeater control is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.NoCtl.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_HeaderVisible_TrueNoTrigger()
    // CLAIM: Visible() of the header control is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_ActionVisible_FirstCall_True()
    // CLAIM: Visible() of the action is true also as the first call after SetValue, before any value read; Close runs no trigger.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('s1 triggers', Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1 triggers', 'V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_AddFirst_StaysOnNewLine()
    // CLAIM: an action on that line that inserts a row which sorts first in the view: the view is read again and the page still shows the blank new line.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('s2', '/3:R:;A:/3;a:/3;R:B1;R:B1;R:B2;R:B3;R:B1;R:A0;W:3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_AddFirstUpd_StaysOnNewLine()
    // CLAIM: an action on that line that inserts a row which sorts first in the view, then CurrPage.Update(false): the view is read again and the page still shows the blank new line.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('s2', '/3:R:;A:/3;a:/3;R:B1;R:B1;R:B2;R:B3;R:B1;R:A0;W:3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_ActionVisible_TrueNoTrigger()
    // CLAIM: Visible() of an action whose Visible is a page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/7:V;v;W:7;W:7;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_ActionEnabled_TrueNoTrigger()
    // CLAIM: Enabled() of an action whose Enabled is a page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.Shown.Enabled(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/7:V;v;W:7;W:7;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_OtherActionVisible_TrueNoTrigger()
    // CLAIM: Visible() of an action without the property is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.AddFirst.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/7:V;v;W:7;W:7;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_RowFieldEditable_TrueNoTrigger()
    // CLAIM: Editable() of a repeater control that reads the page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/7:V;v;W:7;W:7;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_RowFieldVisible_TrueNoTrigger()
    // CLAIM: Visible() of a repeater control is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.NoCtl.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/7:V;v;W:7;W:7;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_HeaderVisible_TrueNoTrigger()
    // CLAIM: Visible() of the header control is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/7:V;v;W:7;W:7;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_ActionVisible_FirstCall_True()
    // CLAIM: Visible() of the action is true also as the first call after SetValue, before any value read; Close runs no trigger.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('s1 triggers', Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1 triggers', 'V;v;W:7;W:7;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_AddFirst_StaysOnNewLine()
    // CLAIM: an action on that line that inserts a row which sorts first in the view: the view is read again and the page still shows the blank new line.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/7:V;v;W:7;W:7;');
        Observer.Expect('s2', '/7:A:/7;a:/7;R:A0;W:7;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_AddFirstUpd_StaysOnNewLine()
    // CLAIM: an action on that line that inserts a row which sorts first in the view, then CurrPage.Update(false): the view is read again and the page still shows the blank new line.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/7:V;v;W:7;W:7;');
        Observer.Expect('s2', '/7:A:/7;a:/7;R:A0;W:7;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_ActionVisible_ThenOneRow_ActionVisible_TrueThenFalse()
    // CLAIM: Visible() of an action whose Visible is a page variable is true after the first header filter and false after a second one whose OnValidate clears the page variable.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('read 2', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('read 2', 'false');
        Observer.Expect('s2', '/1:V;v;R:A1;W:1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_ActionEnabled_ThenOneRow_ActionEnabled_TrueThenFalse()
    // CLAIM: Enabled() of an action whose Enabled is a page variable is true after the first header filter and false after a second one whose OnValidate clears the page variable.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('read', Format(P.Shown.Enabled(), 0, 9));
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('read 2', Format(P.Shown.Enabled(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('read 2', 'false');
        Observer.Expect('s2', '/1:V;v;R:A1;W:1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_RowFieldEditable_ThenOneRow_RowFieldEditable_TrueThenFalse()
    // CLAIM: Editable() of a repeater control that reads the page variable is true after the first header filter and false after a second one whose OnValidate clears the page variable.
    var
        P: TestPage "HFP List RecNew";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9));
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('read 2', Format(P.RowBatchCtl.Editable(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('read 2', 'false');
        Observer.Expect('s2', '/1:V;v;R:A1;W:1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_ActionVisible_TrueNoTrigger()
    // CLAIM: Visible() of an action whose Visible is a page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_ActionEnabled_TrueNoTrigger()
    // CLAIM: Enabled() of an action whose Enabled is a page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.Shown.Enabled(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_OtherActionVisible_TrueNoTrigger()
    // CLAIM: Visible() of an action without the property is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.AddFirst.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_RowFieldEditable_TrueNoTrigger()
    // CLAIM: Editable() of a repeater control that reads the page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_RowFieldVisible_TrueNoTrigger()
    // CLAIM: Visible() of a repeater control is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.NoCtl.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_HeaderVisible_TrueNoTrigger()
    // CLAIM: Visible() of the header control is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_ActionVisible_FirstCall_True()
    // CLAIM: Visible() of the action is true also as the first call after SetValue, before any value read; Close runs no trigger.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('s1 triggers', Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1 triggers', 'V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_AddFirst_StaysOnNewLine()
    // CLAIM: an action on that line that inserts a row which sorts first in the view: the view is read again and the page still shows the blank new line.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('s2', '/3:R:;A:/3;a:/3;R:B1;R:B1;R:B2;R:B3;R:B1;R:A0;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_AddFirstUpd_StaysOnNewLine()
    // CLAIM: an action on that line that inserts a row which sorts first in the view, then CurrPage.Update(false): the view is read again and the page still shows the blank new line.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('s2', '/3:R:;A:/3;a:/3;R:B1;R:B1;R:B2;R:B3;R:B1;R:A0;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_ActionVisible_TrueNoTrigger()
    // CLAIM: Visible() of an action whose Visible is a page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/7:V;v;W:7;C:;W:7;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_ActionEnabled_TrueNoTrigger()
    // CLAIM: Enabled() of an action whose Enabled is a page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.Shown.Enabled(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/7:V;v;W:7;C:;W:7;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_OtherActionVisible_TrueNoTrigger()
    // CLAIM: Visible() of an action without the property is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.AddFirst.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/7:V;v;W:7;C:;W:7;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_RowFieldEditable_TrueNoTrigger()
    // CLAIM: Editable() of a repeater control that reads the page variable is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/7:V;v;W:7;C:;W:7;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_RowFieldVisible_TrueNoTrigger()
    // CLAIM: Visible() of a repeater control is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.NoCtl.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/7:V;v;W:7;C:;W:7;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_HeaderVisible_TrueNoTrigger()
    // CLAIM: Visible() of the header control is true on the new line after the header filter; reading it runs no page trigger and moves nothing, and Close runs none.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9));
        Observer.Observe('read triggers', Log.Take());
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/7:V;v;W:7;C:;W:7;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('read triggers', '');
        Observer.Expect('s2', '/7:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_ActionVisible_FirstCall_True()
    // CLAIM: Visible() of the action is true also as the first call after SetValue, before any value read; Close runs no trigger.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('s1 triggers', Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1 triggers', 'V;v;W:7;C:;W:7;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_AddFirst_StaysOnNewLine()
    // CLAIM: an action on that line that inserts a row which sorts first in the view: the view is read again and the page still shows the blank new line.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/7:V;v;W:7;C:;W:7;C:;');
        Observer.Expect('s2', '/7:A:/7;a:/7;R:A0;R:A0;C:A0;W:7;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_AddFirstUpd_StaysOnNewLine()
    // CLAIM: an action on that line that inserts a row which sorts first in the view, then CurrPage.Update(false): the view is read again and the page still shows the blank new line.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(7);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/7:V;v;W:7;C:;W:7;C:;');
        Observer.Expect('s2', '/7:A:/7;a:/7;R:A0;R:A0;C:A0;W:7;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_ActionVisible_ThenOneRow_ActionVisible_TrueThenFalse()
    // CLAIM: Visible() of an action whose Visible is a page variable is true after the first header filter and false after a second one whose OnValidate clears the page variable.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('read', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('read 2', Format(P.Shown.Visible(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('read 2', 'false');
        Observer.Expect('s2', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_ActionEnabled_ThenOneRow_ActionEnabled_TrueThenFalse()
    // CLAIM: Enabled() of an action whose Enabled is a page variable is true after the first header filter and false after a second one whose OnValidate clears the page variable.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('read', Format(P.Shown.Enabled(), 0, 9));
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('read 2', Format(P.Shown.Enabled(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('read 2', 'false');
        Observer.Expect('s2', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_RowFieldEditable_ThenOneRow_RowFieldEditable_TrueThenFalse()
    // CLAIM: Editable() of a repeater control that reads the page variable is true after the first header filter and false after a second one whose OnValidate clears the page variable.
    var
        P: TestPage "HFP List Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9));
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('read 2', Format(P.RowBatchCtl.Editable(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('read', 'true');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('read 2', 'false');
        Observer.Expect('s2', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "HFP Row";
    begin
        Clear(Observer);
        Row.DeleteAll();
        AddRow('A1', 1);
        AddRow('B1', 3);
        AddRow('B2', 3);
        AddRow('B3', 3);
        if Log.Take() <> '' then;
    end;

    local procedure AddRow(No: Code[20]; Batch: Integer)
    var
        Row: Record "HFP Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Batch := Batch;
        Row.Insert();
    end;
}
