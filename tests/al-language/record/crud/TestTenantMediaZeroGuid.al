// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

codeunit 51775 "REC TenantMediaZeroGu Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DirectTenantMediaInsertKeepsExplicitZeroGuid()
    // CLAIM: The explicit zero GUID is preserved and a second insert with that key returns false.
    var
        MediaRow: Record "Tenant Media";
        Id: Guid;
    begin
        Initialize();
        if MediaRow.Get(Id) then
            Error('The synthetic tenant already contains a zero GUID media row.');
        MediaRow.Init();
        MediaRow.ID := Id;
        MediaRow.Description := 'Synthetic placeholder';
        MediaRow.Insert(false);
        if MediaRow.ID <> Id then
            Error('Insert replaced the zero GUID.');
        Clear(MediaRow);
        MediaRow.Get(Id);
        MediaRow.TestField(Description, 'Synthetic placeholder');
        if MediaRow.Insert(false) then
            Error('A second zero GUID Insert unexpectedly succeeded.');
        MediaRow.Delete();
    end;

    local procedure Initialize()
    var
        Source: Record "REC Empty Media Source";
        Publisher: Record "REC Key Publisher";
        MediaRow: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if MediaRow.Get(EmptyId) then
            Error('The synthetic tenant already contains a zero GUID media row.');
        Source.DeleteAll();
        Publisher.DeleteAll();
        // Tenant Media is shared. Only touch the test's own key, never bulk-delete media.
    end;

    [Test]
    procedure Record_CalcFields_NullMediaIdSubscriber_ContentEmpty()
    // CLAIM: An automatic reader sees empty Content after a manually bound subscriber writes the empty Media ID.
    var
        Source: Record "REC Empty Media Source";
        Subscriber: Codeunit "REC Empty Media Writer";
        EmptyId: Guid;
        Seen: Boolean;
    begin
        Initialize();
        BindSubscription(Subscriber);
        Source.ReadPicture();
        Source.CheckPicture(Seen);
        UnbindSubscription(Subscriber);
        if not Seen then
            Error('The reader did not run.');
        CheckAndRemove(EmptyId, 'Empty picture');
    end;

    [Test]
    procedure Record_CalcFields_DirectWriter_Empty()
    // CLAIM: An automatic reader sees empty Content after a direct test-method write.
    var
        Source: Record "REC Empty Media Source";
        Row: Record "Tenant Media";
        EmptyId: Guid;
        Seen: Boolean;
    begin
        Initialize();
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Empty picture';
        Row.Insert(false);
        Source.CheckPicture(Seen);
        if not Seen then
            Error('The reader did not run.');
        CheckAndRemove(EmptyId, 'Empty picture');
    end;

    [Test]
    procedure Record_CalcFields_AutoWriter_Empty()
    // CLAIM: An automatic reader sees empty Content after an automatic subscriber writes the row.
    var
        Source: Record "REC Empty Media Source";
        EmptyId: Guid;
        Seen: Boolean;
    begin
        Initialize();
        Source.AutoWrite();
        Source.CheckPicture(Seen);
        if not Seen then
            Error('The reader did not run.');
        CheckAndRemove(EmptyId, 'Empty picture');
    end;

    [Test]
    procedure Record_Get_AfterDelete_ReturnsFalse()
    // CLAIM: A subscriber cannot retrieve the null key after the test deletes it.
    var
        Source: Record "REC Empty Media Source";
        Row: Record "Tenant Media";
        EmptyId: Guid;
        Seen: Boolean;
    begin
        Initialize();
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Empty picture';
        Row.Insert(false);
        Row.Delete();
        Source.CheckAbsent(Seen);
        if not Seen then
            Error('The reader did not run.');
    end;

    [Test]
    procedure Record_CalcFields_SingleReader_Empty()
    // CLAIM: A SingleInstance reader sees empty Content on the stored null key.
    var
        Source: Record "REC Empty Media Source";
        Row: Record "Tenant Media";
        EmptyId: Guid;
        Seen: Boolean;
    begin
        Initialize();
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Empty picture';
        Row.Insert(false);
        Source.SingleRead(Seen);
        if not Seen then
            Error('The reader did not run.');
        CheckAndRemove(EmptyId, 'Empty picture');
    end;

    [Test]
    procedure Record_CalcFields_AfterInsertReader_Empty()
    // CLAIM: An AfterInsert subscriber reads empty Content and marks the source record as checked.
    var
        Source: Record "REC Empty Media Source";
        Row: Record "Tenant Media";
        EmptyId: Guid;
        Seen: Boolean;
    begin
        Initialize();
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Empty picture';
        Row.Insert(false);
        Source.Entry := 1;
        Source.Insert(false);
        Seen := Source.Checked;
        Source.Delete();
        if not Seen then
            Error('The reader did not run.');
        CheckAndRemove(EmptyId, 'Empty picture');
    end;

    [Test]
    procedure Record_Insert_OneHelper_KeepsKey()
    // CLAIM: Moving the insert one helper call below the test preserves the null key.
    var
        EmptyId: Guid;
    begin
        Initialize();
        WriteOnce();
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_TwoHelpers_KeepsKey()
    // CLAIM: A second helper call does not change the null key written by the inner helper.
    var
        EmptyId: Guid;
    begin
        Initialize();
        WriteTwice();
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_OnRun_KeepsKey()
    // CLAIM: An unguarded codeunit OnRun stores the null key.
    var
        EmptyId: Guid;
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Writer.Run();
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_OpenPage_KeepsKey()
    // CLAIM: A page OnOpenPage trigger stores the null key before the page closes.
    var
        EmptyId: Guid;
        Probe: TestPage "REC Write Page";
    begin
        Initialize();
        Probe.OpenView();
        Probe.Close();
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_EmptyMedia_KeepsKey()
    // CLAIM: The ID returned by MediaId on an empty Media field is stored as the null key.
    var
        EmptyId: Guid;
        Row: Record "Tenant Media";
        Source: Record "REC Empty Media Source";
    begin
        Initialize();
        Row.Init();
        Row.ID := Source.Picture.MediaId();
        Row.Description := 'Writer';
        Row.Insert(false);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_EmptyMediaSet_KeepsKey()
    // CLAIM: The ID returned by MediaId on an empty MediaSet field is stored as the null key.
    var
        EmptyId: Guid;
        Row: Record "Tenant Media";
        Source: Record "REC Empty Media Source";
    begin
        Initialize();
        Row.Init();
        Row.ID := Source.Pictures.MediaId();
        Row.Description := 'Writer';
        Row.Insert(false);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_RoundTrip_KeepsKey()
    // CLAIM: Formatting and evaluating a null GUID before insertion preserves the key.
    var
        EmptyId: Guid;
        Row: Record "Tenant Media";
        KeyId: Guid;
    begin
        Initialize();
        Evaluate(KeyId, Format(EmptyId));
        Row.Init();
        Row.ID := KeyId;
        Row.Description := 'Writer';
        Row.Insert(false);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Record_Insert_AutoRollback_KeepsKey()
    // CLAIM: With AutoRollback the null key can be read back before the test ends.
    var
        EmptyId: Guid;
        Row: Record "Tenant Media";
    begin
        Initialize();
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_ExplicitGuid_KeepsKey()
    // CLAIM: An integration event subscriber can insert an explicit null GUID independent of a Media field.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Writer.Choose(1);
        BindSubscription(Writer);
        Source.RaiseExplicitGuid();
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_SubscriberHelper_KeepsKey()
    // CLAIM: The null key survives a helper call from the event subscriber.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Writer.Choose(2);
        BindSubscription(Writer);
        Source.RaiseSubscriberHelper();
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_Business_KeepsKey()
    // CLAIM: A BusinessEvent subscriber stores the null key.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Writer.Choose(3);
        BindSubscription(Writer);
        Source.RaiseBusiness();
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_BeforeInsert_KeepsKey()
    // CLAIM: The OnBeforeInsertEvent subscriber stores the null key when the publisher runs Insert.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Writer.Choose(4);
        BindSubscription(Writer);
        Source.Insert(false);
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_AfterInsert_KeepsKey()
    // CLAIM: The OnAfterInsertEvent subscriber stores the null key when the publisher runs Insert.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Writer.Choose(5);
        BindSubscription(Writer);
        Source.Insert(false);
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_BeforeModify_KeepsKey()
    // CLAIM: The OnBeforeModifyEvent subscriber stores the null key when the publisher runs Modify.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Source.Insert(false);
        Writer.Choose(6);
        BindSubscription(Writer);
        Source.Modify(false);
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_AfterModify_KeepsKey()
    // CLAIM: The OnAfterModifyEvent subscriber stores the null key when the publisher runs Modify.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Source.Insert(false);
        Writer.Choose(7);
        BindSubscription(Writer);
        Source.Modify(false);
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_BeforeDelete_KeepsKey()
    // CLAIM: The OnBeforeDeleteEvent subscriber stores the null key when the publisher runs Delete.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Source.Insert(false);
        Writer.Choose(8);
        BindSubscription(Writer);
        Source.Delete(false);
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_AfterDelete_KeepsKey()
    // CLAIM: The OnAfterDeleteEvent subscriber stores the null key when the publisher runs Delete.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Source.Insert(false);
        Writer.Choose(9);
        BindSubscription(Writer);
        Source.Delete(false);
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_BeforeValidate_KeepsKey()
    // CLAIM: The OnBeforeValidateEvent subscriber stores the null key when the publisher runs Validate.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Writer.Choose(10);
        BindSubscription(Writer);
        Source.Validate(Note, 1);
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_AfterValidate_KeepsKey()
    // CLAIM: The OnAfterValidateEvent subscriber stores the null key when the publisher runs Validate.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Writer.Choose(11);
        BindSubscription(Writer);
        Source.Validate(Note, 1);
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_ItemInsert_KeepsKey()
    // CLAIM: An AfterInsert subscriber on a temporary Item can store the null media key.
    var
        EmptyId: Guid;
        Writer: Codeunit "REC Key Writer";
        Product: Record Item temporary;
    begin
        Initialize();
        Writer.Choose(12);
        BindSubscription(Writer);
        Product."No." := 'MEDIA-PROBE';
        Product.Insert(false);
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_SkipFlags_KeepsKey()
    // CLAIM: Enabling both subscriber skip flags still allows the writer to store the null key.
    var
        EmptyId: Guid;
        Source: Record "REC Key Publisher";
        Writer: Codeunit "REC Key Writer";
    begin
        Initialize();
        Writer.Choose(13);
        BindSubscription(Writer);
        Source.RaiseSkipFlags();
        UnbindSubscription(Writer);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Record_Insert_GuardedRunFailure_RollsBack()
    // CLAIM: A failed Boolean Codeunit.Run rolls back a null key that was readable inside OnRun.
    var
        Writer: Codeunit "REC Empty Media Writer";
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Initialize();
        Commit();
        ClearLastError();
        if Writer.Run() then
            Error('The guarded writer must fail.');
        if GetLastErrorText() <> 'Rollback after reading the null media key.' then
            Error('The writer failed before reading its row: %1', GetLastErrorText());
        if Row.Get(EmptyId) then
            Error('The guarded write survived the error.');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Record_Insert_AfterCommit_KeepsKey()
    // CLAIM: A null key inserted after committing earlier writes is readable in the new transaction.
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Initialize();
        Commit();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Record_Insert_CommitAfterWrite_KeepsKey()
    // CLAIM: The null key remains readable after committing the media insert.
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Initialize();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
        Commit();
        CheckAndRemove(EmptyId, 'Writer');
        Commit();
    end;

    [Test]
    procedure Record_Insert_StoredItemEvent_KeepsKey()
    // CLAIM: An AfterInsert subscriber on a stored Item writes the null media key in the same transaction.
    var
        EmptyId: Guid;
        Writer: Codeunit "REC Key Writer";
        Product: Record Item;
        Stored: Record Item;
    begin
        Initialize();
        Writer.Choose(12);
        BindSubscription(Writer);
        Product."No." := 'MEDIA-PROBE';
        Product.Insert(false);
        UnbindSubscription(Writer);
        Stored.Get(Product."No.");
        Stored.Delete(false);
        CheckAndRemove(EmptyId, 'Writer');
    end;

    local procedure WriteTwice()
    begin
        WriteOnce();
    end;

    local procedure WriteOnce()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    local procedure CheckAndRemove(KeyId: Guid; Expected: Text)
    var
        Row: Record "Tenant Media";
    begin
        Row.Get(KeyId);
        Row.TestField(ID, KeyId);
        Row.TestField(Description, Expected);
        Row.Delete();
        if Row.Get(KeyId) then
            Error('The deleted key still exists.');
    end;
}
