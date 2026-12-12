// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// BC versions: 27, 28, 29
// Facts: compare the stale buffer before and after a write when neither or only one database hook is enabled.
// The fixture tables are in FailedInsertDatabaseHooks.al.
// The test deletes its seeded rows after the assertions and on the next Initialize if interrupted.

using System.TestLibraries.Utilities;

// local object: count only the callbacks of the single-hook control tables in this test codeunit.
codeunit 69571 "REC Control Hook Observer"
{
    SingleInstance = true;

    var
        Inserts: Integer;
        Modifies: Integer;

    internal procedure Reset()
    begin
        Inserts := 0;
        Modifies := 0;
    end;

    internal procedure InsertCount(): Integer
    begin
        exit(Inserts);
    end;

    internal procedure ModifyCount(): Integer
    begin
        exit(Modifies);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Enable(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        OnDatabaseInsert := OnDatabaseInsert or (TableId = Database::"REC Insert Hook Only Row");
        OnDatabaseModify := OnDatabaseModify or (TableId = Database::"REC Modify Hook Only Row");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure ObserveInsert(RecRef: RecordRef)
    begin
        if RecRef.Number = Database::"REC Insert Hook Only Row" then
            Inserts += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure ObserveModify(RecRef: RecordRef)
    begin
        if RecRef.Number = Database::"REC Modify Hook Only Row" then
            Modifies += 1;
    end;
}

codeunit 69573 "REC Failed Insert Controls"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Events: Codeunit "REC Control Hook Observer";

    [Test]
    procedure Record_Modify_NoHooksReadBeforeWrite_RaisesRecordChanged()
    // CLAIM: The stale-version error also occurs with both hooks disabled.
    var
        Source: Record "REC Unguarded Hook Row";
        Target: Record "REC Unguarded Hook Row";
    begin
        Initialize();
        Events.Reset();
        Source.FindSet();
        Source.TestField(Id, 10);
        Target := Source;
        Target.Id := 20;
        Target.Qty := 99;
        if Target.Insert(false) then
            Error('The target key already exists.');
        asserterror Target.Modify(false);
        Assert.AreEqual('DB:RecordChanged', GetLastErrorCode(), 'Reading before a table write leaves the copied version stale.');
        Assert.AreEqual('The changes to the REC Unguarded Hook Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''20''', GetLastErrorText(), 'Complete stale target error.');
        Target.Get(20);
        Target.TestField(Qty, 20);
        Assert.AreEqual(0, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
        Assert.AreEqual(0, Events.ModifyCount(), 'Database Modify callbacks for the stale save.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_NoHooksAfterInsertAndNext_Writes()
    // CLAIM: A write before the read lets the stale copy save with this hook setup.
    var
        Seed: Record "REC Unguarded Hook Row";
        Source: Record "REC Unguarded Hook Row";
        Target: Record "REC Unguarded Hook Row";
    begin
        Initialize();
        Seed.Id := 5;
        Seed.Qty := 5;
        Seed.Insert(false);
        Events.Reset();
        Source.FindSet();
        if Source.Next() <> 1 then
            Error('Scan reached the next source row.');
        Source.TestField(Id, 10);
        Target := Source;
        Target.Id := 20;
        Target.Qty := 99;
        if Target.Insert(false) then
            Error('The target key already exists.');
        Target.Modify(false);
        Target.Get(20);
        Target.TestField(Qty, 99);
        Assert.AreEqual(0, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
        Assert.AreEqual(0, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_InsertHookOnlyAfterInsertAndNext_Writes()
    // CLAIM: A write before the read lets the stale copy save with this hook setup.
    var
        Seed: Record "REC Insert Hook Only Row";
        Source: Record "REC Insert Hook Only Row";
        Target: Record "REC Insert Hook Only Row";
    begin
        Initialize();
        Seed.Id := 5;
        Seed.Qty := 5;
        Seed.Insert(false);
        Events.Reset();
        Source.FindSet();
        if Source.Next() <> 1 then
            Error('Scan reached the next source row.');
        Source.TestField(Id, 10);
        Target := Source;
        Target.Id := 20;
        Target.Qty := 99;
        if Target.Insert(false) then
            Error('The target key already exists.');
        Target.Modify(false);
        Target.Get(20);
        Target.TestField(Qty, 99);
        Assert.AreEqual(1, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
        Assert.AreEqual(0, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_ModifyHookOnlyAfterInsertAndNext_Writes()
    // CLAIM: A write before the read lets the stale copy save with this hook setup.
    var
        Seed: Record "REC Modify Hook Only Row";
        Source: Record "REC Modify Hook Only Row";
        Target: Record "REC Modify Hook Only Row";
    begin
        Initialize();
        Seed.Id := 5;
        Seed.Qty := 5;
        Seed.Insert(false);
        Events.Reset();
        Source.FindSet();
        if Source.Next() <> 1 then
            Error('Scan reached the next source row.');
        Source.TestField(Id, 10);
        Target := Source;
        Target.Id := 20;
        Target.Qty := 99;
        if Target.Insert(false) then
            Error('The target key already exists.');
        Target.Modify(false);
        Target.Get(20);
        Target.TestField(Qty, 99);
        Assert.AreEqual(0, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_InsertHookOnlyReadBeforeWrite_RaisesRecordChanged()
    // CLAIM: The stale-version error also occurs with only the Insert database hook enabled.
    var
        Source: Record "REC Insert Hook Only Row";
        Target: Record "REC Insert Hook Only Row";
    begin
        Initialize();
        Events.Reset();
        Source.FindSet();
        Source.TestField(Id, 10);
        Target := Source;
        Target.Id := 20;
        Target.Qty := 99;
        if Target.Insert(false) then
            Error('The target key already exists.');
        asserterror Target.Modify(false);
        Assert.AreEqual('DB:RecordChanged', GetLastErrorCode(), 'Reading before a table write leaves the copied version stale.');
        Assert.AreEqual('The changes to the REC Insert Hook Only Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''20''', GetLastErrorText(), 'Complete stale target error.');
        Target.Get(20);
        Target.TestField(Qty, 20);
        Assert.AreEqual(1, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
        Assert.AreEqual(0, Events.ModifyCount(), 'Database Modify callbacks for the stale save.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_ModifyHookOnlyReadBeforeWrite_RaisesRecordChanged()
    // CLAIM: The stale-version error also occurs with only the Modify database hook enabled.
    var
        Source: Record "REC Modify Hook Only Row";
        Target: Record "REC Modify Hook Only Row";
    begin
        Initialize();
        Events.Reset();
        Source.FindSet();
        Source.TestField(Id, 10);
        Target := Source;
        Target.Id := 20;
        Target.Qty := 99;
        if Target.Insert(false) then
            Error('The target key already exists.');
        asserterror Target.Modify(false);
        Assert.AreEqual('DB:RecordChanged', GetLastErrorCode(), 'Reading before a table write leaves the copied version stale.');
        Assert.AreEqual('The changes to the REC Modify Hook Only Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''20''', GetLastErrorText(), 'Complete stale target error.');
        Target.Get(20);
        Target.TestField(Qty, 20);
        Assert.AreEqual(0, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the stale save.');
        CleanUp();
    end;

    local procedure Initialize()
    var
        Plain: Record "REC Unguarded Hook Row";
        InsertOnly: Record "REC Insert Hook Only Row";
        ModifyOnly: Record "REC Modify Hook Only Row";
    begin
        Plain.DeleteAll();
        InsertOnly.DeleteAll();
        ModifyOnly.DeleteAll();

        Plain.Id := 10;
        Plain.Qty := 10;
        Plain.Insert(false);
        Plain.Id := 20;
        Plain.Qty := 20;
        Plain.Insert(false);

        InsertOnly.Id := 10;
        InsertOnly.Qty := 10;
        InsertOnly.Insert(false);
        InsertOnly.Id := 20;
        InsertOnly.Qty := 20;
        InsertOnly.Insert(false);

        ModifyOnly.Id := 10;
        ModifyOnly.Qty := 10;
        ModifyOnly.Insert(false);
        ModifyOnly.Id := 20;
        ModifyOnly.Qty := 20;
        ModifyOnly.Insert(false);
        Commit();
        Events.Reset();
    end;

    local procedure CleanUp()
    var
        Plain: Record "REC Unguarded Hook Row";
        InsertOnly: Record "REC Insert Hook Only Row";
        ModifyOnly: Record "REC Modify Hook Only Row";
    begin
        Plain.DeleteAll();
        InsertOnly.DeleteAll();
        ModifyOnly.DeleteAll();
        Commit();
    end;
}
