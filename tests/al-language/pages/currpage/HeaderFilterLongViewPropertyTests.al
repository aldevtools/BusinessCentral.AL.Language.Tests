// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-visible-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterLongViewObjects.al
// Probe (al-runner issue 6924): a header control of a List sets a filter and calls CurrPage.Update(false). With up to 39 rows in the view the page then
//   stands on the blank new line, with 40 or more on the first row. What do Visible(), Enabled() and Editable() answer there, and do they move the page?
// Cells: the test name is Page_Rows_Call_Outcome. Page: RecNew (OnNewRecord, OnAfterGetRecord), Both (those and OnAfterGetCurrRecord). Rows: the rows
//   K001, K002, ... of the view that the header control sets. Every test opens with OpenEdit on a view without rows.
// Observed: 'set' and 'action' give the triggers since the previous step, 'read' the answer of the property and the triggers it ran, 'open' and
//   'shown' the row that the page shows (No./Batch) and the triggers, 'close' the triggers of Close().
//   No control value is read between the SetValue and the call.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order), C<n> = OnAfterGetCurrRecord, V / v =
//   start / end of the control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of the action with the No. and Batch of Rec. _ = blank No.
// Results (BC 27.5, 28.5 and 29.0 gave the same values):
//   - Every property read directly after the SetValue is true, runs no trigger and does not move the page, on the new line (39 rows) and on the
//     first row (40, 41 and 55 rows).
//   - ThenNoRow: the second SetValue, to a view without rows, runs OnNewRecord twice (on Both each time with OnAfterGetCurrRecord), as at the open.
//     The second read is false (the OnValidate cleared the page variable) and runs no trigger; the page then shows the new line of batch 2.
// Measured elsewhere: the same calls with 0, 1 and 3 rows in the view (HeaderFilterPropertyTests.al).
// Not measured: Caption, OpenView, a start from a row, other page types.
// BC versions: 27.5, 28.5, 29.0

codeunit 87402 "HLV Property Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HLV Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure RecNew_39_ActionVisible_TrueNewLine()
    // CLAIM: 39 rows in the view: Visible() of an action whose Visible is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_ActionEnabled_TrueNewLine()
    // CLAIM: 39 rows in the view: Enabled() of an action whose Enabled is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_OtherActionVisible_TrueNewLine()
    // CLAIM: 39 rows in the view: Visible() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_OtherActionEnabled_TrueNewLine()
    // CLAIM: 39 rows in the view: Enabled() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_RowFieldEditable_TrueNewLine()
    // CLAIM: 39 rows in the view: Editable() of a repeater control that reads the page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_HeaderVisible_TrueNewLine()
    // CLAIM: 39 rows in the view: Visible() of the header control, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_ActionVisible_ThenNoRow_False()
    // CLAIM: 39 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Visible() of an action whose Visible is a page variable is true, then false.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;W;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_39_ActionEnabled_ThenNoRow_False()
    // CLAIM: 39 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Enabled() of an action whose Enabled is a page variable is true, then false.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;W;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_ActionVisible_TrueFirstRow()
    // CLAIM: 40 rows in the view: Visible() of an action whose Visible is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_ActionEnabled_TrueFirstRow()
    // CLAIM: 40 rows in the view: Enabled() of an action whose Enabled is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_OtherActionVisible_TrueFirstRow()
    // CLAIM: 40 rows in the view: Visible() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_OtherActionEnabled_TrueFirstRow()
    // CLAIM: 40 rows in the view: Enabled() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_RowFieldEditable_TrueFirstRow()
    // CLAIM: 40 rows in the view: Editable() of a repeater control that reads the page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_HeaderVisible_TrueFirstRow()
    // CLAIM: 40 rows in the view: Visible() of the header control, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_ActionVisible_ThenNoRow_False()
    // CLAIM: 40 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Visible() of an action whose Visible is a page variable is true, then false.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'R1;V;v;W;W;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_40_ActionEnabled_ThenNoRow_False()
    // CLAIM: 40 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Enabled() of an action whose Enabled is a page variable is true, then false.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'R1;V;v;W;W;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_ActionVisible_TrueFirstRow()
    // CLAIM: 41 rows in the view: Visible() of an action whose Visible is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_ActionEnabled_TrueFirstRow()
    // CLAIM: 41 rows in the view: Enabled() of an action whose Enabled is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_OtherActionVisible_TrueFirstRow()
    // CLAIM: 41 rows in the view: Visible() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_OtherActionEnabled_TrueFirstRow()
    // CLAIM: 41 rows in the view: Enabled() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_RowFieldEditable_TrueFirstRow()
    // CLAIM: 41 rows in the view: Editable() of a repeater control that reads the page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_HeaderVisible_TrueFirstRow()
    // CLAIM: 41 rows in the view: Visible() of the header control, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_ActionVisible_ThenNoRow_False()
    // CLAIM: 41 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Visible() of an action whose Visible is a page variable is true, then false.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'R1;V;v;W;W;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_41_ActionEnabled_ThenNoRow_False()
    // CLAIM: 41 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Enabled() of an action whose Enabled is a page variable is true, then false.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'R1;V;v;W;W;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_ActionVisible_TrueFirstRow()
    // CLAIM: 55 rows in the view: Visible() of an action whose Visible is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_ActionEnabled_TrueFirstRow()
    // CLAIM: 55 rows in the view: Enabled() of an action whose Enabled is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_OtherActionVisible_TrueFirstRow()
    // CLAIM: 55 rows in the view: Visible() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_OtherActionEnabled_TrueFirstRow()
    // CLAIM: 55 rows in the view: Enabled() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_RowFieldEditable_TrueFirstRow()
    // CLAIM: 55 rows in the view: Editable() of a repeater control that reads the page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_HeaderVisible_TrueFirstRow()
    // CLAIM: 55 rows in the view: Visible() of the header control, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_ActionVisible_ThenNoRow_False()
    // CLAIM: 55 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Visible() of an action whose Visible is a page variable is true, then false.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'R1;V;v;W;W;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_55_ActionEnabled_ThenNoRow_False()
    // CLAIM: 55 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Enabled() of an action whose Enabled is a page variable is true, then false.
    var
        P: TestPage "HLV RecNew";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;W;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'R1;V;v;W;W;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_ActionVisible_TrueNewLine()
    // CLAIM: 39 rows in the view: Visible() of an action whose Visible is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_ActionEnabled_TrueNewLine()
    // CLAIM: 39 rows in the view: Enabled() of an action whose Enabled is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_OtherActionVisible_TrueNewLine()
    // CLAIM: 39 rows in the view: Visible() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_OtherActionEnabled_TrueNewLine()
    // CLAIM: 39 rows in the view: Enabled() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_RowFieldEditable_TrueNewLine()
    // CLAIM: 39 rows in the view: Editable() of a repeater control that reads the page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_HeaderVisible_TrueNewLine()
    // CLAIM: 39 rows in the view: Visible() of the header control, called directly after SetValue on the header control, is true and runs no trigger; the page shows the blank new line.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', '/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_ActionVisible_ThenNoRow_False()
    // CLAIM: 39 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Visible() of an action whose Visible is a page variable is true, then false.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;C_;W;C_;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_39_ActionEnabled_ThenNoRow_False()
    // CLAIM: 39 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Enabled() of an action whose Enabled is a page variable is true, then false.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;C_;W;C_;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_ActionVisible_TrueFirstRow()
    // CLAIM: 40 rows in the view: Visible() of an action whose Visible is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_ActionEnabled_TrueFirstRow()
    // CLAIM: 40 rows in the view: Enabled() of an action whose Enabled is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_OtherActionVisible_TrueFirstRow()
    // CLAIM: 40 rows in the view: Visible() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_OtherActionEnabled_TrueFirstRow()
    // CLAIM: 40 rows in the view: Enabled() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_RowFieldEditable_TrueFirstRow()
    // CLAIM: 40 rows in the view: Editable() of a repeater control that reads the page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_HeaderVisible_TrueFirstRow()
    // CLAIM: 40 rows in the view: Visible() of the header control, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_ActionVisible_ThenNoRow_False()
    // CLAIM: 40 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Visible() of an action whose Visible is a page variable is true, then false.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;C_;W;C_;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_40_ActionEnabled_ThenNoRow_False()
    // CLAIM: 40 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Enabled() of an action whose Enabled is a page variable is true, then false.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;C_;W;C_;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_ActionVisible_TrueFirstRow()
    // CLAIM: 41 rows in the view: Visible() of an action whose Visible is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_ActionEnabled_TrueFirstRow()
    // CLAIM: 41 rows in the view: Enabled() of an action whose Enabled is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_OtherActionVisible_TrueFirstRow()
    // CLAIM: 41 rows in the view: Visible() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_OtherActionEnabled_TrueFirstRow()
    // CLAIM: 41 rows in the view: Enabled() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_RowFieldEditable_TrueFirstRow()
    // CLAIM: 41 rows in the view: Editable() of a repeater control that reads the page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_HeaderVisible_TrueFirstRow()
    // CLAIM: 41 rows in the view: Visible() of the header control, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_ActionVisible_ThenNoRow_False()
    // CLAIM: 41 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Visible() of an action whose Visible is a page variable is true, then false.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;C_;W;C_;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_41_ActionEnabled_ThenNoRow_False()
    // CLAIM: 41 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Enabled() of an action whose Enabled is a page variable is true, then false.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;C_;W;C_;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_ActionVisible_TrueFirstRow()
    // CLAIM: 55 rows in the view: Visible() of an action whose Visible is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_ActionEnabled_TrueFirstRow()
    // CLAIM: 55 rows in the view: Enabled() of an action whose Enabled is a page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_OtherActionVisible_TrueFirstRow()
    // CLAIM: 55 rows in the view: Visible() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_OtherActionEnabled_TrueFirstRow()
    // CLAIM: 55 rows in the view: Enabled() of an action without the property, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.UpdateOnly.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_RowFieldEditable_TrueFirstRow()
    // CLAIM: 55 rows in the view: Editable() of a repeater control that reads the page variable, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.RowBatchCtl.Editable(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_HeaderVisible_TrueFirstRow()
    // CLAIM: 55 rows in the view: Visible() of the header control, called directly after SetValue on the header control, is true and runs no trigger; the page shows the first row.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.BatchCtl.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('shown', 'K001/1:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_ActionVisible_ThenNoRow_False()
    // CLAIM: 55 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Visible() of an action whose Visible is a page variable is true, then false.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Visible(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;C_;W;C_;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_55_ActionEnabled_ThenNoRow_False()
    // CLAIM: 55 rows in the view, then a second SetValue to a view without rows whose OnValidate clears the page variable: Enabled() of an action whose Enabled is a page variable is true, then false.
    var
        P: TestPage "HLV Both";
    begin
        Initialize(55);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('set', Log.Take());
        Observer.Observe('read', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('set 2', Log.Take());
        Observer.Observe('read 2', Format(P.ReadRec.Enabled(), 0, 9) + ':' + Log.Take());
        Observer.Observe('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W;C_;W;C_;');
        Observer.Expect('set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('read', 'true:');
        Observer.Expect('set 2', 'V;v;W;C_;W;C_;');
        Observer.Expect('read 2', 'false:');
        Observer.Expect('shown', '/2:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure Initialize(Rows: Integer)
    begin
        Clear(Observer);
        Log.Start(Rows);
    end;
}
