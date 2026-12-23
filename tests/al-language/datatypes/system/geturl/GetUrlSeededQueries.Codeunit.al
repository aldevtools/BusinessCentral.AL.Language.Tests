// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 80540 "GU7586 RC Row"; the seven queries of a fresh tenant's Web Service rows
// (100 to 105 and 257).
// Probe: al-runner issue 7586 (review of the pull request for the client types, 2026-12-23). GetUrl for every client type against each
// seeded published query, without a record, with a Record and with a Record and UseFilters true; and against the id 59999, which no
// object has, for the five object types. The record has its key set and a filter on a field that is not in the key.
// Facts: see the Expect lines; host, port, instance and company are masked. OData and ODataV4 give the service address of each seeded
// query without a record; with a record, and for SOAP and Api, the text is empty.
// BC versions: 27, 28, 29

codeunit 81903 "GU7586 Seeded Queries"
{
    Subtype = Test;
    TestPermissions = Disabled;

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

    local procedure Shape(Value: Text): Text
    var
        B: Text;
    begin
        B := Base();
        if B <> '' then
            Value := Value.Replace(B, '<base>');
        exit(Host(Value));
    end;

    local procedure Query(var Observer: Codeunit "Probe Observer"; Client: ClientType; Name: Text; Id: Integer)
    var
        Row: Record "GU7586 RC Row";
    begin
        Row.Id := 'LT7586';
        Row.SetRange(Name, 'Alpha');
        Observer.Observe(Name, 'ok|' + Shape(GetUrl(Client, CompanyName(), ObjectType::Query, Id)));
        Observer.Observe(Name + ' rec', 'ok|' + Shape(GetUrl(Client, CompanyName(), ObjectType::Query, Id, Row)));
        Observer.Observe(Name + ' rec true', 'ok|' + Shape(GetUrl(Client, CompanyName(), ObjectType::Query, Id, Row, true)));
    end;

    local procedure Missing(var Observer: Codeunit "Probe Observer"; Client: ClientType; Name: Text; ObjType: ObjectType)
    begin
        Observer.Observe(Name, 'ok|' + Shape(GetUrl(Client, CompanyName(), ObjType, 59999)));
    end;

    [Test]
    procedure Seeded_Default()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Query(Observer, ClientType::Default, 'Default q100', 100);
        Query(Observer, ClientType::Default, 'Default q101', 101);
        Query(Observer, ClientType::Default, 'Default q102', 102);
        Query(Observer, ClientType::Default, 'Default q103', 103);
        Query(Observer, ClientType::Default, 'Default q104', 104);
        Query(Observer, ClientType::Default, 'Default q105', 105);
        Query(Observer, ClientType::Default, 'Default q257', 257);
        Missing(Observer, ClientType::Default, 'Default Codeunit 59999', ObjectType::Codeunit);
        Missing(Observer, ClientType::Default, 'Default Query 59999', ObjectType::Query);
        Missing(Observer, ClientType::Default, 'Default Table 59999', ObjectType::Table);
        Missing(Observer, ClientType::Default, 'Default Page 59999', ObjectType::Page);
        Missing(Observer, ClientType::Default, 'Default Report 59999', ObjectType::Report);
        Observer.Expect('Default q100', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=100');
        Observer.Expect('Default q100 rec', 'ok|');
        Observer.Expect('Default q100 rec true', 'ok|');
        Observer.Expect('Default q101', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=101');
        Observer.Expect('Default q101 rec', 'ok|');
        Observer.Expect('Default q101 rec true', 'ok|');
        Observer.Expect('Default q102', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=102');
        Observer.Expect('Default q102 rec', 'ok|');
        Observer.Expect('Default q102 rec true', 'ok|');
        Observer.Expect('Default q103', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=103');
        Observer.Expect('Default q103 rec', 'ok|');
        Observer.Expect('Default q103 rec true', 'ok|');
        Observer.Expect('Default q104', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=104');
        Observer.Expect('Default q104 rec', 'ok|');
        Observer.Expect('Default q104 rec true', 'ok|');
        Observer.Expect('Default q105', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=105');
        Observer.Expect('Default q105 rec', 'ok|');
        Observer.Expect('Default q105 rec true', 'ok|');
        Observer.Expect('Default q257', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=257');
        Observer.Expect('Default q257 rec', 'ok|');
        Observer.Expect('Default q257 rec true', 'ok|');
        Observer.Expect('Default Codeunit 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=59999');
        Observer.Expect('Default Query 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=59999');
        Observer.Expect('Default Table 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=59999');
        Observer.Expect('Default Page 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=59999');
        Observer.Expect('Default Report 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runreport?report=59999');
        Observer.Verify();
    end;

    [Test]
    procedure Seeded_Windows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Query(Observer, ClientType::Windows, 'Windows q100', 100);
        Query(Observer, ClientType::Windows, 'Windows q101', 101);
        Query(Observer, ClientType::Windows, 'Windows q102', 102);
        Query(Observer, ClientType::Windows, 'Windows q103', 103);
        Query(Observer, ClientType::Windows, 'Windows q104', 104);
        Query(Observer, ClientType::Windows, 'Windows q105', 105);
        Query(Observer, ClientType::Windows, 'Windows q257', 257);
        Missing(Observer, ClientType::Windows, 'Windows Codeunit 59999', ObjectType::Codeunit);
        Missing(Observer, ClientType::Windows, 'Windows Query 59999', ObjectType::Query);
        Missing(Observer, ClientType::Windows, 'Windows Table 59999', ObjectType::Table);
        Missing(Observer, ClientType::Windows, 'Windows Page 59999', ObjectType::Page);
        Missing(Observer, ClientType::Windows, 'Windows Report 59999', ObjectType::Report);
        Observer.Expect('Windows q100', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=100');
        Observer.Expect('Windows q100 rec', 'ok|');
        Observer.Expect('Windows q100 rec true', 'ok|');
        Observer.Expect('Windows q101', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=101');
        Observer.Expect('Windows q101 rec', 'ok|');
        Observer.Expect('Windows q101 rec true', 'ok|');
        Observer.Expect('Windows q102', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=102');
        Observer.Expect('Windows q102 rec', 'ok|');
        Observer.Expect('Windows q102 rec true', 'ok|');
        Observer.Expect('Windows q103', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=103');
        Observer.Expect('Windows q103 rec', 'ok|');
        Observer.Expect('Windows q103 rec true', 'ok|');
        Observer.Expect('Windows q104', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=104');
        Observer.Expect('Windows q104 rec', 'ok|');
        Observer.Expect('Windows q104 rec true', 'ok|');
        Observer.Expect('Windows q105', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=105');
        Observer.Expect('Windows q105 rec', 'ok|');
        Observer.Expect('Windows q105 rec true', 'ok|');
        Observer.Expect('Windows q257', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=257');
        Observer.Expect('Windows q257 rec', 'ok|');
        Observer.Expect('Windows q257 rec true', 'ok|');
        Observer.Expect('Windows Codeunit 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=59999');
        Observer.Expect('Windows Query 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=59999');
        Observer.Expect('Windows Table 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=59999');
        Observer.Expect('Windows Page 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=59999');
        Observer.Expect('Windows Report 59999', 'ok|dynamicsnav://<host>/<instance>/<Company>/runreport?report=59999');
        Observer.Verify();
    end;

    [Test]
    procedure Seeded_Phone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Query(Observer, ClientType::Phone, 'Phone q100', 100);
        Query(Observer, ClientType::Phone, 'Phone q101', 101);
        Query(Observer, ClientType::Phone, 'Phone q102', 102);
        Query(Observer, ClientType::Phone, 'Phone q103', 103);
        Query(Observer, ClientType::Phone, 'Phone q104', 104);
        Query(Observer, ClientType::Phone, 'Phone q105', 105);
        Query(Observer, ClientType::Phone, 'Phone q257', 257);
        Missing(Observer, ClientType::Phone, 'Phone Codeunit 59999', ObjectType::Codeunit);
        Missing(Observer, ClientType::Phone, 'Phone Query 59999', ObjectType::Query);
        Missing(Observer, ClientType::Phone, 'Phone Table 59999', ObjectType::Table);
        Missing(Observer, ClientType::Phone, 'Phone Page 59999', ObjectType::Page);
        Missing(Observer, ClientType::Phone, 'Phone Report 59999', ObjectType::Report);
        Observer.Expect('Phone q100', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=100');
        Observer.Expect('Phone q100 rec', 'ok|');
        Observer.Expect('Phone q100 rec true', 'ok|');
        Observer.Expect('Phone q101', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=101');
        Observer.Expect('Phone q101 rec', 'ok|');
        Observer.Expect('Phone q101 rec true', 'ok|');
        Observer.Expect('Phone q102', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=102');
        Observer.Expect('Phone q102 rec', 'ok|');
        Observer.Expect('Phone q102 rec true', 'ok|');
        Observer.Expect('Phone q103', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=103');
        Observer.Expect('Phone q103 rec', 'ok|');
        Observer.Expect('Phone q103 rec true', 'ok|');
        Observer.Expect('Phone q104', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=104');
        Observer.Expect('Phone q104 rec', 'ok|');
        Observer.Expect('Phone q104 rec true', 'ok|');
        Observer.Expect('Phone q105', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=105');
        Observer.Expect('Phone q105 rec', 'ok|');
        Observer.Expect('Phone q105 rec true', 'ok|');
        Observer.Expect('Phone q257', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=257');
        Observer.Expect('Phone q257 rec', 'ok|');
        Observer.Expect('Phone q257 rec true', 'ok|');
        Observer.Expect('Phone Codeunit 59999', 'ok|');
        Observer.Expect('Phone Query 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=59999');
        Observer.Expect('Phone Table 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=59999');
        Observer.Expect('Phone Page 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=59999');
        Observer.Expect('Phone Report 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=59999');
        Observer.Verify();
    end;

    [Test]
    procedure Seeded_Tablet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Query(Observer, ClientType::Tablet, 'Tablet q100', 100);
        Query(Observer, ClientType::Tablet, 'Tablet q101', 101);
        Query(Observer, ClientType::Tablet, 'Tablet q102', 102);
        Query(Observer, ClientType::Tablet, 'Tablet q103', 103);
        Query(Observer, ClientType::Tablet, 'Tablet q104', 104);
        Query(Observer, ClientType::Tablet, 'Tablet q105', 105);
        Query(Observer, ClientType::Tablet, 'Tablet q257', 257);
        Missing(Observer, ClientType::Tablet, 'Tablet Codeunit 59999', ObjectType::Codeunit);
        Missing(Observer, ClientType::Tablet, 'Tablet Query 59999', ObjectType::Query);
        Missing(Observer, ClientType::Tablet, 'Tablet Table 59999', ObjectType::Table);
        Missing(Observer, ClientType::Tablet, 'Tablet Page 59999', ObjectType::Page);
        Missing(Observer, ClientType::Tablet, 'Tablet Report 59999', ObjectType::Report);
        Observer.Expect('Tablet q100', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=100');
        Observer.Expect('Tablet q100 rec', 'ok|');
        Observer.Expect('Tablet q100 rec true', 'ok|');
        Observer.Expect('Tablet q101', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=101');
        Observer.Expect('Tablet q101 rec', 'ok|');
        Observer.Expect('Tablet q101 rec true', 'ok|');
        Observer.Expect('Tablet q102', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=102');
        Observer.Expect('Tablet q102 rec', 'ok|');
        Observer.Expect('Tablet q102 rec true', 'ok|');
        Observer.Expect('Tablet q103', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=103');
        Observer.Expect('Tablet q103 rec', 'ok|');
        Observer.Expect('Tablet q103 rec true', 'ok|');
        Observer.Expect('Tablet q104', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=104');
        Observer.Expect('Tablet q104 rec', 'ok|');
        Observer.Expect('Tablet q104 rec true', 'ok|');
        Observer.Expect('Tablet q105', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=105');
        Observer.Expect('Tablet q105 rec', 'ok|');
        Observer.Expect('Tablet q105 rec true', 'ok|');
        Observer.Expect('Tablet q257', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=257');
        Observer.Expect('Tablet q257 rec', 'ok|');
        Observer.Expect('Tablet q257 rec true', 'ok|');
        Observer.Expect('Tablet Codeunit 59999', 'ok|');
        Observer.Expect('Tablet Query 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=59999');
        Observer.Expect('Tablet Table 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=59999');
        Observer.Expect('Tablet Page 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=59999');
        Observer.Expect('Tablet Report 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=59999');
        Observer.Verify();
    end;

    [Test]
    procedure Seeded_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Query(Observer, ClientType::Desktop, 'Desktop q100', 100);
        Query(Observer, ClientType::Desktop, 'Desktop q101', 101);
        Query(Observer, ClientType::Desktop, 'Desktop q102', 102);
        Query(Observer, ClientType::Desktop, 'Desktop q103', 103);
        Query(Observer, ClientType::Desktop, 'Desktop q104', 104);
        Query(Observer, ClientType::Desktop, 'Desktop q105', 105);
        Query(Observer, ClientType::Desktop, 'Desktop q257', 257);
        Missing(Observer, ClientType::Desktop, 'Desktop Codeunit 59999', ObjectType::Codeunit);
        Missing(Observer, ClientType::Desktop, 'Desktop Query 59999', ObjectType::Query);
        Missing(Observer, ClientType::Desktop, 'Desktop Table 59999', ObjectType::Table);
        Missing(Observer, ClientType::Desktop, 'Desktop Page 59999', ObjectType::Page);
        Missing(Observer, ClientType::Desktop, 'Desktop Report 59999', ObjectType::Report);
        Observer.Expect('Desktop q100', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=100');
        Observer.Expect('Desktop q100 rec', 'ok|');
        Observer.Expect('Desktop q100 rec true', 'ok|');
        Observer.Expect('Desktop q101', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=101');
        Observer.Expect('Desktop q101 rec', 'ok|');
        Observer.Expect('Desktop q101 rec true', 'ok|');
        Observer.Expect('Desktop q102', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=102');
        Observer.Expect('Desktop q102 rec', 'ok|');
        Observer.Expect('Desktop q102 rec true', 'ok|');
        Observer.Expect('Desktop q103', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=103');
        Observer.Expect('Desktop q103 rec', 'ok|');
        Observer.Expect('Desktop q103 rec true', 'ok|');
        Observer.Expect('Desktop q104', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=104');
        Observer.Expect('Desktop q104 rec', 'ok|');
        Observer.Expect('Desktop q104 rec true', 'ok|');
        Observer.Expect('Desktop q105', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=105');
        Observer.Expect('Desktop q105 rec', 'ok|');
        Observer.Expect('Desktop q105 rec true', 'ok|');
        Observer.Expect('Desktop q257', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=257');
        Observer.Expect('Desktop q257 rec', 'ok|');
        Observer.Expect('Desktop q257 rec true', 'ok|');
        Observer.Expect('Desktop Codeunit 59999', 'ok|');
        Observer.Expect('Desktop Query 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=59999');
        Observer.Expect('Desktop Table 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=59999');
        Observer.Expect('Desktop Page 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=59999');
        Observer.Expect('Desktop Report 59999', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=59999');
        Observer.Verify();
    end;

    [Test]
    procedure Seeded_SOAP()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Query(Observer, ClientType::SOAP, 'SOAP q100', 100);
        Query(Observer, ClientType::SOAP, 'SOAP q101', 101);
        Query(Observer, ClientType::SOAP, 'SOAP q102', 102);
        Query(Observer, ClientType::SOAP, 'SOAP q103', 103);
        Query(Observer, ClientType::SOAP, 'SOAP q104', 104);
        Query(Observer, ClientType::SOAP, 'SOAP q105', 105);
        Query(Observer, ClientType::SOAP, 'SOAP q257', 257);
        Missing(Observer, ClientType::SOAP, 'SOAP Codeunit 59999', ObjectType::Codeunit);
        Missing(Observer, ClientType::SOAP, 'SOAP Query 59999', ObjectType::Query);
        Missing(Observer, ClientType::SOAP, 'SOAP Table 59999', ObjectType::Table);
        Missing(Observer, ClientType::SOAP, 'SOAP Page 59999', ObjectType::Page);
        Missing(Observer, ClientType::SOAP, 'SOAP Report 59999', ObjectType::Report);
        Observer.Expect('SOAP q100', 'ok|');
        Observer.Expect('SOAP q100 rec', 'ok|');
        Observer.Expect('SOAP q100 rec true', 'ok|');
        Observer.Expect('SOAP q101', 'ok|');
        Observer.Expect('SOAP q101 rec', 'ok|');
        Observer.Expect('SOAP q101 rec true', 'ok|');
        Observer.Expect('SOAP q102', 'ok|');
        Observer.Expect('SOAP q102 rec', 'ok|');
        Observer.Expect('SOAP q102 rec true', 'ok|');
        Observer.Expect('SOAP q103', 'ok|');
        Observer.Expect('SOAP q103 rec', 'ok|');
        Observer.Expect('SOAP q103 rec true', 'ok|');
        Observer.Expect('SOAP q104', 'ok|');
        Observer.Expect('SOAP q104 rec', 'ok|');
        Observer.Expect('SOAP q104 rec true', 'ok|');
        Observer.Expect('SOAP q105', 'ok|');
        Observer.Expect('SOAP q105 rec', 'ok|');
        Observer.Expect('SOAP q105 rec true', 'ok|');
        Observer.Expect('SOAP q257', 'ok|');
        Observer.Expect('SOAP q257 rec', 'ok|');
        Observer.Expect('SOAP q257 rec true', 'ok|');
        Observer.Expect('SOAP Codeunit 59999', 'ok|');
        Observer.Expect('SOAP Query 59999', 'ok|');
        Observer.Expect('SOAP Table 59999', 'ok|');
        Observer.Expect('SOAP Page 59999', 'ok|');
        Observer.Expect('SOAP Report 59999', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Seeded_OData()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Query(Observer, ClientType::OData, 'OData q100', 100);
        Query(Observer, ClientType::OData, 'OData q101', 101);
        Query(Observer, ClientType::OData, 'OData q102', 102);
        Query(Observer, ClientType::OData, 'OData q103', 103);
        Query(Observer, ClientType::OData, 'OData q104', 104);
        Query(Observer, ClientType::OData, 'OData q105', 105);
        Query(Observer, ClientType::OData, 'OData q257', 257);
        Missing(Observer, ClientType::OData, 'OData Codeunit 59999', ObjectType::Codeunit);
        Missing(Observer, ClientType::OData, 'OData Query 59999', ObjectType::Query);
        Missing(Observer, ClientType::OData, 'OData Table 59999', ObjectType::Table);
        Missing(Observer, ClientType::OData, 'OData Page 59999', ObjectType::Page);
        Missing(Observer, ClientType::OData, 'OData Report 59999', ObjectType::Report);
        Observer.Expect('OData q100', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/TopCustomerOverview');
        Observer.Expect('OData q100 rec', 'ok|');
        Observer.Expect('OData q100 rec true', 'ok|');
        Observer.Expect('OData q101', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/SalesDashboard');
        Observer.Expect('OData q101 rec', 'ok|');
        Observer.Expect('OData q101 rec true', 'ok|');
        Observer.Expect('OData q102', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/ItemSalesByCustomer');
        Observer.Expect('OData q102 rec', 'ok|');
        Observer.Expect('OData q102 rec true', 'ok|');
        Observer.Expect('OData q103', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/ItemSalesAndProfit');
        Observer.Expect('OData q103 rec', 'ok|');
        Observer.Expect('OData q103 rec true', 'ok|');
        Observer.Expect('OData q104', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/SalesOrdersBySalesPerson');
        Observer.Expect('OData q104 rec', 'ok|');
        Observer.Expect('OData q104 rec true', 'ok|');
        Observer.Expect('OData q105', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/SalesOpportunities');
        Observer.Expect('OData q105 rec', 'ok|');
        Observer.Expect('OData q105 rec true', 'ok|');
        Observer.Expect('OData q257', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/DimensionSets');
        Observer.Expect('OData q257 rec', 'ok|');
        Observer.Expect('OData q257 rec true', 'ok|');
        Observer.Expect('OData Codeunit 59999', 'ok|');
        Observer.Expect('OData Query 59999', 'ok|');
        Observer.Expect('OData Table 59999', 'ok|');
        Observer.Expect('OData Page 59999', 'ok|');
        Observer.Expect('OData Report 59999', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Seeded_ODataV4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Query(Observer, ClientType::ODataV4, 'ODataV4 q100', 100);
        Query(Observer, ClientType::ODataV4, 'ODataV4 q101', 101);
        Query(Observer, ClientType::ODataV4, 'ODataV4 q102', 102);
        Query(Observer, ClientType::ODataV4, 'ODataV4 q103', 103);
        Query(Observer, ClientType::ODataV4, 'ODataV4 q104', 104);
        Query(Observer, ClientType::ODataV4, 'ODataV4 q105', 105);
        Query(Observer, ClientType::ODataV4, 'ODataV4 q257', 257);
        Missing(Observer, ClientType::ODataV4, 'ODataV4 Codeunit 59999', ObjectType::Codeunit);
        Missing(Observer, ClientType::ODataV4, 'ODataV4 Query 59999', ObjectType::Query);
        Missing(Observer, ClientType::ODataV4, 'ODataV4 Table 59999', ObjectType::Table);
        Missing(Observer, ClientType::ODataV4, 'ODataV4 Page 59999', ObjectType::Page);
        Missing(Observer, ClientType::ODataV4, 'ODataV4 Report 59999', ObjectType::Report);
        Observer.Expect('ODataV4 q100', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/TopCustomerOverview');
        Observer.Expect('ODataV4 q100 rec', 'ok|');
        Observer.Expect('ODataV4 q100 rec true', 'ok|');
        Observer.Expect('ODataV4 q101', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/SalesDashboard');
        Observer.Expect('ODataV4 q101 rec', 'ok|');
        Observer.Expect('ODataV4 q101 rec true', 'ok|');
        Observer.Expect('ODataV4 q102', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/ItemSalesByCustomer');
        Observer.Expect('ODataV4 q102 rec', 'ok|');
        Observer.Expect('ODataV4 q102 rec true', 'ok|');
        Observer.Expect('ODataV4 q103', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/ItemSalesAndProfit');
        Observer.Expect('ODataV4 q103 rec', 'ok|');
        Observer.Expect('ODataV4 q103 rec true', 'ok|');
        Observer.Expect('ODataV4 q104', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/SalesOrdersBySalesPerson');
        Observer.Expect('ODataV4 q104 rec', 'ok|');
        Observer.Expect('ODataV4 q104 rec true', 'ok|');
        Observer.Expect('ODataV4 q105', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/SalesOpportunities');
        Observer.Expect('ODataV4 q105 rec', 'ok|');
        Observer.Expect('ODataV4 q105 rec true', 'ok|');
        Observer.Expect('ODataV4 q257', 'ok|http://<host>/<instance>/ODataV4/Company(''<Company>'')/DimensionSets');
        Observer.Expect('ODataV4 q257 rec', 'ok|');
        Observer.Expect('ODataV4 q257 rec true', 'ok|');
        Observer.Expect('ODataV4 Codeunit 59999', 'ok|');
        Observer.Expect('ODataV4 Query 59999', 'ok|');
        Observer.Expect('ODataV4 Table 59999', 'ok|');
        Observer.Expect('ODataV4 Page 59999', 'ok|');
        Observer.Expect('ODataV4 Report 59999', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Seeded_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Query(Observer, ClientType::Api, 'Api q100', 100);
        Query(Observer, ClientType::Api, 'Api q101', 101);
        Query(Observer, ClientType::Api, 'Api q102', 102);
        Query(Observer, ClientType::Api, 'Api q103', 103);
        Query(Observer, ClientType::Api, 'Api q104', 104);
        Query(Observer, ClientType::Api, 'Api q105', 105);
        Query(Observer, ClientType::Api, 'Api q257', 257);
        Missing(Observer, ClientType::Api, 'Api Codeunit 59999', ObjectType::Codeunit);
        Missing(Observer, ClientType::Api, 'Api Query 59999', ObjectType::Query);
        Missing(Observer, ClientType::Api, 'Api Table 59999', ObjectType::Table);
        Missing(Observer, ClientType::Api, 'Api Page 59999', ObjectType::Page);
        Missing(Observer, ClientType::Api, 'Api Report 59999', ObjectType::Report);
        Observer.Expect('Api q100', 'ok|');
        Observer.Expect('Api q100 rec', 'ok|');
        Observer.Expect('Api q100 rec true', 'ok|');
        Observer.Expect('Api q101', 'ok|');
        Observer.Expect('Api q101 rec', 'ok|');
        Observer.Expect('Api q101 rec true', 'ok|');
        Observer.Expect('Api q102', 'ok|');
        Observer.Expect('Api q102 rec', 'ok|');
        Observer.Expect('Api q102 rec true', 'ok|');
        Observer.Expect('Api q103', 'ok|');
        Observer.Expect('Api q103 rec', 'ok|');
        Observer.Expect('Api q103 rec true', 'ok|');
        Observer.Expect('Api q104', 'ok|');
        Observer.Expect('Api q104 rec', 'ok|');
        Observer.Expect('Api q104 rec true', 'ok|');
        Observer.Expect('Api q105', 'ok|');
        Observer.Expect('Api q105 rec', 'ok|');
        Observer.Expect('Api q105 rec true', 'ok|');
        Observer.Expect('Api q257', 'ok|');
        Observer.Expect('Api q257 rec', 'ok|');
        Observer.Expect('Api q257 rec true', 'ok|');
        Observer.Expect('Api Codeunit 59999', 'ok|');
        Observer.Expect('Api Query 59999', 'ok|');
        Observer.Expect('Api Table 59999', 'ok|');
        Observer.Expect('Api Page 59999', 'ok|');
        Observer.Expect('Api Report 59999', 'ok|');
        Observer.Verify();
    end;
}
