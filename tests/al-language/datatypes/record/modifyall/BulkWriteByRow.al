// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
// Scope: in-scope
// Fixtures used: Assert; own tables 76851 (Plain) and 76852 (Watched) and subscriber codeunit 76853.
//
// ModifyAll and DeleteAll run as one statement, or row by row. A subscriber of "Global Triggers".GetDatabaseTableTriggerSetup
// that sets the Modify and Delete flags for a table makes them run row by row. What a later write through another variable
// does depends on which way ran.
//   "BWR Watched": this app's own subscriber sets the flags, so the result does not depend on the installed apps.
//   "BWR Plain": no subscriber here. A container with Microsoft's Tests-TestLibraries installed (BcContainerHelper's
//   Windows container) sets the flags for every table and answers like "BWR Watched". The Plain values below hold only
//   without those apps, which is how this app runs.
// Observed on BC on Linux 28.5 with no other app installed. Not measured: SystemRowVersion on Windows, a committed row
//   before ModifyAll on Windows.
// BC versions: 27, 28, 29

table 76851 "BWR Plain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Text[20]) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 76852 "BWR Watched"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Text[20]) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 76853 "BWR Flags"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean)
    begin
        if TableId <> Database::"BWR Watched" then
            exit;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
    end;
}

codeunit 76854 "Test Bulk Write By Row"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Plain: Record "BWR Plain";
        PlainOther: Record "BWR Plain";
        Watched: Record "BWR Watched";
        WatchedOther: Record "BWR Watched";
        SorryTxt: Label 'Sorry, we just updated this page. Reopen it, and try again.', Locked = true;
        WatchedStaleTxt: Label 'The changes to the BWR Watched record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.', Locked = true;

    // Row 'a' with Qty 5, committed or left in the open transaction.
    local procedure Seed(CommitRow: Boolean)
    begin
        Clear(Plain);
        Clear(PlainOther);
        Clear(Watched);
        Clear(WatchedOther);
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
        Plain.Get('a');
        Watched.Get('a');
    end;

    local procedure PlainModifyAll()
    begin
        PlainOther.SetRange(Id, 'a');
        PlainOther.ModifyAll(Qty, 7);
    end;

    local procedure WatchedModifyAll()
    begin
        WatchedOther.SetRange(Id, 'a');
        WatchedOther.ModifyAll(Qty, 7);
    end;

    local procedure ModifyPlain()
    begin
        Plain.Qty := 9;
        Plain.Modify();
    end;

    local procedure ModifyWatched()
    begin
        Watched.Qty := 9;
        Watched.Modify();
    end;

    [Test]
    procedure OpenRowOtherVariable_Plain_Raises()
    begin
        Seed(false);
        PlainModifyAll();
        asserterror ModifyPlain();
        Assert.ExpectedError(SorryTxt);
    end;

    [Test]
    procedure OpenRowOtherVariable_Watched_Writes()
    begin
        Seed(false);
        WatchedModifyAll();
        ModifyWatched();
        Watched.Get('a');
        Assert.AreEqual(9, Watched.Qty, 'stored');
    end;

    [Test]
    procedure OpenRowSameVariable_Plain_Raises()
    begin
        Seed(false);
        Plain.SetRange(Id, 'a');
        Plain.ModifyAll(Qty, 7);
        asserterror ModifyPlain();
        Assert.ExpectedError(SorryTxt);
    end;

    [Test]
    procedure OpenRowSameVariable_Watched_Writes()
    begin
        Seed(false);
        Watched.SetRange(Id, 'a');
        Watched.ModifyAll(Qty, 7);
        ModifyWatched();
        Watched.Get('a');
        Assert.AreEqual(9, Watched.Qty, 'stored');
    end;

    [Test]
    procedure OpenRowModifyFirst_Plain_Raises()
    begin
        Seed(false);
        Plain.Qty := 6;
        Plain.Modify();
        PlainModifyAll();
        asserterror ModifyPlain();
        Assert.ExpectedError(SorryTxt);
    end;

    [Test]
    procedure OpenRowModifyFirst_Watched_Writes()
    begin
        Seed(false);
        Watched.Qty := 6;
        Watched.Modify();
        WatchedModifyAll();
        ModifyWatched();
        Watched.Get('a');
        Assert.AreEqual(9, Watched.Qty, 'stored');
    end;

    [Test]
    procedure OpenRowDelete_BothDelete()
    begin
        Seed(false);
        PlainModifyAll();
        WatchedModifyAll();
        Plain.Delete();
        Watched.Delete();
        Assert.IsTrue(Plain.IsEmpty(), 'plain row');
        Assert.IsTrue(Watched.IsEmpty(), 'watched row');
    end;

    [Test]
    procedure CommittedRow_Plain_RaisesShortText()
    begin
        Seed(true);
        PlainModifyAll();
        asserterror ModifyPlain();
        Assert.ExpectedError(SorryTxt);
    end;

    [Test]
    procedure CommittedRow_Watched_RaisesLongText()
    begin
        Seed(true);
        WatchedModifyAll();
        asserterror ModifyWatched();
        Assert.ExpectedError(WatchedStaleTxt);
    end;

    [Test]
    procedure SameValue_Plain_NewVersion()
    var
        Fresh: Record "BWR Plain";
        Stamp: DateTime;
        Version: BigInteger;
        LastUsed: BigInteger;
    begin
        Seed(true);
        Stamp := Plain.SystemModifiedAt;
        Version := Plain.SystemRowVersion;
        Sleep(50);
        LastUsed := Database.LastUsedRowVersion();
        PlainOther.SetRange(Id, 'a');
        PlainOther.ModifyAll(Qty, 5);
        Assert.AreNotEqual(LastUsed, Database.LastUsedRowVersion(), 'last used row version');
        Fresh.Get('a');
        Assert.AreNotEqual(Stamp, Fresh.SystemModifiedAt, 'SystemModifiedAt');
        Assert.AreNotEqual(Version, Fresh.SystemRowVersion, 'SystemRowVersion');
        asserterror ModifyPlain();
        Assert.ExpectedError(SorryTxt);
    end;

    [Test]
    procedure SameValue_Watched_NoWrite()
    var
        Fresh: Record "BWR Watched";
        Stamp: DateTime;
        Version: BigInteger;
        LastUsed: BigInteger;
    begin
        Seed(true);
        Stamp := Watched.SystemModifiedAt;
        Version := Watched.SystemRowVersion;
        Sleep(50);
        LastUsed := Database.LastUsedRowVersion();
        WatchedOther.SetRange(Id, 'a');
        WatchedOther.ModifyAll(Qty, 5);
        Assert.AreEqual(LastUsed, Database.LastUsedRowVersion(), 'last used row version');
        Fresh.Get('a');
        Assert.AreEqual(Stamp, Fresh.SystemModifiedAt, 'SystemModifiedAt');
        Assert.AreEqual(Version, Fresh.SystemRowVersion, 'SystemRowVersion');
        ModifyWatched();
        Watched.Get('a');
        Assert.AreEqual(9, Watched.Qty, 'stored');
    end;

    // Leaves both held variables behind the committed row: each wrote it, then another variable wrote and committed it.
    local procedure MakeStale()
    var
        OtherPlain: Record "BWR Plain";
        OtherWatched: Record "BWR Watched";
    begin
        Seed(true);
        ModifyPlain();
        ModifyWatched();
        Commit();
        OtherPlain.Get('a');
        OtherPlain.Qty := 7;
        OtherPlain.Modify();
        OtherWatched.Get('a');
        OtherWatched.Qty := 7;
        OtherWatched.Modify();
        Commit();
    end;

    [Test]
    procedure NoRowModifyAll_Plain_StaleWriteAccepted()
    begin
        MakeStale();
        PlainOther.SetRange(Id, 'zz');
        PlainOther.ModifyAll(Qty, 3);
        ModifyPlain();
        Plain.Get('a');
        Assert.AreEqual(9, Plain.Qty, 'stored');
    end;

    [Test]
    procedure NoRowModifyAll_Watched_StaleWriteRaises()
    begin
        MakeStale();
        WatchedOther.SetRange(Id, 'zz');
        WatchedOther.ModifyAll(Qty, 3);
        asserterror ModifyWatched();
        Assert.ExpectedError(WatchedStaleTxt);
    end;

    [Test]
    procedure NoRowDeleteAll_Plain_StaleWriteAccepted()
    begin
        MakeStale();
        PlainOther.SetRange(Id, 'zz');
        PlainOther.DeleteAll();
        ModifyPlain();
        Plain.Get('a');
        Assert.AreEqual(9, Plain.Qty, 'stored');
    end;

    [Test]
    procedure NoRowDeleteAll_Watched_StaleWriteRaises()
    begin
        MakeStale();
        WatchedOther.SetRange(Id, 'zz');
        WatchedOther.DeleteAll();
        asserterror ModifyWatched();
        Assert.ExpectedError(WatchedStaleTxt);
    end;
}
