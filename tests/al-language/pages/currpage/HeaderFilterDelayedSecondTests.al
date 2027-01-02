// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterDelayedSecondObjects.al; table "HDF Row" of HeaderFilterDelayedViewsObjects.al
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   A second header filter: from the blank new line, from a row that the new view keeps, or from one it drops.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".
// Observed: each value holds the log since the previous step; the number in front of its name is the step number.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order; RA40-21 = rows A040 down to A021),
//   C<n> = OnAfterGetCurrRecord, V / v = start / end of the header control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of an action
//   with the No. and Batch of Rec, B / F = extension OnBeforeAction / OnAfterAction, SB / SF = subscribers, X = extension action,
//   TO / TR = OnOpenPage / OnAfterGetRecord of a RunObject target, H = its page handler. _ = blank No.
// Results: measured on BC 28.5.
// Not measured: a second filter from the blank new line with a kept or gone view; descending or key views.

codeunit 90059 "HDF Second Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HDF Second Log";
        Observer: Codeunit "Probe Observer";
        Step: Integer;
        LogNext: Boolean;

    [Test]
    procedure FirstFilter0Rows_Then41Rows_Read_ShowsK001()
    // CLAIM: 41 rows after a first filter without rows: after a first filter on batch 3, then the header filter, then a read of Visible, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'first0', 'S3,S1,Vis,Read,Shown');
        Observer.Expect('1S3', 'V;v;W;W;');
        Observer.Expect('2S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstFilter1Rows_Then41Rows_Read_ShowsK001()
    // CLAIM: 41 rows after a first filter with 1 row: after a first filter on batch 3, then the header filter, then a read of Visible, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'first1', 'S3,S1,Vis,Read,Shown');
        Observer.Expect('1S3', 'V;v;R301;W;');
        Observer.Expect('2S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstFilter4Rows_Then41Rows_Read_ShowsK001()
    // CLAIM: 41 rows after a first filter with 4 rows: after a first filter on batch 3, then the header filter, then a read of Visible, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'first4', 'S3,S1,Vis,Read,Shown');
        Observer.Expect('1S3', 'V;v;R301-304;R301;W;');
        Observer.Expect('2S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstFilter41Rows_Then41Rows_Read_ShowsK041()
    // CLAIM: 41 rows after a first filter with 41 rows: after a first filter on batch 3, then the header filter, then a read of Visible, then a reading action, then a read of the row shown, the page shows K041 at the end, with the triggers observed.
    begin
        Run(41, 'first41', 'S3,S1,Vis,Read,Shown');
        Observer.Expect('1S3', 'V;v;R301-320;R301;R320-340;');
        Observer.Expect('2S1', 'R301;V;v;R41;R40;R39;R38;R37;R36;R35;R34;R33;R32;R31;R30;R29;R28;R27;R26;R25;R24;R23;R22;R21;R41;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R41;R41;A41/1;a41/1;R41;R41;R40;R39;R38;R37;R36;R35;R34;R33;R32;R31;R30;R29;R28;R27;R26;R25;R24;R23;R22;R21;R41;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R41;R1;');
        Observer.Expect('5Shown', 'K041/1:');
        Observer.Expect('6close', '');
        Observer.Verify();
    end;

    [Test]
    procedure SupersetFilterFromRow6_Read_ShowsK006()
    // CLAIM: 41 rows and 3 rows of batch 2: after the header filter, then Next(), then Next(), then Next(), then Next(), then Next(), then a second filter on batches 1 and 2, then a read of Visible, then a reading action, then a read of the row shown, the page shows K006 at the end, with the triggers observed.
    begin
        Run(41, 'super', 'S1,Next,Next,Next,Next,Next,S4,Vis,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', '');
        Observer.Expect('3Next', '');
        Observer.Expect('4Next', '');
        Observer.Expect('5Next', '');
        Observer.Expect('6Next', '');
        Observer.Expect('7S4', 'R6;V;v;R6-25;R6;R5;R4;R3;R2;R1;R000B3;R000B2;R000B1;R6;R25-41;');
        Observer.Expect('8Vis', 'true:');
        Observer.Expect('9Read', 'R6;R6;A6/1;a6/1;R6;R6-25;R6;R5;R4;R3;R2;R1;R000B3;R000B2;R000B1;R6;R25-41;');
        Observer.Expect('10Shown', 'K006/1:');
        Observer.Expect('11close', 'R6;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterAfterNext_KeptMidValueRead_ShowsK002()
    // CLAIM: 41 rows; the second view holds K002, 42 rows that sort before and 41 that sort after: after the header filter, then Next(), then a read of the row shown, then a second filter on another field (Skip), then a read of the row shown, then a reading action, then a read of the row shown, the page shows K002 at the end, with the triggers observed.
    begin
        Nf('K002', 42, 41, 'Shown,S7,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Shown', 'K002/1:');
        Observer.Expect('4S7', 'R2;V;v;R2;RP1-19;R2;RA42-23;R2;RA23-3;R2;RP19-39;');
        Observer.Expect('5Shown', 'K002/1:');
        Observer.Expect('6Read', 'R2;R2;A2/1;a2/1;R2;R2;RP1-19;R2;RA42-23;R2;RA23-3;R2;RP19-39;');
        Observer.Expect('7Shown', 'K002/1:');
        Observer.Expect('8close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterAfterNext_GoneBefore_ShowsA042()
    // CLAIM: 41 rows; the second view holds no K row, 42 rows that sort before and 0 that sort after: after the header filter, then Next(), then a second filter on another field (Skip), then a reading action, then a read of the row shown, the page shows A042 at the end, with the triggers observed.
    begin
        Nf('', 42, 0, 'S7,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3S7', 'R2;V;v;RA42-22;RA42;RA22-2;');
        Observer.Expect('4Read', 'RA42;RA42;AA042/5;aA042/5;RA42;RA42-22;RA42;RA22-2;');
        Observer.Expect('5Shown', 'A042/5:');
        Observer.Expect('6close', 'RA42;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterAfterNext_GoneAfter_ShowsP001()
    // CLAIM: 41 rows; the second view holds no K row, 0 rows that sort before and 42 that sort after: after the header filter, then Next(), then a second filter on another field (Skip), then a reading action, then a read of the row shown, the page shows P001 at the end, with the triggers observed.
    begin
        Nf('', 0, 42, 'S7,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3S7', 'R2;V;v;RP1-20;RP1;RP20-40;');
        Observer.Expect('4Read', 'RP1;RP1;AP001/5;aP001/5;RP1;RP1-20;RP1;RP20-40;');
        Observer.Expect('5Shown', 'P001/5:');
        Observer.Expect('6close', 'RP1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterRowGone_3RowsBefore_0RowsAfter_ShowsA003()
    // CLAIM: 41 rows; the second view drops the current row K001 and holds 3 rows before and 0 after it: after the second filter, the page shows A003 at the end, with the triggers observed.
    begin
        Gone(3, 0);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S7', 'R1;V;v;RA3-1;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'RA3;RA3;AA003/5;aA003/5;RA3;RA3-1;');
        Observer.Expect('5Shown', 'A003/5:');
        Observer.Expect('6close', 'RA3;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterRowGone_42RowsBefore_0RowsAfter_ShowsA042()
    // CLAIM: 41 rows; the second view drops the current row K001 and holds 42 rows before and 0 after it: after the second filter, the page shows A042 at the end, with the triggers observed.
    begin
        Gone(42, 0);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S7', 'R1;V;v;RA42-22;RA42;RA22-2;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'RA42;RA42;AA042/5;aA042/5;RA42;RA42-22;RA42;RA22-2;RA42;RA2-1;');
        Observer.Expect('5Shown', 'A042/5:');
        Observer.Expect('6close', 'RA42;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterRowGone_0RowsBefore_42RowsAfter_ShowsP001()
    // CLAIM: 41 rows; the second view drops the current row K001 and holds 0 rows before and 42 after it: after the second filter, the page shows P001 at the end, with the triggers observed.
    begin
        Gone(0, 42);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S7', 'R1;V;v;RP1-20;RP1;RP20-40;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'RP1;RP1;AP001/5;aP001/5;RP1;RP1-20;RP1;RP20-40;');
        Observer.Expect('5Shown', 'P001/5:');
        Observer.Expect('6close', 'RP1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterRowKept_0RowsBefore_42RowsAfter_ShowsK001()
    // CLAIM: 41 rows; the second view keeps the current row K001 and holds 0 rows before and 42 after it: after the second filter, the page shows K001 at the end, with the triggers observed.
    begin
        Keep(0, 42);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S7', 'R1;V;v;R1;RP1-19;R1;RP19-39;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1;RP1-19;R1;RP19-39;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterRowKept_42RowsBefore_0RowsAfter_ShowsK001()
    // CLAIM: 41 rows; the second view keeps the current row K001 and holds 42 rows before and 0 after it: after the second filter, the page shows K001 at the end, with the triggers observed.
    begin
        Keep(42, 0);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S7', 'R1;V;v;R1;RA42-23;R1;RA23-3;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1;RA42-23;R1;RA23-3;R1;RA3-1;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterRowKept_1RowsBefore_41RowsAfter_ShowsK001()
    // CLAIM: 41 rows; the second view keeps the current row K001 and holds 1 rows before and 41 after it: after the second filter, the page shows K001 at the end, with the triggers observed.
    begin
        Keep(1, 41);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S7', 'R1;V;v;R1;RP1-19;R1;RA1;R1;RP19-39;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1;RP1-19;R1;RA1;R1;RP19-39;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterRowKept_100RowsBefore_100RowsAfter_ShowsK001()
    // CLAIM: 41 rows; the second view keeps the current row K001 and holds 100 rows before and 100 after it: after the second filter, the page shows K001 at the end, with the triggers observed.
    begin
        Keep(100, 100);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S7', 'R1;V;v;R1;RP1-19;R1;RA100-81;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1;RP1-19;R1;RA100-81;R1;RA81-41;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterSameFieldOther_42RowsBefore_0RowsAfter_ShowsA042()
    // CLAIM: 41 rows, and a batch 3 with 42 rows that sort before and 0 that sort after: after the header filter, then a first filter on batch 3, then a read of Visible, then a reading action, then a read of the row shown, the page shows A042 at the end, with the triggers observed.
    begin
        Same(3, 42, 0, 'S3,Vis,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S3', 'R1;V;v;RA42-22;RA42;RA22-2;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'RA42;RA42;AA042/3;aA042/3;RA42;RA42-22;RA42;RA22-2;RA42;RA2-1;');
        Observer.Expect('5Shown', 'A042/3:');
        Observer.Expect('6close', 'RA42;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterSameFieldWider_0RowsBefore_42RowsAfter_ShowsK001()
    // CLAIM: 41 rows, and a batch 2 with 0 rows that sort before and 42 that sort after: after the header filter, then a second filter on batches 1 and 2, then a read of Visible, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Same(2, 0, 42, 'S4,Vis,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2S4', 'R1;V;v;R1-20;R1;R20-40;');
        Observer.Expect('3Vis', 'true:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('5Shown', 'K001/1:');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterSameFieldWiderAfterNext_42RowsBefore_0RowsAfter_ShowsK002()
    // CLAIM: 41 rows, and a batch 2 with 42 rows that sort before and 0 that sort after: after the header filter, then Next(), then a read of the row shown, then a second filter on batches 1 and 2, then a read of the row shown, then a reading action, then a read of the row shown, the page shows K002 at the end, with the triggers observed.
    begin
        Same(2, 42, 0, 'Next,Shown,S4,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Shown', 'K002/1:');
        Observer.Expect('4S4', 'R2;V;v;R2-21;R2;R1;RA42-24;R2;RA24-4;R2;R21-41;');
        Observer.Expect('5Shown', 'K002/1:');
        Observer.Expect('6Read', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1;RA42-24;R2;RA24-4;R2;R21-41;');
        Observer.Expect('7Shown', 'K002/1:');
        Observer.Expect('8close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFilterSameFieldOtherAfterNext_42RowsBefore_3RowsAfter_ShowsP001()
    // CLAIM: 41 rows, and a batch 3 with 42 rows that sort before and 3 that sort after: after the header filter, then Next(), then a read of the row shown, then a first filter on batch 3, then a read of the row shown, then a reading action, then a read of the row shown, the page shows P001 at the end, with the triggers observed.
    begin
        Same(3, 42, 3, 'Next,Shown,S3,Shown,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Next', 'true:');
        Observer.Expect('3Shown', 'K002/1:');
        Observer.Expect('4S3', 'R2;V;v;RP1-3;RP1;RA42-23;RP1;RA23-3;');
        Observer.Expect('5Shown', 'P001/3:');
        Observer.Expect('6Read', 'RP1;RP1;AP001/3;aP001/3;RP1;RP1-3;RP1;RA42-23;RP1;RA23-3;');
        Observer.Expect('7Shown', 'P001/3:');
        Observer.Expect('8close', 'RP1;');
        Observer.Verify();
    end;

    local procedure Init(Rows: Integer; Mode: Text)
    var
        I: Integer;
    begin
        Clear(Observer);
        LogNext := false;
        Log.Start(Rows);
        Step := 0;
        if CopyStr(Mode, 1, 5) = 'first' then begin
            for I := 1 to 41 do
                if Mode = 'first41' then
                    Log.AddRow(300 + I, 3);
            if Mode = 'first4' then
                for I := 1 to 4 do
                    Log.AddRow(300 + I, 3);
            if Mode = 'first1' then
                Log.AddRow(301, 3);
        end;
        if Mode = 'super' then
            for I := 1 to 3 do
                Log.AddCode(CopyStr('K000B' + Format(I), 1, 20), 2, 90 + I);
        Commit();
    end;

    local procedure InitViews(Rows: Integer; Kept: Text; Before: Integer; After: Integer)
    var
        I: Integer;
    begin
        Clear(Observer);
        LogNext := true;
        Log.Start(Rows);
        Step := 0;
        for I := 1 to Before do begin
            Log.AddCode(Log.Pad('A', I), 5, 300 + I);
            Flag(Log.Pad('A', I));
        end;
        for I := 1 to After do begin
            Log.AddCode(Log.Pad('P', I), 5, 600 + I);
            Flag(Log.Pad('P', I));
        end;
        if Kept <> '' then
            Flag(CopyStr(Kept, 1, 20));
        Commit();
    end;

    local procedure Flag(No: Code[20])
    var
        R: Record "HDF Row";
    begin
        R.Get(No);
        R.Skip := true;
        R.Modify();
    end;

    local procedure Note(Name: Text; Value: Text)
    begin
        Step += 1;
        Observer.Observe(Format(Step) + Name, Value + Log.Take());
    end;

    local procedure Run(Rows: Integer; Mode: Text; Calls: Text)
    begin
        Init(Rows, Mode);
        RunSteps(Calls);
    end;

    local procedure RunSteps(Calls: Text)
    var
        P: TestPage "HDF Second List";
        C: Text;
    begin
        P.OpenEdit();
        Log.Take();
        foreach C in Calls.Split(',') do begin
            case C of
                'S1':
                    P.BatchCtl.SetValue(1);
                'S7':
                    P.BatchCtl.SetValue(7);
                'S3':
                    P.BatchCtl.SetValue(3);
                'S4':
                    P.BatchCtl.SetValue(4);
                'Vis':
                    Note(C, Format(P.ReadRec.Visible(), 0, 9) + ':');
                'Next':
                    if LogNext then
                        Note(C, Format(P.Next(), 0, 9) + ':')
                    else
                        P.Next();
                'Read':
                    P.ReadRec.Invoke();
                'Shown':
                    Note(C, P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':');
            end;
            if not (C in ['Vis', 'Ena', 'Edi', 'Shown', 'Total']) and not ((C = 'Next') and LogNext) then
                if CopyStr(C, 1, 2) = 'AE' then
                    Note(C, GetLastErrorText() + ':')
                else
                    Note(C, '');
        end;
        P.Close();
        Note('close', '');
    end;

    local procedure Nf(Kept: Text; Before: Integer; After: Integer; Calls: Text)
    begin
        InitViews(41, Kept, Before, After);
        RunSteps('S1,Next,' + Calls);
    end;

    local procedure Gone(Before: Integer; After: Integer)
    begin
        InitViews(41, '', Before, After);
        RunSteps('S1,S7,Vis,Read,Shown');
    end;

    local procedure Keep(Before: Integer; After: Integer)
    begin
        InitViews(41, 'K001', Before, After);
        RunSteps('S1,S7,Vis,Read,Shown');
    end;

    local procedure Same(Batch: Integer; Before: Integer; After: Integer; Calls: Text)
    var
        I: Integer;
    begin
        InitViews(41, '', 0, 0);
        for I := 1 to Before do
            Log.AddCode(Log.Pad('A', I), Batch, 300 + I);
        for I := 1 to After do
            Log.AddCode(Log.Pad('P', I), Batch, 600 + I);
        Commit();
        RunSteps('S1,' + Calls);
    end;
}
