// A stale write of a committed row right after a TransactionModel None test of the same codeunit, TestPermissions Disabled
// (AL Runner issue 12735). On BC 28 and later the CI runs these codeunits on BC's TestRunnerHub: BC takes the write only when
// the None test tried to write without a transaction (DB:BWTMissing). On BC 27 they run under the page runner, where BC
// raises. The route decides, not TestPermissions itself. The method order is part of every cell.
codeunit 62112 "LT SWNB Dis GetModify Tests"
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
    procedure N1_None_GetModify()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('W');
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S1_StaleModify_Accepted()
    begin
        Cells.ExpectAcceptedFrom28(1);
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure N2_None_GetModify()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('W');
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S2_StaleDelete_Accepted()
    begin
        Cells.ExpectAcceptedFrom28(2);
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure N3_None_GetModify()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('W');
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S3_StaleRename_Accepted()
    begin
        Cells.ExpectAcceptedFrom28(3);
    end;
}

codeunit 62113 "LT SWNB Dis Insert Tests"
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
    procedure N1_None_InsertWithoutRead()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.PK := 'I';
        asserterror Row.Insert();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S1_StaleModify_Accepted()
    begin
        Cells.ExpectAcceptedFrom28(1);
    end;
}

codeunit 62114 "LT SWNB Dis ModifyAll Tests"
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
    procedure N1_None_ModifyAll()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.SetRange(PK, 'W');
        asserterror Row.ModifyAll(N, 5);
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S1_StaleModify_Accepted()
    begin
        Cells.ExpectAcceptedFrom28(1);
    end;
}

codeunit 62115 "LT SWNB Dis DeleteAll Tests"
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
    procedure N1_None_DeleteAllOfNoRow()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.SetRange(PK, 'NONE');
        asserterror Row.DeleteAll();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S1_StaleModify_Accepted()
    begin
        Cells.ExpectAcceptedFrom28(1);
    end;
}

codeunit 62116 "LT SWNB Dis LockTable Tests"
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
    procedure N1_None_LockTableGet()
    var
        Row: Record "LT SWNB Row";
    begin
        asserterror
        begin
            Row.LockTable();
            Row.Get('R');
        end;
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S1_StaleModify_Accepted()
    begin
        Cells.ExpectAcceptedFrom28(1);
    end;
}

codeunit 62117 "LT SWNB Dis CommitWr Tests"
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
    procedure N1_None_CommitThenInsert()
    var
        Row: Record "LT SWNB Row";
    begin
        Commit();
        Row.PK := 'J';
        asserterror Row.Insert();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S1_StaleModify_Accepted()
    begin
        Cells.ExpectAcceptedFrom28(1);
    end;
}

codeunit 62118 "LT SWNB Dis Empty Tests"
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
    procedure N1_None_Empty()
    begin
    end;

    [Test]
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62119 "LT SWNB Dis Read Tests"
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
    procedure N1_None_Read()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('R');
    end;

    [Test]
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure N2_None_Read()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('R');
    end;

    [Test]
    procedure S2_StaleDelete_Raised()
    begin
        Cells.ExpectRaised(2);
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure N3_None_Read()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('R');
    end;

    [Test]
    procedure S3_StaleRename_Raised()
    begin
        Cells.ExpectRaised(3);
    end;
}

codeunit 62120 "LT SWNB Dis Run Tests"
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
    procedure N1_None_CodeunitRunThatWrites()
    begin
        Codeunit.Run(Codeunit::"LT SWNB Writer");
    end;

    [Test]
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62121 "LT SWNB Dis Control Tests"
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
    procedure S1_NoNoneTest_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

// The two codeunits below are adjacent: the None test that tries to write is the last test of the codeunit before.
codeunit 62122 "LT SWNB Dis Before Last Tests"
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
    procedure Z_None_GetModify()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('W');
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;
}

codeunit 62123 "LT SWNB Dis Before Next Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "LT SWNB Cells";

    [Test]
    procedure A_FirstTest_StaleModify_Raised()
    begin
        Cells.Seed();
        Commit();
        Cells.ExpectRaised(1);
    end;
}
