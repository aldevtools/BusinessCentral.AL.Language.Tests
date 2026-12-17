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
    begin
        Source.DeleteAll();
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
