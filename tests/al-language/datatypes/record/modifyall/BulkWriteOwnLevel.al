// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope
// Fixtures used: Assert; tables 76851 "BWR Plain" and 76852 "BWR Watched" and subscriber 76853 of BulkWriteByRow.al.
//
// The writing variable sets its own ReadIsolation after its Get. Another variable then runs a ModifyAll over the row, and
// the first variable writes. Each level gives the same result, on a buffer read from an uncommitted row ("Uncommitted")
// and from a committed one ("Committed").
//   "BWR Plain": ModifyAll is one statement. These values hold only without Microsoft's Tests-TestLibraries and
//   Data Archive installed (see BulkWriteByRow.al), which is how this app runs.
//   "BWR Watched": ModifyAll runs row by row, whatever apps are installed.
// Observed on BC on Linux 28.5 with no other app installed.
// BC versions: 27, 28, 29

codeunit 76860 "Test Bulk Write Own Level"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SorryTxt: Label 'Sorry, we just updated this page. Reopen it, and try again.', Locked = true;
        WatchedStaleTxt: Label 'The changes to the BWR Watched record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.', Locked = true;

    local procedure Plain(Level: IsolationLevel; CommitRow: Boolean; IsDelete: Boolean)
    var
        Rec: Record "BWR Plain";
        Other: Record "BWR Plain";
    begin
        Rec.DeleteAll();
        Commit();
        Rec.Id := 'a';
        Rec.Qty := 5;
        Rec.Insert();
        if CommitRow then
            Commit();
        Rec.Get('a');
        Rec.ReadIsolation := Level;
        Other.SetRange(Id, 'a');
        Other.ModifyAll(Qty, 7);
        Rec.Qty := 9;

        if IsDelete and not CommitRow then begin
            Rec.Delete();
            Assert.IsFalse(Other.Get('a'), 'the row is deleted');
        end else begin
            if IsDelete then
                asserterror Rec.Delete()
            else
                asserterror Rec.Modify();
            Assert.ExpectedError(SorryTxt);
        end;
    end;

    local procedure Watched(Level: IsolationLevel; CommitRow: Boolean; IsDelete: Boolean)
    var
        Rec: Record "BWR Watched";
        Other: Record "BWR Watched";
    begin
        Rec.DeleteAll();
        Commit();
        Rec.Id := 'a';
        Rec.Qty := 5;
        Rec.Insert();
        if CommitRow then
            Commit();
        Rec.Get('a');
        Rec.ReadIsolation := Level;
        Other.SetRange(Id, 'a');
        Other.ModifyAll(Qty, 7);
        Rec.Qty := 9;

        if CommitRow then begin
            if IsDelete then
                asserterror Rec.Delete()
            else
                asserterror Rec.Modify();
            Assert.ExpectedError(WatchedStaleTxt);
            exit;
        end;
        if IsDelete then begin
            Rec.Delete();
            Assert.IsFalse(Other.Get('a'), 'the row is deleted');
        end else begin
            Rec.Modify();
            Other.Get('a');
            Assert.AreEqual(9, Other.Qty, 'the later Modify is stored');
        end;
    end;

    [Test]
    procedure UpdLock_Uncommitted_Modify_Plain_Raises()
    begin
        Plain(IsolationLevel::UpdLock, false, false);
    end;

    [Test]
    procedure UpdLock_Uncommitted_Delete_Plain_Deletes()
    begin
        Plain(IsolationLevel::UpdLock, false, true);
    end;

    [Test]
    procedure UpdLock_Committed_Modify_Plain_Raises()
    begin
        Plain(IsolationLevel::UpdLock, true, false);
    end;

    [Test]
    procedure UpdLock_Committed_Delete_Plain_Raises()
    begin
        Plain(IsolationLevel::UpdLock, true, true);
    end;

    [Test]
    procedure RepeatableRead_Uncommitted_Modify_Plain_Raises()
    begin
        Plain(IsolationLevel::RepeatableRead, false, false);
    end;

    [Test]
    procedure RepeatableRead_Uncommitted_Delete_Plain_Deletes()
    begin
        Plain(IsolationLevel::RepeatableRead, false, true);
    end;

    [Test]
    procedure RepeatableRead_Committed_Modify_Plain_Raises()
    begin
        Plain(IsolationLevel::RepeatableRead, true, false);
    end;

    [Test]
    procedure RepeatableRead_Committed_Delete_Plain_Raises()
    begin
        Plain(IsolationLevel::RepeatableRead, true, true);
    end;

    [Test]
    procedure ReadCommitted_Uncommitted_Modify_Plain_Raises()
    begin
        Plain(IsolationLevel::ReadCommitted, false, false);
    end;

    [Test]
    procedure ReadCommitted_Uncommitted_Delete_Plain_Deletes()
    begin
        Plain(IsolationLevel::ReadCommitted, false, true);
    end;

    [Test]
    procedure ReadCommitted_Committed_Modify_Plain_Raises()
    begin
        Plain(IsolationLevel::ReadCommitted, true, false);
    end;

    [Test]
    procedure ReadCommitted_Committed_Delete_Plain_Raises()
    begin
        Plain(IsolationLevel::ReadCommitted, true, true);
    end;

    [Test]
    procedure ReadUncommitted_Uncommitted_Modify_Plain_Raises()
    begin
        Plain(IsolationLevel::ReadUncommitted, false, false);
    end;

    [Test]
    procedure ReadUncommitted_Uncommitted_Delete_Plain_Deletes()
    begin
        Plain(IsolationLevel::ReadUncommitted, false, true);
    end;

    [Test]
    procedure ReadUncommitted_Committed_Modify_Plain_Raises()
    begin
        Plain(IsolationLevel::ReadUncommitted, true, false);
    end;

    [Test]
    procedure ReadUncommitted_Committed_Delete_Plain_Raises()
    begin
        Plain(IsolationLevel::ReadUncommitted, true, true);
    end;

    [Test]
    procedure UpdLock_Uncommitted_Modify_Watched_Writes()
    begin
        Watched(IsolationLevel::UpdLock, false, false);
    end;

    [Test]
    procedure UpdLock_Uncommitted_Delete_Watched_Deletes()
    begin
        Watched(IsolationLevel::UpdLock, false, true);
    end;

    [Test]
    procedure UpdLock_Committed_Modify_Watched_Raises()
    begin
        Watched(IsolationLevel::UpdLock, true, false);
    end;

    [Test]
    procedure UpdLock_Committed_Delete_Watched_Raises()
    begin
        Watched(IsolationLevel::UpdLock, true, true);
    end;

    [Test]
    procedure RepeatableRead_Uncommitted_Modify_Watched_Writes()
    begin
        Watched(IsolationLevel::RepeatableRead, false, false);
    end;

    [Test]
    procedure RepeatableRead_Uncommitted_Delete_Watched_Deletes()
    begin
        Watched(IsolationLevel::RepeatableRead, false, true);
    end;

    [Test]
    procedure RepeatableRead_Committed_Modify_Watched_Raises()
    begin
        Watched(IsolationLevel::RepeatableRead, true, false);
    end;

    [Test]
    procedure RepeatableRead_Committed_Delete_Watched_Raises()
    begin
        Watched(IsolationLevel::RepeatableRead, true, true);
    end;

    [Test]
    procedure ReadCommitted_Uncommitted_Modify_Watched_Writes()
    begin
        Watched(IsolationLevel::ReadCommitted, false, false);
    end;

    [Test]
    procedure ReadCommitted_Uncommitted_Delete_Watched_Deletes()
    begin
        Watched(IsolationLevel::ReadCommitted, false, true);
    end;

    [Test]
    procedure ReadCommitted_Committed_Modify_Watched_Raises()
    begin
        Watched(IsolationLevel::ReadCommitted, true, false);
    end;

    [Test]
    procedure ReadCommitted_Committed_Delete_Watched_Raises()
    begin
        Watched(IsolationLevel::ReadCommitted, true, true);
    end;

    [Test]
    procedure ReadUncommitted_Uncommitted_Modify_Watched_Writes()
    begin
        Watched(IsolationLevel::ReadUncommitted, false, false);
    end;

    [Test]
    procedure ReadUncommitted_Uncommitted_Delete_Watched_Deletes()
    begin
        Watched(IsolationLevel::ReadUncommitted, false, true);
    end;

    [Test]
    procedure ReadUncommitted_Committed_Modify_Watched_Raises()
    begin
        Watched(IsolationLevel::ReadUncommitted, true, false);
    end;

    [Test]
    procedure ReadUncommitted_Committed_Delete_Watched_Raises()
    begin
        Watched(IsolationLevel::ReadUncommitted, true, true);
    end;
}
