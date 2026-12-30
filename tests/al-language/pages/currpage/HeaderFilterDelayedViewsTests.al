// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterDelayedViewsObjects.al
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   The view is descending (SourceTableView or Rec.Ascending(false)), in a secondary key, MarkedOnly or marked; or the page logs xRec.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".
// Observed: each value holds the log since the previous step; the number in front of its name is the step number.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order; RA40-21 = rows A040 down to A021),
//   C<n> = OnAfterGetCurrRecord, V / v = start / end of the header control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of an action
//   with the No. and Batch of Rec, B / F = extension OnBeforeAction / OnAfterAction, SB / SF = subscribers, X = extension action,
//   TO / TR = OnOpenPage / OnAfterGetRecord of a RunObject target, H = its page handler. _ = blank No.
// Results: measured on BC 28.5.
// Not measured: combinations of the view shapes; descending views with inserts or deletes.

codeunit 90051 "HDF Views Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HDF Views Log";
        Observer: Codeunit "Probe Observer";
        Step: Integer;

    [Test]
    procedure DescendingView_39Rows_Read_ShowsNewLine()
    // CLAIM: 39 rows, SourceTableView order(descending): a reading action after the header filter; the page shows the blank new line at the end, with the triggers observed.
    begin
        Desc(39);
        Observer.Expect('1set', 'V;v;R1-21;R1;R21-39;W;');
        Observer.Expect('2vis', 'truetruetrue:');
        Observer.Expect('3read', 'R_;A_/1;R1;R1-21;R1;R21-39;W;');
        Observer.Expect('4shown', ':');
        Observer.Verify();
    end;

    [Test]
    procedure DescendingView_41Rows_Read_ShowsNewLine()
    // CLAIM: 41 rows, SourceTableView order(descending): a reading action after the header filter; the page shows the blank new line at the end, with the triggers observed.
    begin
        Desc(41);
        Observer.Expect('1set', 'V;v;R1-21;R1;R21-41;W;');
        Observer.Expect('2vis', 'truetruetrue:');
        Observer.Expect('3read', 'R_;A_/1;R1;R1-21;R1;R21-41;R1;R41;W;');
        Observer.Expect('4shown', ':');
        Observer.Verify();
    end;

    [Test]
    procedure AscendingFalse_39Rows_Read_ShowsNewLine()
    // CLAIM: 39 rows with Rec.Ascending(false): after the header filter, then a read of Visible, then a read of Enabled, then a read of Editable, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'desc', 'S1,Vis,Ena,Edi,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-21;R1;R21-39;W;');
        Observer.Expect('2Vis', 'true:');
        Observer.Expect('3Ena', 'true:');
        Observer.Expect('4Edi', 'true:');
        Observer.Expect('5Read', 'R_;A_/1;a_/1;R1;R1-21;R1;R21-39;W;');
        Observer.Expect('6Shown', '/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure AscendingFalse_41Rows_Read_ShowsNewLine()
    // CLAIM: 41 rows with Rec.Ascending(false): after the header filter, then a read of Visible, then a read of Enabled, then a read of Editable, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(41, 'desc', 'S1,Vis,Ena,Edi,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-21;R1;R21-41;W;');
        Observer.Expect('2Vis', 'true:');
        Observer.Expect('3Ena', 'true:');
        Observer.Expect('4Edi', 'true:');
        Observer.Expect('5Read', 'R_;A_/1;a_/1;R1;R1-21;R1;R21-41;R1;R41;W;');
        Observer.Expect('6Shown', '/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure SecondaryKey_39Rows_Read_ShowsNewLine()
    // CLAIM: 39 rows with a secondary key: after the header filter, then a read of Visible, then a read of Enabled, then a read of Editable, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'key', 'S1,Vis,Ena,Edi,Read,Shown');
        Observer.Expect('1S1', 'V;v;R29;R15;R1;R30;R16;R2;R31;R17;R3;R32;R18;R4;R33;R19;R5;R34;R20;R6;R35;R21;R29;R21;R7;R36;R22;R8;R37;R23;R9;R38;R24;R10;R39;R25;R11;R26;R12;R27;R13;R28;R14;W;');
        Observer.Expect('2Vis', 'true:');
        Observer.Expect('3Ena', 'true:');
        Observer.Expect('4Edi', 'true:');
        Observer.Expect('5Read', 'R_;A_/1;a_/1;R29;R29;R15;R1;R30;R16;R2;R31;R17;R3;R32;R18;R4;R33;R19;R5;R34;R20;R6;R35;R21;R29;R21;R7;R36;R22;R8;R37;R23;R9;R38;R24;R10;R39;R25;R11;R26;R12;R27;R13;R28;R14;W;');
        Observer.Expect('6Shown', '/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure SecondaryKey_41Rows_Read_ShowsK029()
    // CLAIM: 41 rows with a secondary key: after the header filter, then a read of Visible, then a read of Enabled, then a read of Editable, then a reading action, then a read of the row shown, the page shows K029 at the end, with the triggers observed.
    begin
        Run(41, 'key', 'S1,Vis,Ena,Edi,Read,Shown');
        Observer.Expect('1S1', 'V;v;R29;R15;R1;R30;R16;R2;R31;R17;R3;R32;R18;R4;R33;R19;R5;R34;R20;R6;R35;R21;R29;R21;R7;R36;R22;R8;R37;R23;R9;R38;R24;R10;R39;R25;R11;R40;R26;R12;R41;R27;R13;R28;');
        Observer.Expect('2Vis', 'true:');
        Observer.Expect('3Ena', 'true:');
        Observer.Expect('4Edi', 'true:');
        Observer.Expect('5Read', 'R29;R29;A29/1;a29/1;R29;R29;R29;R15;R1;R30;R16;R2;R31;R17;R3;R32;R18;R4;R33;R19;R5;R34;R20;R6;R35;R21;R29;R21;R7;R36;R22;R8;R37;R23;R9;R38;R24;R10;R39;R25;R11;R40;R26;R12;R41;R27;R13;R28;');
        Observer.Expect('6Shown', 'K029/1:');
        Observer.Expect('7close', 'R29;');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_39Rows_Read_ShowsNewLine()
    // CLAIM: 39 rows with MarkedOnly: after the header filter, then a read of Visible, then a read of Enabled, then a read of Editable, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'marked', 'S1,Vis,Ena,Edi,Read,Shown');
        Observer.Expect('1S1', 'V;v;R6-25;R6;R25-44;W;');
        Observer.Expect('2Vis', 'true:');
        Observer.Expect('3Ena', 'true:');
        Observer.Expect('4Edi', 'true:');
        Observer.Expect('5Read', 'R_;A_/1;a_/1;R6;R6-25;R6;R25-44;W;');
        Observer.Expect('6Shown', '/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_41Rows_Read_ShowsK006()
    // CLAIM: 41 rows with MarkedOnly: after the header filter, then a read of Visible, then a read of Enabled, then a read of Editable, then a reading action, then a read of the row shown, the page shows K006 at the end, with the triggers observed.
    begin
        Run(41, 'marked', 'S1,Vis,Ena,Edi,Read,Shown');
        Observer.Expect('1S1', 'V;v;R6-25;R6;R25-45;');
        Observer.Expect('2Vis', 'true:');
        Observer.Expect('3Ena', 'true:');
        Observer.Expect('4Edi', 'true:');
        Observer.Expect('5Read', 'R6;R6;A6/1;a6/1;R6;R6-25;R6;R25-45;');
        Observer.Expect('6Shown', 'K006/1:');
        Observer.Expect('7close', 'R6;');
        Observer.Verify();
    end;

    [Test]
    procedure MarksNoMarkedOnly_39Rows_Read_ShowsNewLine()
    // CLAIM: 39 rows with marks but no MarkedOnly: after the header filter, then a read of Visible, then a read of Enabled, then a read of Editable, then a reading action, then a read of the row shown, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'marks', 'S1,Vis,Ena,Edi,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2Vis', 'true:');
        Observer.Expect('3Ena', 'true:');
        Observer.Expect('4Edi', 'true:');
        Observer.Expect('5Read', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('6Shown', '/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MarksNoMarkedOnly_41Rows_Read_ShowsK001()
    // CLAIM: 41 rows with marks but no MarkedOnly: after the header filter, then a read of Visible, then a read of Enabled, then a read of Editable, then a reading action, then a read of the row shown, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'marks', 'S1,Vis,Ena,Edi,Read,Shown');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Vis', 'true:');
        Observer.Expect('3Ena', 'true:');
        Observer.Expect('4Edi', 'true:');
        Observer.Expect('5Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('6Shown', 'K001/1:');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure XRecTriggers_39Rows_Read_ShowsNewLine()
    // CLAIM: 39 rows, a page that logs xRec: a reading action after the header filter; the page shows the blank new line at the end, with the triggers observed.
    begin
        XRec(39);
        Observer.Expect('1open', 'O;W(x_);W(x_);');
        Observer.Expect('2set', 'V;v;R1(x_);R2-20(x-1);R1(x20);R20(x1);R21-39(x-1);W(x39);');
        Observer.Expect('3vis', 'truetruetrue:');
        Observer.Expect('4read', 'R_(x=);A_(x_);R1(x_);R1(x=);R2-20(x-1);R1(x20);R20(x1);R21-39(x-1);W(x39);');
        Observer.Expect('5shown', ':');
        Observer.Verify();
    end;

    [Test]
    procedure XRecTriggers_41Rows_Read_ShowsK001()
    // CLAIM: 41 rows, a page that logs xRec: a reading action after the header filter; the page shows K001 at the end, with the triggers observed.
    begin
        XRec(41);
        Observer.Expect('1open', 'O;W(x_);W(x_);');
        Observer.Expect('2set', 'V;v;R1(x_);R2-20(x-1);R1(x20);R20(x1);R21-40(x-1);');
        Observer.Expect('3vis', 'truetruetrue:');
        Observer.Expect('4read', 'R1(x40);R1(x=);A1(x1);R1(x=);R1(x=);R2-20(x-1);R1(x20);R20(x1);R21-40(x-1);');
        Observer.Expect('5shown', 'K001:');
        Observer.Verify();
    end;

    local procedure Init(Rows: Integer; Mode: Text)
    var
        I: Integer;
    begin
        Clear(Observer);
        Log.Start(Rows);
        Log.SetMode(Mode);
        Step := 0;
        // marked: five unmarked rows come first, the view keeps Rows rows.
        if Mode = 'marked' then
            for I := Rows + 1 to Rows + 5 do
                Log.AddRow(I, 1);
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

    local procedure Note(Name: Text; Value: Text)
    begin
        Step += 1;
        Observer.Observe(Format(Step) + Name, Value + Log.Take());
    end;

    local procedure Run(Rows: Integer; Mode: Text; Calls: Text)
    var
        P: TestPage "HDF Views List";
        C: Text;
    begin
        Init(Rows, Mode);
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
                'Read':
                    P.ReadRec.Invoke();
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

    local procedure XRec(Rows: Integer)
    var
        P: TestPage "HDF Views XRec";
    begin
        Init(Rows, '');
        P.OpenEdit();
        Note('open', '');
        P.BatchCtl.SetValue(1);
        Note('set', '');
        Note('vis', Format(P.ReadRec.Visible(), 0, 9) + Format(P.ReadRec.Enabled(), 0, 9) + Format(P.RowBatchCtl.Editable(), 0, 9) + ':');
        P.ReadRec.Invoke();
        Note('read', '');
        Note('shown', P.NoCtl.Value() + ':');
        P.Close();
    end;

    local procedure Desc(Rows: Integer)
    var
        P: TestPage "HDF Views Desc";
    begin
        Clear(Observer);
        Log.Start(Rows);
        P.OpenEdit();
        Log.Take();
        P.BatchCtl.SetValue(1);
        Observer.Observe('1set', Log.Take());
        Observer.Observe('2vis', Format(P.ReadRec.Visible(), 0, 9) + Format(P.ReadRec.Enabled(), 0, 9) + Format(P.RowBatchCtl.Editable(), 0, 9) + ':' + Log.Take());
        P.ReadRec.Invoke();
        Observer.Observe('3read', Log.Take());
        Observer.Observe('4shown', P.NoCtl.Value() + ':' + Log.Take());
        P.Close();
    end;
}
