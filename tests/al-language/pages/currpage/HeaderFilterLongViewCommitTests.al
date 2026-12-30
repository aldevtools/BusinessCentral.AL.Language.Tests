// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterLongViewCommitObjects.al
// Probe (al-runner issue 6924): a header control of a List sets a filter and calls CurrPage.Update(false). With up to 39 rows in the view the page then
//   stands on the blank new line, with 40 or more on the first row. What does the page do after an action that calls Commit() there, with or without
//   an Insert, Modify or Delete of a row, a modal page and a Message?
// Cells: the test name is Page_Rows_Call_Outcome. Page: RecNew (OnNewRecord, OnAfterGetRecord), Both (those and OnAfterGetCurrRecord). Rows: the rows
//   K001, K002, ... of the view that the header control sets. Every test opens with OpenEdit on a view without rows.
// Observed: 'set' and 'action' give the triggers since the previous step, 'open' and 'shown' the row that the page shows (No./Batch) and the
//   triggers, 'close' the triggers of Close(). No control value is read between the SetValue and the Invoke().
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order), C<n> = OnAfterGetCurrRecord, V / v =
//   start / end of the control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of the action with the No. and Batch of Rec.
//   D = OnOpenPage of the modal page, M = the MessageHandler. _ = blank No.
// Results (BC 27.5, 28.5 and 29.0 gave the same values):
//   - Commit() changes nothing: the triggers, the row shown and Close() are the same with and without it, before or after the write, also with a
//     modal page and a Message after it. For the inserts the values without Commit() are those of HeaderFilterLongViewActionTests.al.
//   - Modify of K001 through another variable: as an action that writes nothing.
//   - Delete of the last row: the page reads the view again and stays where it was, on the blank new line (39 rows) or on K001 (40 rows or more).
//     With 40 rows 39 remain, and the page still stays on K001.
//   - Delete of K001: the page stays on the blank new line (39 rows), or moves from K001 to K002 (40 rows or more).
// Measured elsewhere: actions that only read or insert, without Commit(): codeunit 87403 "HLV Action Tests" (HeaderFilterLongViewActionTests.al).
// Not measured: Rename, ModifyAll, DeleteAll, a write through Rec itself, OpenView, a start from a row, other page types.
// BC versions: 27.5, 28.5, 29.0

codeunit 87405 "HLC Commit Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HLC Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure RecNew_39_CommitOnly_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitOnly.Invoke();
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
    procedure RecNew_39_CommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls Commit(), then CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitUpd.Invoke();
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
    procedure RecNew_39_AddLastCommit_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, then calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommit.Invoke();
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
    procedure RecNew_39_AddLastCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitUpd.Invoke();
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
    procedure RecNew_39_AddFirstCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts first, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstCommitUpd.Invoke();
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
    procedure RecNew_39_CommitAddLastUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastUpd.Invoke();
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
    procedure RecNew_39_CommitAddLastCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastCommitUpd.Invoke();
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
    [HandlerFunctions('DialogHandler')]
    procedure RecNew_39_AddLastCommitDialogUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;D;a_/1;R1;R1-20;R1;R20-39;R999;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DialogHandler,DoneMessageHandler')]
    procedure RecNew_39_AddLastCommitDialogMsgUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, shows a Message, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogMsgUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;D;M;a_/1;R1;R1-20;R1;R20-39;R999;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_ModifyRowUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that modifies K001 through another variable, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowUpd.Invoke();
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
    procedure RecNew_39_ModifyRowCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that modifies K001 through another variable, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowCommitUpd.Invoke();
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
    procedure RecNew_39_DeleteLastUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that deletes the last row, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-38;W;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_DeleteLastCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that deletes the last row, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-38;W;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_DeleteRowUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that deletes K001, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R2-21;R2;R21-39;W;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_DeleteRowCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that deletes K001, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R2-21;R2;R21-39;W;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_CommitOnly_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitOnly.Invoke();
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
    procedure RecNew_40_CommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls Commit(), then CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitUpd.Invoke();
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
    procedure RecNew_40_AddLastCommit_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, then calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommit.Invoke();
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
    procedure RecNew_40_AddLastCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitUpd.Invoke();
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
    procedure RecNew_40_AddFirstCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts first, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstCommitUpd.Invoke();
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
    procedure RecNew_40_CommitAddLastUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastUpd.Invoke();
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
    procedure RecNew_40_CommitAddLastCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastCommitUpd.Invoke();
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
    [HandlerFunctions('DialogHandler')]
    procedure RecNew_40_AddLastCommitDialogUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;D;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DialogHandler,DoneMessageHandler')]
    procedure RecNew_40_AddLastCommitDialogMsgUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, shows a Message, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogMsgUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;D;M;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_ModifyRowUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that modifies K001 through another variable, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowUpd.Invoke();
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
    procedure RecNew_40_ModifyRowCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that modifies K001 through another variable, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowCommitUpd.Invoke();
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
    procedure RecNew_40_DeleteLastUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that deletes the last row, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-39;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_DeleteLastCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that deletes the last row, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-39;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_DeleteRowUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that deletes K001, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R2;R2-21;R2;R21-40;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_DeleteRowCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that deletes K001, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R2;R2-21;R2;R21-40;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_CommitOnly_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitOnly.Invoke();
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
    procedure RecNew_41_CommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls Commit(), then CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitUpd.Invoke();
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
    procedure RecNew_41_AddLastCommit_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, then calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommit.Invoke();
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
    procedure RecNew_41_AddLastCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitUpd.Invoke();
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
    procedure RecNew_41_AddFirstCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts first, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstCommitUpd.Invoke();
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
    procedure RecNew_41_CommitAddLastUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastUpd.Invoke();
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
    procedure RecNew_41_CommitAddLastCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastCommitUpd.Invoke();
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
    [HandlerFunctions('DialogHandler')]
    procedure RecNew_41_AddLastCommitDialogUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;D;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DialogHandler,DoneMessageHandler')]
    procedure RecNew_41_AddLastCommitDialogMsgUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, shows a Message, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogMsgUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;D;M;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_ModifyRowUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that modifies K001 through another variable, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowUpd.Invoke();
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
    procedure RecNew_41_ModifyRowCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that modifies K001 through another variable, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowCommitUpd.Invoke();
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
    procedure RecNew_41_DeleteLastUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that deletes the last row, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastUpd.Invoke();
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
    procedure RecNew_41_DeleteLastCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that deletes the last row, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastCommitUpd.Invoke();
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
    procedure RecNew_41_DeleteRowUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that deletes K001, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R2;R2-21;R2;R21-41;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_DeleteRowCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that deletes K001, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R2;R2-21;R2;R21-41;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_CommitOnly_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitOnly.Invoke();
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
    procedure RecNew_55_CommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls Commit(), then CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitUpd.Invoke();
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
    procedure RecNew_55_AddLastCommit_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, then calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommit.Invoke();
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
    procedure RecNew_55_AddLastCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitUpd.Invoke();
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
    procedure RecNew_55_AddFirstCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts first, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstCommitUpd.Invoke();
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
    procedure RecNew_55_CommitAddLastUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastUpd.Invoke();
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
    procedure RecNew_55_CommitAddLastCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastCommitUpd.Invoke();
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
    [HandlerFunctions('DialogHandler')]
    procedure RecNew_55_AddLastCommitDialogUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;D;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DialogHandler,DoneMessageHandler')]
    procedure RecNew_55_AddLastCommitDialogMsgUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, shows a Message, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogMsgUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;D;M;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_ModifyRowUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that modifies K001 through another variable, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowUpd.Invoke();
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
    procedure RecNew_55_ModifyRowCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that modifies K001 through another variable, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowCommitUpd.Invoke();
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
    procedure RecNew_55_DeleteLastUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that deletes the last row, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastUpd.Invoke();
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
    procedure RecNew_55_DeleteLastCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that deletes the last row, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastCommitUpd.Invoke();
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
    procedure RecNew_55_DeleteRowUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that deletes K001, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R2;R2-21;R2;R21-41;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_DeleteRowCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that deletes K001, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('action', 'R1;R1;A1/1;a1/1;R2;R2-21;R2;R21-41;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_CommitOnly_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitOnly.Invoke();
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
    procedure Both_39_CommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls Commit(), then CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitUpd.Invoke();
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
    procedure Both_39_AddLastCommit_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, then calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommit.Invoke();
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
    procedure Both_39_AddLastCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitUpd.Invoke();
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
    procedure Both_39_AddFirstCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts first, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstCommitUpd.Invoke();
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
    procedure Both_39_CommitAddLastUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastUpd.Invoke();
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
    procedure Both_39_CommitAddLastCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastCommitUpd.Invoke();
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
    [HandlerFunctions('DialogHandler')]
    procedure Both_39_AddLastCommitDialogUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;D;a_/1;R1;R1-20;R1;R20-39;R999;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DialogHandler,DoneMessageHandler')]
    procedure Both_39_AddLastCommitDialogMsgUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, shows a Message, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogMsgUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;D;M;a_/1;R1;R1-20;R1;R20-39;R999;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_ModifyRowUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that modifies K001 through another variable, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowUpd.Invoke();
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
    procedure Both_39_ModifyRowCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that modifies K001 through another variable, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowCommitUpd.Invoke();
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
    procedure Both_39_DeleteLastUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that deletes the last row, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-38;R1;R1;C1;W;C_;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_DeleteLastCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that deletes the last row, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-38;R1;R1;C1;W;C_;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_DeleteRowUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that deletes K001, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R2-21;R2;R21-39;R2;R2;C2;W;C_;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_DeleteRowCommitUpd_OnNewLine()
    // CLAIM: 39 rows in the view: an action that deletes K001, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the blank new line; afterwards the page shows the blank new line.
    var
        P: TestPage "HLC Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('action', 'R_;A_/1;a_/1;R2-21;R2;R21-39;R2;R2;C2;W;C_;');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_CommitOnly_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitOnly.Invoke();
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
    procedure Both_40_CommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls Commit(), then CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitUpd.Invoke();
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
    procedure Both_40_AddLastCommit_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, then calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommit.Invoke();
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
    procedure Both_40_AddLastCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitUpd.Invoke();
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
    procedure Both_40_AddFirstCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts first, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstCommitUpd.Invoke();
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
    procedure Both_40_CommitAddLastUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastUpd.Invoke();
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
    procedure Both_40_CommitAddLastCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastCommitUpd.Invoke();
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
    [HandlerFunctions('DialogHandler')]
    procedure Both_40_AddLastCommitDialogUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;D;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DialogHandler,DoneMessageHandler')]
    procedure Both_40_AddLastCommitDialogMsgUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, shows a Message, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogMsgUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;D;M;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_ModifyRowUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that modifies K001 through another variable, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowUpd.Invoke();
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
    procedure Both_40_ModifyRowCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that modifies K001 through another variable, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowCommitUpd.Invoke();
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
    procedure Both_40_DeleteLastUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that deletes the last row, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-39;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_DeleteLastCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that deletes the last row, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R1;R1-20;R1;R20-39;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_DeleteRowUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that deletes K001, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R2;R2;C2;R2-21;R2;R21-40;R2;R2;C2;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_DeleteRowCommitUpd_OnFirstRow()
    // CLAIM: 40 rows in the view: an action that deletes K001, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R2;R2;C2;R2-21;R2;R21-40;R2;R2;C2;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_CommitOnly_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitOnly.Invoke();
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
    procedure Both_41_CommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls Commit(), then CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitUpd.Invoke();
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
    procedure Both_41_AddLastCommit_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, then calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommit.Invoke();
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
    procedure Both_41_AddLastCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitUpd.Invoke();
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
    procedure Both_41_AddFirstCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts first, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstCommitUpd.Invoke();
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
    procedure Both_41_CommitAddLastUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastUpd.Invoke();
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
    procedure Both_41_CommitAddLastCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastCommitUpd.Invoke();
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
    [HandlerFunctions('DialogHandler')]
    procedure Both_41_AddLastCommitDialogUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;D;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DialogHandler,DoneMessageHandler')]
    procedure Both_41_AddLastCommitDialogMsgUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, shows a Message, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogMsgUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;D;M;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_ModifyRowUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that modifies K001 through another variable, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowUpd.Invoke();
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
    procedure Both_41_ModifyRowCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that modifies K001 through another variable, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowCommitUpd.Invoke();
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
    procedure Both_41_DeleteLastUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that deletes the last row, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastUpd.Invoke();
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
    procedure Both_41_DeleteLastCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that deletes the last row, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastCommitUpd.Invoke();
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
    procedure Both_41_DeleteRowUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that deletes K001, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R2;R2;C2;R2-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_DeleteRowCommitUpd_OnFirstRow()
    // CLAIM: 41 rows in the view: an action that deletes K001, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R2;R2;C2;R2-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_CommitOnly_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitOnly.Invoke();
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
    procedure Both_55_CommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls Commit(), then CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitUpd.Invoke();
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
    procedure Both_55_AddLastCommit_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, then calls Commit(), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommit.Invoke();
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
    procedure Both_55_AddLastCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitUpd.Invoke();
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
    procedure Both_55_AddFirstCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts first, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddFirstCommitUpd.Invoke();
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
    procedure Both_55_CommitAddLastUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastUpd.Invoke();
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
    procedure Both_55_CommitAddLastCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that calls Commit(), inserts a row that sorts last, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.CommitAddLastCommitUpd.Invoke();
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
    [HandlerFunctions('DialogHandler')]
    procedure Both_55_AddLastCommitDialogUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;D;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DialogHandler,DoneMessageHandler')]
    procedure Both_55_AddLastCommitDialogMsgUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that inserts a row that sorts last, calls Commit(), runs a modal page, shows a Message, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.AddLastCommitDialogMsgUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;D;M;a1/1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_ModifyRowUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that modifies K001 through another variable, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowUpd.Invoke();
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
    procedure Both_55_ModifyRowCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that modifies K001 through another variable, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.ModifyRowCommitUpd.Invoke();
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
    procedure Both_55_DeleteLastUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that deletes the last row, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastUpd.Invoke();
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
    procedure Both_55_DeleteLastCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that deletes the last row, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the first row (K001).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteLastCommitUpd.Invoke();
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
    procedure Both_55_DeleteRowUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that deletes K001, then calls CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R2;R2;C2;R2-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_DeleteRowCommitUpd_OnFirstRow()
    // CLAIM: 55 rows in the view: an action that deletes K001, then calls Commit() and CurrPage.Update(false), invoked directly after SetValue on the header control, runs with Rec on the first row; afterwards the page shows the second row (K002).
    var
        P: TestPage "HLC Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        P.DeleteRowCommitUpd.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('action', 'R1;A1/1;a1/1;R2;R2;C2;R2-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('shown', 'K002/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure DialogHandler(var Dialog: TestPage "HLC Dialog")
    begin
        Dialog.OK().Invoke();
    end;

    [MessageHandler]
    procedure DoneMessageHandler(Msg: Text[1024])
    begin
        Log.Add('M');
    end;

    local procedure Initialize(Rows: Integer)
    begin
        Clear(Observer);
        Log.Start(Rows);
    end;
}
