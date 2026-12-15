// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); Base Application objects only (table 18, page 21, page 22, report 101, codeunit 80, query 100,
// record "Customer"); no local object.
// Probe: al-runner issue 7586. GetUrl for the client types SOAP, OData, ODataV4 and Api: with a company only (the current company, which ends
// in a full stop, an empty and a blank company, and company names of other characters than letters, digits and space), and with a codeunit,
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
        Observer.Finish();
    end;

    [Test]
    procedure GetUrl_SOAP_Objects()
    begin
        ObjectsOf(ClientType::SOAP, 'soap');
        Observer.Finish();
    end;

    [Test]
    procedure GetUrl_OData_Companies()
    begin
        CompaniesOf(ClientType::OData, 'odata');
        Observer.Finish();
    end;

    [Test]
    procedure GetUrl_OData_Objects()
    begin
        ObjectsOf(ClientType::OData, 'odata');
        Observer.Finish();
    end;

    [Test]
    procedure GetUrl_ODataV4_Companies()
    begin
        CompaniesOf(ClientType::ODataV4, 'odatav4');
        Observer.Finish();
    end;

    [Test]
    procedure GetUrl_ODataV4_Objects()
    begin
        ObjectsOf(ClientType::ODataV4, 'odatav4');
        Observer.Finish();
    end;

    [Test]
    procedure GetUrl_Api_Companies()
    begin
        CompaniesOf(ClientType::Api, 'api');
        Observer.Finish();
    end;

    [Test]
    procedure GetUrl_Api_Objects()
    begin
        ObjectsOf(ClientType::Api, 'api');
        Observer.Finish();
    end;
}
