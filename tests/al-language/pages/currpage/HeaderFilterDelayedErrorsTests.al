// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterDelayedErrorsObjects.al; table "HDF Row" of HeaderFilterDelayedViewsObjects.al
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   An action fails on the page, with or without an Insert and a Commit before the error; the next call follows.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".
// Observed: each value holds the log since the previous step; the number in front of its name is the step number.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order; RA40-21 = rows A040 down to A021),
//   C<n> = OnAfterGetCurrRecord, V / v = start / end of the header control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of an action
//   with the No. and Batch of Rec, B / F = extension OnBeforeAction / OnAfterAction, SB / SF = subscribers, X = extension action,
//   TO / TR = OnOpenPage / OnAfterGetRecord of a RunObject target, H = its page handler. _ = blank No.
// Results: measured on BC 28.5.
// Not measured: an error after Next; an error on 1 row; an error after a Modify or Delete.

codeunit 90053 "HDF Errors Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HDF Errors Log";
        Observer: Codeunit "Probe Observer";
        Step: Integer;

    [Test]
    procedure ErrorPlain_39Rows_NextActionAfterIt_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then an action that fails, then a count of the table, then a read of the row shown, then a read of Visible, then a reading action, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,AErr,Total,Shown,Vis,Read');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2AErr', 'BOOM:R_;A_/1;');
        Observer.Expect('3Total', 'n=39,K001;');
        Observer.Expect('4Shown', '/1:');
        Observer.Expect('5Vis', 'true:');
        Observer.Expect('6Read', 'R1;R1-20;R1;R20-39;W;R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorPlain_41Rows_NextActionAfterIt_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then an action that fails, then a count of the table, then a read of the row shown, then a read of Visible, then a reading action, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,AErr,Total,Shown,Vis,Read');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2AErr', 'BOOM:R1;R1;A1/1;');
        Observer.Expect('3Total', 'n=41,K001;');
        Observer.Expect('4Shown', 'K001/1:');
        Observer.Expect('5Vis', 'true:');
        Observer.Expect('6Read', 'R1-20;R1;R20-40;R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorAfterInsert_39Rows_NextActionAfterIt_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then an action that inserts and fails, then a count of the table, then a read of the row shown, then a read of Visible, then a reading action, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,AErrI,Total,Shown,Vis,Read');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2AErrI', 'BOOM:R_;A_/1;');
        Observer.Expect('3Total', 'n=39,K001;');
        Observer.Expect('4Shown', '/1:');
        Observer.Expect('5Vis', 'true:');
        Observer.Expect('6Read', 'R1;R1-20;R1;R20-39;W;R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorAfterCommit_39Rows_NextActionAfterIt_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then an action that commits and fails, then a count of the table, then a read of the row shown, then a read of Visible, then a reading action, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,AErrC,Total,Shown,Vis,Read');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2AErrC', 'BOOM:R_;A_/1;');
        Observer.Expect('3Total', 'n=39,K001;');
        Observer.Expect('4Shown', '/1:');
        Observer.Expect('5Vis', 'true:');
        Observer.Expect('6Read', 'R1;R1-20;R1;R20-39;W;R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorAfterInsertCommit_39Rows_NextActionAfterIt_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then an action that inserts, commits and fails, then a count of the table, then a read of the row shown, then a read of Visible, then a reading action, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,AErrIC,Total,Shown,Vis,Read');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2AErrIC', 'BOOM:R_;A_/1;');
        Observer.Expect('3Total', 'n=40,K000;');
        Observer.Expect('4Shown', '/1:');
        Observer.Expect('5Vis', 'true:');
        Observer.Expect('6Read', 'R1;R1-20;R1;R0-1;R20-39;W;R_;A_/1;a_/1;R1;R1-20;R1;R0-1;R20-39;W;');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorAfterInsertCommit_41Rows_NextActionAfterIt_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then an action that inserts, commits and fails, then a count of the table, then a read of the row shown, then a read of Visible, then a reading action, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,AErrIC,Total,Shown,Vis,Read');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2AErrIC', 'BOOM:R1;R1;A1/1;');
        Observer.Expect('3Total', 'n=42,K000;');
        Observer.Expect('4Shown', 'K001/1:');
        Observer.Expect('5Vis', 'true:');
        Observer.Expect('6Read', 'R1-20;R1;R0-1;R20-40;R1;R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Error_3Rows_ValueThenAction_ShowsNewLine()
    // CLAIM: 3 rows: after the header filter, then an action that fails, then a read of the row shown, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(3, 'AErr,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-3;R1;W;');
        Observer.Expect('2AErr', 'BOOM:R_;A_/1;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Read', 'R1;R1-3;R1;W;R_;A_/1;a_/1;R1;R1-3;R1;W;');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Error_21Rows_ValueThenAction_ShowsNewLine()
    // CLAIM: 21 rows: after the header filter, then an action that fails, then a read of the row shown, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(21, 'AErr,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-21;W;');
        Observer.Expect('2AErr', 'BOOM:R_;A_/1;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Read', 'R1;R1-20;R1;R20-21;W;R_;A_/1;a_/1;R1;R1-20;R1;R20-21;W;');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Error_39Rows_ValueThenAction_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then an action that fails, then a read of the row shown, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(39, 'AErr,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2AErr', 'BOOM:R_;A_/1;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Read', 'R1;R1-20;R1;R20-39;W;R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Error_41Rows_ValueThenAction_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then an action that fails, then a read of the row shown, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Nx(41, 'AErr,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2AErr', 'BOOM:R1;R1;A1/1;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Read', 'R1-20;R1;R20-40;R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Error_3Rows_ThenAction_ShowsNewLine()
    // CLAIM: 3 rows: after the header filter, then an action that fails, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(3, 'AErr,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-3;R1;W;');
        Observer.Expect('2AErr', 'BOOM:R_;A_/1;');
        Observer.Expect('3Read', 'R1;R1-3;R1;W;R_;A_/1;a_/1;R1;R1-3;R1;W;');
        Observer.Expect('4Shown', '/1:');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Error_39Rows_ThenAction_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then an action that fails, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(39, 'AErr,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2AErr', 'BOOM:R_;A_/1;');
        Observer.Expect('3Read', 'R1;R1-20;R1;R20-39;W;R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('4Shown', '/1:');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorPlain_3Rows_ReadRowShown_ThenClose()
    // CLAIM: 3 rows: after an action that fails, the page shows the blank new line and Close() runs no trigger.
    begin
        Run(3, 'S1,AErr,Shown');
        Observer.Expect('1S1', 'V;v;R1-3;R1;W;');
        Observer.Expect('2AErr', 'BOOM:R_;A_/1;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4close', '');
        Observer.Verify();
    end;

    local procedure Init(Rows: Integer)
    begin
        Clear(Observer);
        Log.Start(Rows);
        Step := 0;
        Commit();
    end;

    local procedure Note(Name: Text; Value: Text)
    begin
        Step += 1;
        Observer.Observe(Format(Step) + Name, Value + Log.Take());
    end;

    local procedure Total(): Text
    var
        R: Record "HDF Row";
        F: Text;
    begin
        if R.FindFirst() then
            F := R."No.";
        exit('n=' + Format(R.Count()) + ',' + F + ';');
    end;

    local procedure Run(Rows: Integer; Calls: Text)
    var
        P: TestPage "HDF Errors List";
        C: Text;
    begin
        Init(Rows);
        P.OpenEdit();
        Log.Take();
        foreach C in Calls.Split(',') do begin
            case C of
                'S1':
                    P.BatchCtl.SetValue(1);
                'Vis':
                    Note(C, Format(P.ReadRec.Visible(), 0, 9) + ':');
                'Read':
                    P.ReadRec.Invoke();
                'AErr':
                    asserterror P.ErrPlain.Invoke();
                'AErrI':
                    asserterror P.ErrIns.Invoke();
                'AErrC':
                    asserterror P.ErrCommit.Invoke();
                'AErrIC':
                    asserterror P.ErrInsCommit.Invoke();
                'Shown':
                    Note(C, P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':');
                'Total':
                    Note(C, Total());
            end;
            if not (C in ['Vis', 'Ena', 'Edi', 'Shown', 'Total']) then
                if CopyStr(C, 1, 2) = 'AE' then
                    Note(C, GetLastErrorText() + ':')
                else
                    Note(C, '');
        end;
        P.Close();
        Note('close', '');
    end;

    local procedure Nx(Rows: Integer; Calls: Text)
    begin
        Run(Rows, 'S1,' + Calls);
    end;
}
