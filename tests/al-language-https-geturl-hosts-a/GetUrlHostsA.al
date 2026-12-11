// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/configure-server-instance
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, a partner suite): how the host, port, scheme and path of each Public*BaseUrl service-tier setting change what
//   GetUrl returns for each client type. This app runs only in its own CI job "BC GetUrl Hosts A", which sets through bc-linux's
//   server_settings input:
//     PublicWebBaseUrl=https://a-web.test/
//     PublicWinBaseUrl=https://a-win.test/
//     PublicSOAPBaseUrl=https://a-soap.test/
//     PublicODataBaseUrl=https://a-odata.test/
//   Measured on BC 27.5, 28.5 and 29.0 (equal on all three), in a test-client session only: the ClientType::Current cells (Current) are the answer of that
//   session kind (Web there) and say nothing about a web-service session. Nothing is masked except the company id of the Api form (<guid>).
// Questions: base, company, page, report, codeunit, table, query and xmlport forms per client type; the record forms; the Api company id
//   (it is the SystemId of the company, as lower case text without braces) for the session company, other spellings of its name and a
//   second company.
// BC versions: 27, 28, 29

table 81900 "LT HGA Row"
{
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

codeunit 81901 "LT HGA Base"
{
    Subtype = Test;
    TestPermissions = Disabled;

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

    local procedure ClientOf(Index: Integer): ClientType
    begin
        case Index of
            1:
                exit(ClientType::Default);
            2:
                exit(ClientType::Windows);
            3:
                exit(ClientType::Web);
            4:
                exit(ClientType::SOAP);
            5:
                exit(ClientType::OData);
            6:
                exit(ClientType::ODataV4);
            7:
                exit(ClientType::Api);
            8:
                exit(ClientType::Current);
            9:
                exit(ClientType::Tablet);
            10:
                exit(ClientType::Phone);
            11:
                exit(ClientType::Desktop);
        end;
    end;

    local procedure ClientName(Index: Integer): Text
    begin
        exit(Format(ClientOf(Index)));
    end;

    local procedure Show(R: Text): Text
    begin
        if R = '' then
            exit('ok|<empty>');
        exit('ok|' + MaskCompanyId(R));
    end;

    // The Api form with a company carries a company id that differs per container: shown as companies(<guid>) when it is a Guid.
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

    local procedure Bases(var Observer: Codeunit "Probe Observer"; FromIdx: Integer; ToIdx: Integer)
    var
        i: Integer;
    begin
        for i := FromIdx to ToIdx do
            Observer.Observe(ClientName(i), Plain(1, ClientOf(i), '', ObjectType::Page, 0));
    end;

    local procedure Companies(var Observer: Codeunit "Probe Observer"; FromIdx: Integer; ToIdx: Integer; Company: Text)
    var
        i: Integer;
    begin
        for i := FromIdx to ToIdx do
            Observer.Observe(ClientName(i), Plain(2, ClientOf(i), Company, ObjectType::Page, 0));
    end;

    local procedure Objects(var Observer: Codeunit "Probe Observer"; FromIdx: Integer; ToIdx: Integer; Company: Text; ObjType: ObjectType; Id: Integer)
    var
        i: Integer;
    begin
        for i := FromIdx to ToIdx do
            Observer.Observe(ClientName(i), Plain(3, ClientOf(i), Company, ObjType, Id));
    end;

    [Test]
    procedure Base_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Bases(Observer, 1, 3);
        Observer.Expect('Default', 'ok|https://a-win.test:443/BC//');
        Observer.Expect('Windows', 'ok|https://a-win.test:443/BC//');
        Observer.Expect('Web', 'ok|https://a-web.test:443/');
        Observer.Verify();
    end;

    [Test]
    procedure Base_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Bases(Observer, 4, 7);
        Observer.Expect('SOAP', 'ok|https://a-soap.test:443/BC/WS/Services');
        Observer.Expect('OData', 'ok|https://a-odata.test:443/BC/ODataV4');
        Observer.Expect('ODataV4', 'ok|https://a-odata.test:443/BC/ODataV4');
        Observer.Expect('Api', 'ok|https://a-odata.test:443/BC/api/');
        Observer.Verify();
    end;

    [Test]
    procedure Base_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Bases(Observer, 8, 11);
        Observer.Expect('Current', 'ok|https://a-web.test:443/');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://a-web.test:443/');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://a-web.test:443/');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://a-web.test:443/');
        Observer.Verify();
    end;

    [Test]
    procedure Company_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Companies(Observer, 1, 3, 'My Company');
        Observer.Expect('Default', 'ok|https://a-win.test:443/BC/My%20Company/');
        Observer.Expect('Windows', 'ok|https://a-win.test:443/BC/My%20Company/');
        Observer.Expect('Web', 'ok|https://a-web.test:443/?company=My%20Company');
        Observer.Verify();
    end;

    [Test]
    procedure Company_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Companies(Observer, 4, 7, 'My Company');
        Observer.Expect('SOAP', 'ok|https://a-soap.test:443/BC/WS/My%20Company/Services');
        Observer.Expect('OData', 'ok|https://a-odata.test:443/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('ODataV4', 'ok|https://a-odata.test:443/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('Api', 'ok|https://a-odata.test:443/BC/api//companies(<guid>)');
        Observer.Verify();
    end;

    [Test]
    procedure Company_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Companies(Observer, 8, 11, 'My Company');
        Observer.Expect('Current', 'ok|https://a-web.test:443/?company=My%20Company');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 1, 3, 'My Company', ObjectType::Page, 21);
        Observer.Expect('Default', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21');
        Observer.Expect('Windows', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21');
        Observer.Expect('Web', 'ok|https://a-web.test:443/?company=My%20Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 4, 7, 'My Company', ObjectType::Page, 21);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 8, 11, 'My Company', ObjectType::Page, 21);
        Observer.Expect('Current', 'ok|https://a-web.test:443/?company=My%20Company&page=21');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_NoCompany_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 1, 3, '', ObjectType::Page, 21);
        Observer.Expect('Default', 'ok|https://a-win.test:443/BC//runpage?page=21');
        Observer.Expect('Windows', 'ok|https://a-win.test:443/BC//runpage?page=21');
        Observer.Expect('Web', 'ok|https://a-web.test:443/?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_NoCompany_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 4, 7, '', ObjectType::Page, 21);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_NoCompany_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 8, 11, '', ObjectType::Page, 21);
        Observer.Expect('Current', 'ok|https://a-web.test:443/?page=21');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://a-web.test:443/?page=21');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://a-web.test:443/?page=21');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://a-web.test:443/?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Report6_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 1, 3, 'My Company', ObjectType::Report, 6);
        Observer.Expect('Default', 'ok|https://a-win.test:443/BC/My%20Company/runreport?report=6');
        Observer.Expect('Windows', 'ok|https://a-win.test:443/BC/My%20Company/runreport?report=6');
        Observer.Expect('Web', 'ok|https://a-web.test:443/?company=My%20Company&report=6');
        Observer.Verify();
    end;

    [Test]
    procedure Report6_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 4, 7, 'My Company', ObjectType::Report, 6);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Report6_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 8, 11, 'My Company', ObjectType::Report, 6);
        Observer.Expect('Current', 'ok|https://a-web.test:443/?company=My%20Company&report=6');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&report=6');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&report=6');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&report=6');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit1_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 1, 3, 'My Company', ObjectType::Codeunit, 1);
        Observer.Expect('Default', 'ok|https://a-win.test:443/BC/My%20Company/runcodeunit?codeunit=1');
        Observer.Expect('Windows', 'ok|https://a-win.test:443/BC/My%20Company/runcodeunit?codeunit=1');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit1_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 4, 7, 'My Company', ObjectType::Codeunit, 1);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit1_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 8, 11, 'My Company', ObjectType::Codeunit, 1);
        Observer.Expect('Current', 'ok|<empty>');
        Observer.Expect('Tablet', 'ok|<empty>');
        Observer.Expect('Phone', 'ok|<empty>');
        Observer.Expect('Desktop', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Table18_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 1, 3, 'My Company', ObjectType::Table, 18);
        Observer.Expect('Default', 'ok|https://a-win.test:443/BC/My%20Company/runtable?table=18');
        Observer.Expect('Windows', 'ok|https://a-win.test:443/BC/My%20Company/runtable?table=18');
        Observer.Expect('Web', 'ok|https://a-web.test:443/?company=My%20Company&table=18');
        Observer.Verify();
    end;

    [Test]
    procedure Table18_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Objects(Observer, 8, 11, 'My Company', ObjectType::Table, 18);
        Observer.Expect('Current', 'ok|https://a-web.test:443/?company=My%20Company&table=18');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&table=18');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&table=18');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&table=18');
        Observer.Verify();
    end;

    [Test]
    procedure Query_XmlPort_Default_Web_SOAP()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Default, query 9150', Plain(3, ClientType::Default, 'My Company', ObjectType::Query, 9150));
        Observer.Observe('Web, query 9150', Plain(3, ClientType::Web, 'My Company', ObjectType::Query, 9150));
        Observer.Observe('OData, query 9150', Plain(3, ClientType::OData, 'My Company', ObjectType::Query, 9150));
        Observer.Observe('Default, xmlport 1', Plain(3, ClientType::Default, 'My Company', ObjectType::XmlPort, 1));
        Observer.Observe('Web, xmlport 1', Plain(3, ClientType::Web, 'My Company', ObjectType::XmlPort, 1));
        Observer.Observe('SOAP, xmlport 1', Plain(3, ClientType::SOAP, 'My Company', ObjectType::XmlPort, 1));
        Observer.Expect('Default, query 9150', 'ok|https://a-win.test:443/BC/My%20Company/runquery?query=9150');
        Observer.Expect('Web, query 9150', 'ok|https://a-web.test:443/?company=My%20Company&query=9150');
        Observer.Expect('OData, query 9150', 'ok|<empty>');
        Observer.Expect('Default, xmlport 1', 'ok|https://a-win.test:443/BC/My%20Company/runxmlport?xmlport=1');
        Observer.Expect('Web, xmlport 1', 'ok|<empty>');
        Observer.Expect('SOAP, xmlport 1', 'ok|<empty>');
        Observer.Verify();
    end;
}

codeunit 81902 "LT HGA Records"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryRow(Form: Integer; Client: ClientType; Company: Text; var Row: Record "LT HGA Row"; var RecRef: RecordRef; var R: Text)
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

    local procedure ClientOf(Index: Integer): ClientType
    begin
        case Index of
            1:
                exit(ClientType::Default);
            2:
                exit(ClientType::Windows);
            3:
                exit(ClientType::Web);
            4:
                exit(ClientType::SOAP);
            5:
                exit(ClientType::OData);
            6:
                exit(ClientType::ODataV4);
            7:
                exit(ClientType::Api);
            8:
                exit(ClientType::Current);
            9:
                exit(ClientType::Tablet);
            10:
                exit(ClientType::Phone);
            11:
                exit(ClientType::Desktop);
        end;
    end;

    local procedure Show(R: Text): Text
    begin
        if R = '' then
            exit('ok|<empty>');
        exit('ok|' + R);
    end;

    local procedure RowUrl(Form: Integer; Client: ClientType; Company: Text; var Row: Record "LT HGA Row"): Text
    var
        RecRef: RecordRef;
        R: Text;
    begin
        RecRef.GetTable(Row);
        ClearLastError();
        if TryRow(Form, Client, Company, Row, RecRef, R) then
            exit(Show(R));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure Forms(var Observer: Codeunit "Probe Observer"; FromIdx: Integer; ToIdx: Integer; Company: Text)
    var
        Row: Record "LT HGA Row";
        i: Integer;
    begin
        Row.Init();
        Row."No." := 'A1';
        Row.Name := 'Alpha';
        for i := FromIdx to ToIdx do begin
            Row.SetRange(Name);
            Observer.Observe(Format(ClientOf(i)) + ' record', RowUrl(1, ClientOf(i), Company, Row));
            Observer.Observe(Format(ClientOf(i)) + ' recordref', RowUrl(2, ClientOf(i), Company, Row));
            Observer.Observe(Format(ClientOf(i)) + ' false', RowUrl(3, ClientOf(i), Company, Row));
            Row.SetRange(Name, 'Alpha');
            Observer.Observe(Format(ClientOf(i)) + ' true filter', RowUrl(4, ClientOf(i), Company, Row));
        end;
    end;

    [Test]
    procedure Rec_Default_Windows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Forms(Observer, 1, 2, 'My Company');
        Observer.Expect('Default record', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default false', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default true filter', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('Windows record', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Windows recordref', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Windows false', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Windows true filter', 'ok|https://a-win.test:443/BC/My%20Company/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Forms(Observer, 3, 3, 'My Company');
        Observer.Expect('Web record', 'ok|https://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web false', 'ok|https://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web true filter', 'ok|https://a-web.test:443/?company=My%20Company&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_SOAP_OData()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Forms(Observer, 4, 5, 'My Company');
        Observer.Expect('SOAP record', 'ok|<empty>');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('SOAP false', 'ok|<empty>');
        Observer.Expect('SOAP true filter', 'ok|<empty>');
        Observer.Expect('OData record', 'ok|<empty>');
        Observer.Expect('OData recordref', 'ok|<empty>');
        Observer.Expect('OData false', 'ok|<empty>');
        Observer.Expect('OData true filter', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_ODataV4_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Forms(Observer, 6, 7, 'My Company');
        Observer.Expect('ODataV4 record', 'ok|<empty>');
        Observer.Expect('ODataV4 recordref', 'ok|<empty>');
        Observer.Expect('ODataV4 false', 'ok|<empty>');
        Observer.Expect('ODataV4 true filter', 'ok|<empty>');
        Observer.Expect('Api record', 'ok|<empty>');
        Observer.Expect('Api recordref', 'ok|<empty>');
        Observer.Expect('Api false', 'ok|<empty>');
        Observer.Expect('Api true filter', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Current_Tablet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Forms(Observer, 8, 9, 'My Company');
        Observer.Expect('Current record', 'ok|https://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current false', 'ok|https://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current true filter', 'ok|https://a-web.test:443/?company=My%20Company&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('Tablet record', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet false', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet true filter', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Phone_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Forms(Observer, 10, 11, 'My Company');
        Observer.Expect('Phone record', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Phone recordref', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Phone false', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Phone true filter', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('Desktop record', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Desktop recordref', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Desktop false', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Desktop true filter', 'ok|ms-dynamicsnav://a-web.test:443/?company=My%20Company&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_NoCompany_Default()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Forms(Observer, 1, 1, '');
        Observer.Expect('Default record', 'ok|https://a-win.test:443/BC//runpage?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref', 'ok|https://a-win.test:443/BC//runpage?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default false', 'ok|https://a-win.test:443/BC//runpage?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default true filter', 'ok|https://a-win.test:443/BC//runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_NoCompany_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Forms(Observer, 3, 3, '');
        Observer.Expect('Web record', 'ok|https://a-web.test:443/?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://a-web.test:443/?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web false', 'ok|https://a-web.test:443/?page=21&bookmark=15%3b7D8BAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web true filter', 'ok|https://a-web.test:443/?page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;
}

codeunit 81903 "LT HGA Api Id"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Between(R: Text): Text
    var
        StartAt: Integer;
        EndAt: Integer;
    begin
        StartAt := R.IndexOf('companies(');
        if StartAt = 0 then
            exit('<none>');
        StartAt += StrLen('companies(');
        EndAt := R.IndexOf(')', StartAt);
        if EndAt = 0 then
            exit('<unclosed>');
        exit(CopyStr(R, StartAt, EndAt - StartAt));
    end;

    [Test]
    procedure ApiId_SessionCompany_RawAndCompanyTable()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
        Url: Text;
        Id: Text;
    begin
        Company.Get(CompanyName());
        Url := GetUrl(ClientType::Api, CompanyName());
        Id := Between(Url);
        Observer.Observe('url shape (id masked)', Url.Replace(Id, '<id>'));
        Observer.Observe('id length', Format(StrLen(Id)));
        Observer.Observe('id has braces', Format(StrPos(Id, '{') > 0));
        Observer.Observe('id equals SystemId, format 4 lower', Format(Id = LowerCase(Format(Company.SystemId, 0, 4))));
        Observer.Observe('id equals SystemId, format 4 upper', Format(Id = UpperCase(Format(Company.SystemId, 0, 4))));
        Observer.Observe('id equals SystemId, default format', Format(Id = Format(Company.SystemId)));
        Observer.Observe('id equals Company.Id', Format(Id = LowerCase(Format(Company.Id, 0, 4))));
        Observer.Observe('SystemId equals Company.Id', Format(Company.SystemId = Company.Id));
        Observer.Observe('id is lower case', Format(Id = LowerCase(Id)));
        Observer.Observe('id parses as Guid', Format(IsGuid(Id)));
        Observer.Expect('url shape (id masked)', 'https://a-odata.test:443/BC/api//companies(<id>)');
        Observer.Expect('id length', '36');
        Observer.Expect('id has braces', 'No');
        Observer.Expect('id equals SystemId, format 4 lower', 'Yes');
        Observer.Expect('id equals SystemId, format 4 upper', 'No');
        Observer.Expect('id equals SystemId, default format', 'No');
        Observer.Expect('id equals Company.Id', 'Yes');
        Observer.Expect('SystemId equals Company.Id', 'Yes');
        Observer.Expect('id is lower case', 'Yes');
        Observer.Expect('id parses as Guid', 'Yes');
        Observer.Verify();
    end;

    local procedure IsGuid(Id: Text): Boolean
    var
        G: Guid;
    begin
        exit(Evaluate(G, Id));
    end;

    [Test]
    procedure ApiId_EveryCompany_EqualsSystemId()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
        Url: Text;
        Matching: Integer;
        Seen: Integer;
    begin
        Company.FindSet();
        repeat
            Seen += 1;
            Url := GetUrl(ClientType::Api, Company.Name);
            if Between(Url) = LowerCase(Format(Company.SystemId, 0, 4)) then
                Matching += 1;
        until Company.Next() = 0;
        Observer.Observe('every company id equals SystemId', Format(Seen = Matching));
        Observer.Observe('at least one company', Format(Seen > 0));
        Observer.Expect('every company id equals SystemId', 'Yes');
        Observer.Expect('at least one company', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ApiId_OtherCompanyNames()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
        Name: Text;
    begin
        Company.Get(CompanyName());
        Name := Company.Name;
        Observer.Observe('lower case name', ApiOf(LowerCase(Name), Company));
        Observer.Observe('upper case name', ApiOf(UpperCase(Name), Company));
        Observer.Observe('name with trailing blank', ApiOf(Name + ' ', Company));
        Observer.Observe('unknown name', ApiOf('No Such Company 123', Company));
        Observer.Observe('empty name', ApiOf('', Company));
        Observer.Expect('lower case name', 'ok|');
        Observer.Expect('upper case name', 'ok|');
        Observer.Expect('name with trailing blank', 'ok|https://a-odata.test:443/BC/api//companies(<SystemId>)');
        Observer.Expect('unknown name', 'ok|');
        Observer.Expect('empty name', 'ok|https://a-odata.test:443/BC/api/');
        Observer.Verify();
    end;

    local procedure ApiOf(Name: Text; Company: Record Company): Text
    var
        Url: Text;
    begin
        ClearLastError();
        if TryApi(Name, Url) then
            exit('ok|' + Url.Replace(LowerCase(Format(Company.SystemId, 0, 4)), '<SystemId>'));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [Test]
    procedure ApiId_SecondCompany()
    var
        Observer: Codeunit "Probe Observer";
        Other: Record Company;
        Url: Text;
    begin
        // standalone only: creates a company
        if not Other.Get('Zed Probe Co') then begin
            Other.Name := 'Zed Probe Co';
            Other.Insert();
        end;
        Url := GetUrl(ClientType::Api, 'Zed Probe Co');
        Observer.Observe('second company, id matches its SystemId', Format(Url.Contains(LowerCase(Format(Other.SystemId, 0, 4)))));
        Observer.Observe('second company url', Url.Replace(LowerCase(Format(Other.SystemId, 0, 4)), '<SystemId>'));
        Url := GetUrl(ClientType::Web, 'Zed Probe Co');
        Observer.Observe('second company web', Url);
        Url := GetUrl(ClientType::ODataV4, 'Zed Probe Co');
        Observer.Observe('second company odata', Url);
        Observer.Expect('second company, id matches its SystemId', 'Yes');
        Observer.Expect('second company url', 'https://a-odata.test:443/BC/api//companies(<SystemId>)');
        Observer.Expect('second company web', 'https://a-web.test:443/?company=Zed%20Probe%20Co');
        Observer.Expect('second company odata', 'https://a-odata.test:443/BC/ODataV4/Company(''Zed%20Probe%20Co'')');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryApi(Name: Text; var Url: Text)
    begin
        Url := GetUrl(ClientType::Api, Name);
    end;
}
