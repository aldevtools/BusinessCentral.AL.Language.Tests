// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterDelayedShapesObjects.al; table "HDF Row" of HeaderFilterDelayedViewsObjects.al
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   A SourceTableView where filter, a page extension action, extension action triggers, and action event subscribers.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".
// Observed: each value holds the log since the previous step; the number in front of its name is the step number.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order; RA40-21 = rows A040 down to A021),
//   C<n> = OnAfterGetCurrRecord, V / v = start / end of the header control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of an action
//   with the No. and Batch of Rec, B / F = extension OnBeforeAction / OnAfterAction, SB / SF = subscribers, X = extension action,
//   TO / TR = OnOpenPage / OnAfterGetRecord of a RunObject target, H = its page handler. _ = blank No.
// Results: measured on BC 28.5.
// Not measured: combinations of the shapes.

codeunit 90063 "HDF Shapes Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HDF Shapes Log";
        Observer: Codeunit "Probe Observer";
        Step: Integer;

    [Test]
    procedure SourceTableViewFilter_39Rows_ShowsNewLine()
    // CLAIM: 39 rows, a page with a SourceTableView where filter: a reading action after the header filter; the page shows the blank new line at the end, with the triggers observed.
    begin
        View(39);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2vis', 'truetruetrue:');
        Observer.Expect('3read', 'R_;A_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('4shown', ':');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableViewFilter_41Rows_ShowsK001()
    // CLAIM: 41 rows, a page with a SourceTableView where filter: a reading action after the header filter; the page shows K001 at the end, with the triggers observed.
    begin
        View(41);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2vis', 'truetruetrue:');
        Observer.Expect('3read', 'R1;R1;A1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('4shown', 'K001:');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionAction_39Rows_ShowsNewLine()
    // CLAIM: 39 rows: the action ExtRead of the page (with extension or subscribers) after the header filter; the page shows the blank new line at the end, with the triggers observed.
    begin
        Ext(39, 'ExtRead');
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2vis', 'truetrue:');
        Observer.Expect('3ExtRead', 'R_;X_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('4shown', ':');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionAction_41Rows_ShowsK001()
    // CLAIM: 41 rows: the action ExtRead of the page (with extension or subscribers) after the header filter; the page shows K001 at the end, with the triggers observed.
    begin
        Ext(41, 'ExtRead');
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2vis', 'truetrue:');
        Observer.Expect('3ExtRead', 'R1;R1;X1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('4shown', 'K001:');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionActionTriggers_39Rows_ShowsNewLine()
    // CLAIM: 39 rows: the action Wrapped of the page (with extension or subscribers) after the header filter; the page shows the blank new line at the end, with the triggers observed.
    begin
        Ext(39, 'Wrapped');
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2Wrapped', 'R_;B_/1;A_/1;F_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('3shown', ':');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionActionTriggers_41Rows_ShowsK001()
    // CLAIM: 41 rows: the action Wrapped of the page (with extension or subscribers) after the header filter; the page shows K001 at the end, with the triggers observed.
    begin
        Ext(41, 'Wrapped');
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Wrapped', 'R1;R1;B1/1;A1/1;F1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('3shown', 'K001:');
        Observer.Verify();
    end;

    [Test]
    procedure ActionSubscribers_39Rows_ShowsNewLine()
    // CLAIM: 39 rows: the action Subscribed of the page (with extension or subscribers) after the header filter; the page shows the blank new line at the end, with the triggers observed.
    begin
        Ext(39, 'Subscribed');
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2Subscribed', 'R_;SB_/1;A_/1;SF_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('3shown', ':');
        Observer.Verify();
    end;

    [Test]
    procedure ActionSubscribers_41Rows_ShowsK001()
    // CLAIM: 41 rows: the action Subscribed of the page (with extension or subscribers) after the header filter; the page shows K001 at the end, with the triggers observed.
    begin
        Ext(41, 'Subscribed');
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Subscribed', 'R1;R1;SB1/1;A1/1;SF1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('3shown', 'K001:');
        Observer.Verify();
    end;

    local procedure Init(Rows: Integer)
    var
    begin
        Clear(Observer);
        Log.Start(Rows);
        Step := 0;
    end;

    local procedure Note(Name: Text; Value: Text)
    begin
        Step += 1;
        Observer.Observe(Format(Step) + Name, Value + Log.Take());
    end;

    local procedure View(Rows: Integer)
    var
        P: TestPage "HDF Shapes View";
        R: Record "HDF Row";
        I: Integer;
    begin
        Init(Rows);
        // five rows that the SourceTableView hides, the first sorts before all others.
        for I := 0 to 4 do begin
            Log.AddCode(CopyStr(Log.Code3(I * 8) + 'S', 1, 20), 1, 300 + I);
            R.Get(CopyStr(Log.Code3(I * 8) + 'S', 1, 20));
            R.Skip := true;
            R.Modify();
        end;
        P.OpenEdit();
        Log.Take();
        P.BatchCtl.SetValue(1);
        Note('set', '');
        Note('vis', Format(P.ReadRec.Visible(), 0, 9) + Format(P.ReadRec.Enabled(), 0, 9) + Format(P.RowBatchCtl.Editable(), 0, 9) + ':');
        P.ReadRec.Invoke();
        Note('read', '');
        Note('shown', P.NoCtl.Value() + ':');
        P.Close();
    end;

    local procedure Ext(Rows: Integer; Call: Text)
    var
        P: TestPage "HDF Shapes Ext";
    begin
        Init(Rows);
        P.OpenEdit();
        Log.Take();
        P.BatchCtl.SetValue(1);
        Note('set', '');
        case Call of
            'ExtRead':
                begin
                    Note('vis', Format(P.ExtRead.Visible(), 0, 9) + Format(P.ExtRead.Enabled(), 0, 9) + ':');
                    P.ExtRead.Invoke();
                end;
            'Wrapped':
                P.Wrapped.Invoke();
            'Subscribed':
                P.Subscribed.Invoke();
        end;
        Note(Call, '');
        Note('shown', P.NoCtl.Value() + ':');
        P.Close();
    end;
}
