// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterLongViewObjects.al
// Probe (al-runner issue 6924): a header control of a List sets a filter and calls CurrPage.Update(false). With up to 39 rows in the view the page then
//   stands on the blank new line, with 40 or more on the first row. On which row does an action run that is invoked directly after that?
// Cells: the test name is Page_Rows_Call_Outcome. Page: RecNew (OnNewRecord, OnAfterGetRecord), Both (those and OnAfterGetCurrRecord). Rows: the rows
//   K001, K002, ... of the view that the header control sets. Every test opens with OpenEdit on a view without rows.
// Observed: 'set' and 'action' give the triggers since the previous step, 'read' the answer of the property and the triggers it ran, 'open' and
//   'shown' the row that the page shows (No./Batch) and the triggers, 'close' the triggers of Close().
//   No control value is read between the SetValue and the call.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order), C<n> = OnAfterGetCurrRecord, V / v =
//   start / end of the control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of the action with the No. and Batch of Rec. _ = blank No.
// Results (BC 27.5, 28.5 and 29.0 gave the same values):
//   - The action runs with Rec on the blank new line when the view has 39 rows, and on the first row (K001) with 40, 41 and 55 rows. Visible()
//     before the Invoke() changes nothing.
//   - After an action that inserts a row the page reads the view again, also without CurrPage.Update(false): the triggers are the same with and
//     without it.
//   - 39 rows, and the action inserts the 40th: a row that sorts last (AddLast) puts the page on K001. With a row that sorts first (AddFirst) the
//     page stays on the blank new line.
//   - 40 rows or more: the page stays on K001, also when the new row K000 sorts before it.
// Measured elsewhere: actions with 0 and 3 rows in the view (HeaderFilterPropertyTests.al).
// Not measured: an action that changes or deletes Rec, OpenView, a start from a row, other page types.
// BC versions: 27.5, 28.5, 29.0

codeunit 87403 "HLV Action Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HLV Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure RecNew_39_ReadRec_OnNewLine()
    // CLAIM: 39 rows in the view: an action that only reads Rec, invoked directly after SetValue on the header control, runs with Rec on the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_UpdateOnly_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.UpdateOnly.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_AddFirst_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts first in the view, invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R0-1;R20-39;W;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_AddFirstUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts first, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R0-1;R20-39;W;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_AddLast_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last in the view, invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLast.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;R999;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_AddLastUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;R999;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_Visible_ReadRec_OnNewLine()
    // CLAIM: 39 rows in the view: Visible() of an action, then Invoke() of that action, runs it with Rec on the blank new line, as without the Visible() call.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('read', 'true:');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_ReadRec_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that only reads Rec, invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_UpdateOnly_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.UpdateOnly.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_AddFirst_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts first in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_AddFirstUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts first, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_AddLast_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLast.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_AddLastUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_Visible_ReadRec_OnFirstRow()
    // CLAIM: 40 rows in the view: Visible() of an action, then Invoke() of that action, runs it with Rec on the first row, as without the Visible() call.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_ReadRec_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that only reads Rec, invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_UpdateOnly_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.UpdateOnly.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_AddFirst_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts first in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_AddFirstUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts first, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_AddLast_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLast.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_AddLastUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_Visible_ReadRec_OnFirstRow()
    // CLAIM: 41 rows in the view: Visible() of an action, then Invoke() of that action, runs it with Rec on the first row, as without the Visible() call.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_ReadRec_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that only reads Rec, invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_UpdateOnly_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.UpdateOnly.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_AddFirst_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts first in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_AddFirstUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts first, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_AddLast_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLast.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_AddLastUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_Visible_ReadRec_OnFirstRow()
    // CLAIM: 55 rows in the view: Visible() of an action, then Invoke() of that action, runs it with Rec on the first row, as without the Visible() call.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_ReadRec_OnNewLine()
    // CLAIM: 39 rows in the view: an action that only reads Rec, invoked directly after SetValue on the header control, runs with Rec on the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_UpdateOnly_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.UpdateOnly.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_AddFirst_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts first in the view, invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R0-1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_AddFirstUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts first, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R0-1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_AddLast_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last in the view, invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLast.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;R999;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_AddLastUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;R999;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_Visible_ReadRec_OnNewLine()
    // CLAIM: 39 rows in the view: Visible() of an action, then Invoke() of that action, runs it with Rec on the blank new line, as without the Visible() call.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('read', 'true:');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_ReadRec_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that only reads Rec, invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_UpdateOnly_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.UpdateOnly.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_AddFirst_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts first in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_AddFirstUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts first, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_AddLast_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLast.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_AddLastUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_Visible_ReadRec_OnFirstRow()
    // CLAIM: 40 rows in the view: Visible() of an action, then Invoke() of that action, runs it with Rec on the first row, as without the Visible() call.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_ReadRec_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that only reads Rec, invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_UpdateOnly_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.UpdateOnly.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_AddFirst_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts first in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_AddFirstUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts first, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_AddLast_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLast.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_AddLastUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_Visible_ReadRec_OnFirstRow()
    // CLAIM: 41 rows in the view: Visible() of an action, then Invoke() of that action, runs it with Rec on the first row, as without the Visible() call.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_ReadRec_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that only reads Rec, invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_UpdateOnly_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.UpdateOnly.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_AddFirst_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts first in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_AddFirstUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts first, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_AddLast_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last in the view, invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLast.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_AddLastUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the row that was first before the insert.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_Visible_ReadRec_OnFirstRow()
    // CLAIM: 55 rows in the view: Visible() of an action, then Invoke() of that action, runs it with Rec on the first row, as without the Visible() call.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure Initialize(Rows: Integer)
    begin
        Clear(Observer);
        Log.Start(Rows);
    end;
}
