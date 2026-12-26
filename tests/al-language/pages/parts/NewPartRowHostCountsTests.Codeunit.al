// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowHostCountsObjects.al,
// NewPartRowHostRowsObjects.al, NewPartRowMatrixObjects.al and NewPartRowReview2Objects.al.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// CurrPage.Update on a new part row, a list host on a later row. Cells: L_<host type>_<Both, or Def: no UpdatePropagation>_
// <host rows>r<row the host stands on: 2, M middle, E last>_<route: Key, Next, Last>_<UT, UF: Update argument>_<Ins, Deny:
// OnInsertRecord>_<Same, Chg: host row>; S_ the same with a second list part; W_<host type>_<host rows>_<host row>_<route>:
// Both, the host log names the host record it reads (A: OnAfterGetRecord, C: OnAfterGetCurrRecord).
// Probe: values from Business Central 28.5, measured with a standalone test app of the same pages and steps, two runs with
// equal values. BC 27.5 and 29.0: these files are compiled only, not measured. Log lines are shortened (Short).
// BC versions: 27, 28, 29

codeunit 57106 "NPR Host Counts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NPX R2 Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure L_Worksheet_Both_5r2_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 3);
        RunWorksheetBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_5rM_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(2, 2);
        RunWorksheetBothKey(3, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(2<1) A(1<2) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_5rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(4, 0);
        RunWorksheetBothKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_20r2_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 18);
        RunWorksheetBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=20');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=20 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_20rM_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(9, 10);
        RunWorksheetBothKey(10, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=20');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=20 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_20rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(19, 0);
        RunWorksheetBothKey(20, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=20');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=20 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_21r2_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 19);
        RunWorksheetBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_21rM_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(10, 10);
        RunWorksheetBothKey(11, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_21rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunWorksheetBothKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_45r2_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 43);
        RunWorksheetBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_45rM_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(22, 22);
        RunWorksheetBothKey(23, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_45rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(44, 0);
        RunWorksheetBothKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_5rE_Key_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(4, 0);
        RunWorksheetBothKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) C(1<1)');
        Observer.Expect('item stored', 'n=3 h=5');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=5');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW 7)');
        Observer.Expect('qty stored', 'n=3 h=5');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=5');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 7) T.INS(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_20rE_Key_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(19, 0);
        RunWorksheetBothKey(20, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=20');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) C(1<1)');
        Observer.Expect('item stored', 'n=3 h=20');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=20');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW 7)');
        Observer.Expect('qty stored', 'n=3 h=20');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=20');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 7) T.INS(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=20 H1/15000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_21rE_Key_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 0);
        RunWorksheetBothKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) C(1<1)');
        Observer.Expect('item stored', 'n=3 h=21');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW 7)');
        Observer.Expect('qty stored', 'n=3 h=21');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=21');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 7) T.INS(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_45rE_Key_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(44, 0);
        RunWorksheetBothKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) C(1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW 7)');
        Observer.Expect('qty stored', 'n=3 h=45');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=45');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 7) T.INS(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_5rE_Key_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(4, 0);
        RunWorksheetBothKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(2k R2 2<0) a(3k R3 3<2k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=3 h=5 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=5 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=3 h=5 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=5 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=3 h=5 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_21rE_Key_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(20, 0);
        RunWorksheetBothKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(2k R2 2<0) a(3k R3 3<2k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=3 h=21 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_5rM_Next_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(2, 2);
        RunWorksheetBothNext(3, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(2<1) A(1<2) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_5rE_Last_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(4, 0);
        RunWorksheetBothLast(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_21rM_Next_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(10, 10);
        RunWorksheetBothNext(11, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_21rE_Last_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunWorksheetBothLast(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_45rM_Next_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(22, 22);
        RunWorksheetBothNext(23, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_45rE_Last_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(44, 0);
        RunWorksheetBothLast(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_5r2_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 3);
        RunListBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_5rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(4, 0);
        RunListBothKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_21r2_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 19);
        RunListBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_21rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunListBothKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_45r2_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 43);
        RunListBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_45rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(44, 0);
        RunListBothKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_45rM_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(22, 22);
        RunListBothKey(23, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_21rE_Last_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunListBothLast(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_45rE_Last_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(44, 0);
        RunListBothLast(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_5rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(4, 0);
        RunWorksheetDefKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_20rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(19, 0);
        RunWorksheetDefKey(20, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=20');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=20 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=20 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_21rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunWorksheetDefKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_45rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(44, 0);
        RunWorksheetDefKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_21rE_Key_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 0);
        RunWorksheetDefKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(1k R1 1<3k) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0)');
        Observer.Expect('item stored', 'n=3 h=21');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=3 h=21');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=21');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(4k  7) T.INS(4k  7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/40000::7');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_45rE_Key_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(44, 0);
        RunWorksheetDefKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(1k R1 1<3k) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=3 h=45');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=45');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(4k  7) T.INS(4k  7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/40000::7');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_45rE_Key_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(44, 0);
        RunWorksheetDefKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=3 h=45 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_45r2_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 43);
        RunWorksheetDefKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_21rM_Next_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(10, 10);
        RunWorksheetDefNext(11, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Def_45rE_Last_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(44, 0);
        RunWorksheetDefLast(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Def_5rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(4, 0);
        RunListDefKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Def_21rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunListDefKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Def_45rE_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(44, 0);
        RunListDefKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Def_45r2_Key_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 43);
        RunListDefKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Def_45rE_Last_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(44, 0);
        RunListDefLast(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=45 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Both_5r2_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 3);
        RunSWorksheetBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) O.AGR(1k R1 1<1k) O.AGR(15000 NEW 0<1k) O.AGR(2k R2 2<15000) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Both_5rE_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(4, 0);
        RunSWorksheetBothKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) O.AGR(1k R1 1<1k) O.AGR(15000 NEW 0<1k) O.AGR(2k R2 2<15000) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Both_21r2_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 19);
        RunSWorksheetBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) O.AGR(1k R1 1<1k) O.AGR(15000 NEW 0<1k) O.AGR(2k R2 2<15000) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Both_21rE_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunSWorksheetBothKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) O.AGR(1k R1 1<1k) O.AGR(15000 NEW 0<1k) O.AGR(2k R2 2<15000) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Def_5r2_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 3);
        RunSWorksheetDefKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1) O.AGR(15000 NEW 0<1k) O.AGR(15000 NEW 0<15000) O.AGCR(15000 NEW 0<0) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7) O.AGR(1k R1 1<15000)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Def_5rE_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(4, 0);
        RunSWorksheetDefKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1) O.AGR(15000 NEW 0<1k) O.AGR(15000 NEW 0<15000) O.AGCR(15000 NEW 0<0) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7) O.AGR(1k R1 1<15000)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Def_21r2_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 19);
        RunSWorksheetDefKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1) O.AGR(15000 NEW 0<1k) O.AGR(15000 NEW 0<15000) O.AGCR(15000 NEW 0<0) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7) O.AGR(1k R1 1<15000)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Def_21rE_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunSWorksheetDefKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1) O.AGR(15000 NEW 0<1k) O.AGR(15000 NEW 0<15000) O.AGCR(15000 NEW 0<0) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7) O.AGR(1k R1 1<15000)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_List_Both_5r2_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 3);
        RunSListBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) O.AGR(1k R1 1<1k) O.AGR(15000 NEW 0<1k) O.AGR(2k R2 2<15000) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_List_Both_5rE_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(4, 0);
        RunSListBothKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) O.AGR(1k R1 1<1k) O.AGR(15000 NEW 0<1k) O.AGR(2k R2 2<15000) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_List_Both_21r2_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 19);
        RunSListBothKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) O.AGR(1k R1 1<1k) O.AGR(15000 NEW 0<1k) O.AGR(2k R2 2<15000) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_List_Both_21rE_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunSListBothKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) O.AGR(1k R1 1<1k) O.AGR(15000 NEW 0<1k) O.AGR(2k R2 2<15000) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_List_Def_5r2_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 3);
        RunSListDefKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1) O.AGR(15000 NEW 0<1k) O.AGR(15000 NEW 0<15000) O.AGCR(15000 NEW 0<0) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7) O.AGR(1k R1 1<15000)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_List_Def_5rE_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(4, 0);
        RunSListDefKey(5, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=5');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1) O.AGR(15000 NEW 0<1k) O.AGR(15000 NEW 0<15000) O.AGCR(15000 NEW 0<0) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=5 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7) O.AGR(1k R1 1<15000)');
        Observer.Expect('close stored', 'n=4 h=5 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_List_Def_21r2_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 19);
        RunSListDefKey(2, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1) O.AGR(15000 NEW 0<1k) O.AGR(15000 NEW 0<15000) O.AGCR(15000 NEW 0<0) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7) O.AGR(1k R1 1<15000)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_List_Def_21rE_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(20, 0);
        RunSListDefKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) T.INS(15000 NEW 0) L.V.end(15000 NEW) a(15000 NEW 0<0) a(2k R2 2<15000) a(3k R3 3<2k) a(15000 NEW 0<3k) a(1k R1 1<15000) a(15000 NEW 0<1k) a(15000 NEW 0<15000) c(15000 NEW 0<15000) A(2<1) C(2<1) O.AGR(15000 NEW 0<1k) O.AGR(15000 NEW 0<15000) O.AGCR(15000 NEW 0<0) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW 7)');
        Observer.Expect('qty stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=4 h=21 H1/15000:NEW:0 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW 7) T.MOD(15000 NEW 7) O.AGR(1k R1 1<15000)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Both_21rE_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 0);
        RunSWorksheetBothKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) C(1<1) O.AGR(1k R1 1<1k) O.AGR(2k R2 2<1k) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(1<1) B.AGCR(1<1)');
        Observer.Expect('item stored', 'n=3 h=21');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW 7)');
        Observer.Expect('qty stored', 'n=3 h=21');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=21');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 7) T.INS(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Both_21rE_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(20, 0);
        RunSWorksheetBothKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(2k R2 2<0) a(3k R3 3<2k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000) O.AGR(1k R1 1<1k) O.AGR(2k R2 2<1k) O.AGR(3k R3 3<2k) O.AGR(1k R1 1<3k) O.AGR(1k R1 1<1k) O.AGCR(1k R1 1<1k) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=3 h=21 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Def_21rE_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 0);
        RunSWorksheetDefKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(1k R1 1<3k) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0)');
        Observer.Expect('item stored', 'n=3 h=21');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=3 h=21');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=21');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(4k  7) T.INS(4k  7)');
        Observer.Expect('close stored', 'n=4 h=21 H1/40000::7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Worksheet_Def_21rE_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(20, 0);
        RunSWorksheetDefKey(21, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000) A(2<1) C(2<1) B.AGR(2<1) B.AGCR(2<1)');
        Observer.Expect('item stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=21 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=3 h=21 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_21_2_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 19);
        RunWWorksheetBothKey(2, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=21');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_21_21_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 0);
        RunWWorksheetBothKey(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=21');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_39_2_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 37);
        RunWWorksheetBothKey(2, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=39');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=39');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=39');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=39 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_39_19_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(18, 20);
        RunWWorksheetBothKey(19, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=39');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=39');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=39');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=39 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_39_20_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(19, 19);
        RunWWorksheetBothKey(20, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=39');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=39');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=39');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=39 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_39_22_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(21, 17);
        RunWWorksheetBothKey(22, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=39');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H1 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(H1 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=39');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=39');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=39 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_39_23_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 16);
        RunWWorksheetBothKey(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=39');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=39');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=39');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=39 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_39_39_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(38, 0);
        RunWWorksheetBothKey(39, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=39');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(H1 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=39');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=39');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=39 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_40_2_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 38);
        RunWWorksheetBothKey(2, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=40');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=40');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=40');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=40 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_40_20_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(19, 20);
        RunWWorksheetBothKey(20, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=40');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=40');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=40');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=40 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_40_21_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 19);
        RunWWorksheetBothKey(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=40');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=40');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=40');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=40 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_40_22_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(21, 18);
        RunWWorksheetBothKey(22, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=40');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H1 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=40');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=40');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=40 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_40_23_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 17);
        RunWWorksheetBothKey(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=40');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=40');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=40');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=40 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_40_40_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(39, 0);
        RunWWorksheetBothKey(40, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=40');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=40');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=40');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=40 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_41_2_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 39);
        RunWWorksheetBothKey(2, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_41_21_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 20);
        RunWWorksheetBothKey(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_41_22_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(21, 19);
        RunWWorksheetBothKey(22, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_41_23_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 18);
        RunWWorksheetBothKey(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_41_41_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(40, 0);
        RunWWorksheetBothKey(41, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(H1 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_2_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 43);
        RunWWorksheetBothKey(2, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_20_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(19, 25);
        RunWWorksheetBothKey(20, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_21_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 24);
        RunWWorksheetBothKey(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_22_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(21, 23);
        RunWWorksheetBothKey(22, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_23_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 22);
        RunWWorksheetBothKey(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_25_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(24, 20);
        RunWWorksheetBothKey(25, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_26_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(25, 19);
        RunWWorksheetBothKey(26, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_45_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(44, 0);
        RunWWorksheetBothKey(45, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A144 1<1) A(A143 1<1) A(A142 1<1) A(A141 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(H1 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(H1 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_2_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 58);
        RunWWorksheetBothKey(2, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_22_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(21, 38);
        RunWWorksheetBothKey(22, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_23_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 37);
        RunWWorksheetBothKey(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_40_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(39, 20);
        RunWWorksheetBothKey(40, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_41_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(40, 19);
        RunWWorksheetBothKey(41, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_60_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(59, 0);
        RunWWorksheetBothKey(60, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A159 1<1) A(A158 1<1) A(A157 1<1) A(A156 1<1) A(A155 1<1) A(A154 1<1) A(A153 1<1) A(A152 1<1) A(A151 1<1) A(A150 1<1) A(A149 1<1) A(A148 1<1) A(A147 1<1) A(A146 1<1) A(A145 1<1) A(A144 1<1) A(A143 1<1) A(A142 1<1) A(A141 1<1) A(A140 1<1) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_23_Next()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 22);
        RunWWorksheetBothNext(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_45_45_Last()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(44, 0);
        RunWWorksheetBothLast(45, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A144 1<1) A(A143 1<1) A(A142 1<1) A(A141 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(H1 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(H1 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=45');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_23_Next()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 37);
        RunWWorksheetBothNext(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_60_Last()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(59, 0);
        RunWWorksheetBothLast(60, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A159 1<1) A(A158 1<1) A(A157 1<1) A(A156 1<1) A(A155 1<1) A(A154 1<1) A(A153 1<1) A(A152 1<1) A(A151 1<1) A(A150 1<1) A(A149 1<1) A(A148 1<1) A(A147 1<1) A(A146 1<1) A(A145 1<1) A(A144 1<1) A(A143 1<1) A(A142 1<1) A(A141 1<1) A(A140 1<1) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_41_2_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 39);
        RunWListBothKey(2, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_41_23_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 18);
        RunWListBothKey(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_41_22_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(21, 19);
        RunWListBothKey(22, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_41_41_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(40, 0);
        RunWListBothKey(41, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(H1 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_60_2_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 58);
        RunWListBothKey(2, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_60_23_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 37);
        RunWListBothKey(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_60_41_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(40, 19);
        RunWListBothKey(41, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_60_60_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(59, 0);
        RunWListBothKey(60, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A159 1<1) A(A158 1<1) A(A157 1<1) A(A156 1<1) A(A155 1<1) A(A154 1<1) A(A153 1<1) A(A152 1<1) A(A151 1<1) A(A150 1<1) A(A149 1<1) A(A148 1<1) A(A147 1<1) A(A146 1<1) A(A145 1<1) A(A144 1<1) A(A143 1<1) A(A142 1<1) A(A141 1<1) A(A140 1<1) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_60_60_Last()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(59, 0);
        RunWListBothLast(60, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A159 1<1) A(A158 1<1) A(A157 1<1) A(A156 1<1) A(A155 1<1) A(A154 1<1) A(A153 1<1) A(A152 1<1) A(A151 1<1) A(A150 1<1) A(A149 1<1) A(A148 1<1) A(A147 1<1) A(A146 1<1) A(A145 1<1) A(A144 1<1) A(A143 1<1) A(A142 1<1) A(A141 1<1) A(A140 1<1) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_45rE_Key_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        AddHeads(44, 0);
        RunWorksheetBothKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1)');
        Observer.Expect('item stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW 7)');
        Observer.Expect('qty stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 7) T.INS(15000 NEW 7)');
        Observer.Expect('close stored', 'n=4 h=45 H1/15000:NEW:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_Worksheet_Both_45rE_Key_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(44, 0);
        RunWorksheetBothKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(2k R2 2<0) a(3k R3 3<2k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=3 h=45 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure L_List_Both_45rE_Key_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(44, 0);
        RunListBothKey(45, 1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=45');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(1<2) A(1<1) A(1<1) A(1<1) A(1<1) A(2<1) A(2<2) C(2<1) a(2k R2 2<0) a(3k R3 3<2k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=45 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=3 h=45 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_41_21_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 20);
        RunWListBothKey(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_60_21_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 39);
        RunWListBothKey(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_39_21_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 18);
        RunWWorksheetBothKey(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=39');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=39');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=39');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=39 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_21_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 39);
        RunWWorksheetBothKey(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_21_21_Next()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 0);
        RunWWorksheetBothNext(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=21');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_21_21_Last()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(20, 0);
        RunWWorksheetBothLast(21, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=21');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(A102 1<1) A(A101 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=21');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=21');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=21 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_41_23_Next()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 18);
        RunWListBothNext(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_41_23_Next()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(22, 18);
        RunWWorksheetBothNext(23, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=41');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H1 1<1) A(A122 1<1) A(A121 1<1) A(A120 1<1) A(A119 1<1) A(A118 1<1) A(A117 1<1) A(A116 1<1) A(A115 1<1) A(A114 1<1) A(A113 1<1) A(A112 1<1) A(A111 1<1) A(A110 1<1) A(A109 1<1) A(A108 1<1) A(A107 1<1) A(A106 1<1) A(A105 1<1) A(A104 1<1) A(A103 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=41');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=41');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=41 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_60_41_Next()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(40, 19);
        RunWListBothNext(41, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_41_Next()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(40, 19);
        RunWWorksheetBothNext(41, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H119 1<1) A(H1 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(A121 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_List_60_42_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(41, 18);
        RunWListBothKey(42, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H1 1<1) A(A141 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure W_Worksheet_60_42_Key()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(41, 18);
        RunWWorksheetBothKey(42, 1, 1, 1, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=60');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) A(H1 1<1) A(H101 1<1) A(H102 1<1) A(H103 1<1) A(H104 1<1) A(H105 1<1) A(H106 1<1) A(H107 1<1) A(H108 1<1) A(H109 1<1) A(H110 1<1) A(H111 1<1) A(H112 1<1) A(H113 1<1) A(H114 1<1) A(H115 1<1) A(H116 1<1) A(H117 1<1) A(H118 1<1) A(H1 1<1) A(A141 1<1) A(A140 1<1) A(A139 1<1) A(A138 1<1) A(A137 1<1) A(A136 1<1) A(A135 1<1) A(A134 1<1) A(A133 1<1) A(A132 1<1) A(A131 1<1) A(A130 1<1) A(A129 1<1) A(A128 1<1) A(A127 1<1) A(A126 1<1) A(A125 1<1) A(A124 1<1) A(A123 1<1) A(A122 1<1) A(H1 1<1) A(H1 1<1) C(H1 1<1)');
        Observer.Expect('item stored', 'n=3 h=60');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=60');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW 0) T.INS(15000 NEW 0)');
        Observer.Expect('close stored', 'n=4 h=60 H1/15000:NEW:0');
        Observer.Verify();
    end;

    local procedure Initialize(Rows: Integer; SaveArg: Boolean; Flags: Text)
    var
        Head: Record "NPX R2 Head";
        Line: Record "NPX R2 Line";
        i: Integer;
    begin
        Clear(Observer);
        Line.DeleteAll(false);
        Head.DeleteAll(false);
        Head."No." := 'H1';
        Head.Total := 1;
        Head.Insert(false);
        for i := 1 to Rows do begin
            Line.Init();
            Line."Doc No." := 'H1';
            Line."Line No." := i * 10000;
            Line.Item := 'R' + Format(i);
            Line.Qty := i;
            Line.Insert(false);
        end;
        Log.Setup(SaveArg, Flags);
    end;

    local procedure Stored(): Text
    var
        Head: Record "NPX R2 Head";
        Line: Record "NPX R2 Line";
        Result: Text;
        N: Integer;
    begin
        Result := 'n=' + Format(Line.Count()) + ' h=' + Format(Head.Count());
        if Line.FindSet() then
            repeat
                N := Line."Line No." div 10000;
                if (Line."Doc No." <> 'H1') or (Line."Line No." mod 10000 <> 0) or (Line.Item <> 'R' + Format(N)) or (Line.Qty <> N) then
                    Result += ' ' + Line."Doc No." + '/' + Format(Line."Line No.", 0, 9) + ':' + Line.Item + ':' + Format(Line.Qty);
            until Line.Next() = 0;
        if Head.FindSet() then
            repeat
                if Head.Total <> 1 then
                    Result += ' ' + Head."No." + ':t=' + Format(Head.Total);
            until Head.Next() = 0;
        exit(Result);
    end;

    local procedure ObserveStep(Step: Text; Succeeded: Boolean)
    begin
        Observer.Observe(Step + ' ok', Format(Succeeded, 0, 9));
        if not Succeeded then
            Observer.ObserveError(Step);
        Observer.Observe(Step + ' log', Short(Log.Take()));
        Observer.Observe(Step + ' stored', Stored());
    end;

    local procedure AddHeads(Before: Integer; After: Integer)
    var
        Head: Record "NPX R2 Head";
        i: Integer;
    begin
        for i := 1 to Before do
            AddHead('A' + Format(100 + i));
        for i := 1 to After do
            AddHead('H' + Format(100 + i));
    end;

    local procedure AddHead(No: Code[20])
    var
        Head: Record "NPX R2 Head";
    begin
        Head."No." := No;
        Head.Total := 1;
        Head.Insert(false);
    end;

    [TryFunction]
    local procedure TryNewListBothKey(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemListBothKey(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyListBothKey(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownListBothKey(var Host: TestPage "NPX R3 A ListBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseListBothKey(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Close();
    end;

    local procedure RunListBothKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A ListBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewListBothKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemListBothKey(Host));
            ObserveStep('item read', TryShownListBothKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyListBothKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownListBothKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseListBothKey(Host));
    end;

    [TryFunction]
    local procedure TryNewListBothLast(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemListBothLast(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyListBothLast(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownListBothLast(var Host: TestPage "NPX R3 A ListBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseListBothLast(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Close();
    end;

    local procedure RunListBothLast(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A ListBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.Last();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewListBothLast(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemListBothLast(Host));
            ObserveStep('item read', TryShownListBothLast(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyListBothLast(Host));
            Shown := '';
            ObserveStep('last read', TryShownListBothLast(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseListBothLast(Host));
    end;

    [TryFunction]
    local procedure TryNewListDefKey(var Host: TestPage "NPX R3 A ListDef")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemListDefKey(var Host: TestPage "NPX R3 A ListDef")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyListDefKey(var Host: TestPage "NPX R3 A ListDef")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownListDefKey(var Host: TestPage "NPX R3 A ListDef"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseListDefKey(var Host: TestPage "NPX R3 A ListDef")
    begin
        Host.Close();
    end;

    local procedure RunListDefKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A ListDef";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewListDefKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemListDefKey(Host));
            ObserveStep('item read', TryShownListDefKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyListDefKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownListDefKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseListDefKey(Host));
    end;

    [TryFunction]
    local procedure TryNewListDefLast(var Host: TestPage "NPX R3 A ListDef")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemListDefLast(var Host: TestPage "NPX R3 A ListDef")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyListDefLast(var Host: TestPage "NPX R3 A ListDef")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownListDefLast(var Host: TestPage "NPX R3 A ListDef"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseListDefLast(var Host: TestPage "NPX R3 A ListDef")
    begin
        Host.Close();
    end;

    local procedure RunListDefLast(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A ListDef";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.Last();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewListDefLast(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemListDefLast(Host));
            ObserveStep('item read', TryShownListDefLast(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyListDefLast(Host));
            Shown := '';
            ObserveStep('last read', TryShownListDefLast(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseListDefLast(Host));
    end;

    [TryFunction]
    local procedure TryNewWorksheetBothKey(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWorksheetBothKey(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWorksheetBothKey(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWorksheetBothKey(var Host: TestPage "NPX R3 A WorksheetBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWorksheetBothKey(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Close();
    end;

    local procedure RunWorksheetBothKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A WorksheetBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWorksheetBothKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWorksheetBothKey(Host));
            ObserveStep('item read', TryShownWorksheetBothKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWorksheetBothKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownWorksheetBothKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWorksheetBothKey(Host));
    end;

    [TryFunction]
    local procedure TryNewWorksheetBothNext(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWorksheetBothNext(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWorksheetBothNext(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWorksheetBothNext(var Host: TestPage "NPX R3 A WorksheetBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWorksheetBothNext(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Close();
    end;

    local procedure RunWorksheetBothNext(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A WorksheetBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        for i := 2 to HostRow do
            Host.Next();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWorksheetBothNext(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWorksheetBothNext(Host));
            ObserveStep('item read', TryShownWorksheetBothNext(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWorksheetBothNext(Host));
            Shown := '';
            ObserveStep('last read', TryShownWorksheetBothNext(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWorksheetBothNext(Host));
    end;

    [TryFunction]
    local procedure TryNewWorksheetBothLast(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWorksheetBothLast(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWorksheetBothLast(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWorksheetBothLast(var Host: TestPage "NPX R3 A WorksheetBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWorksheetBothLast(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Close();
    end;

    local procedure RunWorksheetBothLast(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A WorksheetBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.Last();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWorksheetBothLast(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWorksheetBothLast(Host));
            ObserveStep('item read', TryShownWorksheetBothLast(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWorksheetBothLast(Host));
            Shown := '';
            ObserveStep('last read', TryShownWorksheetBothLast(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWorksheetBothLast(Host));
    end;

    [TryFunction]
    local procedure TryNewWorksheetDefKey(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWorksheetDefKey(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWorksheetDefKey(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWorksheetDefKey(var Host: TestPage "NPX R3 A WorksheetDef"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWorksheetDefKey(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Close();
    end;

    local procedure RunWorksheetDefKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A WorksheetDef";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWorksheetDefKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWorksheetDefKey(Host));
            ObserveStep('item read', TryShownWorksheetDefKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWorksheetDefKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownWorksheetDefKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWorksheetDefKey(Host));
    end;

    [TryFunction]
    local procedure TryNewWorksheetDefNext(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWorksheetDefNext(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWorksheetDefNext(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWorksheetDefNext(var Host: TestPage "NPX R3 A WorksheetDef"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWorksheetDefNext(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Close();
    end;

    local procedure RunWorksheetDefNext(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A WorksheetDef";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        for i := 2 to HostRow do
            Host.Next();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWorksheetDefNext(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWorksheetDefNext(Host));
            ObserveStep('item read', TryShownWorksheetDefNext(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWorksheetDefNext(Host));
            Shown := '';
            ObserveStep('last read', TryShownWorksheetDefNext(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWorksheetDefNext(Host));
    end;

    [TryFunction]
    local procedure TryNewWorksheetDefLast(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWorksheetDefLast(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWorksheetDefLast(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWorksheetDefLast(var Host: TestPage "NPX R3 A WorksheetDef"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWorksheetDefLast(var Host: TestPage "NPX R3 A WorksheetDef")
    begin
        Host.Close();
    end;

    local procedure RunWorksheetDefLast(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 A WorksheetDef";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.Last();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWorksheetDefLast(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWorksheetDefLast(Host));
            ObserveStep('item read', TryShownWorksheetDefLast(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWorksheetDefLast(Host));
            Shown := '';
            ObserveStep('last read', TryShownWorksheetDefLast(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWorksheetDefLast(Host));
    end;

    [TryFunction]
    local procedure TryNewSListBothKey(var Host: TestPage "NPX R2 Both List")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemSListBothKey(var Host: TestPage "NPX R2 Both List")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtySListBothKey(var Host: TestPage "NPX R2 Both List")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownSListBothKey(var Host: TestPage "NPX R2 Both List"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseSListBothKey(var Host: TestPage "NPX R2 Both List")
    begin
        Host.Close();
    end;

    local procedure RunSListBothKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R2 Both List";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        for i := 2 to OtherRow do
            Host.Other.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewSListBothKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemSListBothKey(Host));
            ObserveStep('item read', TryShownSListBothKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtySListBothKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownSListBothKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseSListBothKey(Host));
    end;

    [TryFunction]
    local procedure TryNewSListDefKey(var Host: TestPage "NPX R5 SListDef")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemSListDefKey(var Host: TestPage "NPX R5 SListDef")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtySListDefKey(var Host: TestPage "NPX R5 SListDef")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownSListDefKey(var Host: TestPage "NPX R5 SListDef"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseSListDefKey(var Host: TestPage "NPX R5 SListDef")
    begin
        Host.Close();
    end;

    local procedure RunSListDefKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R5 SListDef";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        for i := 2 to OtherRow do
            Host.Other.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewSListDefKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemSListDefKey(Host));
            ObserveStep('item read', TryShownSListDefKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtySListDefKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownSListDefKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseSListDefKey(Host));
    end;

    [TryFunction]
    local procedure TryNewSWorksheetBothKey(var Host: TestPage "NPX R2 Both Worksheet")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemSWorksheetBothKey(var Host: TestPage "NPX R2 Both Worksheet")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtySWorksheetBothKey(var Host: TestPage "NPX R2 Both Worksheet")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownSWorksheetBothKey(var Host: TestPage "NPX R2 Both Worksheet"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseSWorksheetBothKey(var Host: TestPage "NPX R2 Both Worksheet")
    begin
        Host.Close();
    end;

    local procedure RunSWorksheetBothKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R2 Both Worksheet";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        for i := 2 to OtherRow do
            Host.Other.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewSWorksheetBothKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemSWorksheetBothKey(Host));
            ObserveStep('item read', TryShownSWorksheetBothKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtySWorksheetBothKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownSWorksheetBothKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseSWorksheetBothKey(Host));
    end;

    [TryFunction]
    local procedure TryNewSWorksheetDefKey(var Host: TestPage "NPX R5 SWorksheetDef")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemSWorksheetDefKey(var Host: TestPage "NPX R5 SWorksheetDef")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtySWorksheetDefKey(var Host: TestPage "NPX R5 SWorksheetDef")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownSWorksheetDefKey(var Host: TestPage "NPX R5 SWorksheetDef"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseSWorksheetDefKey(var Host: TestPage "NPX R5 SWorksheetDef")
    begin
        Host.Close();
    end;

    local procedure RunSWorksheetDefKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R5 SWorksheetDef";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        for i := 2 to OtherRow do
            Host.Other.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewSWorksheetDefKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemSWorksheetDefKey(Host));
            ObserveStep('item read', TryShownSWorksheetDefKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtySWorksheetDefKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownSWorksheetDefKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseSWorksheetDefKey(Host));
    end;

    [TryFunction]
    local procedure TryNewWListBothKey(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWListBothKey(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWListBothKey(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWListBothKey(var Host: TestPage "NPX R5 W ListBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWListBothKey(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Close();
    end;

    local procedure RunWListBothKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R5 W ListBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWListBothKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWListBothKey(Host));
            ObserveStep('item read', TryShownWListBothKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWListBothKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownWListBothKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWListBothKey(Host));
    end;

    [TryFunction]
    local procedure TryNewWListBothNext(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWListBothNext(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWListBothNext(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWListBothNext(var Host: TestPage "NPX R5 W ListBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWListBothNext(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Close();
    end;

    local procedure RunWListBothNext(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R5 W ListBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        for i := 2 to HostRow do
            Host.Next();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWListBothNext(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWListBothNext(Host));
            ObserveStep('item read', TryShownWListBothNext(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWListBothNext(Host));
            Shown := '';
            ObserveStep('last read', TryShownWListBothNext(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWListBothNext(Host));
    end;

    [TryFunction]
    local procedure TryNewWListBothLast(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWListBothLast(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWListBothLast(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWListBothLast(var Host: TestPage "NPX R5 W ListBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWListBothLast(var Host: TestPage "NPX R5 W ListBoth")
    begin
        Host.Close();
    end;

    local procedure RunWListBothLast(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R5 W ListBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.Last();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWListBothLast(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWListBothLast(Host));
            ObserveStep('item read', TryShownWListBothLast(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWListBothLast(Host));
            Shown := '';
            ObserveStep('last read', TryShownWListBothLast(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWListBothLast(Host));
    end;

    [TryFunction]
    local procedure TryNewWWorksheetBothKey(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWWorksheetBothKey(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWWorksheetBothKey(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWWorksheetBothKey(var Host: TestPage "NPX R5 W WorksheetBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWWorksheetBothKey(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Close();
    end;

    local procedure RunWWorksheetBothKey(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R5 W WorksheetBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWWorksheetBothKey(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWWorksheetBothKey(Host));
            ObserveStep('item read', TryShownWWorksheetBothKey(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWWorksheetBothKey(Host));
            Shown := '';
            ObserveStep('last read', TryShownWWorksheetBothKey(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWWorksheetBothKey(Host));
    end;

    [TryFunction]
    local procedure TryNewWWorksheetBothNext(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWWorksheetBothNext(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWWorksheetBothNext(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWWorksheetBothNext(var Host: TestPage "NPX R5 W WorksheetBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWWorksheetBothNext(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Close();
    end;

    local procedure RunWWorksheetBothNext(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R5 W WorksheetBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        for i := 2 to HostRow do
            Host.Next();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWWorksheetBothNext(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWWorksheetBothNext(Host));
            ObserveStep('item read', TryShownWWorksheetBothNext(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWWorksheetBothNext(Host));
            Shown := '';
            ObserveStep('last read', TryShownWWorksheetBothNext(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWWorksheetBothNext(Host));
    end;

    [TryFunction]
    local procedure TryNewWWorksheetBothLast(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWWorksheetBothLast(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWWorksheetBothLast(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWWorksheetBothLast(var Host: TestPage "NPX R5 W WorksheetBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWWorksheetBothLast(var Host: TestPage "NPX R5 W WorksheetBoth")
    begin
        Host.Close();
    end;

    local procedure RunWWorksheetBothLast(HostRow: Integer; Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R5 W WorksheetBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.Last();
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWWorksheetBothLast(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWWorksheetBothLast(Host));
            ObserveStep('item read', TryShownWWorksheetBothLast(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWWorksheetBothLast(Host));
            Shown := '';
            ObserveStep('last read', TryShownWWorksheetBothLast(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWWorksheetBothLast(Host));
    end;

    local procedure Short(Line: Text): Text
    begin
        // The measured app shortened each log line, so that Business Central does not cut a test's message.
        exit(Line.Replace('L.AGR(', 'a(').Replace('L.AGCR(', 'c(').Replace('H.AGR(', 'A(').Replace('H.AGCR(', 'C(').Replace(' q=', ' ').Replace(' x.t=', '<').Replace(' x=', '<').Replace('t=', '').Replace('0000', 'k'));
    end;
}
