// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), self-contained objects of this file, the fresh tenant's web service 'Chart of Accounts'
// Probe: al-runner issue 10004. GetUrl of a web service the test publishes itself: does the page type or query type change the address,
//   which address does an API page or query give for ClientType::Api, which version of several (two majors, five, two minors of one major; page and query) it names, which of two service names
//   with punctuation answers, and the record form of names with punctuation and digits.
// Facts: SOAP, OData and ODataV4 give the same address for every page type. ClientType::Api gives the empty text, except for a page of
//   PageType API and a query of QueryType API: .../api/<publisher>/<group>/<version>/companies(<id>)/<EntitySetName>. Of several
//   declared versions it names the highest by major and then minor, compared as numbers, beta below them.
// BC versions: 27, 28, 29 (observed on 28.5)

codeunit 71515 "OC Sh Codeunit"
{
    procedure Ping(): Text
    begin
        exit('ok');
    end;
}

table 71514 "OC Sh Row"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 71514 "OC Sh List"
{
    PageType = List; SourceTable = "OC Sh Row"; 
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }
}

page 71515 "OC Sh CardPart"
{
    PageType = CardPart; SourceTable = "OC Sh Row"; 
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }
}

page 71516 "OC Sh ListPart"
{
    PageType = ListPart; SourceTable = "OC Sh Row"; 
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }
}

page 71517 "OC Sh Document"
{
    PageType = Document; SourceTable = "OC Sh Row"; 
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }
}

page 71518 "OC Sh Dialog"
{
    PageType = StandardDialog;
    layout { area(Content) {  } }
}

page 71519 "OC Sh Role"
{
    PageType = RoleCenter;
    layout { area(RoleCenter) {  } }
}

page 71520 "OC Sh Temp"
{
    PageType = List; SourceTable = "OC Sh Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }
}

page 71521 "OC Sh Api"
{
    PageType = API; APIPublisher = 'OcPub'; APIGroup = 'ocGrp'; APIVersion = 'v2.0'; EntityName = 'OcRowsx'; EntitySetName = 'OcRows'; DelayedInsert = true; ODataKeyFields = SystemId; SourceTable = "OC Sh Row"; 
    layout { area(Content) { repeater(R) { field(number; Rec.Id) { } } } }
}

page 71522 "OC Sh Api Versions"
{
    PageType = API; APIPublisher = 'OcPub'; APIGroup = 'ocGrp'; APIVersion = 'beta', 'v10.0', 'v2.0'; EntityName = 'ocVersx'; EntitySetName = 'ocVers'; DelayedInsert = true; ODataKeyFields = SystemId; SourceTable = "OC Sh Row"; 
    layout { area(Content) { repeater(R) { field(number; Rec.Id) { } } } }
}

page 71523 "OC Sh Api Plain"
{
    PageType = API; APIPublisher = 'OcPub'; APIGroup = 'ocGrp'; APIVersion = 'v1.0'; EntityName = 'ocPlainsx'; EntitySetName = 'ocPlains'; DelayedInsert = true; ODataKeyFields = SystemId; SourceTable = "OC Sh Row"; 
    layout { area(Content) { repeater(R) { field(number; Rec.Id) { } } } }
}

page 71524 "OC Sh Api NoVersion"
{
    PageType = API; APIPublisher = 'OcPub'; APIGroup = 'ocGrp'; EntityName = 'ocNoversx'; EntitySetName = 'ocNovers'; DelayedInsert = true; ODataKeyFields = SystemId; SourceTable = "OC Sh Row"; 
    layout { area(Content) { repeater(R) { field(number; Rec.Id) { } } } }
}

query 71514 "OC Sh Api Query"
{
    QueryType = API;
    APIPublisher = 'OcPub';
    APIGroup = 'ocGrp';
    APIVersion = 'v1.0';
    EntityName = 'ocQ';
    EntitySetName = 'ocQs';
    elements { dataitem(Row; "OC Sh Row") { column(number; Id) { } } }
}

query 71515 "OC Sh Query"
{
    elements { dataitem(Row; "OC Sh Row") { column(Id; Id) { } } }
}

page 71525 "OC Sh Api Two"
{
    PageType = API; APIPublisher = 'OcPub'; APIGroup = 'ocGrp'; APIVersion = 'v2.0', 'v1.0'; EntityName = 'ocLTwox'; EntitySetName = 'ocLTwo'; DelayedInsert = true; ODataKeyFields = SystemId; SourceTable = "OC Sh Row";
    layout { area(Content) { repeater(R) { field(number; Rec.Id) { } } } }
}

query 71516 "OC Sh Api Two Query"
{
    QueryType = API;
    APIPublisher = 'OcPub';
    APIGroup = 'ocGrp';
    APIVersion = 'v2.0', 'v1.0';
    EntityName = 'ocLTwoQx';
    EntitySetName = 'ocLTwoQs';
    elements { dataitem(Row; "OC Sh Row") { column(number; Id) { } } }
}

page 71526 "OC Sh Api Five"
{
    PageType = API; APIPublisher = 'OcPub'; APIGroup = 'ocGrp'; APIVersion = 'v1.0', 'v1.1', 'v3.0', 'v2.0', 'beta'; EntityName = 'ocLFivex'; EntitySetName = 'ocLFive'; DelayedInsert = true; ODataKeyFields = SystemId; SourceTable = "OC Sh Row";
    layout { area(Content) { repeater(R) { field(number; Rec.Id) { } } } }
}

query 71517 "OC Sh Api Five Query"
{
    QueryType = API;
    APIPublisher = 'OcPub';
    APIGroup = 'ocGrp';
    APIVersion = 'v1.0', 'v1.1', 'v3.0', 'v2.0', 'beta';
    EntityName = 'ocLFiveQx';
    EntitySetName = 'ocLFiveQs';
    elements { dataitem(Row; "OC Sh Row") { column(number; Id) { } } }
}

page 71527 "OC Sh Api Minors"
{
    PageType = API; APIPublisher = 'OcPub'; APIGroup = 'ocGrp'; APIVersion = 'v1.0', 'v1.5'; EntityName = 'ocLMinorsx'; EntitySetName = 'ocLMinors'; DelayedInsert = true; ODataKeyFields = SystemId; SourceTable = "OC Sh Row";
    layout { area(Content) { repeater(R) { field(number; Rec.Id) { } } } }
}

query 71518 "OC Sh Api Minors Query"
{
    QueryType = API;
    APIPublisher = 'OcPub';
    APIGroup = 'ocGrp';
    APIVersion = 'v1.0', 'v1.5';
    EntityName = 'ocLMinorsQx';
    EntitySetName = 'ocLMinorsQs';
    elements { dataitem(Row; "OC Sh Row") { column(number; Id) { } } }
}

page 71528 "OC Sh Api Ten"
{
    PageType = API; APIPublisher = 'OcPub'; APIGroup = 'ocGrp'; APIVersion = 'v1.10', 'v1.2'; EntityName = 'ocLTenx'; EntitySetName = 'ocLTen'; DelayedInsert = true; ODataKeyFields = SystemId; SourceTable = "OC Sh Row";
    layout { area(Content) { repeater(R) { field(number; Rec.Id) { } } } }
}

query 71519 "OC Sh Api Ten Query"
{
    QueryType = API;
    APIPublisher = 'OcPub';
    APIGroup = 'ocGrp';
    APIVersion = 'v1.10', 'v1.2';
    EntityName = 'ocLTenQx';
    EntitySetName = 'ocLTenQs';
    elements { dataitem(Row; "OC Sh Row") { column(number; Id) { } } }
}

codeunit 71517 "OC Ws Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Publish(ObjType: Option; ObjId: Integer; Name: Text)
    var
        Ws: Record "Tenant Web Service";
    begin
        Ws.Init();
        Ws."Object Type" := ObjType;
        Ws."Object ID" := ObjId;
        Ws."Service Name" := CopyStr(Name, 1, MaxStrLen(Ws."Service Name"));
        Ws.Published := true;
        Ws.Insert();
    end;

    local procedure Clean()
    var
        Ws: Record "Tenant Web Service";
        R: Record "OC Sh Row";
    begin
        Ws.SetFilter("Service Name", 'OC*');
        Ws.DeleteAll();
        R.DeleteAll();
    end;

    local procedure Show(R: Text): Text
    var
        Company: Record Company;
        At: Integer;
        Rest: Text;
        Slash: Integer;
    begin
        if R = '' then
            exit('<empty>');
        At := StrPos(R, '://');
        if At > 0 then begin
            Rest := CopyStr(R, At + 3);
            Slash := StrPos(Rest, '/');
            Rest := CopyStr(Rest, Slash + 1);
            Slash := StrPos(Rest + '/', '/');
            R := CopyStr(R, 1, At + 2) + '<host>/<instance>' + CopyStr(Rest, Slash);
        end;
        Company.Get(CompanyName());
        R := R.Replace(LowerCase(DelChr(Format(Company.SystemId), '=', '{}')), '<companyid>');
        exit(R.Replace(CompanyName().Replace(' ', '%20'), '<company>'));
    end;

    local procedure PageForms(Cell: Text; ObjId: Integer; Name: Text)
    begin
        Clean();
        if Name <> '' then
            Publish(8, ObjId, Name);
        Observer.Observe(Cell + ' soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, ObjId)));
        Observer.Observe(Cell + ' odata', Show(GetUrl(ClientType::OData, CompanyName(), ObjectType::Page, ObjId)));
        Observer.Observe(Cell + ' odatav4', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, ObjId)));
        Observer.Observe(Cell + ' api', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, ObjId)));
        Clean();
    end;

    local procedure ExpectForms(Cell: Text; Name: Text; Api: Text)
    begin
        Observer.Expect(Cell + ' soap', 'http://<host>/<instance>/WS/<company>/Page/' + Name);
        Observer.Expect(Cell + ' odata', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/' + Name);
        Observer.Expect(Cell + ' odatav4', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/' + Name);
        Observer.Expect(Cell + ' api', Api);
    end;

    local procedure ApiUrl(Route: Text; EntitySet: Text): Text
    begin
        exit('http://<host>/<instance>/api' + Route + '/companies(<companyid>)/' + EntitySet);
    end;

    [Test]
    procedure PageTypes_PublishedAddress()
    begin
        PageForms('CardPart', 71515, 'OCCardPart');
        PageForms('ListPart', 71516, 'OCListPart');
        PageForms('Document', 71517, 'OCDocument');
        PageForms('Dialog', 71518, 'OCDialog');
        PageForms('Role', 71519, 'OCRole');
        PageForms('Temp', 71520, 'OCTemp');
        ExpectForms('CardPart', 'OCCardPart', '<empty>');
        ExpectForms('ListPart', 'OCListPart', '<empty>');
        ExpectForms('Document', 'OCDocument', '<empty>');
        ExpectForms('Dialog', 'OCDialog', '<empty>');
        ExpectForms('Role', 'OCRole', '<empty>');
        ExpectForms('Temp', 'OCTemp', '<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure ApiPages_PublishedAddress()
    begin
        PageForms('Api', 71521, 'OCApi');
        PageForms('Versions', 71522, 'OCVersions');
        PageForms('Plain', 71523, 'OCPlain');
        PageForms('NoVersion', 71524, 'OCNoVersion');
        ExpectForms('Api', 'OCApi', ApiUrl('/OcPub/ocGrp/v2.0', 'OcRows'));
        ExpectForms('Versions', 'OCVersions', ApiUrl('/OcPub/ocGrp/v10.0', 'ocVers'));
        ExpectForms('Plain', 'OCPlain', ApiUrl('/OcPub/ocGrp/v1.0', 'ocPlains'));
        ExpectForms('NoVersion', 'OCNoVersion', ApiUrl('/OcPub/ocGrp/beta', 'ocNovers'));
        Observer.Verify();
    end;

    [Test]
    procedure ApiPages_VersionLists()
    begin
        Clean();
        Publish(8, Page::"OC Sh Api Two", 'OCListTwo');
        Observer.Observe('TwoMajors page', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, Page::"OC Sh Api Two")));
        Publish(9, Query::"OC Sh Api Two Query", 'OCListTwoQuery');
        Observer.Observe('TwoMajors query', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Query, Query::"OC Sh Api Two Query")));
        Publish(8, Page::"OC Sh Api Five", 'OCListFive');
        Observer.Observe('Five page', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, Page::"OC Sh Api Five")));
        Publish(9, Query::"OC Sh Api Five Query", 'OCListFiveQuery');
        Observer.Observe('Five query', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Query, Query::"OC Sh Api Five Query")));
        Publish(8, Page::"OC Sh Api Minors", 'OCListMinors');
        Observer.Observe('Minors page', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, Page::"OC Sh Api Minors")));
        Publish(9, Query::"OC Sh Api Minors Query", 'OCListMinorsQuery');
        Observer.Observe('Minors query', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Query, Query::"OC Sh Api Minors Query")));
        Publish(8, Page::"OC Sh Api Ten", 'OCListTen');
        Observer.Observe('MinorTen page', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, Page::"OC Sh Api Ten")));
        Publish(9, Query::"OC Sh Api Ten Query", 'OCListTenQuery');
        Observer.Observe('MinorTen query', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Query, Query::"OC Sh Api Ten Query")));
        Clean();
        Observer.Expect('TwoMajors page', ApiUrl('/OcPub/ocGrp/v2.0', 'ocLTwo'));
        Observer.Expect('TwoMajors query', ApiUrl('/OcPub/ocGrp/v2.0', 'ocLTwoQs'));
        Observer.Expect('Five page', ApiUrl('/OcPub/ocGrp/v3.0', 'ocLFive'));
        Observer.Expect('Five query', ApiUrl('/OcPub/ocGrp/v3.0', 'ocLFiveQs'));
        Observer.Expect('Minors page', ApiUrl('/OcPub/ocGrp/v1.5', 'ocLMinors'));
        Observer.Expect('Minors query', ApiUrl('/OcPub/ocGrp/v1.5', 'ocLMinorsQs'));
        Observer.Expect('MinorTen page', ApiUrl('/OcPub/ocGrp/v1.10', 'ocLTen'));
        Observer.Expect('MinorTen query', ApiUrl('/OcPub/ocGrp/v1.10', 'ocLTenQs'));
        Observer.Verify();
    end;

    [Test]
    procedure ApiPage_NotPublished()
    begin
        Clean();
        Observer.Observe('unpublished api', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, Page::"OC Sh Api")));
        Observer.Expect('unpublished api', ApiUrl('/OcPub/ocGrp/v2.0', 'OcRows'));
        Observer.Verify();
    end;

    [Test]
    procedure Queries_PublishedAddress()
    begin
        Clean();
        Publish(9, Query::"OC Sh Api Query", 'OCApiQuery');
        Observer.Observe('apiquery soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Query, Query::"OC Sh Api Query")));
        Observer.Observe('apiquery odatav4', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Query, Query::"OC Sh Api Query")));
        Observer.Observe('apiquery api', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Query, Query::"OC Sh Api Query")));
        Publish(9, Query::"OC Sh Query", 'OCQuery');
        Observer.Observe('query soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Query, Query::"OC Sh Query")));
        Observer.Observe('query odatav4', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Query, Query::"OC Sh Query")));
        Observer.Observe('query api', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Query, Query::"OC Sh Query")));
        Clean();
        Observer.Expect('apiquery soap', '<empty>');
        Observer.Expect('apiquery odatav4', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCApiQuery');
        Observer.Expect('apiquery api', ApiUrl('/OcPub/ocGrp/v1.0', 'ocQs'));
        Observer.Expect('query soap', '<empty>');
        Observer.Expect('query odatav4', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCQuery');
        Observer.Expect('query api', '<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure ServiceNames_PunctuationOrder()
    begin
        Clean();
        Publish(5, Codeunit::"OC Sh Codeunit", 'OC-z');
        Publish(5, Codeunit::"OC Sh Codeunit", 'OCa');
        Observer.Observe('hyphen cu 0', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Sh Codeunit")));
        Clean();
        Publish(5, Codeunit::"OC Sh Codeunit", 'OCa');
        Publish(5, Codeunit::"OC Sh Codeunit", 'OC-z');
        Observer.Observe('hyphen cu 1', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Sh Codeunit")));
        Clean();
        Publish(8, Page::"OC Sh List", 'OC-z');
        Publish(8, Page::"OC Sh List", 'OCa');
        Observer.Observe('hyphen page 0', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Sh List")));
        Clean();
        Publish(8, Page::"OC Sh List", 'OCa');
        Publish(8, Page::"OC Sh List", 'OC-z');
        Observer.Observe('hyphen page 1', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Sh List")));
        Clean();
        Publish(5, Codeunit::"OC Sh Codeunit", 'OC_a');
        Publish(5, Codeunit::"OC Sh Codeunit", 'OCa');
        Observer.Observe('underscore cu 0', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Sh Codeunit")));
        Clean();
        Publish(5, Codeunit::"OC Sh Codeunit", 'OCa');
        Publish(5, Codeunit::"OC Sh Codeunit", 'OC_a');
        Observer.Observe('underscore cu 1', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Sh Codeunit")));
        Clean();
        Publish(8, Page::"OC Sh List", 'OC_a');
        Publish(8, Page::"OC Sh List", 'OCa');
        Observer.Observe('underscore page 0', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Sh List")));
        Clean();
        Publish(8, Page::"OC Sh List", 'OCa');
        Publish(8, Page::"OC Sh List", 'OC_a');
        Observer.Observe('underscore page 1', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Sh List")));
        Clean();
        Publish(5, Codeunit::"OC Sh Codeunit", 'OC''a');
        Publish(5, Codeunit::"OC Sh Codeunit", 'OCa');
        Observer.Observe('apostrophe cu 0', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Sh Codeunit")));
        Clean();
        Publish(5, Codeunit::"OC Sh Codeunit", 'OCa');
        Publish(5, Codeunit::"OC Sh Codeunit", 'OC''a');
        Observer.Observe('apostrophe cu 1', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Sh Codeunit")));
        Clean();
        Publish(8, Page::"OC Sh List", 'OC''a');
        Publish(8, Page::"OC Sh List", 'OCa');
        Observer.Observe('apostrophe page 0', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Sh List")));
        Clean();
        Publish(8, Page::"OC Sh List", 'OCa');
        Publish(8, Page::"OC Sh List", 'OC''a');
        Observer.Observe('apostrophe page 1', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Sh List")));
        Clean();
        Observer.Expect('hyphen cu 0', 'http://<host>/<instance>/WS/<company>/Codeunit/OCa');
        Observer.Expect('hyphen cu 1', 'http://<host>/<instance>/WS/<company>/Codeunit/OCa');
        Observer.Expect('hyphen page 0', 'http://<host>/<instance>/WS/<company>/Page/OCa');
        Observer.Expect('hyphen page 1', 'http://<host>/<instance>/WS/<company>/Page/OCa');
        Observer.Expect('underscore cu 0', 'http://<host>/<instance>/WS/<company>/Codeunit/OC_a');
        Observer.Expect('underscore cu 1', 'http://<host>/<instance>/WS/<company>/Codeunit/OC_a');
        Observer.Expect('underscore page 0', 'http://<host>/<instance>/WS/<company>/Page/OC_a');
        Observer.Expect('underscore page 1', 'http://<host>/<instance>/WS/<company>/Page/OC_a');
        Observer.Expect('apostrophe cu 0', 'http://<host>/<instance>/WS/<company>/Codeunit/OCa');
        Observer.Expect('apostrophe cu 1', 'http://<host>/<instance>/WS/<company>/Codeunit/OCa');
        Observer.Expect('apostrophe page 0', 'http://<host>/<instance>/WS/<company>/Page/OCa');
        Observer.Expect('apostrophe page 1', 'http://<host>/<instance>/WS/<company>/Page/OCa');
        Observer.Verify();
    end;

    [Test]
    procedure PagePublished_RecordForms()
    var
        Row: Record "OC Sh Row";
    begin
        Clean();
        Publish(8, Page::"OC Sh List", 'OC a_b-c.d &e');
        Row.Id := 7;
        Row.Insert();
        Observer.Observe('punct soap record', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row)));
        Observer.Observe('punct odata record', Show(GetUrl(ClientType::OData, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row)));
        Observer.Observe('punct odatav4 record', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row)));
        Observer.Observe('punct api record', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row)));
        Observer.Observe('punct odatav4 record filters', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row, true)));
        Clean();
        Publish(8, Page::"OC Sh List", 'OCPage2');
        Row.Id := 7;
        Row.Insert();
        Observer.Observe('digit soap record', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row)));
        Observer.Observe('digit odata record', Show(GetUrl(ClientType::OData, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row)));
        Observer.Observe('digit odatav4 record', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row)));
        Observer.Observe('digit api record', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row)));
        Observer.Observe('digit odatav4 record filters', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"OC Sh List", Row, true)));
        Clean();
        Observer.Expect('punct soap record', '<empty>');
        Observer.Expect('punct odata record', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OC_a_b_c_d__x0026_e(7)');
        Observer.Expect('punct odatav4 record', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OC_a_b_c_d__x0026_e(7)');
        Observer.Expect('punct api record', '<empty>');
        Observer.Expect('punct odatav4 record filters', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OC_a_b_c_d__x0026_e(7)?$filter=');
        Observer.Expect('digit soap record', '<empty>');
        Observer.Expect('digit odata record', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCPage2(7)');
        Observer.Expect('digit odatav4 record', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCPage2(7)');
        Observer.Expect('digit api record', '<empty>');
        Observer.Expect('digit odatav4 record filters', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCPage2(7)?$filter=');
        Observer.Verify();
    end;

    [Test]
    procedure SeededTenantPage_ChartOfAccounts()
    begin
        Observer.Observe('page16 soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, 16)));
        Observer.Observe('page16 odatav4', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 16)));
        Observer.Observe('page16 api', Show(GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, 16)));
        Observer.Expect('page16 soap', 'http://<host>/<instance>/WS/<company>/Page/Chart_of_Accounts');
        Observer.Expect('page16 odatav4', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/Chart_of_Accounts');
        Observer.Expect('page16 api', '<empty>');
        Observer.Verify();
    end;
}
