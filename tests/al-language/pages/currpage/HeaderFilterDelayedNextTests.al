// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterDelayedNextObjects.al; table "HDF Row" of HeaderFilterDelayedViewsObjects.al
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   Next() or Previous() of the TestPage after the filter, then an action.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".
// Observed: each value holds the log since the previous step; the number in front of its name is the step number.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order; RA40-21 = rows A040 down to A021),
//   C<n> = OnAfterGetCurrRecord, V / v = start / end of the header control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of an action
//   with the No. and Batch of Rec, B / F = extension OnBeforeAction / OnAfterAction, SB / SF = subscribers, X = extension action,
//   TO / TR = OnOpenPage / OnAfterGetRecord of a RunObject target, H = its page handler. _ = blank No.
// Results: measured on BC 28.5.
// Not measured: Next on views of other sizes than 39 and 41.

codeunit 90057 "HDF Next Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HDF Next Log";
        Observer: Codeunit "Probe Observer";
        Step: Integer;

    [Test]
    procedure Next_41Rows_Read_ShowsK002()
    // CLAIM: 41 rows: after the header filter, then Next(), then a reading action, then a read of the row shown, the page shows K002 at the end, with the triggers observed.
    begin
        Nx(41, 'Next,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Read', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1-2;R21-41;');
        Observer.Expect('4Shown', 'K002/1:');
        Observer.Expect('5close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Next_41Rows_ValueRead_ShowsK002()
    // CLAIM: 41 rows: after the header filter, then Next(), then a read of the row shown, then a reading action, then a read of the row shown, the page shows K002 at the end, with the triggers observed.
    begin
        Nx(41, 'Next,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Shown', 'K002/1:');
        Observer.Expect('4Read', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1-2;R21-41;');
        Observer.Expect('5Shown', 'K002/1:');
        Observer.Expect('6close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Next_41Rows_PropertyRead_ShowsK002()
    // CLAIM: 41 rows: after the header filter, then Next(), then a read of Visible, then a reading action, then a read of the row shown, the page shows K002 at the end, with the triggers observed.
    begin
        Nx(41, 'Next,Vis,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1-2;R21-41;');
        Observer.Expect('5Shown', 'K002/1:');
        Observer.Expect('6close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Next_41Rows_ThreeNextValueRead_ShowsK004()
    // CLAIM: 41 rows: after the header filter, then Next(), then Next(), then Next(), then a read of the row shown, then a reading action, then a read of the row shown, the page shows K004 at the end, with the triggers observed.
    begin
        Nx(41, 'Next,Next,Next,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Next', 'true:');
        Observer.Expect('4Next', 'true:');
        Observer.Expect('5Shown', 'K004/1:');
        Observer.Expect('6Read', 'R4;R4;A4/1;a4/1;R4;R4-23;R4;R3;R2;R1;R4;R23-41;');
        Observer.Expect('7Shown', 'K004/1:');
        Observer.Expect('8close', 'R4;');
        Observer.Verify();
    end;

    [Test]
    procedure Next_41Rows_PreviousValueRead_ShowsK002()
    // CLAIM: 41 rows: after the header filter, then Next(), then Next(), then Previous(), then a read of the row shown, then a reading action, then a read of the row shown, the page shows K002 at the end, with the triggers observed.
    begin
        Nx(41, 'Next,Next,Prev,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Next', 'true:');
        Observer.Expect('4Prev', 'true:');
        Observer.Expect('5Shown', 'K002/1:');
        Observer.Expect('6Read', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1-2;R21-41;');
        Observer.Expect('7Shown', 'K002/1:');
        Observer.Expect('8close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Next_41Rows_UpdateThenRead_ShowsK002()
    // CLAIM: 41 rows: after the header filter, then Next(), then a read of the row shown, then an action with CurrPage.Update(false), then a read of the row shown, then a reading action, then a read of the row shown, the page shows K002 at the end, with the triggers observed.
    begin
        Nx(41, 'Next,Shown,Upd,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Shown', 'K002/1:');
        Observer.Expect('4Upd', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1-2;R21-41;');
        Observer.Expect('5Shown', 'K002/1:');
        Observer.Expect('6Read', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1-2;R21-41;');
        Observer.Expect('7Shown', 'K002/1:');
        Observer.Expect('8close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Next_41Rows_ReadNextRead_ShowsK002()
    // CLAIM: 41 rows: after the header filter, then a reading action, then Next(), then a read of the row shown, then a reading action, then a read of the row shown, the page shows K002 at the end, with the triggers observed.
    begin
        Nx(41, 'Read,Next,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('3Next', 'true:');
        Observer.Expect('4Shown', 'K002/1:');
        Observer.Expect('5Read', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1-2;R21-41;');
        Observer.Expect('6Shown', 'K002/1:');
        Observer.Expect('7close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Next_39Rows_Read_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then Next(), then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(39, 'Next,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2Next', 'false:');
        Observer.Expect('3Read', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('4Shown', '/1:');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Next_39Rows_ValueRead_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then Next(), then a read of the row shown, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Nx(39, 'Next,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2Next', 'false:');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Read', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('5Shown', '/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyViewFilter_41Rows_ActionOnTheLine()
    // CLAIM: 41 rows: a second header filter leaves no row; the page stands on the blank new line and the action runs there.
    begin
        Nx(41, 'S3,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S3', 'R1;V;v;W;W;');
        Observer.Expect('3Shown', '/3:');
        Observer.Expect('4Read', 'A_/3;a_/3;W;W;');
        Observer.Expect('5Shown', '/3:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Next_EmptyViewFilter_41Rows_ActionOnTheLine()
    // CLAIM: 41 rows, Next() first: a second header filter leaves no row; the page stands on the blank new line and the action runs there.
    begin
        Nx(41, 'Next,Shown,S3,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Shown', 'K002/1:');
        Observer.Expect('4S3', 'R2;V;v;W;W;');
        Observer.Expect('5Shown', '/3:');
        Observer.Expect('6Read', 'A_/3;a_/3;W;W;');
        Observer.Expect('7Shown', '/3:');
        Observer.Expect('8close', '');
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

    local procedure Run(Calls: Text)
    var
        P: TestPage "HDF Next List";
        C: Text;
    begin
        P.OpenEdit();
        Log.Take();
        foreach C in Calls.Split(',') do begin
            case C of
                'S1':
                    P.BatchCtl.SetValue(1);
                'S3':
                    P.BatchCtl.SetValue(3);
                'Vis':
                    Note(C, Format(P.ReadRec.Visible(), 0, 9) + ':');
                'Next':
                    Note(C, Format(P.Next(), 0, 9) + ':');
                'Prev':
                    Note(C, Format(P.Previous(), 0, 9) + ':');
                'Read':
                    P.ReadRec.Invoke();
                'Upd':
                    P.UpdateOnly.Invoke();
                'Shown':
                    Note(C, P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':');
            end;
            if not (C in ['Vis', 'Next', 'Prev', 'Shown', 'Total']) then
                if C = 'AErr' then
                    Note(C, GetLastErrorText() + ':')
                else
                    Note(C, '');
        end;
        P.Close();
        Note('close', '');
    end;

    local procedure Nx(Rows: Integer; Calls: Text)
    begin
        Init(Rows);
        Run('S1,' + Calls);
    end;
}
