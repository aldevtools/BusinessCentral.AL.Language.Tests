// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpagetestpage-runpagebackgroundtask-method
// Scope: in-scope
// Fixtures used: BgCache Row (50215), BgCache Card (50216), BgCache Worker (50217), BgCache Cell (50218), Assert (60021)
//
// Probe: written against BC 27.5, 28.5 and 29.0 (same result on all three); reported in BusinessCentral.AL.Runner#10422.
// A page background task worker reads row K of a table by Get or FindFirst. Before it, the test session (or the worker itself)
// may have read K (found or missing), and a transaction step may have written the table. Each test has its own key, so no read is
// answered from an earlier test's read; the value is "<first read>|<worker read after the step>" ('-' = no first read).
// Facts in plain words:
//   - After a first read of a MISSING K (test Get, test FindFirst or an earlier worker read) the worker's next read still sees
//     every COMMITTED change: a commit of an insert of K, of another row, of a modify of another row, ModifyAll or DeleteAll.
//     A commit of an insert of another row does not hide anything (the reported shape: 'missing').
//   - After a first read of a missing K, an UNCOMMITTED insert of K stays invisible to the worker ('missing'); with no first
//     read the worker sees it (control tests NoRead_*).
//   - Every other cell gives the same value as its NoRead control: committed modify, delete, ModifyAll and DeleteAll of K are
//     seen. Uncommitted modify and delete of a committed K are not seen, but only because the step reads K (Row.Get) before it
//     writes, while the table is still unwritten, and that read answers the worker. Without such a read a first worker read
//     does see an uncommitted change (BgQueryCache_Page_TestWriteOnly_FirstReadSeesIt).
//     Master's datatypes/page/enqueuebackgroundtask/BQMode.Codeunit.al (codeunit 97506) already claims what the W/M/insK_nc and
//     W/F/modK_nc cells repeat (BgQueryCache_Run_GetMissing_InsertedRow_FirstAnswer, BgQueryCache_Page_Get_ChangedRow_FirstAnswer);
//     those cells stay as controls of this matrix.
//   - KUncommitted: the worker sees the caller's own uncommitted insert of K before and after the commit.
// Get and FindFirst give the same value in every cell. Names: <first read>_<state of K>_<step>_<worker read>.

codeunit 50219 "BgCache TG M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "BgCache Cell";
        Assert: Codeunit Assert;

    [Test]
    procedure TestGet_KMissing_CommitOnly_WorkerGet()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'commit', 'Get', 'K001'), 'TestGet_KMissing_CommitOnly_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_CommitOnly_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'commit', 'First', 'K002'), 'TestGet_KMissing_CommitOnly_WorkerFindFirst');
    end;

    [Test]
    procedure TestGet_KMissing_NoCommit_WorkerGet()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'nothing', 'Get', 'K003'), 'TestGet_KMissing_NoCommit_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_NoCommit_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'nothing', 'First', 'K004'), 'TestGet_KMissing_NoCommit_WorkerFindFirst');
    end;

    [Test]
    procedure Reporter51411_TestGet_KMissing_InsertOtherCommit_WorkerGet()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'insL', 'Get', 'K005'), 'Reporter51411_TestGet_KMissing_InsertOtherCommit_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_InsertOtherCommit_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'insL', 'First', 'K006'), 'TestGet_KMissing_InsertOtherCommit_WorkerFindFirst');
    end;

    [Test]
    procedure TestGet_KMissing_InsertOtherNoCommit_WorkerGet()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'insL_nc', 'Get', 'K007'), 'TestGet_KMissing_InsertOtherNoCommit_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_InsertOtherNoCommit_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'insL_nc', 'First', 'K008'), 'TestGet_KMissing_InsertOtherNoCommit_WorkerFindFirst');
    end;

    [Test]
    procedure TestGet_KMissing_ModifyOtherCommit_WorkerGet()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'modM', 'Get', 'K009'), 'TestGet_KMissing_ModifyOtherCommit_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_ModifyOtherCommit_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'modM', 'First', 'K010'), 'TestGet_KMissing_ModifyOtherCommit_WorkerFindFirst');
    end;

    [Test]
    procedure TestGet_KMissing_InsertKCommit_WorkerGet()
    begin
        Assert.AreEqual('missing|2', Cell.Run('TG', 'M', 'insK', 'Get', 'K011'), 'TestGet_KMissing_InsertKCommit_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_InsertKCommit_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|2', Cell.Run('TG', 'M', 'insK', 'First', 'K012'), 'TestGet_KMissing_InsertKCommit_WorkerFindFirst');
    end;

    [Test]
    procedure TestGet_KMissing_InsertKNoCommit_WorkerGet()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'insK_nc', 'Get', 'K013'), 'TestGet_KMissing_InsertKNoCommit_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_InsertKNoCommit_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'insK_nc', 'First', 'K014'), 'TestGet_KMissing_InsertKNoCommit_WorkerFindFirst');
    end;

    [Test]
    procedure Reporter51412_TestGet_KMissing_InsertOtherCommitThenInsertK_WorkerGet()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'insL_insK', 'Get', 'K015'), 'Reporter51412_TestGet_KMissing_InsertOtherCommitThenInsertK_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_InsertOtherCommitThenInsertK_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'insL_insK', 'First', 'K016'), 'TestGet_KMissing_InsertOtherCommitThenInsertK_WorkerFindFirst');
    end;

    [Test]
    procedure TestGet_KMissing_ModifyAllCommit_WorkerGet()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'modAll', 'Get', 'K017'), 'TestGet_KMissing_ModifyAllCommit_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_ModifyAllCommit_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'modAll', 'First', 'K018'), 'TestGet_KMissing_ModifyAllCommit_WorkerFindFirst');
    end;

    [Test]
    procedure TestGet_KMissing_DeleteAllCommit_WorkerGet()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'delAll', 'Get', 'K019'), 'TestGet_KMissing_DeleteAllCommit_WorkerGet');
    end;

    [Test]
    procedure TestGet_KMissing_DeleteAllCommit_WorkerFindFirst()
    begin
        Assert.AreEqual('missing|missing', Cell.Run('TG', 'M', 'delAll', 'First', 'K020'), 'TestGet_KMissing_DeleteAllCommit_WorkerFindFirst');
    end;
}
