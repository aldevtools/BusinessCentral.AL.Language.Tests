// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); Base Application objects only (table 18, page 21, page 22, report 101, codeunit 80, query 100,
// record "Customer"); no local object.
// Probe: al-runner issue 7586. GetUrl for the client types Default, Windows (dynamicsnav://) and Phone, Tablet, Desktop (ms-dynamicsnav://)
// with a codeunit, a query, a table, a page (a card and a list) and a report, over the argument forms: company or no company, object type and
// id, a record, a record with UseFilters true and false, and an object id no object has. One test per client type and object group.
// Facts: see the Expect lines; every text is the full address with the host, port and instance masked.
// BC versions: 27, 28, 29

codeunit 74843 "GU7586 Desktop Clients"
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

    local procedure ObjectsOf(Client: ClientType; Tag: Text)
    var
        Row: Record Customer;
    begin
        PrepareRow(Row);
        Observer.Observe(Tag + ' codeunit company', Obj(Client, CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post"));
        Observer.Observe(Tag + ' codeunit no company', Obj(Client, '', ObjectType::Codeunit, Codeunit::"Sales-Post"));
        Observer.Observe(Tag + ' codeunit record', Rec(Client, CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", Row));
        Observer.Observe(Tag + ' codeunit record filters', RecF(Client, CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", Row, true));
        Observer.Observe(Tag + ' codeunit record no filters', RecF(Client, CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", Row, false));
        Observer.Observe(Tag + ' codeunit missing', Obj(Client, CompanyName(), ObjectType::Codeunit, 2147483647));
        Observer.Observe(Tag + ' query company', Obj(Client, CompanyName(), ObjectType::Query, Query::"Top Customer Overview"));
        Observer.Observe(Tag + ' query no company', Obj(Client, '', ObjectType::Query, Query::"Top Customer Overview"));
        Observer.Observe(Tag + ' query record', Rec(Client, CompanyName(), ObjectType::Query, Query::"Top Customer Overview", Row));
        Observer.Observe(Tag + ' query record filters', RecF(Client, CompanyName(), ObjectType::Query, Query::"Top Customer Overview", Row, true));
        Observer.Observe(Tag + ' query record no filters', RecF(Client, CompanyName(), ObjectType::Query, Query::"Top Customer Overview", Row, false));
        Observer.Observe(Tag + ' query missing', Obj(Client, CompanyName(), ObjectType::Query, 2147483647));
        Observer.Observe(Tag + ' table company', Obj(Client, CompanyName(), ObjectType::Table, Database::Customer));
        Observer.Observe(Tag + ' table no company', Obj(Client, '', ObjectType::Table, Database::Customer));
        Observer.Observe(Tag + ' table record', Rec(Client, CompanyName(), ObjectType::Table, Database::Customer, Row));
        Observer.Observe(Tag + ' table record filters', RecF(Client, CompanyName(), ObjectType::Table, Database::Customer, Row, true));
        Observer.Observe(Tag + ' table record no filters', RecF(Client, CompanyName(), ObjectType::Table, Database::Customer, Row, false));
        Observer.Observe(Tag + ' table missing', Obj(Client, CompanyName(), ObjectType::Table, 2147483647));
    end;

    local procedure PagesOf(Client: ClientType; Tag: Text)
    var
        Row: Record Customer;
    begin
        PrepareRow(Row);
        Observer.Observe(Tag + ' card company', Obj(Client, CompanyName(), ObjectType::Page, Page::"Customer Card"));
        Observer.Observe(Tag + ' card no company', Obj(Client, '', ObjectType::Page, Page::"Customer Card"));
        Observer.Observe(Tag + ' card record', Rec(Client, CompanyName(), ObjectType::Page, Page::"Customer Card", Row));
        Observer.Observe(Tag + ' card record no company', Rec(Client, '', ObjectType::Page, Page::"Customer Card", Row));
        Observer.Observe(Tag + ' card record filters', RecF(Client, CompanyName(), ObjectType::Page, Page::"Customer Card", Row, true));
        Observer.Observe(Tag + ' card record no filters', RecF(Client, CompanyName(), ObjectType::Page, Page::"Customer Card", Row, false));
        Observer.Observe(Tag + ' list company', Obj(Client, CompanyName(), ObjectType::Page, Page::"Customer List"));
        Observer.Observe(Tag + ' list record', Rec(Client, CompanyName(), ObjectType::Page, Page::"Customer List", Row));
        Observer.Observe(Tag + ' list record filters', RecF(Client, CompanyName(), ObjectType::Page, Page::"Customer List", Row, true));
        Observer.Observe(Tag + ' list record no filters', RecF(Client, CompanyName(), ObjectType::Page, Page::"Customer List", Row, false));
        Observer.Observe(Tag + ' report company', Obj(Client, CompanyName(), ObjectType::Report, Report::"Customer - List"));
        Observer.Observe(Tag + ' report record', Rec(Client, CompanyName(), ObjectType::Report, Report::"Customer - List", Row));
        Observer.Observe(Tag + ' report record filters', RecF(Client, CompanyName(), ObjectType::Report, Report::"Customer - List", Row, true));
        Observer.Observe(Tag + ' report record no filters', RecF(Client, CompanyName(), ObjectType::Report, Report::"Customer - List", Row, false));
    end;

    [Test]
    procedure GetUrl_Default_Objects()
    begin
        ObjectsOf(ClientType::Default, 'default');
        Observer.Expect('default codeunit company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=80');
        Observer.Expect('default codeunit no company', 'ok|dynamicsnav://<host>/<instance>//runcodeunit?codeunit=80');
        Observer.Expect('default codeunit record', 'ok|');
        Observer.Expect('default codeunit record filters', 'ok|');
        Observer.Expect('default codeunit record no filters', 'ok|');
        Observer.Expect('default codeunit missing', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=2147483647');
        Observer.Expect('default query company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=100');
        Observer.Expect('default query no company', 'ok|dynamicsnav://<host>/<instance>//runquery?query=100');
        Observer.Expect('default query record', 'ok|');
        Observer.Expect('default query record filters', 'ok|');
        Observer.Expect('default query record no filters', 'ok|');
        Observer.Expect('default query missing', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=2147483647');
        Observer.Expect('default table company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=18');
        Observer.Expect('default table no company', 'ok|dynamicsnav://<host>/<instance>//runtable?table=18');
        Observer.Expect('default table record', 'ok|');
        Observer.Expect('default table record filters', 'ok|');
        Observer.Expect('default table record no filters', 'ok|');
        Observer.Expect('default table missing', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=2147483647');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Default_Pages()
    begin
        PagesOf(ClientType::Default, 'default');
        Observer.Expect('default card company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21');
        Observer.Expect('default card no company', 'ok|dynamicsnav://<host>/<instance>//runpage?page=21');
        Observer.Expect('default card record', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default card record no company', 'ok|dynamicsnav://<host>/<instance>//runpage?page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default card record filters', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default card record no filters', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default list company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22');
        Observer.Expect('default list record', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default list record filters', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default list record no filters', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default report company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runreport?report=101');
        Observer.Expect('default report record', 'ok|');
        Observer.Expect('default report record filters', 'ok|');
        Observer.Expect('default report record no filters', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Windows_Objects()
    begin
        ObjectsOf(ClientType::Windows, 'windows');
        Observer.Expect('windows codeunit company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=80');
        Observer.Expect('windows codeunit no company', 'ok|dynamicsnav://<host>/<instance>//runcodeunit?codeunit=80');
        Observer.Expect('windows codeunit record', 'ok|');
        Observer.Expect('windows codeunit record filters', 'ok|');
        Observer.Expect('windows codeunit record no filters', 'ok|');
        Observer.Expect('windows codeunit missing', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=2147483647');
        Observer.Expect('windows query company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=100');
        Observer.Expect('windows query no company', 'ok|dynamicsnav://<host>/<instance>//runquery?query=100');
        Observer.Expect('windows query record', 'ok|');
        Observer.Expect('windows query record filters', 'ok|');
        Observer.Expect('windows query record no filters', 'ok|');
        Observer.Expect('windows query missing', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=2147483647');
        Observer.Expect('windows table company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=18');
        Observer.Expect('windows table no company', 'ok|dynamicsnav://<host>/<instance>//runtable?table=18');
        Observer.Expect('windows table record', 'ok|');
        Observer.Expect('windows table record filters', 'ok|');
        Observer.Expect('windows table record no filters', 'ok|');
        Observer.Expect('windows table missing', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=2147483647');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Windows_Pages()
    begin
        PagesOf(ClientType::Windows, 'windows');
        Observer.Expect('windows card company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21');
        Observer.Expect('windows card no company', 'ok|dynamicsnav://<host>/<instance>//runpage?page=21');
        Observer.Expect('windows card record', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows card record no company', 'ok|dynamicsnav://<host>/<instance>//runpage?page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows card record filters', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows card record no filters', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows list company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22');
        Observer.Expect('windows list record', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows list record filters', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows list record no filters', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows report company', 'ok|dynamicsnav://<host>/<instance>/<Company>/runreport?report=101');
        Observer.Expect('windows report record', 'ok|');
        Observer.Expect('windows report record filters', 'ok|');
        Observer.Expect('windows report record no filters', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Phone_Objects()
    begin
        ObjectsOf(ClientType::Phone, 'phone');
        Observer.Expect('phone codeunit company', 'ok|');
        Observer.Expect('phone codeunit no company', 'ok|');
        Observer.Expect('phone codeunit record', 'ok|');
        Observer.Expect('phone codeunit record filters', 'ok|');
        Observer.Expect('phone codeunit record no filters', 'ok|');
        Observer.Expect('phone codeunit missing', 'ok|');
        Observer.Expect('phone query company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=100');
        Observer.Expect('phone query no company', 'ok|ms-dynamicsnav://<host>/<instance>?query=100');
        Observer.Expect('phone query record', 'ok|');
        Observer.Expect('phone query record filters', 'ok|');
        Observer.Expect('phone query record no filters', 'ok|');
        Observer.Expect('phone query missing', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=2147483647');
        Observer.Expect('phone table company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=18');
        Observer.Expect('phone table no company', 'ok|ms-dynamicsnav://<host>/<instance>?table=18');
        Observer.Expect('phone table record', 'ok|');
        Observer.Expect('phone table record filters', 'ok|');
        Observer.Expect('phone table record no filters', 'ok|');
        Observer.Expect('phone table missing', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=2147483647');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Phone_Pages()
    begin
        PagesOf(ClientType::Phone, 'phone');
        Observer.Expect('phone card company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21');
        Observer.Expect('phone card no company', 'ok|ms-dynamicsnav://<host>/<instance>?page=21');
        Observer.Expect('phone card record', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone card record no company', 'ok|ms-dynamicsnav://<host>/<instance>?page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone card record filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone card record no filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone list company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22');
        Observer.Expect('phone list record', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone list record filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone list record no filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone report company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=101');
        Observer.Expect('phone report record', 'ok|');
        Observer.Expect('phone report record filters', 'ok|');
        Observer.Expect('phone report record no filters', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Tablet_Objects()
    begin
        ObjectsOf(ClientType::Tablet, 'tablet');
        Observer.Expect('tablet codeunit company', 'ok|');
        Observer.Expect('tablet codeunit no company', 'ok|');
        Observer.Expect('tablet codeunit record', 'ok|');
        Observer.Expect('tablet codeunit record filters', 'ok|');
        Observer.Expect('tablet codeunit record no filters', 'ok|');
        Observer.Expect('tablet codeunit missing', 'ok|');
        Observer.Expect('tablet query company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=100');
        Observer.Expect('tablet query no company', 'ok|ms-dynamicsnav://<host>/<instance>?query=100');
        Observer.Expect('tablet query record', 'ok|');
        Observer.Expect('tablet query record filters', 'ok|');
        Observer.Expect('tablet query record no filters', 'ok|');
        Observer.Expect('tablet query missing', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=2147483647');
        Observer.Expect('tablet table company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=18');
        Observer.Expect('tablet table no company', 'ok|ms-dynamicsnav://<host>/<instance>?table=18');
        Observer.Expect('tablet table record', 'ok|');
        Observer.Expect('tablet table record filters', 'ok|');
        Observer.Expect('tablet table record no filters', 'ok|');
        Observer.Expect('tablet table missing', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=2147483647');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Tablet_Pages()
    begin
        PagesOf(ClientType::Tablet, 'tablet');
        Observer.Expect('tablet card company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21');
        Observer.Expect('tablet card no company', 'ok|ms-dynamicsnav://<host>/<instance>?page=21');
        Observer.Expect('tablet card record', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet card record no company', 'ok|ms-dynamicsnav://<host>/<instance>?page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet card record filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet card record no filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet list company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22');
        Observer.Expect('tablet list record', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet list record filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet list record no filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet report company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=101');
        Observer.Expect('tablet report record', 'ok|');
        Observer.Expect('tablet report record filters', 'ok|');
        Observer.Expect('tablet report record no filters', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Desktop_Objects()
    begin
        ObjectsOf(ClientType::Desktop, 'desktop');
        Observer.Expect('desktop codeunit company', 'ok|');
        Observer.Expect('desktop codeunit no company', 'ok|');
        Observer.Expect('desktop codeunit record', 'ok|');
        Observer.Expect('desktop codeunit record filters', 'ok|');
        Observer.Expect('desktop codeunit record no filters', 'ok|');
        Observer.Expect('desktop codeunit missing', 'ok|');
        Observer.Expect('desktop query company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=100');
        Observer.Expect('desktop query no company', 'ok|ms-dynamicsnav://<host>/<instance>?query=100');
        Observer.Expect('desktop query record', 'ok|');
        Observer.Expect('desktop query record filters', 'ok|');
        Observer.Expect('desktop query record no filters', 'ok|');
        Observer.Expect('desktop query missing', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=2147483647');
        Observer.Expect('desktop table company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=18');
        Observer.Expect('desktop table no company', 'ok|ms-dynamicsnav://<host>/<instance>?table=18');
        Observer.Expect('desktop table record', 'ok|');
        Observer.Expect('desktop table record filters', 'ok|');
        Observer.Expect('desktop table record no filters', 'ok|');
        Observer.Expect('desktop table missing', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=2147483647');
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Desktop_Pages()
    begin
        PagesOf(ClientType::Desktop, 'desktop');
        Observer.Expect('desktop card company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21');
        Observer.Expect('desktop card no company', 'ok|ms-dynamicsnav://<host>/<instance>?page=21');
        Observer.Expect('desktop card record', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop card record no company', 'ok|ms-dynamicsnav://<host>/<instance>?page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop card record filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop card record no filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop list company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22');
        Observer.Expect('desktop list record', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop list record filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop list record no filters', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop report company', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=101');
        Observer.Expect('desktop report record', 'ok|');
        Observer.Expect('desktop report record filters', 'ok|');
        Observer.Expect('desktop report record no filters', 'ok|');
        Observer.Verify();
    end;
}
