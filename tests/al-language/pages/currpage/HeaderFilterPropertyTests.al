// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-visible-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterPropertyObjects.al
// Probe (al-runner issue 6924): a TestPage sets a header control of a List. Its OnValidate sets a filter in filter group 2 and calls
//   CurrPage.Update(false), so the page stands on the blank new line. Then the test reads a PROPERTY (Visible, Enabled, Editable) of an action or
//   control, or invokes an action that inserts a row which sorts first in the view. Which row triggers does that run, and what does the page show?
// Cells: the test name is Page_Target_Step_Close. Page: RecNew (OnNewRecord, OnAfterGetRecord), Both (those and OnAfterGetCurrRecord). Target: the
//   rows of the view that the header control sets. Every test opens with OpenEdit on a view without rows.
// Observed: open, s1 and s2 give the row the page shows (its No. and Batch) and the triggers since the previous step; 'read' the answer of the
//   property, 'read triggers' the triggers it ran; 'close' the triggers of Close().
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no> = OnAfterGetRecord, C:<no> = OnAfterGetCurrRecord, V / v = start / end of the control's
//   OnValidate, A:<no> / a:<no> = start / end of the action with the No. of Rec.
// Results: still measuring (every test ends with Observer.Finish until the values of BC are in).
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
    procedure RecNew_ThreeRows_ActionVisible_Close()
    // CLAIM: Visible() of an action whose Visible is a page variable on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_ThreeRows_ActionEnabled_Close()
    // CLAIM: Enabled() of that action on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_ThreeRows_OtherActionVisible_Close()
    // CLAIM: Visible() of an action without the property on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_ThreeRows_RowFieldEditable_Close()
    // CLAIM: Editable() of a repeater control that reads the page variable on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_ThreeRows_RowFieldVisible_Close()
    // CLAIM: Visible() of a repeater control on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_ThreeRows_HeaderVisible_Close()
    // CLAIM: Visible() of the header control on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_ThreeRows_ActionVisible_FirstCall()
    // CLAIM: the same with Visible() of the action as the first call after SetValue, before any value read.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_ThreeRows_AddFirst_Close()
    // CLAIM: an action on that line that inserts a row which sorts first in the view: the row shown and the triggers.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_ThreeRows_AddFirstUpd_Close()
    // CLAIM: an action on that line that inserts a row which sorts first in the view, then CurrPage.Update(false): the row shown and the triggers.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_NoRow_ActionVisible_Close()
    // CLAIM: Visible() of an action whose Visible is a page variable on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_NoRow_ActionEnabled_Close()
    // CLAIM: Enabled() of that action on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_NoRow_OtherActionVisible_Close()
    // CLAIM: Visible() of an action without the property on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_NoRow_RowFieldEditable_Close()
    // CLAIM: Editable() of a repeater control that reads the page variable on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_NoRow_RowFieldVisible_Close()
    // CLAIM: Visible() of a repeater control on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_NoRow_HeaderVisible_Close()
    // CLAIM: Visible() of the header control on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_NoRow_ActionVisible_FirstCall()
    // CLAIM: the same with Visible() of the action as the first call after SetValue, before any value read.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_NoRow_AddFirst_Close()
    // CLAIM: an action on that line that inserts a row which sorts first in the view: the row shown and the triggers.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_NoRow_AddFirstUpd_Close()
    // CLAIM: an action on that line that inserts a row which sorts first in the view, then CurrPage.Update(false): the row shown and the triggers.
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
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_ThreeRows_ActionVisible_ThenOneRow_ActionVisible()
    // CLAIM: the control set, Visible() read, the control set to a value that hides the action, Visible() read again.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_ActionVisible_Close()
    // CLAIM: Visible() of an action whose Visible is a page variable on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_ActionEnabled_Close()
    // CLAIM: Enabled() of that action on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_OtherActionVisible_Close()
    // CLAIM: Visible() of an action without the property on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_RowFieldEditable_Close()
    // CLAIM: Editable() of a repeater control that reads the page variable on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_RowFieldVisible_Close()
    // CLAIM: Visible() of a repeater control on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_HeaderVisible_Close()
    // CLAIM: Visible() of the header control on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_ActionVisible_FirstCall()
    // CLAIM: the same with Visible() of the action as the first call after SetValue, before any value read.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_AddFirst_Close()
    // CLAIM: an action on that line that inserts a row which sorts first in the view: the row shown and the triggers.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_AddFirstUpd_Close()
    // CLAIM: an action on that line that inserts a row which sorts first in the view, then CurrPage.Update(false): the row shown and the triggers.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_ActionVisible_Close()
    // CLAIM: Visible() of an action whose Visible is a page variable on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_ActionEnabled_Close()
    // CLAIM: Enabled() of that action on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_OtherActionVisible_Close()
    // CLAIM: Visible() of an action without the property on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_RowFieldEditable_Close()
    // CLAIM: Editable() of a repeater control that reads the page variable on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_RowFieldVisible_Close()
    // CLAIM: Visible() of a repeater control on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_HeaderVisible_Close()
    // CLAIM: Visible() of the header control on the new line after the header filter: its answer, the page triggers it runs, and those of Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_ActionVisible_FirstCall()
    // CLAIM: the same with Visible() of the action as the first call after SetValue, before any value read.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_AddFirst_Close()
    // CLAIM: an action on that line that inserts a row which sorts first in the view: the row shown and the triggers.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_AddFirstUpd_Close()
    // CLAIM: an action on that line that inserts a row which sorts first in the view, then CurrPage.Update(false): the row shown and the triggers.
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_ThreeRows_ActionVisible_ThenOneRow_ActionVisible()
    // CLAIM: the control set, Visible() read, the control set to a value that hides the action, Visible() read again.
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
        Observer.Finish();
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
