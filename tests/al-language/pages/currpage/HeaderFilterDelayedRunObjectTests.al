// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterDelayedRunObjectObjects.al; table "HDF Row" of HeaderFilterDelayedViewsObjects.al
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   A RunObject action on the page, with and without RunPageOnRec; the next calls follow.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".
// Observed: each value holds the log since the previous step; the number in front of its name is the step number.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order; RA40-21 = rows A040 down to A021),
//   C<n> = OnAfterGetCurrRecord, V / v = start / end of the header control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of an action
//   with the No. and Batch of Rec, B / F = extension OnBeforeAction / OnAfterAction, SB / SF = subscribers, X = extension action,
//   TO / TR = OnOpenPage / OnAfterGetRecord of a RunObject target, H = its page handler. _ = blank No.
// Results: measured on BC 28.5.
// Not measured: RunObject after Next; RunPageLink; Report and Codeunit targets; a target that writes.

codeunit 90055 "HDF RunObject Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HDF RunObject Log";
        Observer: Codeunit "Probe Observer";
        Step: Integer;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCard_39Rows_TargetShowsFirstRow_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then a RunObject action, then a read of the row shown, then a read of Visible, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,RunC,Shown,Vis');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2RunC', 'TO;TR1;HK001;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Vis', 'true:');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCard_41Rows_TargetShowsFirstRow_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then a RunObject action, then a read of the row shown, then a read of Visible, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,RunC,Shown,Vis');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2RunC', 'TO;TR1;HK001;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Vis', 'true:');
        Observer.Expect('5close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListH')]
    procedure RunListOnRec_39Rows_TargetShowsFirstRow_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then a RunObject action on a list with RunPageOnRec, then a read of the row shown, then a read of Visible, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,RunLR,Shown,Vis');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2RunLR', 'TO;HK001;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Vis', 'true:');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCard_3Rows_ValueThenAction_ShowsNewLine()
    // CLAIM: 3 rows: after the header filter, then a RunObject action, then a read of the row shown, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(3, 'RunC,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-3;R1;W;');
        Observer.Expect('2RunC', 'TO;TR1;HK001;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Read', 'R_;A_/1;a_/1;R1;R1-3;R1;W;');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCard_39Rows_ValueThenAction_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then a RunObject action, then a read of the row shown, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(39, 'RunC,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2RunC', 'TO;TR1;HK001;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Read', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCard_41Rows_ValueThenAction_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then a RunObject action, then a read of the row shown, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Nx(41, 'RunC,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2RunC', 'TO;TR1;HK001;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCard_3Rows_ThenAction_ShowsNewLine()
    // CLAIM: 3 rows: after the header filter, then a RunObject action, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(3, 'RunC,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-3;R1;W;');
        Observer.Expect('2RunC', 'TO;TR1;HK001;');
        Observer.Expect('3Read', 'R_;A_/1;a_/1;R1;R1-3;R1;W;');
        Observer.Expect('4Shown', '/1:');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCard_39Rows_ThenAction_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then a RunObject action, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(39, 'RunC,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2RunC', 'TO;TR1;HK001;');
        Observer.Expect('3Read', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('4Shown', '/1:');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCardOnRec_3Rows_ValueThenAction_ShowsNewLine()
    // CLAIM: 3 rows: after the header filter, then a RunObject action with RunPageOnRec, then a read of the row shown, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(3, 'RunCR,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-3;R1;W;');
        Observer.Expect('2RunCR', 'TO;TR1;HK001;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Read', 'R_;A_/1;a_/1;R1;R1-3;R1;W;');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCardOnRec_39Rows_ValueThenAction_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then a RunObject action with RunPageOnRec, then a read of the row shown, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(39, 'RunCR,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2RunCR', 'TO;TR1;HK001;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Read', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunCardOnRec_41Rows_ValueThenAction_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then a RunObject action with RunPageOnRec, then a read of the row shown, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Nx(41, 'RunCR,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2RunCR', 'TO;TR1;HK001;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [PageHandler]
    procedure CardH(var C: TestPage "HDF Run Card")
    begin
        Log.Add('H' + C.NoCtl.Value());
        C.Close();
    end;

    [PageHandler]
    procedure ListH(var C: TestPage "HDF Run Target")
    begin
        Log.Add('H' + C.NoCtl.Value());
        C.Close();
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
        P: TestPage "HDF RunObject List";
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
                'RunC':
                    P.RunCard.Invoke();
                'RunCR':
                    P.RunCardOnRec.Invoke();
                'RunLR':
                    P.RunListOnRec.Invoke();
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

    local procedure Nx(Rows: Integer; Calls: Text)
    begin
        Run(Rows, 'S1,' + Calls);
    end;
}
