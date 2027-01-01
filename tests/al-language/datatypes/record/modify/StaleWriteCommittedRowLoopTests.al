// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); table 94120 "LT SW Row"; page 94120 and codeunit 94127 (StaleWriteCommittedRowLoopObjects.al)
// Probe (AL Runner issue 12735). Measured on a BC 28.5 service tier with a standalone app; the other versions are checked by the corpus CI.
// BC versions: 27+
/// <summary>
/// 60 committed rows. B reads with FindSet, Find('-'), FindFirst or Get and walks to a row with Next. Another variable A changes
/// that row, either before B reaches it or after. AfterReach: B holds the old version and the write raises DB:RecordChanged, on
/// every row and step size. BeforeReach: B's Next gives the new values (N = 2, not the value from before A's write) and the
/// write is accepted.
/// </summary>
codeunit 94126 "LT SW Loop Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "LT SW Loop Cells";

    local procedure AfterReach(How: Text; Pos: Integer; Step: Integer; Op: Text)
    begin
        Cells.Seed();
        Commit();
        asserterror Cells.Loop(How, Pos, false, Step, Op);
        ExpectChanged(Cells.KeyOf(Pos));
    end;

    local procedure BeforeReach(How: Text; Pos: Integer; Step: Integer; Op: Text; Stored: Text)
    begin
        Cells.Seed();
        Commit();
        asserterror Cells.Loop(How, Pos, true, Step, Op);
        Assert.ExpectedError(StrSubstNo('DONE at=%1 seen=2 n=%2 z=gone', Cells.KeyOf(Pos), Stored));
    end;

    local procedure ExpectChanged(Pk: Code[10])
    var
        ChangedTxt: Label 'The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''%1''', Locked = true;
    begin
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError(StrSubstNo(ChangedTxt, Pk));
    end;

    [Test]
    procedure FindSet_Row01_AfterReach() begin AfterReach('findset', 1, 1, 'modify'); end;

    [Test]
    procedure FindSet_Row02_AfterReach() begin AfterReach('findset', 2, 1, 'modify'); end;

    [Test]
    procedure FindSet_Row03_AfterReach() begin AfterReach('findset', 3, 1, 'modify'); end;

    [Test]
    procedure FindSet_Row49_AfterReach() begin AfterReach('findset', 49, 1, 'modify'); end;

    [Test]
    procedure FindSet_Row50_AfterReach() begin AfterReach('findset', 50, 1, 'modify'); end;

    [Test]
    procedure FindSet_Row51_AfterReach() begin AfterReach('findset', 51, 1, 'modify'); end;

    [Test]
    procedure FindSet_Row60_AfterReach() begin AfterReach('findset', 60, 1, 'modify'); end;

    [Test]
    procedure FindMinus_Row01_AfterReach() begin AfterReach('findminus', 1, 1, 'modify'); end;

    [Test]
    procedure FindMinus_Row02_AfterReach() begin AfterReach('findminus', 2, 1, 'modify'); end;

    [Test]
    procedure FindMinus_Row03_AfterReach() begin AfterReach('findminus', 3, 1, 'modify'); end;

    [Test]
    procedure FindMinus_Row49_AfterReach() begin AfterReach('findminus', 49, 1, 'modify'); end;

    [Test]
    procedure FindMinus_Row50_AfterReach() begin AfterReach('findminus', 50, 1, 'modify'); end;

    [Test]
    procedure FindMinus_Row51_AfterReach() begin AfterReach('findminus', 51, 1, 'modify'); end;

    [Test]
    procedure FindMinus_Row60_AfterReach() begin AfterReach('findminus', 60, 1, 'modify'); end;

    [Test]
    procedure FindSet_Next2_Row03_AfterReach() begin AfterReach('findset', 3, 2, 'modify'); end;

    [Test]
    procedure FindMinus_Next2_Row03_AfterReach() begin AfterReach('findminus', 3, 2, 'modify'); end;

    [Test]
    procedure Get_Next_Row02_AfterReach() begin AfterReach('get', 2, 1, 'modify'); end;

    [Test]
    procedure Get_Next_Row03_AfterReach() begin AfterReach('get', 3, 1, 'modify'); end;

    [Test]
    procedure FindFirst_60Rows_AfterReach() begin AfterReach('findfirst', 1, 1, 'modify'); end;

    [Test]
    procedure FindSet_Row02_AfterReach_Delete() begin AfterReach('findset', 2, 1, 'delete'); end;

    [Test]
    procedure FindSet_Row02_AfterReach_Rename() begin AfterReach('findset', 2, 1, 'rename'); end;

    [Test]
    procedure FindSet_Row02_BeforeReach() begin BeforeReach('findset', 2, 1, 'modify', '12'); end;

    [Test]
    procedure FindSet_Row03_BeforeReach() begin BeforeReach('findset', 3, 1, 'modify', '12'); end;

    [Test]
    procedure FindSet_Row49_BeforeReach() begin BeforeReach('findset', 49, 1, 'modify', '12'); end;

    [Test]
    procedure FindSet_Row50_BeforeReach() begin BeforeReach('findset', 50, 1, 'modify', '12'); end;

    [Test]
    procedure FindSet_Row51_BeforeReach() begin BeforeReach('findset', 51, 1, 'modify', '12'); end;

    [Test]
    procedure FindSet_Row60_BeforeReach() begin BeforeReach('findset', 60, 1, 'modify', '12'); end;

    [Test]
    procedure FindMinus_Row02_BeforeReach() begin BeforeReach('findminus', 2, 1, 'modify', '12'); end;

    [Test]
    procedure FindMinus_Row03_BeforeReach() begin BeforeReach('findminus', 3, 1, 'modify', '12'); end;

    [Test]
    procedure FindMinus_Row49_BeforeReach() begin BeforeReach('findminus', 49, 1, 'modify', '12'); end;

    [Test]
    procedure FindMinus_Row50_BeforeReach() begin BeforeReach('findminus', 50, 1, 'modify', '12'); end;

    [Test]
    procedure FindMinus_Row51_BeforeReach() begin BeforeReach('findminus', 51, 1, 'modify', '12'); end;

    [Test]
    procedure FindMinus_Row60_BeforeReach() begin BeforeReach('findminus', 60, 1, 'modify', '12'); end;

    [Test]
    procedure FindSet_Next2_Row03_BeforeReach() begin BeforeReach('findset', 3, 2, 'modify', '12'); end;

    [Test]
    procedure FindMinus_Next2_Row03_BeforeReach() begin BeforeReach('findminus', 3, 2, 'modify', '12'); end;

    [Test]
    procedure Get_Next_Row02_BeforeReach() begin BeforeReach('get', 2, 1, 'modify', '12'); end;

    [Test]
    procedure Get_Next_Row03_BeforeReach() begin BeforeReach('get', 3, 1, 'modify', '12'); end;

    [Test]
    procedure FindSet_Row02_BeforeReach_Delete() begin BeforeReach('findset', 2, 1, 'delete', 'gone'); end;

    [Test]
    procedure FindSet_Row51_BeforeReach_Delete() begin BeforeReach('findset', 51, 1, 'delete', 'gone'); end;

    [Test]
    procedure OwnInsertedRow_Delete_Written()
    begin
        // CLAIM: the transaction inserted the row and did not commit: the stale Delete is accepted.
        Cells.Seed();
        SeedRowA();
        asserterror Cells.OwnRow('delete');
        Assert.ExpectedError('DONE n=gone z=gone');
    end;

    [Test]
    procedure OwnInsertedRow_Rename_Written()
    begin
        // CLAIM: the transaction inserted the row and did not commit: the stale Rename is accepted, the renamed row has N = 1.
        Cells.Seed();
        SeedRowA();
        asserterror Cells.OwnRow('rename');
        Assert.ExpectedError('DONE n=gone z=1');
    end;

    [Test]
    procedure OwnInsertedRow_Page_Written()
    begin
        // CLAIM: the transaction inserted the row and did not commit: the page writes over the other variable's change.
        Cells.Seed();
        SeedRowA();
        asserterror Cells.PageWrite();
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure CommittedRow_Page_Raises()
    begin
        // CLAIM: the page holds a committed row that another variable changed: setting a field on the page raises.
        Cells.Seed();
        SeedRowA();
        Commit();
        asserterror Cells.PageWrite();
        Assert.ExpectedErrorCode('TestWrapped');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure CommittedRow_RecordRefGetBySystemId_Raises()
    begin
        // CLAIM: B is a RecordRef that read the committed row with GetBySystemId: its Modify raises.
        Cells.Seed();
        SeedRowA();
        Commit();
        asserterror Cells.RefBySystemId();
        ExpectChanged('A');
    end;

    local procedure SeedRowA()
    var
        Row: Record "LT SW Row";
    begin
        Row.PK := 'A';
        Row.N := 1;
        Row.Insert();
    end;
}
