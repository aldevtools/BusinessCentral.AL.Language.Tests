// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: own objects 53813..53819
// Area: GetUrl for the service client types with a fifth argument.
//   A "Tenant Web Service" record picks the service by its Service Name (exact case). The row in the database must be published and match
//   the called object type and id; the other values of the record are not read. Any other record is appended as a key to the default
//   service (OData only; SOAP answers the empty text).
//   The server address is cut off before /OData or /WS/; the URL-encoded company name is written as <Company>.
// local object: the pages, query and codeunit are published as tenant web services by these tests only.

table 53813 "LT TwsUrl Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 53814 "LT TwsUrl Unrelated"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 53815 "LT TwsUrl List"
{
    PageType = List;
    SourceTable = "LT TwsUrl Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

page 53816 "LT TwsUrl Other"
{
    PageType = List;
    SourceTable = "LT TwsUrl Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

query 53817 "LT TwsUrl Query"
{
    elements
    {
        dataitem(Row; "LT TwsUrl Row")
        {
            column(Id; Id) { }
        }
    }
}

codeunit 53818 "LT TwsUrl Service"
{
    procedure Ping(): Integer
    begin
        exit(1);
    end;
}

codeunit 53819 "Test GetUrl Tenant WS Record"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ServiceA: Record "Tenant Web Service";
        ServiceB: Record "Tenant Web Service";
        Unpublished: Record "Tenant Web Service";
        QueryService: Record "Tenant Web Service";
        CodeunitService: Record "Tenant Web Service";
        Assert: Codeunit Assert;

    [Test]
    procedure FourArguments_ODataV4_DefaultService()
    begin
        Initialize();
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsA', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815));
    end;

    [Test]
    procedure ServiceRecord_ODataV4_NamedService()
    begin
        Initialize();
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, ServiceB));
    end;

    [Test]
    procedure ServiceRecord_OData_NamedService()
    begin
        Initialize();
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', GetUrl(ClientType::OData, CompanyName(), ObjectType::Page, 53815, ServiceB));
    end;

    [Test]
    procedure ServiceRecord_Soap_NamedService()
    begin
        Initialize();
        AssertUrl('/WS/<Company>/Page/LtTwsB', GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, 53815, ServiceB));
    end;

    [Test]
    procedure ServiceRecord_Api_Empty()
    begin
        Initialize();
        AssertUrl('', GetUrl(ClientType::Api, CompanyName(), ObjectType::Page, 53815, ServiceB));
    end;

    [Test]
    procedure ServiceRecord_UseFiltersFalse_NamedService()
    begin
        Initialize();
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, ServiceB, false));
    end;

    [Test]
    procedure ServiceRecord_UseFiltersTrueUnfiltered_EmptyFilter()
    begin
        Initialize();
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB?$filter=', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, ServiceB, true));
    end;

    [Test]
    procedure ServiceRecord_EmptyCompany_NoCompanySegment()
    begin
        Initialize();
        AssertUrl('/ODataV4/LtTwsB', GetUrl(ClientType::ODataV4, '', ObjectType::Page, 53815, ServiceB));
    end;

    [Test]
    procedure BlankServiceRecord_DefaultService()
    var
        Ws: Record "Tenant Web Service";
    begin
        Initialize();
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsA', PageUrl(Ws));
    end;

    [Test]
    procedure RecordFilledNotRead_NamedService()
    var
        Ws: Record "Tenant Web Service";
    begin
        Initialize();
        Ws."Object Type" := Ws."Object Type"::Page;
        Ws."Object ID" := 53815;
        Ws."Service Name" := 'LtTwsB';
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', PageUrl(Ws));
    end;

    [Test]
    procedure RecordServiceNameOnly_NamedService()
    var
        Ws: Record "Tenant Web Service";
    begin
        Initialize();
        Ws."Service Name" := 'LtTwsB';
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', PageUrl(Ws));
    end;

    [Test]
    procedure RecordOtherObjectId_NamedService()
    var
        Ws: Record "Tenant Web Service";
    begin
        Initialize();
        Ws."Object Type" := Ws."Object Type"::Page;
        Ws."Object ID" := 53816;
        Ws."Service Name" := 'LtTwsB';
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', PageUrl(Ws));
    end;

    [Test]
    procedure RecordNameWithoutRow_Empty()
    var
        Ws: Record "Tenant Web Service";
    begin
        Initialize();
        Ws."Object Type" := Ws."Object Type"::Page;
        Ws."Object ID" := 53815;
        Ws."Service Name" := 'NoSuch';
        AssertUrl('', PageUrl(Ws));
    end;

    [Test]
    procedure RecordNameInOtherCase_Empty()
    var
        Ws: Record "Tenant Web Service";
    begin
        Initialize();
        Ws."Object Type" := Ws."Object Type"::Page;
        Ws."Object ID" := 53815;
        Ws."Service Name" := 'lttwsb';
        AssertUrl('', PageUrl(Ws));
    end;

    [Test]
    procedure ServiceOfOtherPageId_Empty()
    begin
        Initialize();
        AssertUrl('', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53816, ServiceB));
    end;

    [Test]
    procedure QueryCallWithPageService_Empty()
    begin
        Initialize();
        AssertUrl('', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Query, 53817, ServiceB));
    end;

    [Test]
    procedure PageCallWithQueryService_Empty()
    begin
        Initialize();
        AssertUrl('', PageUrl(QueryService));
    end;

    [Test]
    procedure UnpublishedService_Empty()
    begin
        Initialize();
        AssertUrl('', PageUrl(Unpublished));
    end;

    [Test]
    procedure UnpublishedRow_RecordSaysPublished_Empty()
    var
        Ws: Record "Tenant Web Service";
    begin
        Initialize();
        Ws := Unpublished;
        Ws.Published := true;
        AssertUrl('', PageUrl(Ws));
    end;

    [Test]
    procedure PublishedRow_RecordSaysUnpublished_NamedService()
    var
        Ws: Record "Tenant Web Service";
    begin
        Initialize();
        Ws := ServiceB;
        Ws.Published := false;
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', PageUrl(Ws));
    end;

    [Test]
    procedure TemporaryRecordNotInserted_NamedService()
    var
        TempWs: Record "Tenant Web Service" temporary;
    begin
        Initialize();
        TempWs."Object Type" := TempWs."Object Type"::Page;
        TempWs."Object ID" := 53815;
        TempWs."Service Name" := 'LtTwsB';
        TempWs.Published := true;
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', PageUrl(TempWs));
    end;

    [Test]
    procedure TemporaryRowOnly_Empty()
    var
        TempWs: Record "Tenant Web Service" temporary;
    begin
        Initialize();
        TempWs."Object Type" := TempWs."Object Type"::Page;
        TempWs."Object ID" := 53815;
        TempWs."Service Name" := 'LtTwsTmp';
        TempWs.Published := true;
        TempWs.Insert();
        AssertUrl('', PageUrl(TempWs));
    end;

    [Test]
    procedure RecordRefHoldingService_NamedService()
    var
        Ref: RecordRef;
    begin
        Initialize();
        Ref.GetTable(ServiceB);
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, Ref));
    end;

    [Test]
    procedure RecordFilteredToOtherService_NamesTheHeldRow()
    begin
        Initialize();
        ServiceB.SetRange("Service Name", 'LtTwsA');
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB', PageUrl(ServiceB));
    end;

    [Test]
    procedure RecordFiltered_UseFilters_FilterAppended()
    begin
        Initialize();
        ServiceB.SetRange("Service Name", 'LtTwsA');
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsB?$filter=Service_Name eq ''LtTwsA''', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, ServiceB, true));
    end;

    [Test]
    procedure QueryService_ODataV4_NamedService()
    begin
        Initialize();
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsQ', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Query, 53817, QueryService));
    end;

    [Test]
    procedure QueryService_OData_NamedService()
    begin
        Initialize();
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsQ', GetUrl(ClientType::OData, CompanyName(), ObjectType::Query, 53817, QueryService));
    end;

    [Test]
    procedure QueryService_Soap_Empty()
    begin
        Initialize();
        AssertUrl('', GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Query, 53817, QueryService));
    end;

    [Test]
    procedure CodeunitService_Soap_NamedService()
    begin
        Initialize();
        AssertUrl('/WS/<Company>/Codeunit/LtTwsCu', GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, 53818, CodeunitService));
    end;

    [Test]
    procedure CodeunitService_ODataV4_Empty()
    begin
        Initialize();
        AssertUrl('', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Codeunit, 53818, CodeunitService));
    end;

    [Test]
    procedure CodeunitFourArguments_ODataV4_Empty()
    begin
        Initialize();
        AssertUrl('', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Codeunit, 53818));
    end;

    [Test]
    procedure UnpublishedService_Soap_Empty()
    begin
        Initialize();
        AssertUrl('', GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, 53815, Unpublished));
    end;

    [Test]
    procedure SourceRow_Record_KeyOnDefaultService()
    var
        Row: Record "LT TwsUrl Row";
    begin
        Initialize();
        InsertRow(Row);
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsA(7)', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, Row));
    end;

    [Test]
    procedure SourceRow_RecordRef_KeyOnDefaultService()
    var
        Row: Record "LT TwsUrl Row";
        Ref: RecordRef;
    begin
        Initialize();
        InsertRow(Row);
        Ref.GetTable(Row);
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsA(7)', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, Ref));
    end;

    [Test]
    procedure SourceRow_UseFilters_KeyAndEmptyFilter()
    var
        Row: Record "LT TwsUrl Row";
        Ref: RecordRef;
    begin
        Initialize();
        InsertRow(Row);
        Ref.GetTable(Row);
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsA(7)?$filter=', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, Ref, true));
    end;

    [Test]
    procedure SourceRow_Soap_Empty()
    var
        Row: Record "LT TwsUrl Row";
        Ref: RecordRef;
    begin
        Initialize();
        InsertRow(Row);
        Ref.GetTable(Row);
        AssertUrl('', GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, 53815, Ref));
    end;

    [Test]
    procedure UnrelatedRow_KeyOnDefaultService()
    var
        Ref: RecordRef;
    begin
        Initialize();
        UnrelatedRow(Ref);
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsA(''X'')', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, Ref));
    end;

    [Test]
    procedure UnrelatedRow_UseFilters_KeyAndEmptyFilter()
    var
        Ref: RecordRef;
    begin
        Initialize();
        UnrelatedRow(Ref);
        AssertUrl('/ODataV4/Company(''<Company>'')/LtTwsA(''X'')?$filter=', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, Ref, true));
    end;

    [Test]
    procedure UnrelatedRow_Soap_Empty()
    var
        Ref: RecordRef;
    begin
        Initialize();
        UnrelatedRow(Ref);
        AssertUrl('', GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, 53815, Ref));
    end;

    [Test]
    procedure SourceRow_NothingPublished_ODataV4_Empty()
    var
        Row: Record "LT TwsUrl Row";
    begin
        Row.DeleteAll();
        InsertRow(Row);
        AssertUrl('', GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, Row));
    end;

    [Test]
    procedure SourceRow_NothingPublished_Soap_Empty()
    var
        Row: Record "LT TwsUrl Row";
    begin
        Row.DeleteAll();
        InsertRow(Row);
        AssertUrl('', GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, 53815, Row));
    end;

    local procedure Initialize()
    var
        Row: Record "LT TwsUrl Row";
        Unrelated: Record "LT TwsUrl Unrelated";
    begin
        Row.DeleteAll();
        Unrelated.DeleteAll();
        Publish(ServiceB, ServiceB."Object Type"::Page, 53815, 'LtTwsB', true);
        Publish(ServiceA, ServiceA."Object Type"::Page, 53815, 'LtTwsA', true);
        Publish(Unpublished, Unpublished."Object Type"::Page, 53815, 'LtTwsC', false);
        Publish(QueryService, QueryService."Object Type"::Query, 53817, 'LtTwsQ', true);
        Publish(CodeunitService, CodeunitService."Object Type"::Codeunit, 53818, 'LtTwsCu', true);
    end;

    local procedure Publish(var Ws: Record "Tenant Web Service"; Type: Option; Id: Integer; Name: Text[240]; IsPublished: Boolean)
    begin
        Ws.Reset();
        Ws.Init();
        Ws."Object Type" := Type;
        Ws."Object ID" := Id;
        Ws."Service Name" := Name;
        Ws.Published := IsPublished;
        Ws.Insert();
    end;

    local procedure InsertRow(var Row: Record "LT TwsUrl Row")
    begin
        Row.Id := 7;
        Row.Insert();
    end;

    local procedure UnrelatedRow(var Ref: RecordRef)
    var
        Row: Record "LT TwsUrl Unrelated";
    begin
        Row.Code := 'X';
        Row.Insert();
        Ref.GetTable(Row);
    end;

    local procedure PageUrl(var Ws: Record "Tenant Web Service"): Text
    begin
        exit(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, 53815, Ws));
    end;

    local procedure AssertUrl(Expected: Text; Url: Text)
    var
        Start: Integer;
        Company: Text;
    begin
        Start := StrPos(Url, '/OData');
        if Start = 0 then
            Start := StrPos(Url, '/WS/');
        if Start > 0 then
            Url := CopyStr(Url, Start);
        Company := CompanyName();
        Url := Url.Replace(Company.Replace(' ', '%20'), '<Company>');
        Assert.AreEqual(Expected, Url, 'GetUrl result after the server address');
    end;
}
