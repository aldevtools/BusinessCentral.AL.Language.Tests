// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-clienttype-string-objecttype-integer-table-boolean-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 76532 to 76534 and test codeunit 76535
// Probe: al-runner issue 6924 (a partner suite). Measuring with Observer.Finish; the values are filled in from the corpus CI.
// Facts: the bookmark= value of GetUrl(Client, Company, ObjectType::Page, Id, Record | RecordRef [, UseFilters]) for a record whose primary key is a Guid.
//   Existing cells pin the bookmark of Code, Integer, enum plus Code and two Code keys (GetUrlBookmarkFilter.al, GetUrlBookmarkDigitCode.al,
//   GetUrlBookmarkEnumKey.al); no cell has a Guid key. This file covers: a Guid as the only key field, a Guid before and after a Code[10] key field, ten
//   Guid values that change one group of bytes at a time (to read the byte order), the null Guid, a row that is inserted against one that is not, the Job
//   Queue Entry table (key: ID, a Guid) with page 673, and the forms Record and RecordRef, with 5 arguments, UseFilters false and true, for ClientType::Web,
//   Default and Windows. Each result is shown after the base address of the same client type ('<base>'), with %20 written as <sp>.
// The blocker it settles: a partner suite sends a link of a Job Queue Entry (GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"Job Queue Entry
//   Card", JobQueueEntry)). The runner refuses a bookmark of a primary key other than the Code, Integer and two Code forms the corpus pins.
// BC versions: 27, 28, 29

table 76532 "GUG Guid Row"
{
    // local object: a Guid as the only primary key field
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76533 "GUG Guid Code Row"
{
    // local object: a Guid followed by a Code[10] in the primary key
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 76534 "GUG Code Guid Row"
{
    // local object: a Code[10] followed by a Guid in the primary key
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

codeunit 76535 "GUG GetUrl Guid Key"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Rel(Url: Text; Base: Text): Text
    begin
        if Url = '' then
            exit('<empty>');
        if Base.EndsWith('/') then
            Base := CopyStr(Base, 1, StrLen(Base) - 1);
        if Url.StartsWith(Base) then
            Url := '<base>' + CopyStr(Url, StrLen(Base) + 1);
        exit(Url.Replace('%20', '<sp>'));
    end;

    local procedure ToGuid(Value: Text): Guid
    var
        G: Guid;
    begin
        Evaluate(G, Value);
        exit(G);
    end;

    // Form 1: RecordRef, 5 arguments. 2: RecordRef, UseFilters false. 3: RecordRef, UseFilters true.
    [TryFunction]
    local procedure TryRef(Form: Integer; Client: ClientType; ObjType: ObjectType; Id: Integer; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', ObjType, Id, RecRef);
            2:
                R := GetUrl(Client, 'My Company', ObjType, Id, RecRef, false);
            3:
                R := GetUrl(Client, 'My Company', ObjType, Id, RecRef, true);
        end;
    end;

    // Form 1: Record, 5 arguments. 2: Record, UseFilters false. 3: Record, UseFilters true.
    [TryFunction]
    local procedure TryGuidRow(Form: Integer; Client: ClientType; ObjType: ObjectType; Id: Integer; var Row: Record "GUG Guid Row"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', ObjType, Id, Row);
            2:
                R := GetUrl(Client, 'My Company', ObjType, Id, Row, false);
            3:
                R := GetUrl(Client, 'My Company', ObjType, Id, Row, true);
        end;
    end;

    [TryFunction]
    local procedure TryJobQueueEntry(Form: Integer; Client: ClientType; var JobQueueEntry: Record "Job Queue Entry"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', ObjectType::Page, 673, JobQueueEntry);
            2:
                R := GetUrl(Client, 'My Company', ObjectType::Page, 673, JobQueueEntry, false);
            3:
                R := GetUrl(Client, 'My Company', ObjectType::Page, 673, JobQueueEntry, true);
        end;
    end;

    local procedure RefUrl(Form: Integer; Client: ClientType; var RecRef: RecordRef): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRef(Form, Client, ObjectType::Page, 21, RecRef, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure RowUrl(Form: Integer; Client: ClientType; var Row: Record "GUG Guid Row"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryGuidRow(Form, Client, ObjectType::Page, 21, Row, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure JobUrl(Form: Integer; Client: ClientType; var JobQueueEntry: Record "Job Queue Entry"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryJobQueueEntry(Form, Client, JobQueueEntry, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    // A Guid as the only key field: the Record and RecordRef forms with 5 arguments, UseFilters false and true.
    local procedure GuidOnly(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "GUG Guid Row";
        RecRef: RecordRef;
    begin
        Row.Init();
        Row.Id := ToGuid('{01020304-0506-0708-090A-0B0C0D0E0F10}');
        Row.Name := 'Alpha';
        RecRef.GetTable(Row);
        Observer.Observe('record 5', RowUrl(1, Client, Row));
        Observer.Observe('record false', RowUrl(2, Client, Row));
        Observer.Observe('record true', RowUrl(3, Client, Row));
        Observer.Observe('recordref 5', RefUrl(1, Client, RecRef));
        Observer.Observe('recordref false', RefUrl(2, Client, RecRef));
        Observer.Observe('recordref true', RefUrl(3, Client, RecRef));
        Observer.Finish();
    end;

    [Test]
    procedure Web_GuidKey_Page_Record_And_RecordRef()
    begin
        GuidOnly(ClientType::Web);
    end;

    [Test]
    procedure Default_GuidKey_Page_Record_And_RecordRef()
    begin
        GuidOnly(ClientType::Default);
    end;

    [Test]
    procedure Windows_GuidKey_Page_Record_And_RecordRef()
    begin
        GuidOnly(ClientType::Windows);
    end;

    // Ten Guid values: the null Guid, a one in each group of bytes, all bits set, and a value with every byte different. The bookmark shows the byte order.
    local procedure GuidValues(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "GUG Guid Row";
    begin
        Row.Init();
        Row.Id := ToGuid('{00000000-0000-0000-0000-000000000000}');
        Observer.Observe('null', RowUrl(2, Client, Row));
        Row.Id := ToGuid('{00000001-0000-0000-0000-000000000000}');
        Observer.Observe('00000001-', RowUrl(2, Client, Row));
        Row.Id := ToGuid('{01000000-0000-0000-0000-000000000000}');
        Observer.Observe('01000000-', RowUrl(2, Client, Row));
        Row.Id := ToGuid('{00000000-0001-0000-0000-000000000000}');
        Observer.Observe('-0001-', RowUrl(2, Client, Row));
        Row.Id := ToGuid('{00000000-0000-0001-0000-000000000000}');
        Observer.Observe('-0001- (third group)', RowUrl(2, Client, Row));
        Row.Id := ToGuid('{00000000-0000-0000-0100-000000000000}');
        Observer.Observe('-0100-', RowUrl(2, Client, Row));
        Row.Id := ToGuid('{00000000-0000-0000-0001-000000000000}');
        Observer.Observe('-0001- (fourth group)', RowUrl(2, Client, Row));
        Row.Id := ToGuid('{00000000-0000-0000-0000-000000000001}');
        Observer.Observe('-000000000001', RowUrl(2, Client, Row));
        Row.Id := ToGuid('{FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFF}');
        Observer.Observe('all bits set', RowUrl(2, Client, Row));
        Row.Id := ToGuid('{01020304-0506-0708-090A-0B0C0D0E0F10}');
        Observer.Observe('every byte different', RowUrl(2, Client, Row));
        Observer.Finish();
    end;

    [Test]
    procedure Web_GuidKey_Values_ByteOrder()
    begin
        GuidValues(ClientType::Web);
    end;

    [Test]
    procedure Default_GuidKey_Values_ByteOrder()
    begin
        GuidValues(ClientType::Default);
    end;

    // A row that is inserted against one that is not: the same bookmark; a change of the non key field changes nothing.
    [Test]
    procedure GuidKey_InsertedRow_SameAsNotInserted()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "GUG Guid Row";
        Before: Text;
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := ToGuid('{01020304-0506-0708-090A-0B0C0D0E0F10}');
        Row.Name := 'Alpha';
        Before := RowUrl(2, ClientType::Web, Row);
        Row.Insert();
        Row.Get(Row.Id);
        Observer.Observe('not inserted', Before);
        Observer.Observe('inserted equal', Format(Before = RowUrl(2, ClientType::Web, Row)));
        Row.Name := 'Beta';
        Row.Modify();
        Observer.Observe('modified equal', Format(Before = RowUrl(2, ClientType::Web, Row)));
        Row.DeleteAll();
        Observer.Finish();
    end;

    // A Guid next to a Code[10]: Guid first, Code first; Record-less RecordRef forms (UseFilters false), Web and Default.
    local procedure GuidAndCode(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        GuidCode: Record "GUG Guid Code Row";
        CodeGuid: Record "GUG Code Guid Row";
        RecRef: RecordRef;
    begin
        GuidCode.Init();
        GuidCode.Id := ToGuid('{01020304-0506-0708-090A-0B0C0D0E0F10}');
        GuidCode."Code" := 'A1';
        RecRef.GetTable(GuidCode);
        Observer.Observe('guid, code A1', RefUrl(2, Client, RecRef));
        GuidCode."Code" := '';
        RecRef.GetTable(GuidCode);
        Observer.Observe('guid, blank code', RefUrl(2, Client, RecRef));
        GuidCode.Id := ToGuid('{00000000-0000-0000-0000-000000000000}');
        GuidCode."Code" := 'A1';
        RecRef.GetTable(GuidCode);
        Observer.Observe('null guid, code A1', RefUrl(2, Client, RecRef));
        CodeGuid.Init();
        CodeGuid."Code" := 'A1';
        CodeGuid.Id := ToGuid('{01020304-0506-0708-090A-0B0C0D0E0F10}');
        RecRef.GetTable(CodeGuid);
        Observer.Observe('code A1, guid', RefUrl(2, Client, RecRef));
        CodeGuid."Code" := '';
        RecRef.GetTable(CodeGuid);
        Observer.Observe('blank code, guid', RefUrl(2, Client, RecRef));
        Observer.Observe('blank code, guid, 5 args', RefUrl(1, Client, RecRef));
        Observer.Finish();
    end;

    [Test]
    procedure Web_GuidAndCodeKeys_BothOrders()
    begin
        GuidAndCode(ClientType::Web);
    end;

    [Test]
    procedure Default_GuidAndCodeKeys_BothOrders()
    begin
        GuidAndCode(ClientType::Default);
    end;

    // The Job Queue Entry card (page 673), key ID: Web with 5 arguments is the form of a partner suite; the others for the matrix.
    local procedure JobQueueEntryForms(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        JobQueueEntry: Record "Job Queue Entry";
    begin
        JobQueueEntry.Init();
        JobQueueEntry.ID := ToGuid('{01020304-0506-0708-090A-0B0C0D0E0F10}');
        JobQueueEntry.Description := 'Alpha';
        Observer.Observe('record 5', JobUrl(1, Client, JobQueueEntry));
        Observer.Observe('record false', JobUrl(2, Client, JobQueueEntry));
        Observer.Observe('record true', JobUrl(3, Client, JobQueueEntry));
        Observer.Finish();
    end;

    [Test]
    procedure Web_JobQueueEntry_Card_Record_FiveArguments()
    begin
        JobQueueEntryForms(ClientType::Web);
    end;

    [Test]
    procedure Default_JobQueueEntry_Card_Record_FiveArguments()
    begin
        JobQueueEntryForms(ClientType::Default);
    end;

    [Test]
    procedure Windows_JobQueueEntry_Card_Record_FiveArguments()
    begin
        JobQueueEntryForms(ClientType::Windows);
    end;

    // A fresh Job Queue Entry with a generated ID (the value changes per run): only the shape is shown.
    [Test]
    procedure JobQueueEntry_GeneratedId_Shape()
    var
        Observer: Codeunit "Probe Observer";
        JobQueueEntry: Record "Job Queue Entry";
        R: Text;
        Rel1: Text;
        Rel2: Text;
    begin
        JobQueueEntry.Init();
        JobQueueEntry.ID := CreateGuid();
        R := GetUrl(ClientType::Web, 'My Company', ObjectType::Page, 673, JobQueueEntry);
        Rel1 := CopyStr(R, StrPos(R, '?'));
        Observer.Observe('prefix', CopyStr(Rel1, 1, StrPos(Rel1, 'bookmark=') + 8));
        Observer.Observe('bookmark length', Format(StrLen(R) - StrPos(R, 'bookmark=') - 8));
        JobQueueEntry.ID := CreateGuid();
        Rel2 := GetUrl(ClientType::Web, 'My Company', ObjectType::Page, 673, JobQueueEntry);
        Observer.Observe('two generated ids differ', Format(R <> Rel2));
        Observer.Observe('same length', Format(StrLen(R) = StrLen(Rel2)));
        Observer.Finish();
    end;
}
