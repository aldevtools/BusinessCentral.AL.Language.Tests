// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); Base Application objects only (table 18, page 21, page 22, report 101, codeunit 80, query 100,
// record "Customer"); no local object.
// Probe: al-runner issue 7586. GetUrl for the client types SOAP, OData, ODataV4 and Api: with a company only (the current company, which ends
// in a full stop, an empty and a blank company, company names of other characters than letters, digits and space, and missing companies with plain names), and with a codeunit,
// a query, a table, a page with a record and a report. One test per client type and group.
// Facts: see the Expect lines; every text is the full address with the host, port and instance masked, and the company id of the Api form
// shown as <id>.
// BC versions: 27, 28, 29

codeunit 74844 "GU7586 Service Clients"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // The server address (the GetUrl(ClientType::Web) text up to the first ?) becomes <base>; the host and port of a dynamicsnav://,
    // ms-dynamicsnav:// or http:// address and the instance name become <host>/<instance>.
    local procedure Base(): Text
    var
        Full: Text;
        At: Integer;
    begin
        Full := GetUrl(ClientType::Web);
        At := StrPos(Full, '?');
        if At > 0 then
            Full := CopyStr(Full, 1, At - 1);
        exit(Full);
    end;

    local procedure Host(Value: Text): Text
    var
        At: Integer;
        Rest: Text;
        Slash: Integer;
        Q: Integer;
    begin
        At := StrPos(Value, '://');
        if At = 0 then
            exit(Value);
        Rest := CopyStr(Value, At + 3);
        Slash := StrPos(Rest, '/');
        if Slash = 0 then
            exit(CopyStr(Value, 1, At + 2) + '<host>');
        Rest := CopyStr(Rest, Slash + 1);
        Slash := StrPos(Rest + '/', '/');
        Q := StrPos(Rest + '?', '?');
        if Q < Slash then
            Slash := Q;
        exit(CopyStr(Value, 1, At + 2) + '<host>/<instance>' + CopyStr(Rest, Slash));
    end;

    local procedure MaskCompanyId(Url: Text): Text
    var
        At: Integer;
        Close: Integer;
    begin
        At := StrPos(Url, '/companies(');
        if At = 0 then
            exit(Url);
        Close := StrPos(CopyStr(Url, At), ')');
        if Close = 0 then
            exit(Url);
        exit(CopyStr(Url, 1, At + 10) + '<id>' + CopyStr(Url, At + Close - 1));
    end;

    local procedure Shape(Value: Text): Text
    var
        B: Text;
    begin
        B := Base();
        if B <> '' then
            Value := Value.Replace(B, '<base>');
        exit(MaskCompanyId(Host(Value)));
    end;

    [TryFunction]
    local procedure TryCompany(Client: ClientType; Company: Text; var Result: Text)
    begin
        Result := GetUrl(Client, Company);
    end;

    [TryFunction]
    local procedure TryObject(Client: ClientType; Company: Text; ObjType: ObjectType; ObjId: Integer; var Result: Text)
    begin
        Result := GetUrl(Client, Company, ObjType, ObjId);
    end;

    [TryFunction]
    local procedure TryRecord(Client: ClientType; Company: Text; ObjType: ObjectType; ObjId: Integer; var Cust: Record Customer; var Result: Text)
    begin
        Result := GetUrl(Client, Company, ObjType, ObjId, Cust);
    end;

    [TryFunction]
    local procedure TryRecordFilters(Client: ClientType; Company: Text; ObjType: ObjectType; ObjId: Integer; var Cust: Record Customer; UseFilters: Boolean; var Result: Text)
    begin
        Result := GetUrl(Client, Company, ObjType, ObjId, Cust, UseFilters);
    end;

    local procedure Company(Client: ClientType; Name: Text): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryCompany(Client, Name, R) then
            exit('ok|' + Shape(R));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure Obj(Client: ClientType; Name: Text; ObjType: ObjectType; ObjId: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryObject(Client, Name, ObjType, ObjId, R) then
            exit('ok|' + Shape(R));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure Rec(Client: ClientType; Name: Text; ObjType: ObjectType; ObjId: Integer; var Cust: Record Customer): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRecord(Client, Name, ObjType, ObjId, Cust, R) then
            exit('ok|' + Shape(R));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure RecF(Client: ClientType; Name: Text; ObjType: ObjectType; ObjId: Integer; var Cust: Record Customer; UseFilters: Boolean): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRecordFilters(Client, Name, ObjType, ObjId, Cust, UseFilters, R) then
            exit('ok|' + Shape(R));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    // A Customer record that is not stored: its key is set (the bookmark), and a filter on Name (the filter part of the address).
    local procedure PrepareRow(var Cust: Record Customer)
    begin
        Clear(Cust);
        Cust."No." := 'LT7586';
        Cust.SetRange(Name, 'Alpha');
    end;

    local procedure CompaniesOf(Client: ClientType; Tag: Text)
    begin
        Observer.Observe(Tag + ' current company', Company(Client, CompanyName()));
        Observer.Observe(Tag + ' empty', Company(Client, ''));
        Observer.Observe(Tag + ' blank', Company(Client, ' '));
        Observer.Observe(Tag + ' my company', Company(Client, 'My Company'));
        Observer.Observe(Tag + ' full stop', Company(Client, 'Ltd.'));
        Observer.Observe(Tag + ' inner full stop', Company(Client, 'A.B C'));
        Observer.Observe(Tag + ' comma', Company(Client, 'A,B'));
        Observer.Observe(Tag + ' ampersand', Company(Client, 'A&B'));
        Observer.Observe(Tag + ' apostrophe', Company(Client, 'It''s'));
        Observer.Observe(Tag + ' slash', Company(Client, 'A/B'));
        Observer.Observe(Tag + ' umlaut', Company(Client, 'Ü'));
        Observer.Observe(Tag + ' plus', Company(Client, 'A+B'));
        Observer.Observe(Tag + ' parentheses', Company(Client, 'A(B)'));
        Observer.Observe(Tag + ' percent', Company(Client, '100%'));
        Observer.Observe(Tag + ' missing plain letters', Company(Client, 'NoSuchCompany'));
        Observer.Observe(Tag + ' missing letters and digits', Company(Client, 'Xyz123'));
        Observer.Observe(Tag + ' missing without full stop', Company(Client, 'Ltd'));
        Observer.Observe(Tag + ' missing with spaces', Company(Client, 'No Such Co'));
        Observer.Observe(Tag + ' other case of my company', Company(Client, 'MY COMPANY'));
    end;

    local procedure ObjectsOf(Client: ClientType; Tag: Text)
    var
        Row: Record Customer;
    begin
        PrepareRow(Row);
        Observer.Observe(Tag + ' codeunit', Obj(Client, CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post"));
        Observer.Observe(Tag + ' codeunit no company', Obj(Client, '', ObjectType::Codeunit, Codeunit::"Sales-Post"));
        Observer.Observe(Tag + ' codeunit record', Rec(Client, CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", Row));
        Observer.Observe(Tag + ' query', Obj(Client, CompanyName(), ObjectType::Query, Query::"Top Customer Overview"));
        Observer.Observe(Tag + ' query record', Rec(Client, CompanyName(), ObjectType::Query, Query::"Top Customer Overview", Row));
        Observer.Observe(Tag + ' table', Obj(Client, CompanyName(), ObjectType::Table, Database::Customer));
        Observer.Observe(Tag + ' table record', Rec(Client, CompanyName(), ObjectType::Table, Database::Customer, Row));
        Observer.Observe(Tag + ' card', Obj(Client, CompanyName(), ObjectType::Page, Page::"Customer Card"));
        Observer.Observe(Tag + ' card record', Rec(Client, CompanyName(), ObjectType::Page, Page::"Customer Card", Row));
        Observer.Observe(Tag + ' card record filters', RecF(Client, CompanyName(), ObjectType::Page, Page::"Customer Card", Row, true));
        Observer.Observe(Tag + ' card record no filters', RecF(Client, CompanyName(), ObjectType::Page, Page::"Customer Card", Row, false));
        Observer.Observe(Tag + ' list record', Rec(Client, CompanyName(), ObjectType::Page, Page::"Customer List", Row));
        Observer.Observe(Tag + ' report', Obj(Client, CompanyName(), ObjectType::Report, Report::"Customer - List"));
        Observer.Observe(Tag + ' report record', Rec(Client, CompanyName(), ObjectType::Report, Report::"Customer - List", Row));
    end;

    [Test]
    procedure GetUrl_SOAP_Companies()
    begin
        CompaniesOf(ClientType::SOAP, 'soap');
        Observer.Expect('soap current company', 'ok|http://<host>/<instance>/WS/<Company>/Services');
        Observer.Expect('soap empty', 'ok|http://<host>/<instance>/WS/Services');
        Observer.Expect('soap blank', 'ok|http://<host>/<instance>/WS/%20/Services');
        Observer.Expect('soap my company', 'ok|http://<host>/<instance>/WS/My%20Company/Services');
        Observer.Expect('soap full stop', 'ok|http://<host>/<instance>/WS/Ltd./Services');
        Observer.Expect('soap inner full stop', 'ok|http://<host>/<instance>/WS/A.B%20C/Services');
        Observer.Expect('soap comma', 'ok|http://<host>/<instance>/WS/A%2CB/Services');
        Observer.Expect('soap ampersand', 'ok|http://<host>/<instance>/WS/A%26B/Services');
        Observer.Expect('soap apostrophe', 'ok|http://<host>/<instance>/WS/It%27s/Services');
        Observer.Expect('soap slash', 'ok|http://<host>/<instance>/WS/A%2FB/Services');
        Observer.Expect('soap umlaut', 'ok|http://<host>/<instance>/WS/%C3%9C/Services');
        Observer.Expect('soap plus', 'ok|http://<host>/<instance>/WS/A%2BB/Services');
        Observer.Expect('soap parentheses', 'ok|http://<host>/<instance>/WS/A%28B%29/Services');
        Observer.Expect('soap percent', 'ok|http://<host>/<instance>/WS/100%25/Services');
        Observer.Expect('soap missing plain letters', 'ok|http://<host>/<instance>/WS/NoSuchCompany/Services');
        Observer.Expect('soap missing letters and digits', 'ok|http://<host>/<instance>/WS/Xyz123/Services');
        Observer.Expect('soap missing without full stop', 'ok|http://<host>/<instance>/WS/Ltd/Services');
        Observer.Expect('soap missing with spaces', 'ok|http://<host>/<instance>/WS/No%20Such%20Co/Services');
        Observer.Expect('soap other case of my company', 'ok|http://<host>/<instance>/WS/MY%20COMPANY/Services');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_SOAP_Objects()
    begin
        ObjectsOf(ClientType::SOAP, 'soap');
        Observer.Expect('soap codeunit', 'ok|');
        Observer.Expect('soap codeunit no company', 'ok|');
        Observer.Expect('soap codeunit record', 'ok|');
        Observer.Expect('soap query', 'ok|');
        Observer.Expect('soap query record', 'ok|');
        Observer.Expect('soap table', 'ok|');
        Observer.Expect('soap table record', 'ok|');
        Observer.Expect('soap card', 'ok|');
        Observer.Expect('soap card record', 'ok|');
        Observer.Expect('soap card record filters', 'ok|');
        Observer.Expect('soap card record no filters', 'ok|');
        Observer.Expect('soap list record', 'ok|');
        Observer.Expect('soap report', 'ok|');
        Observer.Expect('soap report record', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_OData_Companies()
    begin
        CompaniesOf(ClientType::OData, 'odata');
        Observer.Expect('odata current company', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')');
        Observer.Expect('odata empty', 'ok|http://<host>/<instance>/ODataV4');
        Observer.Expect('odata blank', 'ok|http://<host>/<instance>/ODataV4/Company(''%20'')');
        Observer.Expect('odata my company', 'ok|http://<host>/<instance>/ODataV4/Company(''My%20Company'')');
        Observer.Expect('odata full stop', 'ok|http://<host>/<instance>/ODataV4/Company(''Ltd.'')');
        Observer.Expect('odata inner full stop', 'ok|http://<host>/<instance>/ODataV4/Company(''A.B%20C'')');
        Observer.Expect('odata comma', 'ok|http://<host>/<instance>/ODataV4/Company(''A%2CB'')');
        Observer.Expect('odata ampersand', 'ok|http://<host>/<instance>/ODataV4/Company(''A%26B'')');
        Observer.Expect('odata apostrophe', 'ok|http://<host>/<instance>/ODataV4/Company(''It%27%27s'')');
        Observer.Expect('odata slash', 'ok|http://<host>/<instance>/ODataV4/Company(''A%2FB'')');
        Observer.Expect('odata umlaut', 'ok|http://<host>/<instance>/ODataV4/Company(''%C3%9C'')');
        Observer.Expect('odata plus', 'ok|http://<host>/<instance>/ODataV4/Company(''A%2BB'')');
        Observer.Expect('odata parentheses', 'ok|http://<host>/<instance>/ODataV4/Company(''A%28B%29'')');
        Observer.Expect('odata percent', 'ok|http://<host>/<instance>/ODataV4/Company(''100%25'')');
        Observer.Expect('odata missing plain letters', 'ok|http://<host>/<instance>/ODataV4/Company(''NoSuchCompany'')');
        Observer.Expect('odata missing letters and digits', 'ok|http://<host>/<instance>/ODataV4/Company(''Xyz123'')');
        Observer.Expect('odata missing without full stop', 'ok|http://<host>/<instance>/ODataV4/Company(''Ltd'')');
        Observer.Expect('odata missing with spaces', 'ok|http://<host>/<instance>/ODataV4/Company(''No%20Such%20Co'')');
        Observer.Expect('odata other case of my company', 'ok|http://<host>/<instance>/ODataV4/Company(''MY%20COMPANY'')');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_OData_Objects()
    begin
        ObjectsOf(ClientType::OData, 'odata');
        Observer.Expect('odata codeunit', 'ok|');
        Observer.Expect('odata codeunit no company', 'ok|');
        Observer.Expect('odata codeunit record', 'ok|');
        Observer.Expect('odata query', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/TopCustomerOverview');
        Observer.Expect('odata query record', 'ok|');
        Observer.Expect('odata table', 'ok|');
        Observer.Expect('odata table record', 'ok|');
        Observer.Expect('odata card', 'ok|');
        Observer.Expect('odata card record', 'ok|');
        Observer.Expect('odata card record filters', 'ok|');
        Observer.Expect('odata card record no filters', 'ok|');
        Observer.Expect('odata list record', 'ok|');
        Observer.Expect('odata report', 'ok|');
        Observer.Expect('odata report record', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_ODataV4_Companies()
    begin
        CompaniesOf(ClientType::ODataV4, 'odatav4');
        Observer.Expect('odatav4 current company', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')');
        Observer.Expect('odatav4 empty', 'ok|http://<host>/<instance>/ODataV4');
        Observer.Expect('odatav4 blank', 'ok|http://<host>/<instance>/ODataV4/Company(''%20'')');
        Observer.Expect('odatav4 my company', 'ok|http://<host>/<instance>/ODataV4/Company(''My%20Company'')');
        Observer.Expect('odatav4 full stop', 'ok|http://<host>/<instance>/ODataV4/Company(''Ltd.'')');
        Observer.Expect('odatav4 inner full stop', 'ok|http://<host>/<instance>/ODataV4/Company(''A.B%20C'')');
        Observer.Expect('odatav4 comma', 'ok|http://<host>/<instance>/ODataV4/Company(''A%2CB'')');
        Observer.Expect('odatav4 ampersand', 'ok|http://<host>/<instance>/ODataV4/Company(''A%26B'')');
        Observer.Expect('odatav4 apostrophe', 'ok|http://<host>/<instance>/ODataV4/Company(''It%27%27s'')');
        Observer.Expect('odatav4 slash', 'ok|http://<host>/<instance>/ODataV4/Company(''A%2FB'')');
        Observer.Expect('odatav4 umlaut', 'ok|http://<host>/<instance>/ODataV4/Company(''%C3%9C'')');
        Observer.Expect('odatav4 plus', 'ok|http://<host>/<instance>/ODataV4/Company(''A%2BB'')');
        Observer.Expect('odatav4 parentheses', 'ok|http://<host>/<instance>/ODataV4/Company(''A%28B%29'')');
        Observer.Expect('odatav4 percent', 'ok|http://<host>/<instance>/ODataV4/Company(''100%25'')');
        Observer.Expect('odatav4 missing plain letters', 'ok|http://<host>/<instance>/ODataV4/Company(''NoSuchCompany'')');
        Observer.Expect('odatav4 missing letters and digits', 'ok|http://<host>/<instance>/ODataV4/Company(''Xyz123'')');
        Observer.Expect('odatav4 missing without full stop', 'ok|http://<host>/<instance>/ODataV4/Company(''Ltd'')');
        Observer.Expect('odatav4 missing with spaces', 'ok|http://<host>/<instance>/ODataV4/Company(''No%20Such%20Co'')');
        Observer.Expect('odatav4 other case of my company', 'ok|http://<host>/<instance>/ODataV4/Company(''MY%20COMPANY'')');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_ODataV4_Objects()
    begin
        ObjectsOf(ClientType::ODataV4, 'odatav4');
        Observer.Expect('odatav4 codeunit', 'ok|');
        Observer.Expect('odatav4 codeunit no company', 'ok|');
        Observer.Expect('odatav4 codeunit record', 'ok|');
        Observer.Expect('odatav4 query', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/TopCustomerOverview');
        Observer.Expect('odatav4 query record', 'ok|');
        Observer.Expect('odatav4 table', 'ok|');
        Observer.Expect('odatav4 table record', 'ok|');
        Observer.Expect('odatav4 card', 'ok|');
        Observer.Expect('odatav4 card record', 'ok|');
        Observer.Expect('odatav4 card record filters', 'ok|');
        Observer.Expect('odatav4 card record no filters', 'ok|');
        Observer.Expect('odatav4 list record', 'ok|');
        Observer.Expect('odatav4 report', 'ok|');
        Observer.Expect('odatav4 report record', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Api_Companies()
    begin
        CompaniesOf(ClientType::Api, 'api');
        Observer.Expect('api current company', 'ok|http://<host>/<instance>/api//companies(<id>)');
        Observer.Expect('api empty', 'ok|http://<host>/<instance>/api/');
        Observer.Expect('api blank', 'ok|');
        Observer.Expect('api my company', 'ok|http://<host>/<instance>/api//companies(<id>)');
        Observer.Expect('api full stop', 'ok|');
        Observer.Expect('api inner full stop', 'ok|');
        Observer.Expect('api comma', 'ok|');
        Observer.Expect('api ampersand', 'ok|');
        Observer.Expect('api apostrophe', 'ok|');
        Observer.Expect('api slash', 'ok|');
        Observer.Expect('api umlaut', 'ok|');
        Observer.Expect('api plus', 'ok|');
        Observer.Expect('api parentheses', 'ok|');
        Observer.Expect('api percent', 'ok|');
        Observer.Expect('api missing plain letters', 'ok|');
        Observer.Expect('api missing letters and digits', 'ok|');
        Observer.Expect('api missing without full stop', 'ok|');
        Observer.Expect('api missing with spaces', 'ok|');
        Observer.Expect('api other case of my company', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Api_Objects()
    begin
        ObjectsOf(ClientType::Api, 'api');
        Observer.Expect('api codeunit', 'ok|');
        Observer.Expect('api codeunit no company', 'ok|');
        Observer.Expect('api codeunit record', 'ok|');
        Observer.Expect('api query', 'ok|');
        Observer.Expect('api query record', 'ok|');
        Observer.Expect('api table', 'ok|');
        Observer.Expect('api table record', 'ok|');
        Observer.Expect('api card', 'ok|');
        Observer.Expect('api card record', 'ok|');
        Observer.Expect('api card record filters', 'ok|');
        Observer.Expect('api card record no filters', 'ok|');
        Observer.Expect('api list record', 'ok|');
        Observer.Expect('api report', 'ok|');
        Observer.Expect('api report record', 'ok|');
        Observer.Verify();
    end;

    // A company that exists with a name of plain letters: the record is inserted into the Company table (rolled back with the test).
    [Test]
    procedure GetUrl_Companies_Existing_PlainName()
    var
        Plain: Record Company;
    begin
        Plain.Init();
        Plain.Name := 'Plain';
        Plain.Insert();
        Observer.Observe('soap plain', Company(ClientType::SOAP, 'Plain'));
        Observer.Observe('odata plain', Company(ClientType::OData, 'Plain'));
        Observer.Observe('odatav4 plain', Company(ClientType::ODataV4, 'Plain'));
        Observer.Observe('api plain', Company(ClientType::Api, 'Plain'));
        Observer.Expect('soap plain', 'ok|http://<host>/<instance>/WS/Plain/Services');
        Observer.Expect('odata plain', 'ok|http://<host>/<instance>/ODataV4/Company(''Plain'')');
        Observer.Expect('odatav4 plain', 'ok|http://<host>/<instance>/ODataV4/Company(''Plain'')');
        Observer.Expect('api plain', 'ok|http://<host>/<instance>/api//companies(<id>)');
        Observer.Verify();
    end;
}
