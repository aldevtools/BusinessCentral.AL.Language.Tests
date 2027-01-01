// A stale write of a committed row right after a TransactionModel None test (AL Runner issue 12735). The test route decides.
// On BC 28 and later the CI runs a test codeunit on BC's TestRunnerHub when it has no handlers and every test has
// TestPermissions = Disabled. There BC takes a stale write in the test right after a refused write or LockTable of the same
// table. No case here has a test between the two: what such a test does can change the result. Every other codeunit, and
// every codeunit on BC 27, runs under the page runner (codeunit 130450), where BC raises. A method with another
// [TestPermissions] moves its whole codeunit to the page runner, so LT SWNA Disabled Tests raises on every version and
// says nothing about the attribute on the hub. After a lock level or FindSet(true) BC raises on both routes.
// The method order is part of every cell.
codeunit 62135 "LT SWNA Steps"
{
    var
        Assert: Codeunit Assert;

    // B reads the row, A changes and stores it, B writes. BC 28 and later take B's write, BC 27 raises.
    procedure ExpectAcceptedFrom28()
#if BC28PLUS
    var
        A: Record "LT SWNB Row";
        B: Record "LT SWNB Row";
        Row: Record "LT SWNB Row";
#else
    var
        Cells: Codeunit "LT SWNB Cells";
#endif
    begin
#if BC28PLUS
        B.Get('1');
        A.Get('1');
        A.N += 1;
        A.Modify();
        B.N += 10;
        B.Modify();
        Row.Get('1');
        Assert.AreEqual(B.N, Row.N, 'the stale Modify stores the value of B');
#else
        Cells.ExpectRaised(1);
#endif
    end;
}

codeunit 62136 "LT SWNA Disabled Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "LT SWNB Cells";
        Steps: Codeunit "LT SWNA Steps";

    [Test]
    procedure M00_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure N01_NoneRestrictive()
    var
        Row: Record "LT SWNB Row";
    begin
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S01_Raised()
    begin
        Cells.ExpectRaised(1);
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure N02_NonePlain()
    var
        Row: Record "LT SWNB Row";
    begin
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure S02_StaleRestrictive_Raised()
    begin
        Cells.ExpectRaised(1);
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure N03_NoneNonRestrictive()
    var
        Row: Record "LT SWNB Row";
    begin
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure S03_BothNonRestrictive_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62141 "LT SWNA LockTable Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "LT SWNB Cells";
        Steps: Codeunit "LT SWNA Steps";

    [Test]
    procedure M00_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure N04_LockTableOnly()
    var
        Row: Record "LT SWNB Row";
    begin
        asserterror Row.LockTable();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S04_Accepted()
    begin
        Steps.ExpectAcceptedFrom28();
    end;
}

codeunit 62139 "LT SWNA Lock Level Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "LT SWNB Cells";

    [Test]
    procedure M00_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure N05_LockLevelSetRange()
    var
        Row: Record "LT SWNB Row";
    begin
        asserterror
        begin
            Row.ReadIsolation := IsolationLevel::UpdLock;
            Row.SetRange(PK, 'R');
        end;
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S05_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62140 "LT SWNA FindSet Update Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "LT SWNB Cells";

    [Test]
    procedure M00_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure N06_FindSetForUpdate()
    var
        Row: Record "LT SWNB Row";
    begin
        asserterror Row.FindSet(true);
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S06_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62137 "LT SWNA NonR Tests"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Cells: Codeunit "LT SWNB Cells";

    [Test]
    procedure M00_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    [TestPermissions(TestPermissions::Disabled)]
    procedure N01_NoneDisabled()
    var
        Row: Record "LT SWNB Row";
    begin
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure S01_BothDisabled_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62138 "LT SWNA Restr Tests"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Cells: Codeunit "LT SWNB Cells";

    [Test]
    procedure M00_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure N01_NonePlain()
    var
        Row: Record "LT SWNB Row";
    begin
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure S01_StaleDisabled_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}
