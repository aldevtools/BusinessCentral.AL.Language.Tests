// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterDelayedAgainObjects.al; table "HDF Row" of HeaderFilterDelayedViewsObjects.al
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   New() before an action, an action that updates after an insert, and a second action after a first.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".
// Observed: each value holds the log since the previous step; the number in front of its name is the step number.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order; RA40-21 = rows A040 down to A021),
//   C<n> = OnAfterGetCurrRecord, V / v = start / end of the header control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of an action
//   with the No. and Batch of Rec, B / F = extension OnBeforeAction / OnAfterAction, SB / SF = subscribers, X = extension action,
//   TO / TR = OnOpenPage / OnAfterGetRecord of a RunObject target, H = its page handler. _ = blank No.
// Results: measured on BC 28.5.
// Not measured: other sizes than 38, 39 and 41.

codeunit 90061 "HDF Again Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HDF Again Log";
        Observer: Codeunit "Probe Observer";
        Step: Integer;

    [Test]
    procedure NewThenUpdate_41Rows_ThenRead_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then New(), then an action with CurrPage.Update(false), then a read of Visible, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,New,Upd,Vis,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2New', 'W;');
        Observer.Expect('3Upd', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('4Vis', 'true:');
        Observer.Expect('5Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('6Shown', 'K001/1:');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure AddLastUpdate_38Rows_Reads_ShowsNewLine()
    // CLAIM: 38 rows: after the header filter, then an action that inserts a row that sorts last and updates the page, then a read of Visible, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(38, 'S1,AddLU,Vis,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-38;W;');
        Observer.Expect('2AddLU', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-38;R999;W;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-38;R999;W;');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    procedure AddLastUpdate_39Rows_Reads_ShowsK001()
    // CLAIM: 39 rows: after the header filter, then an action that inserts a row that sorts last and updates the page, then a read of Visible, then a read of Enabled, then a read of Editable, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Run(39, 'S1,AddLU,Vis,Ena,Edi,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2AddLU', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;R999;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Ena', 'true:');
        Observer.Expect('5Edi', 'true:');
        Observer.Expect('6Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-39;R999;');
        Observer.Expect('7Shown', 'K001/1:');
        Observer.Expect('8close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondAction_41Rows_AfterUpdate_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then an action with CurrPage.Update(false), then a reading action, then a read of Visible, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,Upd,Read,Vis,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Upd', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('3Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('4Vis', 'true:');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondAction_41Rows_AfterRead_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then a reading action, then an action with CurrPage.Update(false), then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,Read,Upd,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('3Upd', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('4Shown', 'K001/1:');
        Observer.Expect('5close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondAction_41Rows_AfterAddFirst_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then an action that inserts a row that sorts first, then a reading action, then a read of Visible, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,AddF,Read,Vis,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2AddF', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;');
        Observer.Expect('3Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R0-1;R20-40;');
        Observer.Expect('4Vis', 'true:');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondAction_39Rows_AfterAddFirst_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then an action that inserts a row that sorts first, then a reading action, then a read of Visible, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,AddF,Read,Vis,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2AddF', 'R_;A_/1;a_/1;R1;R1-20;R1;R0-1;R20-39;W;');
        Observer.Expect('3Read', 'R_;A_/1;a_/1;R1;R1-20;R1;R0-1;R20-39;W;');
        Observer.Expect('4Vis', 'true:');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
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

    local procedure Run(Rows: Integer; Calls: Text)
    var
        P: TestPage "HDF Again List";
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
                'Ena':
                    Note(C, Format(P.ReadRec.Enabled(), 0, 9) + ':');
                'Edi':
                    Note(C, Format(P.RowBatchCtl.Editable(), 0, 9) + ':');
                'New':
                    P.New();
                'Read':
                    P.ReadRec.Invoke();
                'Upd':
                    P.UpdateOnly.Invoke();
                'AddF':
                    P.AddFirst.Invoke();
                'AddLU':
                    P.AddLastUpd.Invoke();
                'Shown':
                    Note(C, P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':');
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
}
