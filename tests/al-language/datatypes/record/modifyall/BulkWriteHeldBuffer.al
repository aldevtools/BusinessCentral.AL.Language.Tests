// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
// Scope: in-scope
// Fixtures used: Assert; tables 76851 "BWR Plain" and 76852 "BWR Watched" and subscriber 76853 of BulkWriteByRow.al.
//
// What a later Modify or Delete through a record variable does after another write of the row. It depends on whether
// the variable's buffer is "held" (read of an uncommitted row version, or read under a lock), on whether the transaction
// has written or locked the table, and on whether the row's last write was a one-statement ModifyAll.
//   "BWR Plain": ModifyAll is one statement. These values hold only without Microsoft's Tests-TestLibraries and
//   Data Archive installed (see BulkWriteByRow.al), which is how this app runs.
//   "BWR Watched": ModifyAll runs row by row, whatever apps are installed.
// Observed on BC on Linux 28.5 with no other app installed.
// BC versions: 27, 28, 29

codeunit 76855 "Test Bulk Write Held Buffer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SorryTxt: Label 'Sorry, we just updated this page. Reopen it, and try again.', Locked = true;
        PlainStaleTxt: Label 'The changes to the BWR Plain record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.', Locked = true;
        WatchedStaleTxt: Label 'The changes to the BWR Watched record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.', Locked = true;
        NotExistTxt: Label 'does not exist', Locked = true;

    // One row 'a' with Qty 5 in each table, committed or left in the open transaction.
    local procedure Seed(CommitRow: Boolean)
    var
        Plain: Record "BWR Plain";
        Watched: Record "BWR Watched";
    begin
        Plain.DeleteAll();
        Watched.DeleteAll();
        Commit();
        Plain.Id := 'a';
        Plain.Qty := 5;
        Plain.Insert();
        Watched.Id := 'a';
        Watched.Qty := 5;
        Watched.Insert();
        if CommitRow then
            Commit();
    end;

    local procedure PlainModifyAll()
    var
        Other: Record "BWR Plain";
    begin
        Other.SetRange(Id, 'a');
        Other.ModifyAll(Qty, 7);
    end;

    local procedure WatchedModifyAll()
    var
        Other: Record "BWR Watched";
    begin
        Other.SetRange(Id, 'a');
        Other.ModifyAll(Qty, 7);
    end;

    local procedure PlainOtherModify()
    var
        Other: Record "BWR Plain";
    begin
        Other.Get('a');
        Other.Qty := 8;
        Other.Modify();
    end;

    local procedure WatchedOtherModify()
    var
        Other: Record "BWR Watched";
    begin
        Other.Get('a');
        Other.Qty := 8;
        Other.Modify();
    end;

    local procedure ModifyPlain(var Held: Record "BWR Plain")
    begin
        Held.Qty := 9;
        Held.Modify();
    end;

    local procedure ModifyWatched(var Held: Record "BWR Watched")
    begin
        Held.Qty := 9;
        Held.Modify();
    end;

    local procedure AssertPlainStored()
    var
        Fresh: Record "BWR Plain";
    begin
        Fresh.Get('a');
        Assert.AreEqual(9, Fresh.Qty, 'stored');
    end;

    local procedure AssertWatchedStored()
    var
        Fresh: Record "BWR Watched";
    begin
        Fresh.Get('a');
        Assert.AreEqual(9, Fresh.Qty, 'stored');
    end;

    // Held by the variable's own Modify.
    [Test]
    procedure HeldOwnModify_Modify_Plain_Raises()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        PlainModifyAll();
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(SorryTxt);
    end;

    [Test]
    procedure HeldOwnModify_Modify_Watched_Writes()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        WatchedModifyAll();
        ModifyWatched(Held);
        AssertWatchedStored();
    end;

    [Test]
    procedure HeldOwnModify_Delete_Plain_Deletes()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        PlainModifyAll();
        Held.Delete();
        Assert.IsTrue(Held.IsEmpty(), 'row');
    end;

    [Test]
    procedure HeldOwnModify_Delete_Watched_Deletes()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        WatchedModifyAll();
        Held.Delete();
        Assert.IsTrue(Held.IsEmpty(), 'row');
    end;

    [Test]
    procedure HeldCopy_Modify_Watched_Writes()
    var
        Held: Record "BWR Watched";
        Copied: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        Copied := Held;
        WatchedModifyAll();
        ModifyWatched(Copied);
        AssertWatchedStored();
    end;

    [Test]
    procedure HeldOwnModifyCommitted_Modify_Watched_Writes()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        Commit();
        WatchedModifyAll();
        ModifyWatched(Held);
        AssertWatchedStored();
    end;

    [Test]
    procedure NotHeld_Delete_Plain_Raises()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        PlainModifyAll();
        asserterror Held.Delete();
        Assert.ExpectedError(SorryTxt);
    end;

    [Test]
    procedure NotHeld_Delete_Watched_Raises()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        WatchedModifyAll();
        asserterror Held.Delete();
        Assert.ExpectedError(WatchedStaleTxt);
    end;

    // LockTable and isolation.
    [Test]
    procedure LockTableBeforeGet_Modify_Plain_Writes()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.LockTable();
        Held.Get('a');
        PlainModifyAll();
        ModifyPlain(Held);
        AssertPlainStored();
    end;

    [Test]
    procedure LockTableBeforeGet_Modify_Watched_Writes()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.LockTable();
        Held.Get('a');
        WatchedModifyAll();
        ModifyWatched(Held);
        AssertWatchedStored();
    end;

    [Test]
    procedure LockTableBeforeGet_Delete_Plain_Deletes()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.LockTable();
        Held.Get('a');
        PlainModifyAll();
        Held.Delete();
        Assert.IsTrue(Held.IsEmpty(), 'row');
    end;

    [Test]
    procedure LockTableAfterGet_Modify_Plain_Raises()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        Held.LockTable();
        PlainModifyAll();
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(SorryTxt);
    end;

    [Test]
    procedure LockTableAfterGet_Modify_Watched_Raises()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        Held.LockTable();
        WatchedModifyAll();
        asserterror ModifyWatched(Held);
        Assert.ExpectedError(WatchedStaleTxt);
    end;

    [Test]
    procedure UpdLock_Modify_Plain_Raises()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.ReadIsolation := IsolationLevel::UpdLock;
        Held.Get('a');
        PlainModifyAll();
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(SorryTxt);
    end;

    [Test]
    procedure UpdLock_Modify_Watched_Writes()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.ReadIsolation := IsolationLevel::UpdLock;
        Held.Get('a');
        WatchedModifyAll();
        ModifyWatched(Held);
        AssertWatchedStored();
    end;

    [Test]
    procedure UpdLock_Delete_Plain_Deletes()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.ReadIsolation := IsolationLevel::UpdLock;
        Held.Get('a');
        PlainModifyAll();
        Held.Delete();
        Assert.IsTrue(Held.IsEmpty(), 'row');
    end;

    [Test]
    procedure RecordRefLock_Modify_Plain_Writes()
    var
        Held: Record "BWR Plain";
        Ref: RecordRef;
    begin
        Seed(true);
        Ref.Open(Database::"BWR Plain");
        Ref.LockTable();
        Held.Get('a');
        PlainModifyAll();
        ModifyPlain(Held);
        AssertPlainStored();
    end;

    [Test]
    procedure RecordRefLock_Modify_Watched_Writes()
    var
        Held: Record "BWR Watched";
        Ref: RecordRef;
    begin
        Seed(true);
        Ref.Open(Database::"BWR Watched");
        Ref.LockTable();
        Held.Get('a');
        WatchedModifyAll();
        ModifyWatched(Held);
        AssertWatchedStored();
    end;

    // The transaction has, or has not, written or locked the table.
    [Test]
    procedure HeldNoWriteInTxn_Modify_Plain_Raises()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        Commit();
        PlainOtherModify();
        Commit();
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(PlainStaleTxt);
    end;

    [Test]
    procedure HeldNoWriteInTxn_Modify_Watched_Raises()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        Commit();
        WatchedOtherModify();
        Commit();
        asserterror ModifyWatched(Held);
        Assert.ExpectedError(WatchedStaleTxt);
    end;

    [Test]
    procedure HeldOtherRowInserted_Modify_Plain_Writes()
    var
        Held: Record "BWR Plain";
        Extra: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        Commit();
        PlainOtherModify();
        Commit();
        Extra.Id := 'x';
        Extra.Insert();
        ModifyPlain(Held);
        AssertPlainStored();
    end;

    [Test]
    procedure HeldOtherRowInserted_Modify_Watched_Writes()
    var
        Held: Record "BWR Watched";
        Extra: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        Commit();
        WatchedOtherModify();
        Commit();
        Extra.Id := 'x';
        Extra.Insert();
        ModifyWatched(Held);
        AssertWatchedStored();
    end;

    [Test]
    procedure HeldLockTableAfterCommit_Modify_Watched_Writes()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        Commit();
        WatchedOtherModify();
        Commit();
        Held.LockTable();
        ModifyWatched(Held);
        AssertWatchedStored();
    end;

    [Test]
    procedure HeldNoRowModifyAllRolledBack_Modify_Plain_Raises()
    var
        Held: Record "BWR Plain";
        NoRow: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        Held.Qty := 6;
        Held.Modify();
        Commit();
        PlainOtherModify();
        Commit();
        NoRow.SetRange(Id, 'zz');
        NoRow.ModifyAll(Qty, 7);
        asserterror Error('x');
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(PlainStaleTxt);
    end;

    // Commit ends what the transaction holds of the table; the mark of the one-statement ModifyAll stays on the row.
    [Test]
    procedure UpdLockThenCommit_Modify_Plain_Raises()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.ReadIsolation := IsolationLevel::UpdLock;
        Held.Get('a');
        PlainModifyAll();
        Commit();
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(PlainStaleTxt);
    end;

    [Test]
    procedure UpdLockThenCommit_Modify_Watched_Raises()
    var
        Held: Record "BWR Watched";
    begin
        Seed(true);
        Held.ReadIsolation := IsolationLevel::UpdLock;
        Held.Get('a');
        WatchedModifyAll();
        Commit();
        asserterror ModifyWatched(Held);
        Assert.ExpectedError(WatchedStaleTxt);
    end;

    [Test]
    procedure LockTableThenCommit_Modify_Plain_Raises()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.LockTable();
        Held.Get('a');
        PlainModifyAll();
        Commit();
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(SorryTxt);
    end;

    // A later write of one row clears the mark of the one-statement ModifyAll; a ModifyAll over no row does not.
    [Test]
    procedure ModifyAllThenRowModify_Plain_Raises()
    var
        Held: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        PlainModifyAll();
        PlainOtherModify();
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(PlainStaleTxt);
    end;

    [Test]
    procedure ModifyAllThenRowModify_OpenRow_Plain_Writes()
    var
        Held: Record "BWR Plain";
    begin
        Seed(false);
        Held.Get('a');
        PlainModifyAll();
        PlainOtherModify();
        ModifyPlain(Held);
        AssertPlainStored();
    end;

    [Test]
    procedure ModifyAllThenNoRowModifyAll_Plain_Raises()
    var
        Held: Record "BWR Plain";
        NoRow: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        PlainModifyAll();
        NoRow.SetRange(Id, 'zz');
        NoRow.ModifyAll(Qty, 7);
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(SorryTxt);
    end;

    // The row is gone.
    [Test]
    procedure DeleteAll_Modify_Plain_DoesNotExist()
    var
        Held: Record "BWR Plain";
        Other: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        Other.SetRange(Id, 'a');
        Other.DeleteAll();
        asserterror ModifyPlain(Held);
        Assert.ExpectedError(NotExistTxt);
    end;

    [Test]
    procedure DeleteAll_Modify_Watched_DoesNotExist()
    var
        Held: Record "BWR Watched";
        Other: Record "BWR Watched";
    begin
        Seed(true);
        Held.Get('a');
        Other.SetRange(Id, 'a');
        Other.DeleteAll();
        asserterror ModifyWatched(Held);
        Assert.ExpectedError(NotExistTxt);
    end;

    [Test]
    procedure DeleteAll_Delete_Plain_DoesNotExist()
    var
        Held: Record "BWR Plain";
        Other: Record "BWR Plain";
    begin
        Seed(true);
        Held.Get('a');
        Other.SetRange(Id, 'a');
        Other.DeleteAll();
        asserterror Held.Delete();
        Assert.ExpectedError(NotExistTxt);
    end;
}
