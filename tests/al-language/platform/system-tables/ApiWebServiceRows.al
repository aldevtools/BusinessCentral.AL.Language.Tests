// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-api-pagetype
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PMI XA Row API (page 54505, app XApp A)
// local object: the page and query types and their API properties are under test.
// Probe (al-runner issue 8259): which rows the virtual table "Api Web Service" has for the objects of an app, with which
//   values, and how the reads, filters and writes of AL code answer. "MCP Config".CreateAPITool reads it on BC 29.
//   Measured before: LTPIListsApp.Codeunit.al (OnPrem app) pins only that a row exists for an API page.
// Cells: ApiWebService_<Read>_<Object>. A row prints as Object Type|Object ID minus 83981|Service Name|Published|Publisher|Group|Version|
//   Package ID (own = the App Package ID that AllObj has for the object). Keys prints Type:id:name:version per row.
// Results (measured; 27.5, 28.5 and 29.0 answer alike where no version is named):
//   An API page and an API query have one row per value of APIVersion, also for an object of another app. A Card page, a Normal query and a
//     codeunit have none, and a row in Tenant Web Service adds none.
//   Service Name = EntitySetName, Publisher and Group = the API properties, Published = true on every row, Package ID = AllObj "App Package ID".
//     SystemId and SystemCreatedAt are blank. RecordRef.FieldCount is 8 on 27.5 and 28.5 and 13 on 29.0.
//   Order: Object Type, Object ID, Service Name, Version (beta before v1.0 before v2.0). SetRange on Service Name, Publisher and Group is
//     case-sensitive.
//   Insert, Modify, ModifyAll, Rename, Delete and DeleteAll raise "The Api Web Service table is read-only.".
//   "MCP Config".CreateAPITool accepts the API pages; 28.5 refuses the page with only the version beta. A Card page and a missing page raise.
//   Predicted: the three filters of SetRange_Version (their first form used a value longer than the field, so BC gave no answer yet).
// Not measured: a read in an install or upgrade session (are the API objects of the app that is being installed listed?), an API page
//   without APIPublisher or APIGroup, the rows of Microsoft's own API pages, a session with restricted permissions.
// BC versions: 27.5, 28.5, 29.0

table 83981 "TBL AWS Row"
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

page 83982 "TBL AWS One Version"
{
    PageType = API;
    SourceTable = "TBL AWS Row";
    APIPublisher = 'awsprobe';
    APIGroup = 'awsGroup';
    APIVersion = 'v1.0';
    EntityName = 'awsOne';
    EntitySetName = 'awsOnes';
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { }
                field(number; Rec.Id) { }
            }
        }
    }
}

page 83983 "TBL AWS Three Versions"
{
    PageType = API;
    SourceTable = "TBL AWS Row";
    APIPublisher = 'awsprobe';
    APIGroup = 'awsGroup';
    APIVersion = 'v2.0', 'beta', 'v1.0';
    EntityName = 'awsThree';
    EntitySetName = 'awsThrees';
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { }
                field(number; Rec.Id) { }
            }
        }
    }
}

page 83984 "TBL AWS Beta"
{
    PageType = API;
    SourceTable = "TBL AWS Row";
    APIPublisher = 'awsprobe';
    APIGroup = 'awsGroup';
    APIVersion = 'beta';
    EntityName = 'awsBeta';
    EntitySetName = 'awsBetas';
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { }
                field(number; Rec.Id) { }
            }
        }
    }
}

page 83985 "TBL AWS Card"
{
    PageType = Card;
    SourceTable = "TBL AWS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
        }
    }
}

page 83986 "TBL AWS Read Only"
{
    PageType = API;
    SourceTable = "TBL AWS Row";
    APIPublisher = 'awsprobe';
    APIGroup = 'awsGroup';
    APIVersion = 'v1.0';
    EntityName = 'awsReadOnly';
    EntitySetName = 'awsReadOnlys';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { }
                field(number; Rec.Id) { }
            }
        }
    }
}

query 83987 "TBL AWS Query One"
{
    QueryType = API;
    APIPublisher = 'awsprobe';
    APIGroup = 'awsGroup';
    APIVersion = 'v1.0';
    EntityName = 'awsQueryOne';
    EntitySetName = 'awsQueryOnes';

    elements
    {
        dataitem(Row; "TBL AWS Row")
        {
            column(id; Id) { }
        }
    }
}

query 83988 "TBL AWS Query Two"
{
    QueryType = API;
    APIPublisher = 'awsprobe';
    APIGroup = 'awsGroup';
    APIVersion = 'v2.0', 'v1.0';
    EntityName = 'awsQueryTwo';
    EntitySetName = 'awsQueryTwos';

    elements
    {
        dataitem(Row; "TBL AWS Row")
        {
            column(id; Id) { }
        }
    }
}

query 83989 "TBL AWS Query Normal"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "TBL AWS Row")
        {
            column(id; Id) { }
        }
    }
}

codeunit 83990 "TBL AWS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        TenantWebService: Record "Tenant Web Service";
    begin
        Clear(Observer);
        // the four rows that the TenantWebService tests insert
        if TenantWebService.Get(TenantWebService."Object Type"::Page, 'awsTenantCard') then
            TenantWebService.Delete();
        if TenantWebService.Get(TenantWebService."Object Type"::Page, 'awsTenantPage') then
            TenantWebService.Delete();
        if TenantWebService.Get(TenantWebService."Object Type"::Query, 'awsTenantQuery') then
            TenantWebService.Delete();
        if TenantWebService.Get(TenantWebService."Object Type"::Codeunit, 'awsTenantCodeunit') then
            TenantWebService.Delete();
    end;

    local procedure ShortId(ObjectId: Integer): Text
    begin
        exit(Format(ObjectId - 83981, 0, 9));
    end;

    local procedure PackageState(var ApiWebService: Record "Api Web Service"): Text
    var
        AllObj: Record AllObj;
    begin
        if IsNullGuid(ApiWebService."Package ID") then
            exit('blank');
        AllObj.SetRange("Object ID", ApiWebService."Object ID");
        case ApiWebService."Object Type" of
            ApiWebService."Object Type"::Page:
                AllObj.SetRange("Object Type", AllObj."Object Type"::Page);
            ApiWebService."Object Type"::Query:
                AllObj.SetRange("Object Type", AllObj."Object Type"::Query);
            else
                AllObj.SetRange("Object Type", AllObj."Object Type"::Codeunit);
        end;
        if not AllObj.FindFirst() then
            exit('no AllObj row');
        if AllObj."App Package ID" = ApiWebService."Package ID" then
            exit('own');
        if AllObj."App Runtime Package ID" = ApiWebService."Package ID" then
            exit('runtime package');
        exit('other');
    end;

    local procedure PackageOf(var ApiWebService: Record "Api Web Service"): Text
    begin
        if not ApiWebService.FindFirst() then
            exit('no row');
        exit(PackageState(ApiWebService));
    end;

    local procedure AllRows(var ApiWebService: Record "Api Web Service") Result: Text
    begin
        Result := Format(ApiWebService.Count()) + ' rows';
        if ApiWebService.FindSet() then
            repeat
                Result += '; ' + Format(ApiWebService."Object Type") + '|' + ShortId(ApiWebService."Object ID") + '|' + ApiWebService."Service Name" + '|' +
                    Format(ApiWebService.Published) + '|' + ApiWebService.Publisher + '|' + ApiWebService.Group + '|' + ApiWebService.Version + '|' + PackageState(ApiWebService);
            until ApiWebService.Next() = 0;
    end;

    local procedure Keys(var ApiWebService: Record "Api Web Service") Result: Text
    begin
        Result := '[';
        if ApiWebService.FindSet() then
            repeat
                Result += Format(ApiWebService."Object Type") + ':' + ShortId(ApiWebService."Object ID") + ':' + ApiWebService."Service Name" + ':' + ApiWebService.Version + ';';
            until ApiWebService.Next() = 0;
        Result += ']';
    end;

    local procedure RowsOfOneVersionPage(): Text
    var
        ApiWebService: Record "Api Web Service";
    begin
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        exit(Keys(ApiWebService));
    end;

    local procedure EmptyAndCount(var ApiWebService: Record "Api Web Service"): Text
    begin
        exit('empty=' + Format(ApiWebService.IsEmpty()) + ' count=' + Format(ApiWebService.Count()));
    end;

    // Ends with an error on purpose: no write in a TryFunction, and asserterror rolls the configuration back.
    local procedure CreateToolThenError(PageId: Integer)
    var
        MCPConfig: Codeunit "MCP Config";
        ConfigId: Guid;
        ToolId: Guid;
    begin
        ConfigId := MCPConfig.CreateConfiguration('AWS probe', '');
        ToolId := MCPConfig.CreateAPITool(ConfigId, PageId);
        Error('accepted, tool id blank=%1', IsNullGuid(ToolId));
    end;

    [Test]
    procedure ApiWebService_Rows_OnePage_OneRow()
    // CLAIM: an API page with one version has one row, with the entity set name as Service Name.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('rows', '1 rows; Page|1|awsOnes|Yes|awsprobe|awsGroup|v1.0|own');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_OnePage_AllPublished()
    // CLAIM: an API page with one version has one row and Published is true on every row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('published', 'empty=No count=1');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Rows_ThreeVersionsPage_RowPerVersion()
    // CLAIM: an API page has one row per value of APIVersion, sorted by version, with the entity set name as Service Name.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Three Versions");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('rows', '3 rows; Page|2|awsThrees|Yes|awsprobe|awsGroup|beta|own; Page|2|awsThrees|Yes|awsprobe|awsGroup|v1.0|own; Page|2|awsThrees|Yes|awsprobe|awsGroup|v2.0|own');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_ThreeVersionsPage_AllPublished()
    // CLAIM: an API page has one row per value of APIVersion and Published is true on every row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Three Versions");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('published', 'empty=No count=3');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Rows_BetaPage_OneRow()
    // CLAIM: an API page with only the version beta has one row, with the entity set name as Service Name.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Beta");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('rows', '1 rows; Page|3|awsBetas|Yes|awsprobe|awsGroup|beta|own');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_BetaPage_AllPublished()
    // CLAIM: an API page with only the version beta has one row and Published is true on every row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Beta");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('published', 'empty=No count=1');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Rows_ReadOnlyPage_OneRow()
    // CLAIM: an API page that allows no write has a row like any other API page, with the entity set name as Service Name.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Read Only");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('rows', '1 rows; Page|5|awsReadOnlys|Yes|awsprobe|awsGroup|v1.0|own');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_ReadOnlyPage_AllPublished()
    // CLAIM: an API page that allows no write has a row like any other API page and Published is true on every row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Read Only");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('published', 'empty=No count=1');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Rows_CardPage_NoRow()
    // CLAIM: a Card page has no row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Card");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('rows', '0 rows');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_CardPage_NeverPublished()
    // CLAIM: a Card page has no row, neither with Published = true nor with Published = false.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Card");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('published', 'empty=Yes count=0');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Rows_OtherAppPage_OneRow()
    // CLAIM: an API page of another app has a row, with the entity set name as Service Name.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"LT PMI XA Row API");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('rows', '1 rows; Page|-29476|pmiXaRows|Yes|ltpmi|pmi|v1.0|own');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_OtherAppPage_AllPublished()
    // CLAIM: an API page of another app has a row and Published is true on every row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"LT PMI XA Row API");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('published', 'empty=No count=1');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Rows_OneQuery_OneRow()
    // CLAIM: an API query with one version has one row, with the entity set name as Service Name.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query One");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('rows', '1 rows; Query|6|awsQueryOnes|Yes|awsprobe|awsGroup|v1.0|own');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_OneQuery_AllPublished()
    // CLAIM: an API query with one version has one row and Published is true on every row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query One");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('published', 'empty=No count=1');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Rows_TwoVersionsQuery_RowPerVersion()
    // CLAIM: an API query has one row per value of APIVersion, sorted by version, with the entity set name as Service Name.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query Two");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('rows', '2 rows; Query|7|awsQueryTwos|Yes|awsprobe|awsGroup|v1.0|own; Query|7|awsQueryTwos|Yes|awsprobe|awsGroup|v2.0|own');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_TwoVersionsQuery_AllPublished()
    // CLAIM: an API query has one row per value of APIVersion and Published is true on every row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query Two");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('published', 'empty=No count=2');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Rows_NormalQuery_NoRow()
    // CLAIM: a Normal query has no row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query Normal");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('rows', '0 rows');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_NormalQuery_NeverPublished()
    // CLAIM: a Normal query has no row, neither with Published = true nor with Published = false.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('published', 'empty=Yes count=0');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Rows_Codeunit_NoRow()
    // CLAIM: a codeunit has no row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Codeunit);
        ApiWebService.SetRange("Object ID", Codeunit::"TBL AWS Tests");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('rows', '0 rows');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_Codeunit_NeverPublished()
    // CLAIM: a codeunit has no row, neither with Published = true nor with Published = false.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Codeunit);
        ApiWebService.SetRange("Object ID", Codeunit::"TBL AWS Tests");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('published', 'empty=Yes count=0');
        Observer.Expect('not published', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_ObjectTypeFilter_Text_OptionNames()
    // CLAIM: GetFilter("Object Type") gives the option name: Page, Query or Codeunit.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        Observer.Observe('page', ApiWebService.GetFilter("Object Type") + '|' + Format(ApiWebService."Object Type"::Page, 0, 9));
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        Observer.Observe('query', ApiWebService.GetFilter("Object Type") + '|' + Format(ApiWebService."Object Type"::Query, 0, 9));
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Codeunit);
        Observer.Observe('codeunit', ApiWebService.GetFilter("Object Type") + '|' + Format(ApiWebService."Object Type"::Codeunit, 0, 9));
        Observer.Expect('page', 'Page|8');
        Observer.Expect('query', 'Query|9');
        Observer.Expect('codeunit', 'Codeunit|5');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_WrongObjectType_Page_NoRow()
    // CLAIM: the id of an API page has no row under the types Query and Codeunit.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        Observer.Observe('query', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Codeunit);
        Observer.Observe('codeunit', EmptyAndCount(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('query', 'empty=Yes count=0');
        Observer.Expect('codeunit', 'empty=Yes count=0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_RangeOverAllObjects_NoSort_PrimaryKeyOrder()
    // CLAIM: without a sort order the rows come in the order of the primary key.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Publisher, 'awsprobe');
        Observer.Observe('rows', Keys(ApiWebService));
        Observer.Expect('rows', '[Page:1:awsOnes:v1.0;Page:2:awsThrees:beta;Page:2:awsThrees:v1.0;Page:2:awsThrees:v2.0;Page:3:awsBetas:beta;Page:5:awsReadOnlys:v1.0;Query:6:awsQueryOnes:v1.0;Query:7:awsQueryTwos:v1.0;Query:7:awsQueryTwos:v2.0;]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_RangeOverAllObjects_Descending_ReversedOrder()
    // CLAIM: Ascending(false) reverses the order of the rows.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Publisher, 'awsprobe');
        ApiWebService.Ascending(false);
        Observer.Observe('rows', Keys(ApiWebService));
        Observer.Expect('rows', '[Query:7:awsQueryTwos:v2.0;Query:7:awsQueryTwos:v1.0;Query:6:awsQueryOnes:v1.0;Page:5:awsReadOnlys:v1.0;Page:3:awsBetas:beta;Page:2:awsThrees:v2.0;Page:2:awsThrees:v1.0;Page:2:awsThrees:beta;Page:1:awsOnes:v1.0;]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_RangeOverAllObjects_SortedByVersion_VersionThenKey()
    // CLAIM: SetCurrentKey(Version) sorts by version and then by the primary key.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Publisher, 'awsprobe');
        ApiWebService.SetCurrentKey(Version);
        Observer.Observe('rows', Keys(ApiWebService));
        Observer.Expect('rows', '[Page:2:awsThrees:beta;Page:3:awsBetas:beta;Page:1:awsOnes:v1.0;Page:2:awsThrees:v1.0;Page:5:awsReadOnlys:v1.0;Query:6:awsQueryOnes:v1.0;Query:7:awsQueryTwos:v1.0;Page:2:awsThrees:v2.0;Query:7:awsQueryTwos:v2.0;]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_SetRange_ServiceName_CaseSensitive()
    // CLAIM: SetRange on Service Name needs the entity set name in the same case; the entity name finds nothing.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Publisher, 'awsprobe');
        ApiWebService.SetRange("Service Name", 'awsOnes');
        Observer.Observe('awsOnes', Keys(ApiWebService));
        ApiWebService.SetRange("Service Name", 'awsOne');
        Observer.Observe('awsOne', Keys(ApiWebService));
        ApiWebService.SetRange("Service Name", 'AWSONES');
        Observer.Observe('AWSONES', Keys(ApiWebService));
        Observer.Expect('awsOnes', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('awsOne', '[]');
        Observer.Expect('AWSONES', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_SetRange_Version_CaseSensitive()
    // CLAIM: SetRange on Version finds the rows of that version, in the same case only.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Publisher, 'awsprobe');
        ApiWebService.SetRange(Version, 'v1.0');
        Observer.Observe('v1.0', Keys(ApiWebService));
        ApiWebService.SetRange(Version, 'beta');
        Observer.Observe('beta', Keys(ApiWebService));
        ApiWebService.SetRange(Version, 'BETA');
        Observer.Observe('BETA', Keys(ApiWebService));
        Observer.Expect('v1.0', '[Page:1:awsOnes:v1.0;Page:2:awsThrees:v1.0;Page:5:awsReadOnlys:v1.0;Query:6:awsQueryOnes:v1.0;Query:7:awsQueryTwos:v1.0;]');
        Observer.Expect('beta', '[Page:2:awsThrees:beta;Page:3:awsBetas:beta;]');
        Observer.Expect('BETA', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_SetRange_Publisher_CaseSensitive()
    // CLAIM: SetRange on Publisher finds the rows in the same case only.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Publisher, 'awsprobe');
        Observer.Observe('awsprobe', Keys(ApiWebService));
        ApiWebService.SetRange(Publisher, 'AWSPROBE');
        Observer.Observe('AWSPROBE', Keys(ApiWebService));
        Observer.Expect('awsprobe', '[Page:1:awsOnes:v1.0;Page:2:awsThrees:beta;Page:2:awsThrees:v1.0;Page:2:awsThrees:v2.0;Page:3:awsBetas:beta;Page:5:awsReadOnlys:v1.0;Query:6:awsQueryOnes:v1.0;Query:7:awsQueryTwos:v1.0;Query:7:awsQueryTwos:v2.0;]');
        Observer.Expect('AWSPROBE', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_SetRange_Group_CaseSensitive()
    // CLAIM: SetRange on Group finds the rows in the same case only.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Publisher, 'awsprobe');
        ApiWebService.SetRange(Group, 'awsGroup');
        Observer.Observe('awsGroup', Keys(ApiWebService));
        ApiWebService.SetRange(Group, 'awsgroup');
        Observer.Observe('awsgroup', Keys(ApiWebService));
        Observer.Expect('awsGroup', '[Page:1:awsOnes:v1.0;Page:2:awsThrees:beta;Page:2:awsThrees:v1.0;Page:2:awsThrees:v2.0;Page:3:awsBetas:beta;Page:5:awsReadOnlys:v1.0;Query:6:awsQueryOnes:v1.0;Query:7:awsQueryTwos:v1.0;Query:7:awsQueryTwos:v2.0;]');
        Observer.Expect('awsgroup', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_SetFilter_WildcardAndCase_BothFind()
    // CLAIM: SetFilter with a wildcard, also with @ in another case, finds the rows of the page.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Publisher, 'awsprobe');
        ApiWebService.SetFilter("Service Name", 'awsT*');
        Observer.Observe('wildcard', Keys(ApiWebService));
        ApiWebService.SetFilter("Service Name", '@AWSTHREE*');
        Observer.Observe('case', Keys(ApiWebService));
        Observer.Expect('wildcard', '[Page:2:awsThrees:beta;Page:2:awsThrees:v1.0;Page:2:awsThrees:v2.0;]');
        Observer.Expect('case', '[Page:2:awsThrees:beta;Page:2:awsThrees:v1.0;Page:2:awsThrees:v2.0;]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_FindFirst_FindLast_Next_InVersionOrder()
    // CLAIM: FindFirst gives beta, Next v1.0, FindLast v2.0 and Next after the last row returns 0.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Three Versions");
        Observer.Observe('first', Format(ApiWebService.FindFirst()) + '|' + ApiWebService.Version);
        Observer.Observe('next', Format(ApiWebService.Next()) + '|' + ApiWebService.Version);
        Observer.Observe('last', Format(ApiWebService.FindLast()) + '|' + ApiWebService.Version);
        Observer.Observe('next after last', Format(ApiWebService.Next()) + '|' + ApiWebService.Version);
        Observer.Expect('first', 'Yes|beta');
        Observer.Expect('next', '1|v1.0');
        Observer.Expect('last', 'Yes|v2.0');
        Observer.Expect('next after last', '0|v2.0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Get_FullKey_OnlyExactKey()
    // CLAIM: Get finds a row with its full key only: another version or a blank Package ID finds nothing.
    var
        First: Record "Api Web Service";
        Other: Record "Api Web Service";
        EmptyGuid: Guid;
    begin
        Initialize();
        First.SetRange("Object ID", Page::"TBL AWS One Version");
        if not First.FindFirst() then
            Observer.Observe('find', 'no row');
        Observer.Observe('same key', Format(Other.Get(First."Object Type", First."Object ID", First."Service Name", First.Publisher, First.Group, First.Version, First."Package ID")));
        Observer.Observe('other version', Format(Other.Get(First."Object Type", First."Object ID", First."Service Name", First.Publisher, First.Group, 'v9.0', First."Package ID")));
        Observer.Observe('blank package', Format(Other.Get(First."Object Type", First."Object ID", First."Service Name", First.Publisher, First.Group, First.Version, EmptyGuid)));
        Observer.Expect('same key', 'Yes');
        Observer.Expect('other version', 'No');
        Observer.Expect('blank package', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_PackageId_AgainstAllObj_SameAsAllObj()
    // CLAIM: Package ID is the App Package ID that AllObj has for the object, for the own app and for another app.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        Observer.Observe('own', PackageOf(ApiWebService));
        ApiWebService.SetRange("Object ID", Page::"LT PMI XA Row API");
        Observer.Observe('other app', PackageOf(ApiWebService));
        Observer.Expect('own', 'own');
        Observer.Expect('other app', 'own');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_SystemFields_Blank()
    // CLAIM: SystemId and SystemCreatedAt are blank on a row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('null id', Format(IsNullGuid(ApiWebService.SystemId)));
        Observer.Observe('created', Format(ApiWebService.SystemCreatedAt = 0DT));
        Observer.Expect('find', 'Yes');
        Observer.Expect('null id', 'Yes');
        Observer.Expect('created', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_RecordRef_Read_SameRow()
    // CLAIM: RecordRef reads the same row; FieldCount is 8 on BC 27 and 28 and 13 on BC 29.
    var
        RecRef: RecordRef;
    begin
        Initialize();
        RecRef.Open(Database::"Api Web Service");
        RecRef.Field(6).SetRange(Page::"TBL AWS One Version");
        Observer.Observe('count', Format(RecRef.Count()));
        Observer.Observe('fields', Format(RecRef.FieldCount()));
        Observer.Observe('find', Format(RecRef.FindFirst()));
        Observer.Observe('values', Format(RecRef.Field(3).Value()) + '|' + Format(RecRef.Field(9).Value()) + '|' + Format(RecRef.Field(12).Value()) + '|' + Format(RecRef.Field(14).Value()) + '|' + Format(RecRef.Field(15).Value()) + '|' + Format(RecRef.Field(18).Value()));
        Observer.Expect('count', '1');
#if BC29PLUS // FieldCount of the table is 13 on BC 29, 8 before
        Observer.Expect('fields', '13');
#else
        Observer.Expect('fields', '8');
#endif
        Observer.Expect('find', 'Yes');
        Observer.Expect('values', 'Page|awsOnes|Yes|awsprobe|awsGroup|v1.0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Write_Insert_RaisesReadOnly()
    // CLAIM: Insert raises that the table is read-only.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService."Object Type" := ApiWebService."Object Type"::Page;
        ApiWebService."Object ID" := Page::"TBL AWS Card";
        ApiWebService."Service Name" := 'awsCards';
        ApiWebService.Published := true;
        asserterror ApiWebService.Insert();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The Api Web Service table is read-only.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Write_Modify_RaisesReadOnly()
    // CLAIM: Modify raises that the table is read-only.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        ApiWebService.FindFirst();
        ApiWebService.Published := false;
        asserterror ApiWebService.Modify();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The Api Web Service table is read-only.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Write_Delete_RaisesReadOnly()
    // CLAIM: Delete raises that the table is read-only.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        ApiWebService.FindFirst();
        asserterror ApiWebService.Delete();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The Api Web Service table is read-only.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Write_DeleteAll_RaisesReadOnly()
    // CLAIM: DeleteAll raises that the table is read-only.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        asserterror ApiWebService.DeleteAll();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The Api Web Service table is read-only.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Write_ModifyAll_RaisesReadOnly()
    // CLAIM: ModifyAll raises that the table is read-only.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        asserterror ApiWebService.ModifyAll(Published, false);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The Api Web Service table is read-only.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Write_Rename_RaisesReadOnly()
    // CLAIM: Rename raises that the table is read-only.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        ApiWebService.FindFirst();
        asserterror ApiWebService.Rename(ApiWebService."Object Type", ApiWebService."Object ID", 'awsOther', ApiWebService.Publisher, ApiWebService.Group, ApiWebService.Version, ApiWebService."Package ID");
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The Api Web Service table is read-only.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_Temporary_InsertAndRead_OwnRowOnly()
    // CLAIM: a temporary record holds only the row that the test inserted.
    var
        TempApiWebService: Record "Api Web Service" temporary;
    begin
        Initialize();
        TempApiWebService."Object Type" := TempApiWebService."Object Type"::Page;
        TempApiWebService."Object ID" := Page::"TBL AWS Card";
        TempApiWebService."Service Name" := 'awsCards';
        TempApiWebService.Published := true;
        TempApiWebService.Insert();
        Observer.Observe('count', Format(TempApiWebService.Count()));
        Observer.Observe('rows', Keys(TempApiWebService));
        Observer.Expect('count', '1');
        Observer.Expect('rows', '[Page:4:awsCards:;]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_TenantWebService_CardPage_StillNoRow()
    // CLAIM: a row in Tenant Web Service for a Card page adds no row.
    var
        ApiWebService: Record "Api Web Service";
        TenantWebService: Record "Tenant Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Card");
        Observer.Observe('before', Keys(ApiWebService));
        TenantWebService."Object Type" := TenantWebService."Object Type"::Page;
        TenantWebService."Object ID" := Page::"TBL AWS Card";
        TenantWebService."Service Name" := 'awsTenantCard';
        TenantWebService.Published := true;
        TenantWebService.Insert();
        Observer.Observe('after', Keys(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('before', '[]');
        Observer.Expect('after', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_TenantWebService_OnePage_StillOneRow()
    // CLAIM: a row in Tenant Web Service for an API page adds no second row.
    var
        ApiWebService: Record "Api Web Service";
        TenantWebService: Record "Tenant Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        Observer.Observe('before', Keys(ApiWebService));
        TenantWebService."Object Type" := TenantWebService."Object Type"::Page;
        TenantWebService."Object ID" := Page::"TBL AWS One Version";
        TenantWebService."Service Name" := 'awsTenantPage';
        TenantWebService.Published := true;
        TenantWebService.Insert();
        Observer.Observe('after', Keys(ApiWebService));
        Observer.Expect('before', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('after', '[Page:1:awsOnes:v1.0;]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_TenantWebService_NormalQuery_StillNoRow()
    // CLAIM: a row in Tenant Web Service for a Normal query adds no row.
    var
        ApiWebService: Record "Api Web Service";
        TenantWebService: Record "Tenant Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query Normal");
        Observer.Observe('before', Keys(ApiWebService));
        TenantWebService."Object Type" := TenantWebService."Object Type"::Query;
        TenantWebService."Object ID" := Query::"TBL AWS Query Normal";
        TenantWebService."Service Name" := 'awsTenantQuery';
        TenantWebService.Published := true;
        TenantWebService.Insert();
        Observer.Observe('after', Keys(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('before', '[]');
        Observer.Expect('after', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_TenantWebService_Codeunit_StillNoRow()
    // CLAIM: a row in Tenant Web Service for a codeunit adds no row.
    var
        ApiWebService: Record "Api Web Service";
        TenantWebService: Record "Tenant Web Service";
    begin
        Initialize();
        Observer.Observe('control: rows of the API page', RowsOfOneVersionPage());
        ApiWebService.SetRange("Object ID", Codeunit::"TBL AWS Tests");
        Observer.Observe('before', Keys(ApiWebService));
        TenantWebService."Object Type" := TenantWebService."Object Type"::Codeunit;
        TenantWebService."Object ID" := Codeunit::"TBL AWS Tests";
        TenantWebService."Service Name" := 'awsTenantCodeunit';
        TenantWebService.Published := true;
        TenantWebService.Insert();
        Observer.Observe('after', Keys(ApiWebService));
        Observer.Expect('control: rows of the API page', '[Page:1:awsOnes:v1.0;]');
        Observer.Expect('before', '[]');
        Observer.Expect('after', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_OnePage_Accepted()
    // CLAIM: "MCP Config".CreateAPITool accepts an API page.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::"TBL AWS One Version");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'accepted, tool id blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_ThreeVersionsPage_Accepted()
    // CLAIM: "MCP Config".CreateAPITool accepts an API page with three versions.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::"TBL AWS Three Versions");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'accepted, tool id blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_BetaPage_RefusedOn28Only()
    // CLAIM: "MCP Config".CreateAPITool refuses an API page with only the version beta on BC 28.5 and accepts it on 27.5 and 29.0.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::"TBL AWS Beta");
        Observer.Observe('result', GetLastErrorText());
#if BC29PLUS // only the System Application of 28.5 refuses this page
        Observer.Expect('result', 'accepted, tool id blank=No');
#elif BC28PLUS
        Observer.Expect('result', 'This API page is not available for MCP configuration.');
#else
        Observer.Expect('result', 'accepted, tool id blank=No');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_CardPage_Raises()
    // CLAIM: "MCP Config".CreateAPITool raises an error for a Card page.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::"TBL AWS Card");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'Only API pages are supported.');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_MissingPage_Raises()
    // CLAIM: "MCP Config".CreateAPITool raises an error for a page that does not exist.
    begin
        Initialize();
        asserterror CreateToolThenError(83999);
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'Page not found.');
        Observer.Verify();
    end;
}
