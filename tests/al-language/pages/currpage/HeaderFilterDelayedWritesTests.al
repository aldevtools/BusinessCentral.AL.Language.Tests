// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterDelayedWritesObjects.al; table "HDF Row" of HeaderFilterDelayedViewsObjects.al
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   An action inserts, modifies or deletes several rows while the page stands on the blank new line or on a row.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".
// Observed: each value holds the log since the previous step; the number in front of its name is the step number.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order; RA40-21 = rows A040 down to A021),
//   C<n> = OnAfterGetCurrRecord, V / v = start / end of the header control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of an action
//   with the No. and Batch of Rec, B / F = extension OnBeforeAction / OnAfterAction, SB / SF = subscribers, X = extension action,
//   TO / TR = OnOpenPage / OnAfterGetRecord of a RunObject target, H = its page handler. _ = blank No.
// Results: measured on BC 28.5.
// MarkedOnly view (one test): every row but the first five is marked; the action deletes the first marked rows.
// Not measured: inserts from a row other than K001, K002, K003, K010 and K021; 2 or 4 new rows on 21 to 38 rows; 4, 10 or 20 deleted rows.

codeunit 90066 "HDF Writes Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HDF Writes Log";
        Observer: Codeunit "Probe Observer";
        Step: Integer;

    [Test]
    procedure Insert2First_39Rows_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then the action I2F, then a read of the row shown, then a count of the table, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,I2F,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2I2F', 'R_;A_/1;a_/1;R1;R1-20;R1;R000A02;R000A01;R1;R20-39;W;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Total', 'n=41,K000A01;');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Insert2First_41Rows_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then the action I2F, then a read of the row shown, then a count of the table, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,I2F,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2I2F', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R000A02;R000A01;R1;R20-40;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=43,K000A01;');
        Observer.Expect('5close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert10First_39Rows_ShowsK001()
    // CLAIM: 39 rows: after the header filter, then the action I10F, then a read of the row shown, then a count of the table, the page shows K001 at the end, with the triggers observed.
    begin
        Run(39, 'S1,I10F,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2I10F', 'R_;A_/1;a_/1;R1;R1-20;R1;R000A10;R000A09;R000A08;R000A07;R000A06;R000A05;R000A04;R000A03;R000A02;R000A01;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=49,K000A01;');
        Observer.Expect('5close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert20First_39Rows_ShowsK001()
    // CLAIM: 39 rows: after the header filter, then the action I20F, then a read of the row shown, then a reading action, then a count of the table, the page shows K001 at the end, with the triggers observed.
    begin
        Run(39, 'S1,I20F,Shown,Read,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2I20F', 'R_;A_/1;a_/1;R1;R1-20;R1;R000A20;R000A19;R000A18;R000A17;R000A16;R000A15;R000A14;R000A13;R000A12;R000A11;R000A10;R000A09;R000A08;R000A07;R000A06;R000A05;R000A04;R000A03;R000A02;R000A01;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R000A20;R000A19;R000A18;R000A17;R000A16;R000A15;R000A14;R000A13;R000A12;R000A11;R000A10;R000A09;R000A08;R000A07;R000A06;R000A05;R000A04;R000A03;R000A02;R000A01;');
        Observer.Expect('5Total', 'n=59,K000A01;');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert20First_41Rows_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then the action I20F, then a read of the row shown, then a reading action, then a count of the table, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,I20F,Shown,Read,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2I20F', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R000A20;R000A19;R000A18;R000A17;R000A16;R000A15;R000A14;R000A13;R000A12;R000A11;R000A10;R000A09;R000A08;R000A07;R000A06;R000A05;R000A04;R000A03;R000A02;R000A01;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R000A20;R000A19;R000A18;R000A17;R000A16;R000A15;R000A14;R000A13;R000A12;R000A11;R000A10;R000A09;R000A08;R000A07;R000A06;R000A05;R000A04;R000A03;R000A02;R000A01;');
        Observer.Expect('5Total', 'n=61,K000A01;');
        Observer.Expect('6close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert2Last_39Rows_ShowsK001()
    // CLAIM: 39 rows: after the header filter, then the action I2L, then a read of the row shown, then a count of the table, the page shows K001 at the end, with the triggers observed.
    begin
        Run(39, 'S1,I2L,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2I2L', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;R999A01;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=41,K001;');
        Observer.Expect('5close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert2Middle_39Rows_ShowsK001()
    // CLAIM: 39 rows: after the header filter, then the action I2M, then a read of the row shown, then a count of the table, the page shows K001 at the end, with the triggers observed.
    begin
        Run(39, 'S1,I2M,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2I2M', 'R_;A_/1;a_/1;R1;R1-20;R1;R20;R020M01;R020M02;R21-38;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=41,K001;');
        Observer.Expect('5close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_3Rows_60NewRows_ShowsNewLine()
    // CLAIM: 3 rows: an action inserts 60 rows that sort first: the page shows the blank new line at the end, with the triggers observed.
    begin
        Ins(3, 60);
        Observer.Expect('1S1', 'V;v;R1-3;R1;W;');
        Observer.Expect('2InsN', 'R_;A_/1;a_/1;R1;R1-3;R1;RA60-41;R1;RA41-21;W;RA21-1;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Total', 'n=63,A001;');
        Observer.Expect('5Read', 'R_;A_/1;a_/1;R1;R1-3;R1;RA60-41;R1;RA41-21;R1;RA21-1;W;');
        Observer.Expect('6Shown', '/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_20Rows_6NewRows_ShowsNewLine()
    // CLAIM: 20 rows: an action inserts 6 rows that sort first: the page shows the blank new line at the end, with the triggers observed.
    begin
        Ins(20, 6);
        Observer.Expect('1S1', 'V;v;R1-20;R1;W;');
        Observer.Expect('2InsN', 'R_;A_/1;a_/1;R1;R1-20;R1;RA6-1;W;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Total', 'n=26,A001;');
        Observer.Expect('5Read', 'R_;A_/1;a_/1;R1;R1-20;R1;RA6-1;W;');
        Observer.Expect('6Shown', '/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_20Rows_40NewRows_ShowsNewLine()
    // CLAIM: 20 rows: an action inserts 40 rows that sort first: the page shows the blank new line at the end, with the triggers observed.
    begin
        Ins(20, 40);
        Observer.Expect('1S1', 'V;v;R1-20;R1;W;');
        Observer.Expect('2InsN', 'R_;A_/1;a_/1;R1;R1-20;R1;RA40-21;R1;RA21-1;W;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Total', 'n=60,A001;');
        Observer.Expect('5Read', 'R_;A_/1;a_/1;R1;R1-20;R1;RA40-21;R1;RA21-1;W;');
        Observer.Expect('6Shown', '/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_21Rows_5NewRows_ShowsNewLine()
    // CLAIM: 21 rows: an action inserts 5 rows that sort first: the page shows the blank new line at the end, with the triggers observed.
    begin
        Ins(21, 5);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-21;W;');
        Observer.Expect('2InsN', 'R_;A_/1;a_/1;R1;R1-20;R1;RA5-1;R1;R20-21;W;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Total', 'n=26,A001;');
        Observer.Expect('5Read', 'R_;A_/1;a_/1;R1;R1-20;R1;RA5-1;R1;R20-21;W;');
        Observer.Expect('6Shown', '/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_21Rows_6NewRows_ShowsK001()
    // CLAIM: 21 rows: an action inserts 6 rows that sort first: the page shows K001 at the end, with the triggers observed.
    begin
        Ins(21, 6);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-21;W;');
        Observer.Expect('2InsN', 'R_;A_/1;a_/1;R1;R1-20;R1;RA6-1;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=27,A001;');
        Observer.Expect('5Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA6-1;');
        Observer.Expect('6Shown', 'K001/1:');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_21Rows_40NewRows_ShowsK001()
    // CLAIM: 21 rows: an action inserts 40 rows that sort first: the page shows K001 at the end, with the triggers observed.
    begin
        Ins(21, 40);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-21;W;');
        Observer.Expect('2InsN', 'R_;A_/1;a_/1;R1;R1-20;R1;RA40-21;R1;RA21-1;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=61,A001;');
        Observer.Expect('5Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA40-21;R1;RA21-1;');
        Observer.Expect('6Shown', 'K001/1:');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_39Rows_6NewRows_ShowsK001()
    // CLAIM: 39 rows: an action inserts 6 rows that sort first: the page shows K001 at the end, with the triggers observed.
    begin
        Ins(39, 6);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2InsN', 'R_;A_/1;a_/1;R1;R1-20;R1;RA6-1;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=45,A001;');
        Observer.Expect('5Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA6-1;');
        Observer.Expect('6Shown', 'K001/1:');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_41Rows_4NewRows_ShowsK001()
    // CLAIM: 41 rows: an action inserts 4 rows that sort first: the page shows K001 at the end, with the triggers observed.
    begin
        Ins(41, 4);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2InsN', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA4-1;R1;R20-40;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=45,A001;');
        Observer.Expect('5Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA4-1;R1;R20-40;');
        Observer.Expect('6Shown', 'K001/1:');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_41Rows_5NewRows_ShowsK001()
    // CLAIM: 41 rows: an action inserts 5 rows that sort first: the page shows K001 at the end, with the triggers observed.
    begin
        Ins(41, 5);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2InsN', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA5-1;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=46,A001;');
        Observer.Expect('5Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA5-1;R1;R20-40;');
        Observer.Expect('6Shown', 'K001/1:');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFirst_41Rows_60NewRows_ShowsK001()
    // CLAIM: 41 rows: an action inserts 60 rows that sort first: the page shows K001 at the end, with the triggers observed.
    begin
        Ins(41, 60);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2InsN', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA60-41;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=101,A001;');
        Observer.Expect('5Read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA60-41;R1;RA41-1;');
        Observer.Expect('6Shown', 'K001/1:');
        Observer.Expect('7close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst1_41Rows_CurrRecordTrigger_ShowsK002()
    // CLAIM: 41 rows: an action deletes the first 1 rows: the page shows K002 at the end, with the triggers observed.
    begin
        DelC(41, 1);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2del', 'R1;A1/1;a1/1;R2;R2;C2;R2-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('3shown', 'K002:');
        Observer.Expect('4total', 'n=40,K002;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst2_41Rows_CurrRecordTrigger_ShowsK003()
    // CLAIM: 41 rows: an action deletes the first 2 rows: the page shows K003 at the end, with the triggers observed.
    begin
        DelC(41, 2);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2del', 'R1;A1/1;a1/1;R3;R3;C3;R3;C3;R3-22;R3;R22-41;R3;R3;C3;');
        Observer.Expect('3shown', 'K003:');
        Observer.Expect('4total', 'n=39,K003;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst3_41Rows_CurrRecordTrigger_ShowsK004()
    // CLAIM: 41 rows: an action deletes the first 3 rows: the page shows K004 at the end, with the triggers observed.
    begin
        DelC(41, 3);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2del', 'R1;A1/1;a1/1;R4;R4;C4;R4;C4;R4;C4;R4-23;R4;R23-41;R4;R4;C4;');
        Observer.Expect('3shown', 'K004:');
        Observer.Expect('4total', 'n=38,K004;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst30_71Rows_CurrRecordTrigger_ShowsK031()
    // CLAIM: 71 rows: an action deletes the first 30 rows: the page shows K031 at the end, with the triggers observed.
    begin
        DelC(71, 30);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2del', 'R1;A1/1;a1/1;R31;R31-50;R31;R50-70;R31;R31;C31;');
        Observer.Expect('3shown', 'K031:');
        Observer.Expect('4total', 'n=41,K031;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst3_41Rows_ShowsK004()
    // CLAIM: 41 rows: an action deletes the first 3 rows: the page shows K004 at the end, with the triggers observed.
    begin
        DelR(41, 3);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2DelN', 'R1;R1;A1/1;a1/1;R4;R4-23;R4;R23-41;');
        Observer.Expect('3Shown', 'K004/1:');
        Observer.Expect('4Total', 'n=38,K004;');
        Observer.Expect('5Read', 'R4;R4;A4/1;a4/1;R4;R4-23;R4;R23-41;');
        Observer.Expect('6Shown', 'K004/1:');
        Observer.Expect('7close', 'R4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst30_41Rows_ShowsK031()
    // CLAIM: 41 rows: an action deletes the first 30 rows: the page shows K031 at the end, with the triggers observed.
    begin
        DelR(41, 30);
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2DelN', 'R1;R1;A1/1;a1/1;R31;R31-41;R31;');
        Observer.Expect('3Shown', 'K031/1:');
        Observer.Expect('4Total', 'n=11,K031;');
        Observer.Expect('5Read', 'R31;A31/1;a31/1;R31;R31-41;R31;');
        Observer.Expect('6Shown', 'K031/1:');
        Observer.Expect('7close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst2_39Rows_ByAction_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then the action DelF, then a read of the row shown, then a count of the table, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,DelF,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2DelF', 'R_;A_/1;a_/1;R3-22;R3;R22-39;W;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Total', 'n=37,K003;');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst2_41Rows_ByAction_ShowsK003()
    // CLAIM: 41 rows: after the header filter, then the action DelF, then a read of the row shown, then a count of the table, the page shows K003 at the end, with the triggers observed.
    begin
        Run(41, 'S1,DelF,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2DelF', 'R1;R1;A1/1;a1/1;R3;R3-22;R3;R22-41;');
        Observer.Expect('3Shown', 'K003/1:');
        Observer.Expect('4Total', 'n=39,K003;');
        Observer.Expect('5close', 'R3;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteLast2_39Rows_ByAction_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then the action DelL, then a read of the row shown, then a count of the table, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,DelL,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2DelL', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-37;W;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Total', 'n=37,K001;');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteLast2_41Rows_ByAction_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then the action DelL, then a read of the row shown, then a count of the table, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,DelL,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2DelL', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-39;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=39,K001;');
        Observer.Expect('5close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Modify2_39Rows_ByAction_ShowsNewLine()
    // CLAIM: 39 rows: after the header filter, then the action Mod2, then a read of the row shown, then a count of the table, the page shows the blank new line at the end, with the triggers observed.
    begin
        Run(39, 'S1,Mod2,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-39;W;');
        Observer.Expect('2Mod2', 'R_;A_/1;a_/1;R1;R1-20;R1;R20-39;W;');
        Observer.Expect('3Shown', '/1:');
        Observer.Expect('4Total', 'n=39,K001;');
        Observer.Expect('5close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Modify2_41Rows_ByAction_ShowsK001()
    // CLAIM: 41 rows: after the header filter, then the action Mod2, then a read of the row shown, then a count of the table, the page shows K001 at the end, with the triggers observed.
    begin
        Run(41, 'S1,Mod2,Shown,Total');
        Observer.Expect('1S1', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2Mod2', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;R20-40;');
        Observer.Expect('3Shown', 'K001/1:');
        Observer.Expect('4Total', 'n=41,K001;');
        Observer.Expect('5close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert20First_41Rows_WithCurrRecordTrigger_ShowsK001()
    // CLAIM: 41 rows, page with OnAfterGetCurrRecord: an action inserts 20 rows that sort first; the page shows K001 at the end, with the triggers observed.
    begin
        Both(41, 'I20F');
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2I20F', 'R1;A1/1;a1/1;R1;R1-20;R1;R000A20;R000A19;R000A18;R000A17;R000A16;R000A15;R000A14;R000A13;R000A12;R000A11;R000A10;R000A09;R000A08;R000A07;R000A06;R000A05;R000A04;R000A03;R000A02;R000A01;R1;R1;C1;');
        Observer.Expect('3shown', 'K001:');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst2_39Rows_WithCurrRecordTrigger_ShowsNewLine()
    // CLAIM: 39 rows, page with OnAfterGetCurrRecord: an action deletes the first 2 rows; the page shows the blank new line at the end, with the triggers observed.
    begin
        Both(39, 'DelF');
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('2DelF', 'R_;A_/1;a_/1;R3-22;R3;R22-39;R3;R3;C3;W;C_;');
        Observer.Expect('3shown', ':');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst2_41Rows_WithCurrRecordTrigger_ShowsK003()
    // CLAIM: 41 rows, page with OnAfterGetCurrRecord: an action deletes the first 2 rows; the page shows K003 at the end, with the triggers observed.
    begin
        Both(41, 'DelF');
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2DelF', 'R1;A1/1;a1/1;R3;R3;C3;R3;C3;R3-22;R3;R22-41;R3;R3;C3;');
        Observer.Expect('3shown', 'K003:');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst5_71Rows_CurrRecordTrigger_ShowsK006()
    // CLAIM: 71 rows: an action deletes the first 5 rows; the page reads each next row it stands on before the fill and shows K006.
    begin
        Dm(71, 0, 5, 0, 0);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'R1;A1/1;a1/1;R6;R6;C6;R6;C6;R6;C6;R6;C6;R6;C6;R6-25;R6;R25-45;R6;R6;C6;');
        Observer.Expect('3shown', 'K006:');
        Observer.Expect('4total', 'n=66,K006;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst6_71Rows_CurrRecordTrigger_ShowsK007()
    // CLAIM: 71 rows: an action deletes the first 6 rows; no row is read before the fill and the page shows K007.
    begin
        Dm(71, 0, 6, 0, 0);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'R1;A1/1;a1/1;R7;R7-26;R7;R26-46;R7;R7;C7;');
        Observer.Expect('3shown', 'K007:');
        Observer.Expect('4total', 'n=65,K007;');
        Observer.Verify();
    end;

    [Test]
    procedure Next_DeleteFirst5_71Rows_CurrRecordTrigger_ShowsK006()
    // CLAIM: 71 rows, Next() first: an action deletes the first 5 rows; the page shows K006.
    begin
        Dm(71, 1, 5, 0, 0);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2next', 'K002:R2;R2;C2;');
        Observer.Expect('3act', 'R2;A2/1;a2/1;R6;R6;C6;R6;C6;R6;C6;R6;C6;R6-25;R6;R25-45;R6;R6;C6;');
        Observer.Expect('4shown', 'K006:');
        Observer.Expect('5total', 'n=66,K006;');
        Observer.Verify();
    end;

    [Test]
    procedure MoveOut1_71Rows_CurrRecordTrigger_ShowsK002()
    // CLAIM: 71 rows: an action moves the current row out of the filter; the page shows K002.
    begin
        Dm(71, 0, 0, 1, 1);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'R1;A1/1;a1/1;R2;R2-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('3shown', 'K002:');
        Observer.Expect('4total', 'n=70,K002;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete1_MoveOut4_71Rows_CurrRecordTrigger_ShowsK002()
    // CLAIM: 71 rows: an action deletes 1 row and moves rows 20 to 23 out of the filter (5 changes); the page shows K002.
    begin
        Dm(71, 0, 1, 20, 23);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'R1;A1/1;a1/1;R2;R2;C2;R2-19;R24-25;R2;R25-45;R2;R2;C2;');
        Observer.Expect('3shown', 'K002:');
        Observer.Expect('4total', 'n=66,K002;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete1_MoveOut5_71Rows_CurrRecordTrigger_ShowsK002()
    // CLAIM: 71 rows: an action deletes 1 row and moves rows 20 to 24 out of the filter (6 changes); the page shows K002.
    begin
        Dm(71, 0, 1, 20, 24);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'R1;A1/1;a1/1;R2;R2-19;R25-26;R2;R26-46;R2;R2;C2;');
        Observer.Expect('3shown', 'K002:');
        Observer.Expect('4total', 'n=65,K002;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete3_MoveOut2_71Rows_CurrRecordTrigger_ShowsK004()
    // CLAIM: 71 rows: an action deletes 3 rows and moves rows 10 to 11 out of the filter (5 changes); the page shows K004.
    begin
        Dm(71, 0, 3, 10, 11);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'R1;A1/1;a1/1;R4;R4;C4;R4;C4;R4;C4;R4-9;R12-25;R4;R25-45;R4;R4;C4;');
        Observer.Expect('3shown', 'K004:');
        Observer.Expect('4total', 'n=66,K004;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete3_MoveOut3_71Rows_CurrRecordTrigger_ShowsK004()
    // CLAIM: 71 rows: an action deletes 3 rows and moves rows 10 to 12 out of the filter (6 changes); the page shows K004.
    begin
        Dm(71, 0, 3, 10, 12);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'R1;A1/1;a1/1;R4;R4-9;R13-26;R4;R26-46;R4;R4;C4;');
        Observer.Expect('3shown', 'K004:');
        Observer.Expect('4total', 'n=65,K004;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert100First_41Rows_ShowsK001()
    // CLAIM: 41 rows: an action inserts 100 rows that sort first; the page shows K001, and a second action loads more rows above.
    begin
        InsertFirst(41, 0, 100);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2act', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA100-81;');
        Observer.Expect('3shown', 'K001:');
        Observer.Expect('4read', 'R1;R1;A1/1;a1/1;R1;R1-20;R1;RA100-81;R1;RA81-41;');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Insert6First_41Rows_ShowsK002()
    // CLAIM: 41 rows, Next() first: an action inserts 6 rows that sort first; the page shows K002.
    begin
        InsertFirst(41, 1, 6);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;');
        Observer.Expect('2next', 'K002:');
        Observer.Expect('3act', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1;RA6-1;R2;R21-41;');
        Observer.Expect('4shown', 'K002:');
        Observer.Expect('5read', 'R2;R2;A2/1;a2/1;R2;R2-21;R2;R1;RA6-1;R2;R21-41;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst39_71Rows_CurrRecordTrigger_ShowsK040()
    // CLAIM: 71 rows: an action deletes the first 39 rows; the page shows K040.
    begin
        Dm(71, 0, 39, 0, 0);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'R1;A1/1;a1/1;R40;R40-59;R40;R59-71;R40;R40;C40;');
        Observer.Expect('3shown', 'K040:');
        Observer.Expect('4total', 'n=32,K040;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFirst40_71Rows_CurrRecordTrigger_ShowsK041()
    // CLAIM: 71 rows: an action deletes the first 40 rows; the page shows K041 and reads rows 41 to 71 twice.
    begin
        Dm(71, 0, 40, 0, 0);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'R1;A1/1;a1/1;R41;R41-60;R41;R60-71;R41;R41;C41;R41-60;R41;R60-71;R41;R41;C41;');
        Observer.Expect('3shown', 'K041:');
        Observer.Expect('4total', 'n=31,K041;');
        Observer.Verify();
    end;

    [Test]
    procedure Next2_DeleteFirst5_71Rows_CurrRecordTrigger_ShowsK006()
    // CLAIM: 71 rows, two Next() first: an action deletes the first 5 rows, the current row among them; the page shows K006.
    begin
        Dm(71, 2, 5, 0, 0);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2next', 'K003:R2;R2;C2;R3;R3;C3;');
        Observer.Expect('3act', 'R3;A3/1;a3/1;R6;R6;C6;R6;C6;R6;C6;R6-25;R6;R25-45;R6;R6;C6;');
        Observer.Expect('4shown', 'K006:');
        Observer.Expect('5total', 'n=66,K006;');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_DeleteFirst3_71Rows_CurrRecordTrigger_ShowsK009()
    // CLAIM: 71 rows, MarkedOnly view without rows 1 to 5: an action deletes the first 3 marked rows; the page shows K009.
    begin
        DmView(71, 0, 3, 0, 0, true);
        Observer.Expect('1set', 'V;v;R6-25;R6;R25-45;R6;R6;C6;');
        Observer.Expect('2act', 'R6;A6/1;a6/1;R9;R9;C9;R9;C9;R9;C9;R9-28;R9;R28-48;R9;R9;C9;');
        Observer.Expect('3shown', 'K009:');
        Observer.Expect('4total', 'n=68,K001;');
        Observer.Verify();
    end;

    [Test]
    procedure Next2_Insert6First_41Rows_CurrRecordTrigger_ShowsK003()
    // CLAIM: 41 rows, two Next() first: an action inserts 6 rows that sort first; the page shows K003.
    begin
        Act(41, 3, 6, false);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2next', 'K003:R2;R2;C2;R3;R3;C3;');
        Observer.Expect('3act', 'R3;A3/1;a3/1;R3;R3-22;R3;R2;R1;RA6-1;R3;R22-41;R3;R3;C3;');
        Observer.Expect('4shown', 'K003:');
        Observer.Verify();
    end;

    [Test]
    procedure Next9_NoInsert_41Rows_CurrRecordTrigger_ShowsK010()
    // CLAIM: 41 rows, nine Next() first: an action writes nothing; the page shows K010.
    begin
        Act(41, 10, 0, false);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2next', 'K010:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;');
        Observer.Expect('3act', 'R10;A10/1;a10/1;R10;R10-29;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R10;R10;C10;');
        Observer.Expect('4shown', 'K010:');
        Observer.Verify();
    end;

    [Test]
    procedure Next9_Insert6First_41Rows_SecondAction_ShowsK010()
    // CLAIM: 41 rows, nine Next() first: an action inserts 6 rows that sort first; the page shows K010, and a second action reads the same rows.
    begin
        Act(41, 10, 6, true);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2next', 'K010:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;');
        Observer.Expect('3act', 'R10;A10/1;a10/1;R10;R10-29;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;RA6-1;R10;R10;C10;');
        Observer.Expect('4shown', 'K010:');
        Observer.Expect('5read', 'R10;A10/1;R10;R10-29;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;RA6-1;R10;R10;C10;');
        Observer.Verify();
    end;

    [Test]
    procedure Next20_Insert6First_41Rows_CurrRecordTrigger_ShowsK021()
    // CLAIM: 41 rows, twenty Next() first: an action inserts 6 rows that sort first; the page shows K021.
    begin
        Act(41, 21, 6, false);
        Observer.Expect('1set', 'V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2next', 'K021:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;');
        Observer.Expect('3act', 'R21;A21/1;a21/1;R21;R21-40;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R21;R1;RA6-1;R21;R21;C21;');
        Observer.Expect('4shown', 'K021:');
        Observer.Verify();
    end;

    // Page with OnAfterGetCurrRecord: the page goes to row Row, then an action inserts N rows sorted first (N = 0 writes nothing).
    // Read: a second action that writes nothing follows; it logs no a<n> entry.
    local procedure Act(Rows: Integer; Row: Integer; N: Integer; Read: Boolean)
    var
        P: TestPage "HDF Writes Both";
        I: Integer;
    begin
        InitN(Rows, N);
        P.OpenEdit();
        Log.Take();
        P.BatchCtl.SetValue(1);
        Note('set', '');
        for I := 2 to Row do
            P.Next();
        Note('next', P.NoCtl.Value() + ':');
        P.InsN.Invoke();
        Note('act', '');
        Note('shown', P.NoCtl.Value() + ':');
        if Read then begin
            P.ReadRec.Invoke();
            Note('read', '');
        end;
        P.Close();
    end;

    // Page with OnAfterGetCurrRecord: Nexts moves, then an action deletes the first Del rows and moves rows From..Upto out.
    local procedure Dm(Rows: Integer; Nexts: Integer; Del: Integer; From: Integer; Upto: Integer)
    begin
        DmView(Rows, Nexts, Del, From, Upto, false);
    end;

    local procedure DmView(Rows: Integer; Nexts: Integer; Del: Integer; From: Integer; Upto: Integer; Marked: Boolean)
    var
        P: TestPage "HDF Writes Both";
        I: Integer;
    begin
        InitN(Rows, Del);
        Log.SetMod(From, Upto);
        if Marked then
            Log.SetMarked();
        P.OpenEdit();
        Log.Take();
        P.BatchCtl.SetValue(1);
        Note('set', '');
        for I := 1 to Nexts do
            P.Next();
        if Nexts > 0 then
            Note('next', P.NoCtl.Value() + ':');
        P.ModN.Invoke();
        Note('act', '');
        Note('shown', P.NoCtl.Value() + ':');
        Note('total', TotalOfBatch1());
        P.Close();
    end;

    // N rows inserted sorted first by an action; the current row is row Nexts + 1.
    local procedure InsertFirst(Rows: Integer; Nexts: Integer; N: Integer)
    var
        P: TestPage "HDF Writes List";
        I: Integer;
    begin
        InitN(Rows, N);
        P.OpenEdit();
        Log.Take();
        P.BatchCtl.SetValue(1);
        Note('set', '');
        for I := 1 to Nexts do
            P.Next();
        if Nexts > 0 then
            Note('next', P.NoCtl.Value() + ':');
        P.InsN.Invoke();
        Note('act', '');
        Note('shown', P.NoCtl.Value() + ':');
        P.ReadRec.Invoke();
        Note('read', '');
        P.Close();
    end;

    local procedure TotalOfBatch1(): Text
    var
        R: Record "HDF Row";
        F: Text;
    begin
        R.SetRange(Batch, 1);
        if R.FindFirst() then
            F := R."No.";
        exit('n=' + Format(R.Count()) + ',' + F + ';');
    end;

    local procedure Init(Rows: Integer)
    begin
        Clear(Observer);
        Log.Start(Rows);
        Log.SetMod(0, 0);
        Step := 0;
        Commit();
    end;

    local procedure InitN(Rows: Integer; N: Integer)
    begin
        Init(Rows);
        Log.SetN(N);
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
        P: TestPage "HDF Writes List";
        C: Text;
    begin
        Init(Rows);
        P.OpenEdit();
        Log.Take();
        foreach C in Calls.Split(',') do begin
            case C of
                'S1':
                    P.BatchCtl.SetValue(1);
                'Read':
                    P.ReadRec.Invoke();
                'I10F':
                    P.Ins10First.Invoke();
                'I2F':
                    P.Ins2First.Invoke();
                'I20F':
                    P.Ins20First.Invoke();
                'I2L':
                    P.Ins2Last.Invoke();
                'I2M':
                    P.Ins2Mid.Invoke();
                'Mod2':
                    P.Mod2.Invoke();
                'DelF':
                    P.DelFirst2.Invoke();
                'DelL':
                    P.DelLast2.Invoke();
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

    local procedure RunSteps(Calls: Text)
    var
        P: TestPage "HDF Writes List";
        C: Text;
    begin
        P.OpenEdit();
        Log.Take();
        foreach C in Calls.Split(',') do begin
            case C of
                'S1':
                    P.BatchCtl.SetValue(1);
                'Read':
                    P.ReadRec.Invoke();
                'InsN':
                    P.InsN.Invoke();
                'DelN':
                    P.DelN.Invoke();
                'Shown':
                    Note(C, P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':');
                'Total':
                    Note(C, Total());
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

    local procedure Ins(Rows: Integer; N: Integer)
    begin
        InitN(Rows, N);
        RunSteps('S1,InsN,Shown,Total,Read,Shown');
    end;

    local procedure DelR(Rows: Integer; N: Integer)
    begin
        InitN(Rows, N);
        RunSteps('S1,DelN,Shown,Total,Read,Shown');
    end;

    local procedure DelC(Rows: Integer; N: Integer)
    var
        P: TestPage "HDF Writes Both";
    begin
        InitN(Rows, N);
        P.OpenEdit();
        Log.Take();
        P.BatchCtl.SetValue(1);
        Note('set', '');
        P.DelN.Invoke();
        Note('del', '');
        Note('shown', P.NoCtl.Value() + ':');
        Note('total', Total());
        P.Close();
    end;

    local procedure Both(Rows: Integer; Call: Text)
    var
        P: TestPage "HDF Writes Both";
    begin
        Init(Rows);
        P.OpenEdit();
        Log.Take();
        P.BatchCtl.SetValue(1);
        Note('set', '');
        if Call = 'I20F' then
            P.Ins20First.Invoke()
        else
            P.DelFirst2.Invoke();
        Note(Call, '');
        Note('shown', P.NoCtl.Value() + ':');
        P.Close();
    end;
}
