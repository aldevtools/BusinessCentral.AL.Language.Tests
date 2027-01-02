// A stale write of a committed row right after a TransactionModel None test of the same codeunit, for the other
// TestPermissions values (AL Runner issue 12735). The CI runs these codeunits under the page runner (codeunit 130450), not on
// the TestRunnerHub, and there BC raises DB:RecordChanged whatever the None test did. The route decides, not the value.
codeunit 62124 "LT SWNB NonR Write Tests"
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
    procedure N1_None_GetModify()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('W');
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62125 "LT SWNB NonR Read Tests"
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
}

codeunit 62126 "LT SWNB NonR Empty Tests"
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
    procedure N1_None_Empty()
    begin
    end;

    [Test]
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62127 "LT SWNB NonR Assign Tests"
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
    procedure N1_None_Assignment()
    var
        X: Integer;
    begin
        X := 1;
    end;

    [Test]
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62128 "LT SWNB NonR Commit Tests"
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
    procedure N1_None_CommitOnly()
    begin
        Commit();
    end;

    [Test]
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62129 "LT SWNB NonR Temp Tests"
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
    procedure N1_None_TemporaryInsert()
    var
        TempRow: Record "LT SWNB Row" temporary;
    begin
        TempRow.Insert();
    end;

    [Test]
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62130 "LT SWNB Inherit Write Tests"
{
    Subtype = Test;
    TestPermissions = InheritFromTestCodeunit;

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
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62131 "LT SWNB Inherit Empty Tests"
{
    Subtype = Test;
    TestPermissions = InheritFromTestCodeunit;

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

codeunit 62132 "LT SWNB Default Write Tests"
{
    Subtype = Test;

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
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}

codeunit 62133 "LT SWNB Restr Write Tests"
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
    procedure N1_None_GetModify()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('W');
        asserterror Row.Modify();
        Cells.ExpectNoTransaction();
    end;

    [Test]
    procedure S1_StaleModify_Raised()
    begin
        Cells.ExpectRaised(1);
    end;
}
