// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// BC versions: 27, 28, 29
// Facts: observe duplicate Insert and the subsequent Modify, saved values, and database callback counts.
// Vary the earlier write's order and key, FindSet versus Next, and the enabled database callbacks.
// Not measured: callback table reads or locks, callback buffer changes, RecordRef writes, TryFunction, or a second Next.
// local object: each fixture table has a fixed hook setup, and its committed seed is isolated from other tests.
// Test methods delete their committed seed and pending rows on success. Initialize also clears rows from any interrupted test.

using System.TestLibraries.Utilities;

table 69576 "REC Database Hook Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 69572 "REC Unguarded Hook Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 69574 "REC Insert Hook Only Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 69575 "REC Modify Hook Only Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 69577 "REC Database Hook Observer"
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
        OnDatabaseInsert := OnDatabaseInsert or (TableId in [Database::"REC Database Hook Row", Database::"REC Insert Hook Only Row"]);
        OnDatabaseModify := OnDatabaseModify or (TableId in [Database::"REC Database Hook Row", Database::"REC Modify Hook Only Row"]);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure ObserveInsert(RecRef: RecordRef)
    begin
        if RecRef.Number in [Database::"REC Database Hook Row", Database::"REC Insert Hook Only Row"] then
            Inserts += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure ObserveModify(RecRef: RecordRef)
    begin
        if RecRef.Number in [Database::"REC Database Hook Row", Database::"REC Modify Hook Only Row"] then
            Modifies += 1;
    end;
}

codeunit 69578 "REC Failed Insert DB Hook"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Events: Codeunit "REC Database Hook Observer";

    [Test]
    procedure Record_Modify_FailedInsertReadBeforeWrite_RaisesRecordChanged()
    // CLAIM: Reading before a write leaves the moved buffer stale.
    var
        Source: Record "REC Database Hook Row";
        Target: Record "REC Database Hook Row";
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
        Target.Get(20);
        Target.TestField(Qty, 20);
        Assert.AreEqual(1, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_FailedInsertAfterInsertAndNext_Writes()
    // CLAIM: FindSet followed by Next sees an earlier same-table Insert.
    var
        Seed: Record "REC Database Hook Row";
        Source: Record "REC Database Hook Row";
        Target: Record "REC Database Hook Row";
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
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        Source.Get(10);
        Source.TestField(Qty, 10);
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_FailedInsertAfterInsertAndModifyAndFindSet_Writes()
    // CLAIM: The first FindSet row sees an earlier same-table Insert and Modify.
    var
        Seed: Record "REC Database Hook Row";
        Source: Record "REC Database Hook Row";
        Target: Record "REC Database Hook Row";
    begin
        Initialize();
        Seed.Id := 30;
        Seed.Qty := 30;
        Seed.Insert(false);
        Seed.Get(30);
        Seed.Qty += 1;
        Seed.Modify(false);
        Events.Reset();
        Source.FindSet();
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
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        Source.Get(10);
        Source.TestField(Qty, 10);
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_FailedInsertOnSuccessiveFindSetRows_WritesBothTargets()
    // CLAIM: Next sees the version after the previous target is saved.
    var
        Seed: Record "REC Database Hook Row";
        Source: Record "REC Database Hook Row";
        Target: Record "REC Database Hook Row";
    begin
        Initialize();
        Seed.Id := 11;
        Seed.Qty := 11;
        Seed.Insert(false);
        Seed.Id := 21;
        Seed.Qty := 21;
        Seed.Insert(false);
        Commit();
        Seed.Id := 30;
        Seed.Qty := 30;
        Seed.Insert(false);
        Seed.Get(30);
        Seed.Qty += 1;
        Seed.Modify(false);
        Events.Reset();
        Source.FindSet();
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
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        if Source.Next() <> 1 then
            Error('Scan reached the second source row.');
        Source.TestField(Id, 11);
        Target := Source;
        Target.Id := 21;
        Target.Qty := 100;
        if Target.Insert(false) then
            Error('The target key already exists.');
        Target.Modify(false);
        Target.Get(21);
        Target.TestField(Qty, 100);
        Assert.AreEqual(2, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
        Assert.AreEqual(2, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_FailedInsertAfterDeleteAndInsertAndNext_Writes()
    // CLAIM: FindSet and Next see a third-row Delete before the Insert.
    var
        Seed: Record "REC Database Hook Row";
        Source: Record "REC Database Hook Row";
        Target: Record "REC Database Hook Row";
    begin
        Initialize();
        Seed.Get(40);
        Seed.Delete(false);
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
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_FailedInsertAfterEarlierTargetModify_Writes()
    // CLAIM: An earlier Modify of the target does not stop the stale copy from saving.
    var
        Seed: Record "REC Database Hook Row";
        Source: Record "REC Database Hook Row";
        Target: Record "REC Database Hook Row";
    begin
        Initialize();
        Seed.Id := 30;
        Seed.Qty := 30;
        Seed.Insert(false);
        Seed.Get(20);
        Seed.Qty += 1;
        Seed.Modify(false);
        Events.Reset();
        Source.FindSet();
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
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_FailedInsertAfterEarlierSourceModify_Writes()
    // CLAIM: A source modified before the read remains older than the next target write.
    var
        Seed: Record "REC Database Hook Row";
        Source: Record "REC Database Hook Row";
        Target: Record "REC Database Hook Row";
    begin
        Initialize();
        Seed.Get(10);
        Seed.Qty += 1;
        Seed.Modify(false);
        Seed.Get(20);
        Seed.Qty += 1;
        Seed.Modify(false);
        Events.Reset();
        Source.FindSet();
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
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        Source.Get(10);
        Source.TestField(Qty, 11);
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_FailedInsertAfterInsertOfSource_Writes()
    // CLAIM: The inserted source is older than the target modified after that Insert.
    var
        Seed: Record "REC Database Hook Row";
        Source: Record "REC Database Hook Row";
        Target: Record "REC Database Hook Row";
    begin
        Initialize();
        Seed.Id := 5;
        Seed.Qty := 5;
        Seed.Insert(false);
        Seed.Get(20);
        Seed.Qty += 1;
        Seed.Modify(false);
        Events.Reset();
        Source.FindSet();
        Source.TestField(Id, 5);
        Target := Source;
        Target.Id := 20;
        Target.Qty := 99;
        if Target.Insert(false) then
            Error('The target key already exists.');
        Target.Modify(false);
        Target.Get(20);
        Target.TestField(Qty, 99);
        Assert.AreEqual(1, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        CleanUp();
    end;

    [Test]
    procedure Record_Modify_FailedInsertAfterInsertOnlyAndFindSet_Writes()
    // CLAIM: The first FindSet row sees an earlier same-table Insert alone.
    var
        Seed: Record "REC Database Hook Row";
        Source: Record "REC Database Hook Row";
        Target: Record "REC Database Hook Row";
    begin
        Initialize();
        Seed.Id := 30;
        Seed.Qty := 30;
        Seed.Insert(false);
        Events.Reset();
        Source.FindSet();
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
        Assert.AreEqual(1, Events.ModifyCount(), 'Database Modify callbacks for the save.');
        CleanUp();
    end;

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
        Target.Get(20);
        Target.TestField(Qty, 20);
        Assert.AreEqual(0, Events.InsertCount(), 'Database Insert callbacks for the duplicate attempt.');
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

    local procedure Initialize()
    var
        Hooked: Record "REC Database Hook Row";
        Plain: Record "REC Unguarded Hook Row";
        InsertOnly: Record "REC Insert Hook Only Row";
        ModifyOnly: Record "REC Modify Hook Only Row";
    begin
        Hooked.DeleteAll();
        Plain.DeleteAll();
        InsertOnly.DeleteAll();
        ModifyOnly.DeleteAll();

        Hooked.Id := 10;
        Hooked.Qty := 10;
        Hooked.Insert(false);
        Hooked.Id := 20;
        Hooked.Qty := 20;
        Hooked.Insert(false);
        Hooked.Id := 40;
        Hooked.Qty := 40;
        Hooked.Insert(false);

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
        Hooked: Record "REC Database Hook Row";
        Plain: Record "REC Unguarded Hook Row";
        InsertOnly: Record "REC Insert Hook Only Row";
        ModifyOnly: Record "REC Modify Hook Only Row";
    begin
        Hooked.DeleteAll();
        Plain.DeleteAll();
        InsertOnly.DeleteAll();
        ModifyOnly.DeleteAll();
        Commit();
    end;
}
