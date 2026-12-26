// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowHostCountsObjects.al,
// NewPartRowHostRowsObjects.al, NewPartRowMatrixObjects.al and NewPartRowReview2Objects.al.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// OnInsertRecord returns false beside a second part without UpdatePropagation = Both. Cells: D_<second part with (Agcr) or
// without (NoAgcr) OnAfterGetCurrRecord>_<host type>_<rows of the updated part><row New() is called on>_<UT, UF: Update
// argument>_<Same, Chg: host row>.
// Probe: values from Business Central 28.5, measured with a standalone test app of the same pages and steps, two runs with
// equal values. BC 27.5 and 29.0: these files are compiled only, not measured. Log lines are shortened (Short).
// BC versions: 27, 28, 29

codeunit 57107 "NPR Refused Counts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NPX R2 Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure D_Agcr_Card_0None_UT_Same()
    begin
        Initialize(0, true, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=0 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(2k NEW 0) L.V.end(2k NEW) c(0  0<0) c(0  0<0) c(0  0<0)');
        Observer.Expect('item stored', 'n=0 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=0 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=0 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=0 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(1k  7)');
        Observer.Expect('close stored', 'n=0 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_0None_UT_Chg()
    begin
        Initialize(0, true, 'ITEM HOST DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=0 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(2k NEW 0) L.V.end(2k NEW) c(0  0<0) c(0  0<0) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(1k  7)');
        Observer.Expect('close stored', 'n=0 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_0None_UF_Same()
    begin
        Initialize(0, false, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=0 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) c(0  0<0) c(0  0<0) c(0  0<0)');
        Observer.Expect('item stored', 'n=0 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=0 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=0 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=0 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(1k  7)');
        Observer.Expect('close stored', 'n=0 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_0None_UF_Chg()
    begin
        Initialize(0, false, 'ITEM HOST DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=0 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) c(0  0<0) c(0  0<0) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(1k  7)');
        Observer.Expect('close stored', 'n=0 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_2Last_UT_Same()
    begin
        Initialize(2, true, 'ITEM DENY');
        RunAgcrCard(2, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=2 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(3k NEW 0) L.V.end(3k NEW) a(2k R2 2<0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<3k)');
        Observer.Expect('item stored', 'n=2 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=2 h=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=2 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=2 h=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=2 h=1 H1/20000:R2:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_2Last_UT_Chg()
    begin
        Initialize(2, true, 'ITEM HOST DENY');
        RunAgcrCard(2, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=2 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(3k NEW 0) L.V.end(3k NEW) a(2k R2 2<0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<3k) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=2 h=1 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_2Last_UF_Same()
    begin
        Initialize(2, false, 'ITEM DENY');
        RunAgcrCard(2, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=2 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(2k R2 2<0) a(2k R2 2<2k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<2k) c(0  0<0)');
        Observer.Expect('item stored', 'n=2 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=2 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=2 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=2 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(3k  7)');
        Observer.Expect('close stored', 'n=2 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_2Last_UF_Chg()
    begin
        Initialize(2, false, 'ITEM HOST DENY');
        RunAgcrCard(2, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=2 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(2k R2 2<0) a(2k R2 2<2k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<2k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(3k  7)');
        Observer.Expect('close stored', 'n=2 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_2First_UT_Same()
    begin
        Initialize(2, true, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=2 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=2 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=2 h=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=2 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=2 h=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=2 h=1 H1/20000:R2:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_2First_UF_Same()
    begin
        Initialize(2, false, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=2 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(1k R1 1<2k) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0)');
        Observer.Expect('item stored', 'n=2 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=2 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=2 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=2 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(3k  7)');
        Observer.Expect('close stored', 'n=2 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_3Last_UT_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunAgcrCard(3, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(4k NEW 0) L.V.end(4k NEW) a(3k R3 3<0) a(2k R2 2<3k) a(1k R1 1<2k) a(3k R3 3<1k) a(3k R3 3<3k) c(3k R3 3<4k)');
        Observer.Expect('item stored', 'n=3 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=1');
        Observer.Expect('item shown', 'line=30000 item=R3 qty=3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(3k R3 7)');
        Observer.Expect('qty stored', 'n=3 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=1');
        Observer.Expect('last shown', 'line=30000 item=R3 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(3k R3 7) T.MOD(3k R3 7)');
        Observer.Expect('close stored', 'n=3 h=1 H1/30000:R3:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_3Last_UT_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunAgcrCard(3, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(4k NEW 0) L.V.end(4k NEW) a(3k R3 3<0) a(2k R2 2<3k) a(1k R1 1<2k) a(3k R3 3<1k) a(3k R3 3<3k) c(3k R3 3<4k) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=3 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=30000 item=R3 qty=3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(3k R3 7)');
        Observer.Expect('qty stored', 'n=3 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=30000 item=R3 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(3k R3 7) T.MOD(3k R3 7)');
        Observer.Expect('close stored', 'n=3 h=1 H1/30000:R3:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_3Last_UF_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunAgcrCard(3, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(3k R3 3<0) a(3k R3 3<3k) a(2k R2 2<3k) a(1k R1 1<2k) a(3k R3 3<1k) a(3k R3 3<3k) c(3k R3 3<3k) c(0  0<0)');
        Observer.Expect('item stored', 'n=3 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=3 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(4k  7)');
        Observer.Expect('close stored', 'n=3 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_3Last_UF_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunAgcrCard(3, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(3k R3 3<0) a(3k R3 3<3k) a(2k R2 2<3k) a(1k R1 1<2k) a(3k R3 3<1k) a(3k R3 3<3k) c(3k R3 3<3k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=3 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=3 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(4k  7)');
        Observer.Expect('close stored', 'n=3 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_3First_UT_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=3 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=3 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=3 h=1 H1/20000:R2:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_3First_UF_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=3 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(1k R1 1<3k) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0)');
        Observer.Expect('item stored', 'n=3 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=3 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=3 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=3 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(4k  7)');
        Observer.Expect('close stored', 'n=3 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20Last_UT_Same()
    begin
        Initialize(20, true, 'ITEM DENY');
        RunAgcrCard(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(21k NEW 0) L.V.end(21k NEW) a(2k0 R20 20<0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<21k)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=200000 item=R20 qty=20');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k0 R20 7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=200000 item=R20 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k0 R20 7) T.MOD(2k0 R20 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/200000:R20:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20Last_UT_Chg()
    begin
        Initialize(20, true, 'ITEM HOST DENY');
        RunAgcrCard(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(21k NEW 0) L.V.end(21k NEW) a(2k0 R20 20<0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<21k) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=200000 item=R20 qty=20');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k0 R20 7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=200000 item=R20 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k0 R20 7) T.MOD(2k0 R20 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/200000:R20:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20Last_UF_Same()
    begin
        Initialize(20, false, 'ITEM DENY');
        RunAgcrCard(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(2k0 R20 20<0) a(2k0 R20 20<2k0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<2k0) c(0  0<0)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20Last_UF_Chg()
    begin
        Initialize(20, false, 'ITEM HOST DENY');
        RunAgcrCard(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(2k0 R20 20<0) a(2k0 R20 20<2k0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<2k0) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20First_UT_Same()
    begin
        Initialize(20, true, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(2k R2 2<2k0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/20000:R2:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20First_UF_Same()
    begin
        Initialize(20, false, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k R1 1<2k0) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_21Last_UT_Same()
    begin
        Initialize(21, true, 'ITEM DENY');
        RunAgcrCard(21, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(22k NEW 0) L.V.end(22k NEW) a(21k R21 21<0) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(21k R21 21<1k) a(21k R21 21<21k) c(21k R21 21<22k)');
        Observer.Expect('item stored', 'n=21 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1');
        Observer.Expect('item shown', 'line=210000 item=R21 qty=21');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(21k R21 7)');
        Observer.Expect('qty stored', 'n=21 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1');
        Observer.Expect('last shown', 'line=210000 item=R21 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(21k R21 7) T.MOD(21k R21 7)');
        Observer.Expect('close stored', 'n=21 h=1 H1/210000:R21:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_21Last_UT_Chg()
    begin
        Initialize(21, true, 'ITEM HOST DENY');
        RunAgcrCard(21, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(22k NEW 0) L.V.end(22k NEW) a(21k R21 21<0) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(21k R21 21<1k) a(21k R21 21<21k) c(21k R21 21<22k) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=210000 item=R21 qty=21');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(21k R21 7)');
        Observer.Expect('qty stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=210000 item=R21 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(21k R21 7) T.MOD(21k R21 7)');
        Observer.Expect('close stored', 'n=21 h=1 H1/210000:R21:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_21Last_UF_Same()
    begin
        Initialize(21, false, 'ITEM DENY');
        RunAgcrCard(21, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(21k R21 21<0) a(21k R21 21<21k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(21k R21 21<1k) a(21k R21 21<21k) c(21k R21 21<21k) c(0  0<0)');
        Observer.Expect('item stored', 'n=21 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=21 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(22k  7)');
        Observer.Expect('close stored', 'n=21 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_21Last_UF_Chg()
    begin
        Initialize(21, false, 'ITEM HOST DENY');
        RunAgcrCard(21, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(21k R21 21<0) a(21k R21 21<21k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(21k R21 21<1k) a(21k R21 21<21k) c(21k R21 21<21k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(22k  7)');
        Observer.Expect('close stored', 'n=21 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_21First_UT_Same()
    begin
        Initialize(21, true, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'a(2k0 R20 20<1k) a(21k R21 21<2k0) c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(21k R21 21<2k0) a(2k R2 2<21k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=21 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=21 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=21 h=1 H1/20000:R2:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_21First_UF_Same()
    begin
        Initialize(21, false, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'a(2k0 R20 20<1k) a(21k R21 21<2k0) c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k R1 1<2k0) a(2k0 R20 20<1k) a(21k R21 21<2k0) a(1k R1 1<21k) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0)');
        Observer.Expect('item stored', 'n=21 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=21 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(22k  7)');
        Observer.Expect('close stored', 'n=21 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_45Last_UT_Same()
    begin
        Initialize(45, true, 'ITEM DENY');
        RunAgcrCard(45, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(46k NEW 0) L.V.end(46k NEW) a(45k R45 45<0) a(44k R44 44<45k) a(43k R43 43<44k) a(42k R42 42<43k) a(41k R41 41<42k) a(4k0 R40 40<41k) a(39k R39 39<4k0) a(38k R38 38<39k) a(37k R37 37<38k) a(36k R36 36<37k) a(35k R35 35<36k) a(34k R34 34<35k) a(33k R33 33<34k) a(32k R32 32<33k) a(31k R31 31<32k) a(3k0 R30 30<31k) a(29k R29 29<3k0) a(28k R28 28<29k) a(27k R27 27<28k) a(26k R26 26<27k) a(25k R25 25<26k) a(45k R45 45<25k) a(25k R25 25<45k) a(24k R24 24<25k) a(23k R23 23<24k) a(22k R22 22<23k) a(21k R21 21<22k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(45k R45 45<5k) a(5k R5 5<45k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(45k R45 45<1k) a(45k R45 45<45k) c(45k R45 45<46k)');
        Observer.Expect('item stored', 'n=45 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1');
        Observer.Expect('item shown', 'line=450000 item=R45 qty=45');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(45k R45 7)');
        Observer.Expect('qty stored', 'n=45 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1');
        Observer.Expect('last shown', 'line=450000 item=R45 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(45k R45 7) T.MOD(45k R45 7)');
        Observer.Expect('close stored', 'n=45 h=1 H1/450000:R45:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_45Last_UT_Chg()
    begin
        Initialize(45, true, 'ITEM HOST DENY');
        RunAgcrCard(45, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(46k NEW 0) L.V.end(46k NEW) a(45k R45 45<0) a(44k R44 44<45k) a(43k R43 43<44k) a(42k R42 42<43k) a(41k R41 41<42k) a(4k0 R40 40<41k) a(39k R39 39<4k0) a(38k R38 38<39k) a(37k R37 37<38k) a(36k R36 36<37k) a(35k R35 35<36k) a(34k R34 34<35k) a(33k R33 33<34k) a(32k R32 32<33k) a(31k R31 31<32k) a(3k0 R30 30<31k) a(29k R29 29<3k0) a(28k R28 28<29k) a(27k R27 27<28k) a(26k R26 26<27k) a(25k R25 25<26k) a(45k R45 45<25k) a(25k R25 25<45k) a(24k R24 24<25k) a(23k R23 23<24k) a(22k R22 22<23k) a(21k R21 21<22k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(45k R45 45<5k) a(5k R5 5<45k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(45k R45 45<1k) a(45k R45 45<45k) c(45k R45 45<46k) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=450000 item=R45 qty=45');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(45k R45 7)');
        Observer.Expect('qty stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=450000 item=R45 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(45k R45 7) T.MOD(45k R45 7)');
        Observer.Expect('close stored', 'n=45 h=1 H1/450000:R45:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_45Last_UF_Same()
    begin
        Initialize(45, false, 'ITEM DENY');
        RunAgcrCard(45, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(45k R45 45<0) a(45k R45 45<45k) a(44k R44 44<45k) a(43k R43 43<44k) a(42k R42 42<43k) a(41k R41 41<42k) a(4k0 R40 40<41k) a(39k R39 39<4k0) a(38k R38 38<39k) a(37k R37 37<38k) a(36k R36 36<37k) a(35k R35 35<36k) a(34k R34 34<35k) a(33k R33 33<34k) a(32k R32 32<33k) a(31k R31 31<32k) a(3k0 R30 30<31k) a(29k R29 29<3k0) a(28k R28 28<29k) a(27k R27 27<28k) a(26k R26 26<27k) a(25k R25 25<26k) a(45k R45 45<25k) a(25k R25 25<45k) a(24k R24 24<25k) a(23k R23 23<24k) a(22k R22 22<23k) a(21k R21 21<22k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(45k R45 45<5k) a(5k R5 5<45k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(45k R45 45<1k) a(45k R45 45<45k) c(45k R45 45<45k) c(0  0<0)');
        Observer.Expect('item stored', 'n=45 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=45 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(46k  7)');
        Observer.Expect('close stored', 'n=45 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_45Last_UF_Chg()
    begin
        Initialize(45, false, 'ITEM HOST DENY');
        RunAgcrCard(45, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(45k R45 45<0) a(45k R45 45<45k) a(44k R44 44<45k) a(43k R43 43<44k) a(42k R42 42<43k) a(41k R41 41<42k) a(4k0 R40 40<41k) a(39k R39 39<4k0) a(38k R38 38<39k) a(37k R37 37<38k) a(36k R36 36<37k) a(35k R35 35<36k) a(34k R34 34<35k) a(33k R33 33<34k) a(32k R32 32<33k) a(31k R31 31<32k) a(3k0 R30 30<31k) a(29k R29 29<3k0) a(28k R28 28<29k) a(27k R27 27<28k) a(26k R26 26<27k) a(25k R25 25<26k) a(45k R45 45<25k) a(25k R25 25<45k) a(24k R24 24<25k) a(23k R23 23<24k) a(22k R22 22<23k) a(21k R21 21<22k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(45k R45 45<5k) a(5k R5 5<45k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(45k R45 45<1k) a(45k R45 45<45k) c(45k R45 45<45k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(46k  7)');
        Observer.Expect('close stored', 'n=45 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_45First_UT_Same()
    begin
        Initialize(45, true, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'a(2k0 R20 20<1k) a(21k R21 21<2k0) a(22k R22 22<21k) a(23k R23 23<22k) a(24k R24 24<23k) a(25k R25 25<24k) a(26k R26 26<25k) a(27k R27 27<26k) a(28k R28 28<27k) a(29k R29 29<28k) a(3k0 R30 30<29k) a(31k R31 31<3k0) a(32k R32 32<31k) a(33k R33 33<32k) a(34k R34 34<33k) a(35k R35 35<34k) a(36k R36 36<35k) a(37k R37 37<36k) a(38k R38 38<37k) a(39k R39 39<38k) a(4k0 R40 40<39k) c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(21k R21 21<2k0) a(2k R2 2<21k) a(1k R1 1<2k) a(2k R2 2<1k) a(21k R21 21<2k) a(22k R22 22<21k) a(23k R23 23<22k) a(24k R24 24<23k) a(25k R25 25<24k) a(26k R26 26<25k) a(27k R27 27<26k) a(28k R28 28<27k) a(29k R29 29<28k) a(3k0 R30 30<29k) a(31k R31 31<3k0) a(32k R32 32<31k) a(33k R33 33<32k) a(34k R34 34<33k) a(35k R35 35<34k) a(36k R36 36<35k) a(37k R37 37<36k) a(38k R38 38<37k) a(39k R39 39<38k) a(4k0 R40 40<39k) a(41k R41 41<4k0) a(2k R2 2<41k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=45 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=45 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=45 h=1 H1/20000:R2:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_45First_UF_Same()
    begin
        Initialize(45, false, 'ITEM DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'a(2k0 R20 20<1k) a(21k R21 21<2k0) a(22k R22 22<21k) a(23k R23 23<22k) a(24k R24 24<23k) a(25k R25 25<24k) a(26k R26 26<25k) a(27k R27 27<26k) a(28k R28 28<27k) a(29k R29 29<28k) a(3k0 R30 30<29k) a(31k R31 31<3k0) a(32k R32 32<31k) a(33k R33 33<32k) a(34k R34 34<33k) a(35k R35 35<34k) a(36k R36 36<35k) a(37k R37 37<36k) a(38k R38 38<37k) a(39k R39 39<38k) a(4k0 R40 40<39k) c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k R1 1<2k0) a(2k0 R20 20<1k) a(21k R21 21<2k0) a(22k R22 22<21k) a(23k R23 23<22k) a(24k R24 24<23k) a(25k R25 25<24k) a(26k R26 26<25k) a(27k R27 27<26k) a(28k R28 28<27k) a(29k R29 29<28k) a(3k0 R30 30<29k) a(31k R31 31<3k0) a(32k R32 32<31k) a(33k R33 33<32k) a(34k R34 34<33k) a(35k R35 35<34k) a(36k R36 36<35k) a(37k R37 37<36k) a(38k R38 38<37k) a(39k R39 39<38k) a(4k0 R40 40<39k) a(1k R1 1<4k0) a(1k R1 1<1k) c(1k R1 1<1k)');
        Observer.Expect('item stored', 'n=45 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(1k R1 7)');
        Observer.Expect('qty stored', 'n=45 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(1k R1 7) T.MOD(1k R1 7)');
        Observer.Expect('close stored', 'n=45 h=1 H1/10000:R1:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_21Mid_UT_Same()
    begin
        Initialize(21, true, 'ITEM DENY');
        RunAgcrCard(11, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'a(2k0 R20 20<11k) a(21k R21 21<2k0) c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(115000 NEW 0) L.V.end(115000 NEW) a(12k R12 12<0) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(21k R21 21<2k0) a(12k R12 12<21k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(12k R12 12<1k) a(12k R12 12<12k) c(12k R12 12<115000)');
        Observer.Expect('item stored', 'n=21 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1');
        Observer.Expect('item shown', 'line=120000 item=R12 qty=12');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(12k R12 7)');
        Observer.Expect('qty stored', 'n=21 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1');
        Observer.Expect('last shown', 'line=120000 item=R12 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(12k R12 7) T.MOD(12k R12 7)');
        Observer.Expect('close stored', 'n=21 h=1 H1/120000:R12:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_45Mid_UT_Same()
    begin
        Initialize(45, true, 'ITEM DENY');
        RunAgcrCard(23, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(235000 NEW 0) L.V.end(235000 NEW) a(24k R24 24<0) a(25k R25 25<24k) a(26k R26 26<25k) a(27k R27 27<26k) a(28k R28 28<27k) a(29k R29 29<28k) a(3k0 R30 30<29k) a(31k R31 31<3k0) a(32k R32 32<31k) a(33k R33 33<32k) a(34k R34 34<33k) a(35k R35 35<34k) a(36k R36 36<35k) a(37k R37 37<36k) a(38k R38 38<37k) a(39k R39 39<38k) a(4k0 R40 40<39k) a(41k R41 41<4k0) a(42k R42 42<41k) a(43k R43 43<42k) a(24k R24 24<43k) a(23k R23 23<24k) a(22k R22 22<23k) a(21k R21 21<22k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(24k R24 24<4k) a(4k R4 4<24k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(24k R24 24<1k) a(24k R24 24<24k) c(24k R24 24<235000)');
        Observer.Expect('item stored', 'n=45 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1');
        Observer.Expect('item shown', 'line=240000 item=R24 qty=24');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(24k R24 7)');
        Observer.Expect('qty stored', 'n=45 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1');
        Observer.Expect('last shown', 'line=240000 item=R24 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(24k R24 7) T.MOD(24k R24 7)');
        Observer.Expect('close stored', 'n=45 h=1 H1/240000:R24:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_0None_UT_Same()
    begin
        Initialize(0, true, 'ITEM DENY');
        RunNoAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=0 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(2k NEW 0) L.V.end(2k NEW) c(0  0<0) c(0  0<0) c(0  0<0)');
        Observer.Expect('item stored', 'n=0 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=0 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=0 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=0 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(1k  7)');
        Observer.Expect('close stored', 'n=0 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_0None_UF_Same()
    begin
        Initialize(0, false, 'ITEM DENY');
        RunNoAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=0 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) c(0  0<0) c(0  0<0) c(0  0<0)');
        Observer.Expect('item stored', 'n=0 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=0 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=0 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=0 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(1k  7)');
        Observer.Expect('close stored', 'n=0 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20Last_UT_Same()
    begin
        Initialize(20, true, 'ITEM DENY');
        RunNoAgcrCard(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(21k NEW 0) L.V.end(21k NEW) a(2k0 R20 20<0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<21k)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=200000 item=R20 qty=20');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k0 R20 7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=200000 item=R20 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k0 R20 7) T.MOD(2k0 R20 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/200000:R20:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20Last_UF_Same()
    begin
        Initialize(20, false, 'ITEM DENY');
        RunNoAgcrCard(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(2k0 R20 20<0) a(2k0 R20 20<2k0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<2k0) c(0  0<0)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_21Last_UT_Same()
    begin
        Initialize(21, true, 'ITEM DENY');
        RunNoAgcrCard(21, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(22k NEW 0) L.V.end(22k NEW) a(21k R21 21<0) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(21k R21 21<1k) a(21k R21 21<21k) c(21k R21 21<22k)');
        Observer.Expect('item stored', 'n=21 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1');
        Observer.Expect('item shown', 'line=210000 item=R21 qty=21');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(21k R21 7)');
        Observer.Expect('qty stored', 'n=21 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1');
        Observer.Expect('last shown', 'line=210000 item=R21 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(21k R21 7) T.MOD(21k R21 7)');
        Observer.Expect('close stored', 'n=21 h=1 H1/210000:R21:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_21Last_UF_Same()
    begin
        Initialize(21, false, 'ITEM DENY');
        RunNoAgcrCard(21, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(21k R21 21<0) a(21k R21 21<21k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(21k R21 21<1k) a(21k R21 21<21k) c(21k R21 21<21k) c(0  0<0)');
        Observer.Expect('item stored', 'n=21 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=21 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(22k  7)');
        Observer.Expect('close stored', 'n=21 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_45Last_UT_Same()
    begin
        Initialize(45, true, 'ITEM DENY');
        RunNoAgcrCard(45, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(46k NEW 0) L.V.end(46k NEW) a(45k R45 45<0) a(44k R44 44<45k) a(43k R43 43<44k) a(42k R42 42<43k) a(41k R41 41<42k) a(4k0 R40 40<41k) a(39k R39 39<4k0) a(38k R38 38<39k) a(37k R37 37<38k) a(36k R36 36<37k) a(35k R35 35<36k) a(34k R34 34<35k) a(33k R33 33<34k) a(32k R32 32<33k) a(31k R31 31<32k) a(3k0 R30 30<31k) a(29k R29 29<3k0) a(28k R28 28<29k) a(27k R27 27<28k) a(26k R26 26<27k) a(25k R25 25<26k) a(45k R45 45<25k) a(25k R25 25<45k) a(24k R24 24<25k) a(23k R23 23<24k) a(22k R22 22<23k) a(21k R21 21<22k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(45k R45 45<5k) a(5k R5 5<45k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(45k R45 45<1k) a(45k R45 45<45k) c(45k R45 45<46k)');
        Observer.Expect('item stored', 'n=45 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1');
        Observer.Expect('item shown', 'line=450000 item=R45 qty=45');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(45k R45 7)');
        Observer.Expect('qty stored', 'n=45 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1');
        Observer.Expect('last shown', 'line=450000 item=R45 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(45k R45 7) T.MOD(45k R45 7)');
        Observer.Expect('close stored', 'n=45 h=1 H1/450000:R45:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_45Last_UF_Same()
    begin
        Initialize(45, false, 'ITEM DENY');
        RunNoAgcrCard(45, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(45k R45 45<0) a(45k R45 45<45k) a(44k R44 44<45k) a(43k R43 43<44k) a(42k R42 42<43k) a(41k R41 41<42k) a(4k0 R40 40<41k) a(39k R39 39<4k0) a(38k R38 38<39k) a(37k R37 37<38k) a(36k R36 36<37k) a(35k R35 35<36k) a(34k R34 34<35k) a(33k R33 33<34k) a(32k R32 32<33k) a(31k R31 31<32k) a(3k0 R30 30<31k) a(29k R29 29<3k0) a(28k R28 28<29k) a(27k R27 27<28k) a(26k R26 26<27k) a(25k R25 25<26k) a(45k R45 45<25k) a(25k R25 25<45k) a(24k R24 24<25k) a(23k R23 23<24k) a(22k R22 22<23k) a(21k R21 21<22k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(45k R45 45<5k) a(5k R5 5<45k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(45k R45 45<1k) a(45k R45 45<45k) c(45k R45 45<45k) c(0  0<0)');
        Observer.Expect('item stored', 'n=45 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=45 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(46k  7)');
        Observer.Expect('close stored', 'n=45 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20Last_UT_Chg()
    begin
        Initialize(20, true, 'ITEM HOST DENY');
        RunNoAgcrCard(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(21k NEW 0) L.V.end(21k NEW) a(2k0 R20 20<0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<21k) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=200000 item=R20 qty=20');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k0 R20 7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=200000 item=R20 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k0 R20 7) T.MOD(2k0 R20 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/200000:R20:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20Last_UF_Chg()
    begin
        Initialize(20, false, 'ITEM HOST DENY');
        RunNoAgcrCard(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(2k0 R20 20<0) a(2k0 R20 20<2k0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<2k0) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_0None_UT_Same()
    begin
        Initialize(0, true, 'ITEM DENY');
        RunAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=0 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(2k NEW 0) L.V.end(2k NEW) c(0  0<0) c(0  0<0) c(0  0<0)');
        Observer.Expect('item stored', 'n=0 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=0 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=0 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=0 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(1k  7)');
        Observer.Expect('close stored', 'n=0 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_0None_UF_Chg()
    begin
        Initialize(0, false, 'ITEM HOST DENY');
        RunAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=0 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) c(0  0<0) c(0  0<0) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=0 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(1k  7)');
        Observer.Expect('close stored', 'n=0 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_2Last_UT_Same()
    begin
        Initialize(2, true, 'ITEM DENY');
        RunAgcrDocument(2, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=2 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(3k NEW 0) L.V.end(3k NEW) a(2k R2 2<0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<3k)');
        Observer.Expect('item stored', 'n=2 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=2 h=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=2 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=2 h=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=2 h=1 H1/20000:R2:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_2Last_UF_Chg()
    begin
        Initialize(2, false, 'ITEM HOST DENY');
        RunAgcrDocument(2, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=2 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(2k R2 2<0) a(2k R2 2<2k) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<2k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=2 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(3k  7)');
        Observer.Expect('close stored', 'n=2 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_21Last_UT_Same()
    begin
        Initialize(21, true, 'ITEM DENY');
        RunAgcrDocument(21, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(22k NEW 0) L.V.end(22k NEW) a(21k R21 21<0) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(21k R21 21<1k) a(21k R21 21<21k) c(21k R21 21<22k)');
        Observer.Expect('item stored', 'n=21 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1');
        Observer.Expect('item shown', 'line=210000 item=R21 qty=21');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(21k R21 7)');
        Observer.Expect('qty stored', 'n=21 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1');
        Observer.Expect('last shown', 'line=210000 item=R21 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(21k R21 7) T.MOD(21k R21 7)');
        Observer.Expect('close stored', 'n=21 h=1 H1/210000:R21:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_21Last_UF_Chg()
    begin
        Initialize(21, false, 'ITEM HOST DENY');
        RunAgcrDocument(21, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=21 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(21k R21 21<0) a(21k R21 21<21k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(21k R21 21<1k) a(21k R21 21<21k) c(21k R21 21<21k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=21 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(22k  7)');
        Observer.Expect('close stored', 'n=21 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_45Last_UT_Same()
    begin
        Initialize(45, true, 'ITEM DENY');
        RunAgcrDocument(45, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(46k NEW 0) L.V.end(46k NEW) a(45k R45 45<0) a(44k R44 44<45k) a(43k R43 43<44k) a(42k R42 42<43k) a(41k R41 41<42k) a(4k0 R40 40<41k) a(39k R39 39<4k0) a(38k R38 38<39k) a(37k R37 37<38k) a(36k R36 36<37k) a(35k R35 35<36k) a(34k R34 34<35k) a(33k R33 33<34k) a(32k R32 32<33k) a(31k R31 31<32k) a(3k0 R30 30<31k) a(29k R29 29<3k0) a(28k R28 28<29k) a(27k R27 27<28k) a(26k R26 26<27k) a(25k R25 25<26k) a(45k R45 45<25k) a(25k R25 25<45k) a(24k R24 24<25k) a(23k R23 23<24k) a(22k R22 22<23k) a(21k R21 21<22k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(45k R45 45<5k) a(5k R5 5<45k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(45k R45 45<1k) a(45k R45 45<45k) c(45k R45 45<46k)');
        Observer.Expect('item stored', 'n=45 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1');
        Observer.Expect('item shown', 'line=450000 item=R45 qty=45');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(45k R45 7)');
        Observer.Expect('qty stored', 'n=45 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1');
        Observer.Expect('last shown', 'line=450000 item=R45 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(45k R45 7) T.MOD(45k R45 7)');
        Observer.Expect('close stored', 'n=45 h=1 H1/450000:R45:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_45Last_UF_Chg()
    begin
        Initialize(45, false, 'ITEM HOST DENY');
        RunAgcrDocument(45, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=45 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(45k R45 45<0) a(45k R45 45<45k) a(44k R44 44<45k) a(43k R43 43<44k) a(42k R42 42<43k) a(41k R41 41<42k) a(4k0 R40 40<41k) a(39k R39 39<4k0) a(38k R38 38<39k) a(37k R37 37<38k) a(36k R36 36<37k) a(35k R35 35<36k) a(34k R34 34<35k) a(33k R33 33<34k) a(32k R32 32<33k) a(31k R31 31<32k) a(3k0 R30 30<31k) a(29k R29 29<3k0) a(28k R28 28<29k) a(27k R27 27<28k) a(26k R26 26<27k) a(25k R25 25<26k) a(45k R45 45<25k) a(25k R25 25<45k) a(24k R24 24<25k) a(23k R23 23<24k) a(22k R22 22<23k) a(21k R21 21<22k) a(2k0 R20 20<21k) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(45k R45 45<5k) a(5k R5 5<45k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(45k R45 45<1k) a(45k R45 45<45k) c(45k R45 45<45k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=45 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(46k  7)');
        Observer.Expect('close stored', 'n=45 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20First_UF_Chg()
    begin
        Initialize(20, false, 'ITEM HOST DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k R1 1<2k0) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20First_UT_Chg()
    begin
        Initialize(20, true, 'ITEM HOST DENY');
        RunAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(2k R2 2<2k0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20Mid_UF_Chg()
    begin
        Initialize(20, false, 'ITEM HOST DENY');
        RunAgcrCard(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k0 R10 10<0) a(1k0 R10 10<1k0) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k0 R10 10<2k0) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(1k0 R10 10<1k) a(1k0 R10 10<1k0) c(1k0 R10 10<1k0) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20Mid_UF_Same()
    begin
        Initialize(20, false, 'ITEM DENY');
        RunAgcrCard(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k0 R10 10<0) a(1k0 R10 10<1k0) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k0 R10 10<2k0) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(1k0 R10 10<1k) a(1k0 R10 10<1k0) c(1k0 R10 10<1k0) c(0  0<0)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20Mid_UT_Chg()
    begin
        Initialize(20, true, 'ITEM HOST DENY');
        RunAgcrCard(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(105000 NEW 0) L.V.end(105000 NEW) a(11k R11 11<0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(11k R11 11<2k0) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(11k R11 11<1k) a(11k R11 11<11k) c(11k R11 11<105000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=110000 item=R11 qty=11');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(11k R11 7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=110000 item=R11 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(11k R11 7) T.MOD(11k R11 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/110000:R11:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Card_20Mid_UT_Same()
    begin
        Initialize(20, true, 'ITEM DENY');
        RunAgcrCard(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(105000 NEW 0) L.V.end(105000 NEW) a(11k R11 11<0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(11k R11 11<2k0) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(11k R11 11<1k) a(11k R11 11<11k) c(11k R11 11<105000)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=110000 item=R11 qty=11');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(11k R11 7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=110000 item=R11 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(11k R11 7) T.MOD(11k R11 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/110000:R11:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20First_UF_Chg()
    begin
        Initialize(20, false, 'ITEM HOST DENY');
        RunAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k R1 1<2k0) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20First_UF_Same()
    begin
        Initialize(20, false, 'ITEM DENY');
        RunAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k R1 1<2k0) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20First_UT_Chg()
    begin
        Initialize(20, true, 'ITEM HOST DENY');
        RunAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(2k R2 2<2k0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20First_UT_Same()
    begin
        Initialize(20, true, 'ITEM DENY');
        RunAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(2k R2 2<2k0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/20000:R2:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20Last_UF_Chg()
    begin
        Initialize(20, false, 'ITEM HOST DENY');
        RunAgcrDocument(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(2k0 R20 20<0) a(2k0 R20 20<2k0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<2k0) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20Last_UF_Same()
    begin
        Initialize(20, false, 'ITEM DENY');
        RunAgcrDocument(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(2k0 R20 20<0) a(2k0 R20 20<2k0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<2k0) c(0  0<0)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20Last_UT_Chg()
    begin
        Initialize(20, true, 'ITEM HOST DENY');
        RunAgcrDocument(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(21k NEW 0) L.V.end(21k NEW) a(2k0 R20 20<0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<21k) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=200000 item=R20 qty=20');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k0 R20 7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=200000 item=R20 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k0 R20 7) T.MOD(2k0 R20 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/200000:R20:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20Last_UT_Same()
    begin
        Initialize(20, true, 'ITEM DENY');
        RunAgcrDocument(20, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(21k NEW 0) L.V.end(21k NEW) a(2k0 R20 20<0) a(19k R19 19<2k0) a(18k R18 18<19k) a(17k R17 17<18k) a(16k R16 16<17k) a(15k R15 15<16k) a(14k R14 14<15k) a(13k R13 13<14k) a(12k R12 12<13k) a(11k R11 11<12k) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(2k0 R20 20<1k) a(2k0 R20 20<2k0) c(2k0 R20 20<21k)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=200000 item=R20 qty=20');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k0 R20 7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=200000 item=R20 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k0 R20 7) T.MOD(2k0 R20 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/200000:R20:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20Mid_UF_Chg()
    begin
        Initialize(20, false, 'ITEM HOST DENY');
        RunAgcrDocument(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k0 R10 10<0) a(1k0 R10 10<1k0) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k0 R10 10<2k0) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(1k0 R10 10<1k) a(1k0 R10 10<1k0) c(1k0 R10 10<1k0) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20Mid_UF_Same()
    begin
        Initialize(20, false, 'ITEM DENY');
        RunAgcrDocument(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k0 R10 10<0) a(1k0 R10 10<1k0) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k0 R10 10<2k0) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(1k0 R10 10<1k) a(1k0 R10 10<1k0) c(1k0 R10 10<1k0) c(0  0<0)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20Mid_UT_Chg()
    begin
        Initialize(20, true, 'ITEM HOST DENY');
        RunAgcrDocument(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(105000 NEW 0) L.V.end(105000 NEW) a(11k R11 11<0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(11k R11 11<2k0) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(11k R11 11<1k) a(11k R11 11<11k) c(11k R11 11<105000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=110000 item=R11 qty=11');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(11k R11 7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=110000 item=R11 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(11k R11 7) T.MOD(11k R11 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/110000:R11:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Agcr_Document_20Mid_UT_Same()
    begin
        Initialize(20, true, 'ITEM DENY');
        RunAgcrDocument(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(105000 NEW 0) L.V.end(105000 NEW) a(11k R11 11<0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(11k R11 11<2k0) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(11k R11 11<1k) a(11k R11 11<11k) c(11k R11 11<105000)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=110000 item=R11 qty=11');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(11k R11 7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=110000 item=R11 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(11k R11 7) T.MOD(11k R11 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/110000:R11:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20First_UF_Chg()
    begin
        Initialize(20, false, 'ITEM HOST DENY');
        RunNoAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k R1 1<2k0) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20First_UF_Same()
    begin
        Initialize(20, false, 'ITEM DENY');
        RunNoAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k R1 1<0) a(1k R1 1<1k) a(2k R2 2<1k) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k R1 1<2k0) a(1k R1 1<1k) c(1k R1 1<1k) c(0  0<0)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20First_UT_Chg()
    begin
        Initialize(20, true, 'ITEM HOST DENY');
        RunNoAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(2k R2 2<2k0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/20000:R2:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20First_UT_Same()
    begin
        Initialize(20, true, 'ITEM DENY');
        RunNoAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(15000 NEW 0) L.V.end(15000 NEW) a(2k R2 2<0) a(3k R3 3<2k) a(4k R4 4<3k) a(5k R5 5<4k) a(6k R6 6<5k) a(7k R7 7<6k) a(8k R8 8<7k) a(9k R9 9<8k) a(1k0 R10 10<9k) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(2k R2 2<2k0) a(1k R1 1<2k) a(2k R2 2<1k) a(2k R2 2<2k) c(2k R2 2<15000)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(2k R2 7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(2k R2 7) T.MOD(2k R2 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/20000:R2:7');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20Mid_UF_Chg()
    begin
        Initialize(20, false, 'ITEM HOST DENY');
        RunNoAgcrCard(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k0 R10 10<0) a(1k0 R10 10<1k0) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k0 R10 10<2k0) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(1k0 R10 10<1k) a(1k0 R10 10<1k0) c(1k0 R10 10<1k0) c(0  0<0) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20Mid_UF_Same()
    begin
        Initialize(20, false, 'ITEM DENY');
        RunNoAgcrCard(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.V.end(0 NEW) a(1k0 R10 10<0) a(1k0 R10 10<1k0) a(11k R11 11<1k0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(1k0 R10 10<2k0) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(1k0 R10 10<1k) a(1k0 R10 10<1k0) c(1k0 R10 10<1k0) c(0  0<0)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(21k  7)');
        Observer.Expect('close stored', 'n=20 h=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20Mid_UT_Chg()
    begin
        Initialize(20, true, 'ITEM HOST DENY');
        RunNoAgcrCard(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(105000 NEW 0) L.V.end(105000 NEW) a(11k R11 11<0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(11k R11 11<2k0) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(11k R11 11<1k) a(11k R11 11<11k) c(11k R11 11<105000) A(2<1) C(2<1)');
        Observer.Expect('item stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('item shown', 'line=110000 item=R11 qty=11');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(11k R11 7)');
        Observer.Expect('qty stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1 H1:t=2');
        Observer.Expect('last shown', 'line=110000 item=R11 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(11k R11 7) T.MOD(11k R11 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/110000:R11:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoAgcr_Card_20Mid_UT_Same()
    begin
        Initialize(20, true, 'ITEM DENY');
        RunNoAgcrCard(10, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'c(0  0<0)');
        Observer.Expect('new stored', 'n=20 h=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW<) L.INSR(105000 NEW 0) L.V.end(105000 NEW) a(11k R11 11<0) a(12k R12 12<11k) a(13k R13 13<12k) a(14k R14 14<13k) a(15k R15 15<14k) a(16k R16 16<15k) a(17k R17 17<16k) a(18k R18 18<17k) a(19k R19 19<18k) a(2k0 R20 20<19k) a(11k R11 11<2k0) a(1k0 R10 10<11k) a(9k R9 9<1k0) a(8k R8 8<9k) a(7k R7 7<8k) a(6k R6 6<7k) a(5k R5 5<6k) a(4k R4 4<5k) a(3k R3 3<4k) a(2k R2 2<3k) a(1k R1 1<2k) a(11k R11 11<1k) a(11k R11 11<11k) c(11k R11 11<105000)');
        Observer.Expect('item stored', 'n=20 h=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'n=20 h=1');
        Observer.Expect('item shown', 'line=110000 item=R11 qty=11');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(11k R11 7)');
        Observer.Expect('qty stored', 'n=20 h=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'n=20 h=1');
        Observer.Expect('last shown', 'line=110000 item=R11 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(11k R11 7) T.MOD(11k R11 7)');
        Observer.Expect('close stored', 'n=20 h=1 H1/110000:R11:7');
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
    local procedure TryNewAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard")
    begin
        Host.Close();
    end;

    local procedure RunAgcrCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D LinkAgcrCard";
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
        ObserveStep('new', TryNewAgcrCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemAgcrCard(Host));
            ObserveStep('item read', TryShownAgcrCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyAgcrCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownAgcrCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseAgcrCard(Host));
    end;

    [TryFunction]
    local procedure TryNewAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument")
    begin
        Host.Close();
    end;

    local procedure RunAgcrDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D LinkAgcrDocument";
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
        ObserveStep('new', TryNewAgcrDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemAgcrDocument(Host));
            ObserveStep('item read', TryShownAgcrDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyAgcrDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownAgcrDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseAgcrDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard")
    begin
        Host.Close();
    end;

    local procedure RunNoAgcrCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D LinkNoAgcrCard";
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
        ObserveStep('new', TryNewNoAgcrCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemNoAgcrCard(Host));
            ObserveStep('item read', TryShownNoAgcrCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyNoAgcrCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownNoAgcrCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseNoAgcrCard(Host));
    end;

    local procedure Short(Line: Text): Text
    begin
        // The measured app shortened each log line, so that Business Central does not cut a test's message.
        exit(Line.Replace('L.AGR(', 'a(').Replace('L.AGCR(', 'c(').Replace('H.AGR(', 'A(').Replace('H.AGCR(', 'C(').Replace(' q=', ' ').Replace(' x.t=', '<').Replace(' x=', '<').Replace('t=', '').Replace('0000', 'k'));
    end;
}
