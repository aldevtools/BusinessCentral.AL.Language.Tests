// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/configure-server-instance
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 81820 and test codeunit 81821
// Probe (al-runner issue 6924, a partner suite): what GetUrl returns when the service tier runs with https public base addresses. The values
//   are measured on BC 27.5, 28.5 and 29.0 (equal on all three) and asserted with Expect / Verify.
//   This app runs only in the CI job "BC HttpsUrls", which sets through bc-linux's server_settings input:
//     PublicWebBaseUrl=https://web.example.com/BC/
//     PublicWinBaseUrl=https://win.example.com:8443/BC/
//     PublicSOAPBaseUrl=https://soap.example.com:7047/BC/WS/
//     PublicODataBaseUrl=https://odata.example.com:7048/BC/OData/
//   Each setting has its own host (and port), so every result shows which setting it was built from. Nothing is masked: scheme, host,
//   port and path are compared as BC returns them, except the company id of the Api form with a company: each container has its own
//   ids, so it is shown as companies(<guid>) (MaskCompanyId). The other legs run on http://localhost and mask the base (GetUrlObjects.al,
//   GetUrlPageRecordClients.al, GetUrlGuidKeyBookmark.al in tests/al-language).
// Questions: the base of each client type (Api has no documented setting of its own), the company forms, a page and a codeunit per client
//   type, the record forms of Default, Windows and Web (5 arguments, UseFilters false and true), and the ODataV4 and Api calls a partner
//   suite makes (1 argument, the session company, a page of the session company).
// BC versions: 27.5, 28.5, 29.0

table 81820 "LT HGU Row"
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

codeunit 81821 "LT HGU Https GetUrl Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Form 1: GetUrl(Client). 2: GetUrl(Client, Company). 3: GetUrl(Client, Company, ObjType, Id).
    [TryFunction]
    local procedure TryPlain(Form: Integer; Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client);
            2:
                R := GetUrl(Client, Company);
            3:
                R := GetUrl(Client, Company, ObjType, Id);
        end;
    end;

    // Form 1: Record, 5 arguments. 2: RecordRef, 5 arguments. 3: Record, UseFilters false. 4: Record, UseFilters true.
    [TryFunction]
    local procedure TryRow(Form: Integer; Client: ClientType; Company: Text; var Row: Record "LT HGU Row"; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, Company, ObjectType::Page, 21, Row);
            2:
                R := GetUrl(Client, Company, ObjectType::Page, 21, RecRef);
            3:
                R := GetUrl(Client, Company, ObjectType::Page, 21, Row, false);
            4:
                R := GetUrl(Client, Company, ObjectType::Page, 21, Row, true);
        end;
    end;

    local procedure Show(R: Text): Text
    begin
        if R = '' then
            exit('ok|<empty>');
        exit('ok|' + MaskCompanyId(R));
    end;

    // The Api form with a company carries the company id (companies(<id>)), and every container has its own ids: the id becomes <guid>
    // when it is a Guid, so the rest of the text can be compared on every leg. Anything else stays as BC returned it.
    local procedure MaskCompanyId(R: Text): Text
    var
        Id: Guid;
        StartAt: Integer;
        EndAt: Integer;
    begin
        StartAt := R.IndexOf('companies(');
        if StartAt = 0 then
            exit(R);
        StartAt += StrLen('companies(');
        EndAt := R.IndexOf(')', StartAt);
        if EndAt = 0 then
            exit(R);
        if not Evaluate(Id, CopyStr(R, StartAt, EndAt - StartAt)) then
            exit(R);
        exit(CopyStr(R, 1, StartAt - 1) + '<guid>' + CopyStr(R, EndAt));
    end;

    local procedure Failed(): Text
    begin
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure Plain(Form: Integer; Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryPlain(Form, Client, Company, ObjType, Id, R) then
            exit(Show(R));
        exit(Failed());
    end;

    local procedure Base(Client: ClientType): Text
    begin
        exit(Plain(1, Client, '', ObjectType::Page, 0));
    end;

    local procedure WithCompany(Client: ClientType; Company: Text): Text
    begin
        exit(Plain(2, Client, Company, ObjectType::Page, 0));
    end;

    local procedure WithObject(Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer): Text
    begin
        exit(Plain(3, Client, Company, ObjType, Id));
    end;

    local procedure RowUrl(Form: Integer; Client: ClientType; var Row: Record "LT HGU Row"): Text
    var
        RecRef: RecordRef;
        R: Text;
    begin
        RecRef.GetTable(Row);
        ClearLastError();
        if TryRow(Form, Client, 'My Company', Row, RecRef, R) then
            exit(Show(R));
        exit(Failed());
    end;

    // CLAIM: GetUrl(ClientType) without object builds each client type on its own public base: Default and Windows on PublicWinBaseUrl, Web,
    //   Current, Tablet, Phone and Desktop on PublicWebBaseUrl (port 443 added; ms-dynamicsnav scheme for Tablet, Phone and Desktop), SOAP
    //   on PublicSOAPBaseUrl, OData, ODataV4 and Api on PublicODataBaseUrl.
    [Test]
    procedure Base_EachClientType_NoArgument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Default', Base(ClientType::Default));
        Observer.Observe('Windows', Base(ClientType::Windows));
        Observer.Observe('Web', Base(ClientType::Web));
        Observer.Observe('SOAP', Base(ClientType::SOAP));
        Observer.Observe('OData', Base(ClientType::OData));
        Observer.Observe('ODataV4', Base(ClientType::ODataV4));
        Observer.Observe('Api', Base(ClientType::Api));
        Observer.Observe('Current', Base(ClientType::Current));
        Observer.Observe('Tablet', Base(ClientType::Tablet));
        Observer.Observe('Phone', Base(ClientType::Phone));
        Observer.Observe('Desktop', Base(ClientType::Desktop));
        Observer.Expect('Default', 'ok|https://win.example.com:8443/BC//');
        Observer.Expect('Windows', 'ok|https://win.example.com:8443/BC//');
        Observer.Expect('Web', 'ok|https://web.example.com:443/BC');
        Observer.Expect('SOAP', 'ok|https://soap.example.com:7047/BC/WS/Services');
        Observer.Expect('OData', 'ok|https://odata.example.com:7048/BC/ODataV4');
        Observer.Expect('ODataV4', 'ok|https://odata.example.com:7048/BC/ODataV4');
        Observer.Expect('Api', 'ok|https://odata.example.com:7048/BC/api/');
        Observer.Expect('Current', 'ok|https://web.example.com:443/BC');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://web.example.com:443/BC');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://web.example.com:443/BC');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://web.example.com:443/BC');
        Observer.Verify();
    end;

    // CLAIM: GetUrl with a company puts the escaped company in the path for Default and Windows and in ?company= for Web; an empty company
    //   gives the base.
    [Test]
    procedure Company_Default_Windows_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Default, My Company', WithCompany(ClientType::Default, 'My Company'));
        Observer.Observe('Default, empty company', WithCompany(ClientType::Default, ''));
        Observer.Observe('Windows, My Company', WithCompany(ClientType::Windows, 'My Company'));
        Observer.Observe('Windows, empty company', WithCompany(ClientType::Windows, ''));
        Observer.Observe('Web, My Company', WithCompany(ClientType::Web, 'My Company'));
        Observer.Observe('Web, empty company', WithCompany(ClientType::Web, ''));
        Observer.Expect('Default, My Company', 'ok|https://win.example.com:8443/BC/My%20Company/');
        Observer.Expect('Default, empty company', 'ok|https://win.example.com:8443/BC//');
        Observer.Expect('Windows, My Company', 'ok|https://win.example.com:8443/BC/My%20Company/');
        Observer.Expect('Windows, empty company', 'ok|https://win.example.com:8443/BC//');
        Observer.Expect('Web, My Company', 'ok|https://web.example.com:443/BC/?company=My%20Company');
        Observer.Expect('Web, empty company', 'ok|https://web.example.com:443/BC');
        Observer.Verify();
    end;

    // CLAIM: GetUrl with a company gives WS/<company>/Services for SOAP, ODataV4/Company('<company>') for OData and ODataV4, and
    //   api//companies(<id>) for Api; an empty company gives the base.
    [Test]
    procedure Company_SOAP_OData_ODataV4_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('SOAP, My Company', WithCompany(ClientType::SOAP, 'My Company'));
        Observer.Observe('SOAP, empty company', WithCompany(ClientType::SOAP, ''));
        Observer.Observe('OData, My Company', WithCompany(ClientType::OData, 'My Company'));
        Observer.Observe('OData, empty company', WithCompany(ClientType::OData, ''));
        Observer.Observe('ODataV4, My Company', WithCompany(ClientType::ODataV4, 'My Company'));
        Observer.Observe('ODataV4, empty company', WithCompany(ClientType::ODataV4, ''));
        Observer.Observe('Api, My Company', WithCompany(ClientType::Api, 'My Company'));
        Observer.Observe('Api, empty company', WithCompany(ClientType::Api, ''));
        Observer.Expect('SOAP, My Company', 'ok|https://soap.example.com:7047/BC/WS/My%20Company/Services');
        Observer.Expect('SOAP, empty company', 'ok|https://soap.example.com:7047/BC/WS/Services');
        Observer.Expect('OData, My Company', 'ok|https://odata.example.com:7048/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('OData, empty company', 'ok|https://odata.example.com:7048/BC/ODataV4');
        Observer.Expect('ODataV4, My Company', 'ok|https://odata.example.com:7048/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('ODataV4, empty company', 'ok|https://odata.example.com:7048/BC/ODataV4');
        Observer.Expect('Api, My Company', 'ok|https://odata.example.com:7048/BC/api//companies(<guid>)');
        Observer.Expect('Api, empty company', 'ok|https://odata.example.com:7048/BC/api/');
        Observer.Verify();
    end;

    // CLAIM: GetUrl of page 21 gives runpage?page=21 for Default and Windows, &page=21 for Web, and an empty text for SOAP, OData, ODataV4
    //   and Api.
    [Test]
    procedure Page21_EachClientType_MyCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Default', WithObject(ClientType::Default, 'My Company', ObjectType::Page, 21));
        Observer.Observe('Windows', WithObject(ClientType::Windows, 'My Company', ObjectType::Page, 21));
        Observer.Observe('Web', WithObject(ClientType::Web, 'My Company', ObjectType::Page, 21));
        Observer.Observe('SOAP', WithObject(ClientType::SOAP, 'My Company', ObjectType::Page, 21));
        Observer.Observe('OData', WithObject(ClientType::OData, 'My Company', ObjectType::Page, 21));
        Observer.Observe('ODataV4', WithObject(ClientType::ODataV4, 'My Company', ObjectType::Page, 21));
        Observer.Observe('Api', WithObject(ClientType::Api, 'My Company', ObjectType::Page, 21));
        Observer.Expect('Default', 'ok|https://win.example.com:8443/BC/My%20Company/runpage?page=21');
        Observer.Expect('Windows', 'ok|https://win.example.com:8443/BC/My%20Company/runpage?page=21');
        Observer.Expect('Web', 'ok|https://web.example.com:443/BC/?company=My%20Company&page=21');
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    // CLAIM: GetUrl of codeunit 1 gives an empty text for SOAP, OData, ODataV4 and Api; a report gives runreport?report= (Default) and
    //   &report= (Web).
    [Test]
    procedure Codeunit1_ServiceClientTypes_MyCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('SOAP', WithObject(ClientType::SOAP, 'My Company', ObjectType::Codeunit, 1));
        Observer.Observe('OData', WithObject(ClientType::OData, 'My Company', ObjectType::Codeunit, 1));
        Observer.Observe('ODataV4', WithObject(ClientType::ODataV4, 'My Company', ObjectType::Codeunit, 1));
        Observer.Observe('Api', WithObject(ClientType::Api, 'My Company', ObjectType::Codeunit, 1));
        Observer.Observe('Default, report 6', WithObject(ClientType::Default, 'My Company', ObjectType::Report, 6));
        Observer.Observe('Web, report 6', WithObject(ClientType::Web, 'My Company', ObjectType::Report, 6));
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Expect('Default, report 6', 'ok|https://win.example.com:8443/BC/My%20Company/runreport?report=6');
        Observer.Expect('Web, report 6', 'ok|https://web.example.com:443/BC/?company=My%20Company&report=6');
        Observer.Verify();
    end;

    local procedure RecordForms(Client: ClientType)
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT HGU Row";
    begin
        Row.Init();
        Row."No." := 'A1';
        Row.Name := 'Alpha';
        Observer.Observe('record 5 args', RowUrl(1, Client, Row));
        Observer.Observe('recordref 5 args', RowUrl(2, Client, Row));
        Observer.Observe('record false', RowUrl(3, Client, Row));
        Row.SetRange(Name, 'Alpha');
        Observer.Observe('record true, filter on Name', RowUrl(4, Client, Row));
        case Client of
            ClientType::Default, ClientType::Windows:
                begin
                    Observer.Expect('record 5 args', 'ok|https://win.example.com:8443/BC/My%20Company/runpage?page=21&bookmark=15%3bnD8BAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref 5 args', 'ok|https://win.example.com:8443/BC/My%20Company/runpage?page=21&bookmark=15%3bnD8BAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record false', 'ok|https://win.example.com:8443/BC/My%20Company/runpage?page=21&bookmark=15%3bnD8BAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record true, filter on Name', 'ok|https://win.example.com:8443/BC/My%20Company/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
                end;
            ClientType::Web:
                begin
                    Observer.Expect('record 5 args', 'ok|https://web.example.com:443/BC/?company=My%20Company&page=21&bookmark=15%3bnD8BAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('recordref 5 args', 'ok|https://web.example.com:443/BC/?company=My%20Company&page=21&bookmark=15%3bnD8BAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record false', 'ok|https://web.example.com:443/BC/?company=My%20Company&page=21&bookmark=15%3bnD8BAAJ7%2f0EAMQ%3d%3d');
                    Observer.Expect('record true, filter on Name', 'ok|https://web.example.com:443/BC/?company=My%20Company&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
                end;
        end;
        Observer.Verify();
    end;

    // CLAIM: GetUrl of page 21 with a Record or RecordRef (5 arguments) adds the bookmark of the row on the Default base; UseFilters true
    //   gives $filter= instead.
    [Test]
    procedure Page21_Record_Default()
    begin
        RecordForms(ClientType::Default);
    end;

    // CLAIM: GetUrl of page 21 with a Record or RecordRef (5 arguments) adds the bookmark of the row on the Windows base; UseFilters true
    //   gives $filter= instead.
    [Test]
    procedure Page21_Record_Windows()
    begin
        RecordForms(ClientType::Windows);
    end;

    // CLAIM: GetUrl of page 21 with a Record or RecordRef (5 arguments) adds &bookmark= on the Web base; UseFilters true gives &filter=
    //   instead.
    [Test]
    procedure Page21_Record_Web()
    begin
        RecordForms(ClientType::Web);
    end;

    // The calls of the partner suite's tests: ODataV4 with the session company (and a page of it), Api with one argument and with the
    // session company.
    // CLAIM: The ODataV4 and Api calls of the partner suite: the session company gives Company('<company>') and api//companies(<id>), a page
    //   of the session company gives an empty text.
    [Test]
    procedure ODataV4_Api_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ODataV4, session company', WithCompany(ClientType::ODataV4, CompanyName()));
        Observer.Observe('ODataV4, session company, page 21', WithObject(ClientType::ODataV4, CompanyName(), ObjectType::Page, 21));
        Observer.Observe('Api', Base(ClientType::Api));
        Observer.Observe('Api, session company', WithCompany(ClientType::Api, CompanyName()));
        Observer.Observe('Api, session company, page 21', WithObject(ClientType::Api, CompanyName(), ObjectType::Page, 21));
        Observer.Observe('Default, session company', WithCompany(ClientType::Default, CompanyName()));
        Observer.Observe('Web, session company', WithCompany(ClientType::Web, CompanyName()));
        Observer.Expect('ODataV4, session company', 'ok|https://odata.example.com:7048/BC/ODataV4/Company(''<Company>'')');
        Observer.Expect('ODataV4, session company, page 21', 'ok|<empty>');
        Observer.Expect('Api', 'ok|https://odata.example.com:7048/BC/api/');
        Observer.Expect('Api, session company', 'ok|https://odata.example.com:7048/BC/api//companies(<guid>)');
        Observer.Expect('Api, session company, page 21', 'ok|<empty>');
        Observer.Expect('Default, session company', 'ok|https://win.example.com:8443/BC/<Company>/');
        Observer.Expect('Web, session company', 'ok|https://web.example.com:443/BC/?company=<Company>');
        Observer.Verify();
    end;
}
