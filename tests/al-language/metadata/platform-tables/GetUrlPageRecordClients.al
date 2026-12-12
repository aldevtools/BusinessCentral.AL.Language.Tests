// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-clienttype-string-objecttype-integer-recordref-boolean-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 76340 and test codeunit 76341
// Probe: al-runner issue 6924 (a partner suite). Measured on BC 27.5, 28.5 and 29.0; every value below is identical on the three.
// Facts: GetUrl(Client, Company, ObjectType::Page, Id, Record | RecordRef) WITHOUT the UseFilters argument (the 5-argument form), for ClientType::Default and
//   ClientType::Windows, against the 6-argument forms with UseFilters false and true and against ClientType::Web. Existing cells pin the 6-argument Default and
//   Windows forms (GetUrlObjects.al, R7002GetUrlDefaultCompany.al) and the 5-argument Web form with a Record (GetUrlRecord.al); this file covers the area around
//   them: Record vs RecordRef, the company forms (CompanyName(), a name with a space, the empty company), a filter on the record (key field and non key field),
//   a Code key, an enum plus Code key (Purchase Header, Warehouse Activity Header) and a blank, a full length and a special character Code key, and the
//   other object types (Report, Table, Codeunit, Query, XMLport, page 0, an unknown page) with a record. Each result is shown after the base address of the
//   same client type ('<base>'), with %20 written as <sp>.
// Results: the 5-argument form is the UseFilters false form for Record and RecordRef, for Default, Windows and Web: it ends in &bookmark= (the position
//   of the record, no filter), the same text as UseFilters false; UseFilters true gives no bookmark and writes &$filter= (Default and Windows) or &filter=
//   (Web) with the filter text of the record, nothing without a filter. A filter on the record does not appear in the 5-argument result (only the position
//   of the record does). Default and Windows write the company as a path segment, the empty company writes nothing (/runpage?...), Web writes ?company=.
//   Default and Windows carry the same bookmark as Web for a Customer, a Purchase Order and a Warehouse Pick header. Report, Table, Codeunit, Query and
//   XMLport with a record give the empty text, page 0 too, an unknown page id still gives a URL. The session company of the CI container is
//   CRONUS International Ltd., as in R7002GetUrlDefaultCompany.al.
// The blocker it settles: a partner suite calls GetUrl(ClientType::Windows, CompanyName(), ObjectType::Page, PageId, RecRef) to store a link in a Record Link
//   (note texts). The runner refuses that form (UseFilters absent) for Default and Windows.
// BC versions: 27, 28, 29

table 76340 "GUP Row"
{
    // local object: a Code[20] primary key and a non key text field to filter on
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 76341 "GUP GetUrl Page Record"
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

    local procedure Bookmark(Url: Text): Text
    var
        P: Integer;
    begin
        P := StrPos(Url, 'bookmark=');
        if P = 0 then
            exit('<no bookmark>');
        exit(CopyStr(Url, P + 9));
    end;

    // Form 1: Record, 5 arguments. 2: RecordRef, 5 arguments. 3: Record, UseFilters false. 4: RecordRef, UseFilters false. 5: Record, UseFilters true.
    // 6: RecordRef, UseFilters true.
    [TryFunction]
    local procedure TryRow(Form: Integer; Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer; var Row: Record "GUP Row"; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, Company, ObjType, Id, Row);
            2:
                R := GetUrl(Client, Company, ObjType, Id, RecRef);
            3:
                R := GetUrl(Client, Company, ObjType, Id, Row, false);
            4:
                R := GetUrl(Client, Company, ObjType, Id, RecRef, false);
            5:
                R := GetUrl(Client, Company, ObjType, Id, Row, true);
            6:
                R := GetUrl(Client, Company, ObjType, Id, RecRef, true);
        end;
    end;

    // Form 1: RecordRef, 5 arguments. 2: UseFilters false. 3: UseFilters true.
    [TryFunction]
    local procedure TryRef(Form: Integer; Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, Company, ObjType, Id, RecRef);
            2:
                R := GetUrl(Client, Company, ObjType, Id, RecRef, false);
            3:
                R := GetUrl(Client, Company, ObjType, Id, RecRef, true);
        end;
    end;

    local procedure RowUrl(Form: Integer; Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer; var Row: Record "GUP Row"): Text
    var
        RecRef: RecordRef;
        R: Text;
    begin
        RecRef.GetTable(Row);
        ClearLastError();
        if TryRow(Form, Client, Company, ObjType, Id, Row, RecRef, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure RefUrl(Form: Integer; Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer; var RecRef: RecordRef): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRef(Form, Client, Company, ObjType, Id, RecRef, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure RefBookmark(Form: Integer; Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer; var RecRef: RecordRef): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRef(Form, Client, Company, ObjType, Id, RecRef, R) then
            exit(Bookmark(R));
        exit('error|' + GetLastErrorCode());
    end;

    // All six forms of one client on the row, the page 21, the company 'My Company'.
    local procedure SixForms(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "GUP Row";
        Rec5: Text;
        Ref5: Text;
        Rec6False: Text;
        Ref6False: Text;
    begin
        Row.Init();
        Row."No." := 'A1';
        Row.Name := 'Alpha';
        Rec5 := RowUrl(1, Client, 'My Company', ObjectType::Page, 21, Row);
        Ref5 := RowUrl(2, Client, 'My Company', ObjectType::Page, 21, Row);
        Rec6False := RowUrl(3, Client, 'My Company', ObjectType::Page, 21, Row);
        Ref6False := RowUrl(4, Client, 'My Company', ObjectType::Page, 21, Row);
        Observer.Observe('record 5 args', Rec5);
        Observer.Observe('recordref 5 args', Ref5);
        Observer.Observe('record false', Rec6False);
        Observer.Observe('recordref false', Ref6False);
        Observer.Observe('record true', RowUrl(5, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('recordref true', RowUrl(6, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('record 5 = record false', Format(Rec5 = Rec6False));
        Observer.Observe('recordref 5 = recordref false', Format(Ref5 = Ref6False));
        Observer.Observe('record 5 = recordref 5', Format(Rec5 = Ref5));
        case Client of
            ClientType::Default:
                begin
                    Observer.Expect('record 5 args', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref 5 args', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record true', 'ok|<base>My<sp>Company/runpage?page=21');
                    Observer.Expect('recordref true', 'ok|<base>My<sp>Company/runpage?page=21');
                    Observer.Expect('record 5 = record false', 'Yes');
                    Observer.Expect('recordref 5 = recordref false', 'Yes');
                    Observer.Expect('record 5 = recordref 5', 'Yes');
                end;
            ClientType::Windows:
                begin
                    Observer.Expect('record 5 args', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref 5 args', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record true', 'ok|<base>My<sp>Company/runpage?page=21');
                    Observer.Expect('recordref true', 'ok|<base>My<sp>Company/runpage?page=21');
                    Observer.Expect('record 5 = record false', 'Yes');
                    Observer.Expect('recordref 5 = recordref false', 'Yes');
                    Observer.Expect('record 5 = recordref 5', 'Yes');
                end;
            ClientType::Web:
                begin
                    Observer.Expect('record 5 args', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref 5 args', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record true', 'ok|<base>/?company=My<sp>Company&page=21');
                    Observer.Expect('recordref true', 'ok|<base>/?company=My<sp>Company&page=21');
                    Observer.Expect('record 5 = record false', 'Yes');
                    Observer.Expect('recordref 5 = recordref false', 'Yes');
                    Observer.Expect('record 5 = recordref 5', 'Yes');
                end;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page_Record_And_RecordRef_FiveArguments_AgainstSixArguments()
    begin
        SixForms(ClientType::Default);
    end;

    [Test]
    procedure Windows_Page_Record_And_RecordRef_FiveArguments_AgainstSixArguments()
    begin
        SixForms(ClientType::Windows);
    end;

    [Test]
    procedure Web_Page_Record_And_RecordRef_FiveArguments_AgainstSixArguments()
    begin
        SixForms(ClientType::Web);
    end;

    // The company forms of the 5-argument Record and RecordRef forms: the session company, a name with a space, the empty company.
    local procedure CompanyForms(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "GUP Row";
        RecRef: RecordRef;
    begin
        Row.Init();
        Row."No." := 'A1';
        RecRef.GetTable(Row);
        Observer.Observe('record, session company', RowUrl(1, Client, CompanyName(), ObjectType::Page, 21, Row));
        Observer.Observe('recordref, session company', RefUrl(1, Client, CompanyName(), ObjectType::Page, 21, RecRef));
        Observer.Observe('record, My Company', RowUrl(1, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('recordref, My Company', RefUrl(1, Client, 'My Company', ObjectType::Page, 21, RecRef));
        Observer.Observe('record, empty company', RowUrl(1, Client, '', ObjectType::Page, 21, Row));
        Observer.Observe('recordref, empty company', RefUrl(1, Client, '', ObjectType::Page, 21, RecRef));
        case Client of
            ClientType::Default:
                begin
                    Observer.Expect('record, session company', 'ok|<base>CRONUS<sp>International<sp>Ltd./runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref, session company', 'ok|<base>CRONUS<sp>International<sp>Ltd./runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record, My Company', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref, My Company', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record, empty company', 'ok|<base>/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref, empty company', 'ok|<base>/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                end;
            ClientType::Windows:
                begin
                    Observer.Expect('record, session company', 'ok|<base>CRONUS<sp>International<sp>Ltd./runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref, session company', 'ok|<base>CRONUS<sp>International<sp>Ltd./runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record, My Company', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref, My Company', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record, empty company', 'ok|<base>/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref, empty company', 'ok|<base>/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                end;
            ClientType::Web:
                begin
                    Observer.Expect('record, session company', 'ok|<base>/?company=CRONUS<sp>International<sp>Ltd.&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref, session company', 'ok|<base>/?company=CRONUS<sp>International<sp>Ltd.&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record, My Company', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref, My Company', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record, empty company', 'ok|<base>/?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref, empty company', 'ok|<base>/?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                end;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page_FiveArguments_CompanyForms()
    begin
        CompanyForms(ClientType::Default);
    end;

    [Test]
    procedure Windows_Page_FiveArguments_CompanyForms()
    begin
        CompanyForms(ClientType::Windows);
    end;

    [Test]
    procedure Web_Page_FiveArguments_CompanyForms()
    begin
        CompanyForms(ClientType::Web);
    end;

    // A filter on the record: on the key field, on a non key field, on both. Does the 5-argument form carry $filter (the UseFilters default)?
    local procedure FilterForms(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "GUP Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'A1';
        Row.Name := 'Alpha';
        Row.Insert();
        Row.Init();
        Row."No." := 'B2';
        Row.Name := 'Beta';
        Row.Insert();
        Row.Get('A1');
        Row.SetRange(Name, 'Alpha');
        Observer.Observe('non key filter, record 5', RowUrl(1, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('non key filter, recordref 5', RowUrl(2, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('non key filter, record false', RowUrl(3, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('non key filter, record true', RowUrl(5, Client, 'My Company', ObjectType::Page, 21, Row));
        Row.Reset();
        Row.SetRange("No.", 'A1', 'B2');
        Row.Get('B2');
        Observer.Observe('key range filter, record 5', RowUrl(1, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('key range filter, recordref 5', RowUrl(2, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('key range filter, record true', RowUrl(5, Client, 'My Company', ObjectType::Page, 21, Row));
        Row.SetFilter(Name, '<>%1', 'Alpha');
        Observer.Observe('two filters, record 5', RowUrl(1, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('two filters, recordref 5', RowUrl(2, Client, 'My Company', ObjectType::Page, 21, Row));
        Observer.Observe('two filters, recordref true', RowUrl(6, Client, 'My Company', ObjectType::Page, 21, Row));
        Row.DeleteAll();
        case Client of
            ClientType::Default:
                begin
                    Observer.Expect('non key filter, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('non key filter, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('non key filter, record false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('non key filter, record true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27Alpha%27');
                    Observer.Expect('key range filter, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('key range filter, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('key range filter, record true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1..B2%27');
                    Observer.Expect('two filters, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('two filters, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('two filters, recordref true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1..B2%27<sp>AND<sp>%27Name%27<sp>IS<sp>%27%3C%3EAlpha%27');
                end;
            ClientType::Windows:
                begin
                    Observer.Expect('non key filter, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('non key filter, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('non key filter, record false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('non key filter, record true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27Alpha%27');
                    Observer.Expect('key range filter, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('key range filter, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('key range filter, record true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1..B2%27');
                    Observer.Expect('two filters, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('two filters, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('two filters, recordref true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1..B2%27<sp>AND<sp>%27Name%27<sp>IS<sp>%27%3C%3EAlpha%27');
                end;
            ClientType::Web:
                begin
                    Observer.Expect('non key filter, record 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('non key filter, recordref 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('non key filter, record false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('non key filter, record true', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27Alpha%27');
                    Observer.Expect('key range filter, record 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('key range filter, recordref 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('key range filter, record true', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27No.%27<sp>IS<sp>%27A1..B2%27');
                    Observer.Expect('two filters, record 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('two filters, recordref 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0IAMg%3d%3d');
                    Observer.Expect('two filters, recordref true', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27No.%27<sp>IS<sp>%27A1..B2%27<sp>AND<sp>%27Name%27<sp>IS<sp>%27%3C%3EAlpha%27');
                end;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page_FiveArguments_FilterOnRecord()
    begin
        FilterForms(ClientType::Default);
    end;

    [Test]
    procedure Windows_Page_FiveArguments_FilterOnRecord()
    begin
        FilterForms(ClientType::Windows);
    end;

    [Test]
    procedure Web_Page_FiveArguments_FilterOnRecord()
    begin
        FilterForms(ClientType::Web);
    end;

    // The records a partner suite hands to the form: a Customer, a Purchase Order and a Warehouse Pick header (enum plus Code keys), as a RecordRef.
    // The bookmark part of Default and Windows is compared with the one of Web.
    [Test]
    procedure BaseRecords_RecordRef_FiveArguments_BookmarkOfDefaultAndWindowsAgainstWeb()
    var
        Observer: Codeunit "Probe Observer";
        Customer: Record Customer;
        PurchHeader: Record "Purchase Header";
        WhseActivity: Record "Warehouse Activity Header";
        RecRef: RecordRef;
    begin
        Customer.Init();
        Customer."No." := '10000';
        RecRef.GetTable(Customer);
        Observer.Observe('customer default', RefUrl(1, ClientType::Default, 'My Company', ObjectType::Page, 21, RecRef));
        Observer.Observe('customer windows', RefUrl(1, ClientType::Windows, 'My Company', ObjectType::Page, 21, RecRef));
        Observer.Observe('customer web', RefUrl(1, ClientType::Web, 'My Company', ObjectType::Page, 21, RecRef));
        Observer.Observe('customer bookmark default = web (false form)', Format(RefBookmark(2, ClientType::Default, 'My Company', ObjectType::Page, 21, RecRef) = RefBookmark(2, ClientType::Web, 'My Company', ObjectType::Page, 21, RecRef)));
        Observer.Observe('customer bookmark windows = default (false form)', Format(RefBookmark(2, ClientType::Windows, 'My Company', ObjectType::Page, 21, RecRef) = RefBookmark(2, ClientType::Default, 'My Company', ObjectType::Page, 21, RecRef)));
        PurchHeader.Init();
        PurchHeader."Document Type" := PurchHeader."Document Type"::Order;
        PurchHeader."No." := '106001';
        RecRef.GetTable(PurchHeader);
        Observer.Observe('purchase order default', RefUrl(1, ClientType::Default, 'My Company', ObjectType::Page, Page::"Purchase Order", RecRef));
        Observer.Observe('purchase order windows', RefUrl(1, ClientType::Windows, 'My Company', ObjectType::Page, Page::"Purchase Order", RecRef));
        Observer.Observe('purchase order web', RefUrl(1, ClientType::Web, 'My Company', ObjectType::Page, Page::"Purchase Order", RecRef));
        Observer.Observe('purchase order bookmark default = web (false form)', Format(RefBookmark(2, ClientType::Default, 'My Company', ObjectType::Page, Page::"Purchase Order", RecRef) = RefBookmark(2, ClientType::Web, 'My Company', ObjectType::Page, Page::"Purchase Order", RecRef)));
        WhseActivity.Init();
        WhseActivity.Type := WhseActivity.Type::Pick;
        WhseActivity."No." := 'P0001';
        RecRef.GetTable(WhseActivity);
        Observer.Observe('warehouse pick windows',RefUrl(1, ClientType::Windows, 'My Company', ObjectType::Page, 5779, RecRef));
        Observer.Observe('warehouse pick web', RefUrl(1, ClientType::Web, 'My Company', ObjectType::Page, 5779, RecRef));
        Observer.Observe('warehouse pick bookmark windows = web (false form)', Format(RefBookmark(2, ClientType::Windows, 'My Company', ObjectType::Page, 5779, RecRef) = RefBookmark(2, ClientType::Web, 'My Company', ObjectType::Page, 5779, RecRef)));
        Observer.Expect('customer default', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=21%3bEgAAAAJ7BTEAMAAwADAAMA%3d%3d');
        Observer.Expect('customer windows', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=21%3bEgAAAAJ7BTEAMAAwADAAMA%3d%3d');
        Observer.Expect('customer web', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=21%3bEgAAAAJ7BTEAMAAwADAAMA%3d%3d');
        Observer.Expect('customer bookmark default = web (false form)', 'Yes');
        Observer.Expect('customer bookmark windows = default (false form)', 'Yes');
        Observer.Expect('purchase order default', 'ok|<base>My<sp>Company/runpage?page=50&bookmark=29%3bJgAAAACLAQAAAAJ7BjEAMAA2ADAAMAAx');
        Observer.Expect('purchase order windows', 'ok|<base>My<sp>Company/runpage?page=50&bookmark=29%3bJgAAAACLAQAAAAJ7BjEAMAA2ADAAMAAx');
        Observer.Expect('purchase order web', 'ok|<base>/?company=My<sp>Company&page=50&bookmark=29%3bJgAAAACLAQAAAAJ7BjEAMAA2ADAAMAAx');
        Observer.Expect('purchase order bookmark default = web (false form)', 'Yes');
        Observer.Expect('warehouse pick windows', 'ok|<base>My<sp>Company/runpage?page=5779&bookmark=27%3bhhYAAACLAgAAAAJ7%2f1AAMAAwADAAMQ%3d%3d');
        Observer.Expect('warehouse pick web', 'ok|<base>/?company=My<sp>Company&page=5779&bookmark=27%3bhhYAAACLAgAAAAJ7%2f1AAMAAwADAAMQ%3d%3d');
        Observer.Expect('warehouse pick bookmark windows = web (false form)', 'Yes');
        Observer.Verify();
    end;

    // The key values: blank, one character, a full length Code[20], a value with characters that are escaped in a URL, a lower case value.
    local procedure KeyValues(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "GUP Row";
    begin
        Row.Init();
        Row."No." := '';
        Observer.Observe('blank key, record 5', RowUrl(1, Client, 'My Company', ObjectType::Page, 21, Row));
        Row."No." := 'X';
        Observer.Observe('one character, record 5', RowUrl(1, Client, 'My Company', ObjectType::Page, 21, Row));
        Row."No." := 'ABCDEFGHIJKLMNOPQRST';
        Observer.Observe('full length, recordref 5', RowUrl(2, Client, 'My Company', ObjectType::Page, 21, Row));
        Row."No." := 'X&Y 2/3?#';
        Observer.Observe('special characters, record 5', RowUrl(1, Client, 'My Company', ObjectType::Page, 21, Row));
        Row."No." := 'abc';
        Observer.Observe('lower case, recordref 5', RowUrl(2, Client, 'My Company', ObjectType::Page, 21, Row));
        Row."No." := '12345';
        Observer.Observe('digits only, recordref 5', RowUrl(2, Client, 'My Company', ObjectType::Page, 21, Row));
        case Client of
            ClientType::Default:
                begin
                    Observer.Expect('blank key, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=11%3bNCoBAAJ7');
                    Observer.Expect('one character, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=13%3bNCoBAAJ7%2f1g%3d');
                    Observer.Expect('full length, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=51%3bNCoBAAJ7%2f0EAQgBDAEQARQBGAEcASABJAEoASwBMAE0ATgBPAFAAUQBSAFMAVA%3d%3d');
                    Observer.Expect('special characters, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bNCoBAAJ7%2f1gAJgBZACAAMgAvADMAPwAj');
                    Observer.Expect('lower case, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=17%3bNCoBAAJ7%2f0EAQgBD');
                    Observer.Expect('digits only, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=21%3bNCoBAAJ7BTEAMgAzADQANQ%3d%3d');
                end;
            ClientType::Windows:
                begin
                    Observer.Expect('blank key, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=11%3bNCoBAAJ7');
                    Observer.Expect('one character, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=13%3bNCoBAAJ7%2f1g%3d');
                    Observer.Expect('full length, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=51%3bNCoBAAJ7%2f0EAQgBDAEQARQBGAEcASABJAEoASwBMAE0ATgBPAFAAUQBSAFMAVA%3d%3d');
                    Observer.Expect('special characters, record 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bNCoBAAJ7%2f1gAJgBZACAAMgAvADMAPwAj');
                    Observer.Expect('lower case, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=17%3bNCoBAAJ7%2f0EAQgBD');
                    Observer.Expect('digits only, recordref 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=21%3bNCoBAAJ7BTEAMgAzADQANQ%3d%3d');
                end;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page_FiveArguments_KeyValues()
    begin
        KeyValues(ClientType::Default);
    end;

    [Test]
    procedure Windows_Page_FiveArguments_KeyValues()
    begin
        KeyValues(ClientType::Windows);
    end;

    // Other object types and ids with a RecordRef, 5 arguments.
    local procedure ObjectTypes(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "GUP Row";
        RecRef: RecordRef;
    begin
        Row.Init();
        Row."No." := 'A1';
        RecRef.GetTable(Row);
        Observer.Observe('page 21', RefUrl(1, Client, 'My Company', ObjectType::Page, 21, RecRef));
        Observer.Observe('page 0', RefUrl(1, Client, 'My Company', ObjectType::Page, 0, RecRef));
        Observer.Observe('page unknown', RefUrl(1, Client, 'My Company', ObjectType::Page, 99999999, RecRef));
        Observer.Observe('report 6', RefUrl(1, Client, 'My Company', ObjectType::Report, 6, RecRef));
        Observer.Observe('table 18', RefUrl(1, Client, 'My Company', ObjectType::Table, 18, RecRef));
        Observer.Observe('codeunit 80', RefUrl(1, Client, 'My Company', ObjectType::Codeunit, 80, RecRef));
        Observer.Observe('query 9150', RefUrl(1, Client, 'My Company', ObjectType::Query, 9150, RecRef));
        Observer.Observe('xmlport 1', RefUrl(1, Client, 'My Company', ObjectType::XMLport, 1, RecRef));
        Observer.Observe('report 6, false', RefUrl(2, Client, 'My Company', ObjectType::Report, 6, RecRef));
        Observer.Observe('table 18, false', RefUrl(2, Client, 'My Company', ObjectType::Table, 18, RecRef));
        case Client of
            ClientType::Default:
                begin
                    Observer.Expect('page 21', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('page 0', 'ok|<empty>');
                    Observer.Expect('page unknown', 'ok|<base>My<sp>Company/runpage?page=99999999&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('report 6', 'ok|<empty>');
                    Observer.Expect('table 18', 'ok|<empty>');
                    Observer.Expect('codeunit 80', 'ok|<empty>');
                    Observer.Expect('query 9150', 'ok|<empty>');
                    Observer.Expect('xmlport 1', 'ok|<empty>');
                    Observer.Expect('report 6, false', 'ok|<empty>');
                    Observer.Expect('table 18, false', 'ok|<empty>');
                end;
            ClientType::Windows:
                begin
                    Observer.Expect('page 21', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('page 0', 'ok|<empty>');
                    Observer.Expect('page unknown', 'ok|<base>My<sp>Company/runpage?page=99999999&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('report 6', 'ok|<empty>');
                    Observer.Expect('table 18', 'ok|<empty>');
                    Observer.Expect('codeunit 80', 'ok|<empty>');
                    Observer.Expect('query 9150', 'ok|<empty>');
                    Observer.Expect('xmlport 1', 'ok|<empty>');
                    Observer.Expect('report 6, false', 'ok|<empty>');
                    Observer.Expect('table 18, false', 'ok|<empty>');
                end;
            ClientType::Web:
                begin
                    Observer.Expect('page 21', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('page 0', 'ok|<empty>');
                    Observer.Expect('page unknown', 'ok|<base>/?company=My<sp>Company&page=99999999&bookmark=15%3bNCoBAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('report 6', 'ok|<empty>');
                    Observer.Expect('table 18', 'ok|<empty>');
                    Observer.Expect('codeunit 80', 'ok|<empty>');
                    Observer.Expect('query 9150', 'ok|<empty>');
                    Observer.Expect('xmlport 1', 'ok|<empty>');
                    Observer.Expect('report 6, false', 'ok|<empty>');
                    Observer.Expect('table 18, false', 'ok|<empty>');
                end;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure Default_RecordRef_FiveArguments_ObjectTypes()
    begin
        ObjectTypes(ClientType::Default);
    end;

    [Test]
    procedure Windows_RecordRef_FiveArguments_ObjectTypes()
    begin
        ObjectTypes(ClientType::Windows);
    end;

    [Test]
    procedure Web_RecordRef_FiveArguments_ObjectTypes()
    begin
        ObjectTypes(ClientType::Web);
    end;
}
