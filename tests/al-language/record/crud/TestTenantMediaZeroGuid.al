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
    begin
        Source.DeleteAll();
        Publisher.DeleteAll();
        // Tenant Media is shared. Only touch the test's own key, never bulk-delete media.
    end;

    // The automatic reader must find the row created by the manually bound writer.
    [Test]
    procedure Record_CalcFields_NullMediaIdSubscriber_ContentEmpty()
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
    procedure Record_Insert_EmptyMediaIdSubscriber_ReadsBack()
    var
        Source: Record "REC Empty Media Source";
        Subscriber: Codeunit "REC Empty Media Writer";
        EmptyId: Guid;
    begin
        Initialize();
        BindSubscription(Subscriber);
        Source.ReadPicture();
        UnbindSubscription(Subscriber);
        CheckAndRemove(EmptyId, 'Empty picture');
    end;

    [Test]
    procedure Record_CalcFields_DirectWriter_Empty()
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
    procedure Record_CalcFields_AfterDelete_Absent()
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
    var
        EmptyId: Guid;
    begin
        Initialize();
        WriteOnce();
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_TwoHelpers_KeepsKey()
    var
        EmptyId: Guid;
    begin
        Initialize();
        WriteTwice();
        CheckAndRemove(EmptyId, 'Writer');
    end;

    [Test]
    procedure Record_Insert_OnRun_KeepsKey()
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

// local object: the empty Media field supplies the ID to the subscriber.
table 68536 "REC Empty Media Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Entry; Integer) { }
        field(2; Picture; Media) { }
        field(4; Pictures; MediaSet) { }
        field(3; Checked; Boolean) { }
    }

    keys
    {
        key(PK; Entry) { Clustered = true; }
    }

    [IntegrationEvent(false, false)]
    local procedure OnReadPicture(var Source: Record "REC Empty Media Source")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCheckPicture(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    begin
    end;

    procedure CheckPicture(var Seen: Boolean)
    begin
        OnCheckPicture(Rec, Seen);
    end;

    procedure AutoWrite()
    begin
        OnAutoWrite(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAutoWrite(var Source: Record "REC Empty Media Source")
    begin
    end;

    procedure CheckAbsent(var Seen: Boolean)
    begin
        OnCheckAbsent(Rec, Seen);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCheckAbsent(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    begin
    end;

    procedure SingleRead(var Seen: Boolean)
    begin
        OnSingleRead(Rec, Seen);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSingleRead(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    begin
    end;

    procedure ReadPicture()
    begin
        OnReadPicture(Rec);
    end;
}

// local object: exercise Insert(false) from a manually bound event subscriber.
codeunit 69987 "REC Empty Media Writer"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnReadPicture', '', false, false)]
    local procedure StorePicture(var Source: Record "REC Empty Media Source")
    var
        Row: Record "Tenant Media";
    begin
        Row.Init();
        Row.ID := Source.Picture.MediaId();
        if not IsNullGuid(Row.ID) then
            Error('Expected the ID of an empty picture to be null.');
        Row.Description := 'Empty picture';
        Row.Insert(false);
        if not IsNullGuid(Row.ID) then
            Error('Insert changed the empty picture ID.');
    end;
}

// local object: read the stored row from a separate, automatically bound subscriber.
codeunit 69988 "REC Empty Media Reader"
{
    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnCheckPicture', '', false, false)]
    local procedure ReadStoredPicture(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    var
        Row: Record "Tenant Media";
    begin
        Row.Get(Source.Picture.MediaId());
        Row.TestField(Description, 'Empty picture');
        Row.TestField(Width, 0);
        Row.TestField(Height, 0);
        Row.CalcFields(Content);
        if Row.Content.HasValue() then
            Error('Unexpected stored content.');
        if Row.Content.Length() <> 0 then
            Error('Expected zero bytes.');
        Seen := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnAutoWrite', '', false, false)]
    local procedure AutoWrite(var Source: Record "REC Empty Media Source")
    var
        Row: Record "Tenant Media";
    begin
        Row.Init();
        Row.ID := Source.Picture.MediaId();
        Row.Description := 'Empty picture';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnCheckAbsent', '', false, false)]
    local procedure CheckAbsent(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    var
        Row: Record "Tenant Media";
    begin
        if Row.Get(Source.Picture.MediaId()) then
            Error('Deleted media was still visible.');
        Seen := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "REC Empty Media Source"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
    begin
        Row.Get(Rec.Picture.MediaId());
        Row.CalcFields(Content);
        if Row.Content.HasValue() or (Row.Content.Length() <> 0) then
            Error('Expected empty content.');
        Rec.Checked := true;
    end;
}

// local object: the reader lifetime is the variable under test.
codeunit 68545 "REC Empty Single Reader"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnSingleRead', '', false, false)]
    local procedure SingleRead(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    var
        Row: Record "Tenant Media";
    begin
        Row.Get(Source.Picture.MediaId());
        Row.CalcFields(Content);
        if Row.Content.HasValue() or (Row.Content.Length() <> 0) then
            Error('Expected empty content.');
        Seen := true;
    end;
}

// local object: isolate custom publishers and trigger events from the media reader.
table 68572 "REC Key Publisher"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Entry; Integer) { }
        field(2; Note; Integer) { }
    }
    keys { key(PK; Entry) { Clustered = true; } }

    procedure RaiseExplicitGuid()
    begin
        OnExplicitGuid(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnExplicitGuid(var Source: Record "REC Key Publisher")
    begin
    end;

    procedure RaiseSubscriberHelper()
    begin
        OnSubscriberHelper(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSubscriberHelper(var Source: Record "REC Key Publisher")
    begin
    end;

    procedure RaiseBusiness()
    begin
        OnBusiness(Rec);
    end;

    [BusinessEvent(false)]
    local procedure OnBusiness(var Source: Record "REC Key Publisher")
    begin
    end;

    procedure RaiseSkipFlags()
    begin
        OnSkipFlags(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSkipFlags(var Source: Record "REC Key Publisher")
    begin
    end;
}

// local object: change the caller of the same insert without changing the row.
codeunit 68573 "REC Key Writer"
{
    EventSubscriberInstance = Manual;

    trigger OnRun()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    var
        Active: Integer;

    procedure Choose(Kind: Integer)
    begin
        Active := Kind;
    end;

    local procedure Store()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnExplicitGuid', '', false, false)]
    local procedure ExplicitGuid(var Source: Record "REC Key Publisher")
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 1 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnSubscriberHelper', '', false, false)]
    local procedure SubscriberHelper(var Source: Record "REC Key Publisher")
    begin
        Store();
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBusiness', '', false, false)]
    local procedure Business(var Source: Record "REC Key Publisher")
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 3 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert(var Rec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 4 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 5 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "REC Key Publisher"; var xRec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 6 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "REC Key Publisher"; var xRec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 7 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDelete(var Rec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 8 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 9 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBeforeValidateEvent', 'Note', false, false)]
    local procedure BeforeValidate(var Rec: Record "REC Key Publisher"; var xRec: Record "REC Key Publisher"; CurrFieldNo: Integer)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 10 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnAfterValidateEvent', 'Note', false, false)]
    local procedure AfterValidate(var Rec: Record "REC Key Publisher"; var xRec: Record "REC Key Publisher"; CurrFieldNo: Integer)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 11 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Item, 'OnAfterInsertEvent', '', false, false)]
    local procedure ItemInsert(var Rec: Record Item; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 12 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnSkipFlags', '', true, true)]
    local procedure SkipFlags(var Source: Record "REC Key Publisher")
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 13 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;
}

// local object: isolate OnOpenPage as the writer.
page 68574 "REC Write Page"
{
    PageType = Card;
    SourceTable = "REC Key Publisher";
    layout { area(Content) { field(Entry; Rec.Entry) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;
}

// local object: TestPermissions applies to the whole test codeunit.
codeunit 68575 "REC Restricted Key Tests"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    [Test]
    procedure Record_Insert_Restrictive_KeepsKey()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Initialize();
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
        Clear(Row);
        Row.Get(EmptyId);
        Row.TestField(Description, 'Writer');
        Row.Delete();
    end;

    local procedure Initialize()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        // Never bulk-delete the shared platform table.
        if Row.Get(EmptyId) then
            Error('Expected the synthetic key to be unused.');
    end;
}
