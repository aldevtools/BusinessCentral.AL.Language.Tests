// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-api-pagetype
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PMI XA Row API (page 54505, app XApp A)
// local object: the page and query types and their API properties are under test.
// Probe (al-runner issue 8259): which rows the virtual table "Api Web Service" has for the objects of an app, with which
//   values, and how the reads, filters and writes of AL code answer. "MCP Config".CreateAPITool reads it on BC 29.
//   Measured before: LTPIListsApp.Codeunit.al (OnPrem app) pins only that a row exists for an API page.
// Cells: ApiWebService_<Read>_<Object>. A row prints as Object Type|Object ID minus 83981|Service Name|Published|Publisher|Group|Version|
//   Package ID (own = the App Package ID that AllObj has for the object). Keys prints Type:id:name:version per row.
// Results: still measuring; every test ends with Observer.Finish, so it fails and prints what BC answers.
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
    begin
        Clear(Observer);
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
    procedure ApiWebService_Rows_OnePage()
    // CLAIM: the rows of an API page with one version, every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_OnePage()
    // CLAIM: type, id and Published = true, then Published = false, for an API page with one version: IsEmpty and Count.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Rows_ThreeVersionsPage()
    // CLAIM: the rows of an API page with APIVersion 'v2.0', 'beta', 'v1.0', every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Three Versions");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_ThreeVersionsPage()
    // CLAIM: type, id and Published = true, then Published = false, for an API page with APIVersion 'v2.0', 'beta', 'v1.0': IsEmpty and Count.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Rows_BetaPage()
    // CLAIM: the rows of an API page with only APIVersion 'beta', every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Beta");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_BetaPage()
    // CLAIM: type, id and Published = true, then Published = false, for an API page with only APIVersion 'beta': IsEmpty and Count.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Rows_ReadOnlyPage()
    // CLAIM: the rows of an API page that allows no write, every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Read Only");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_ReadOnlyPage()
    // CLAIM: type, id and Published = true, then Published = false, for an API page that allows no write: IsEmpty and Count.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Rows_CardPage()
    // CLAIM: the rows of a Card page, every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Card");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_CardPage()
    // CLAIM: type, id and Published = true, then Published = false, for a Card page: IsEmpty and Count.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Card");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Rows_OtherAppPage()
    // CLAIM: the rows of an API page of another app, every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"LT PMI XA Row API");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_OtherAppPage()
    // CLAIM: type, id and Published = true, then Published = false, for an API page of another app: IsEmpty and Count.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Rows_OneQuery()
    // CLAIM: the rows of an API query with one version, every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query One");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_OneQuery()
    // CLAIM: type, id and Published = true, then Published = false, for an API query with one version: IsEmpty and Count.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Rows_TwoVersionsQuery()
    // CLAIM: the rows of an API query with APIVersion 'v2.0', 'v1.0', every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query Two");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_TwoVersionsQuery()
    // CLAIM: type, id and Published = true, then Published = false, for an API query with APIVersion 'v2.0', 'v1.0': IsEmpty and Count.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Rows_NormalQuery()
    // CLAIM: the rows of a Normal query, every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query Normal");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_NormalQuery()
    // CLAIM: type, id and Published = true, then Published = false, for a Normal query: IsEmpty and Count.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Rows_Codeunit()
    // CLAIM: the rows of a codeunit, every field, in the order FindSet gives them.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Codeunit);
        ApiWebService.SetRange("Object ID", Codeunit::"TBL AWS Tests");
        Observer.Observe('rows', AllRows(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PublishedIsEmpty_Codeunit()
    // CLAIM: type, id and Published = true, then Published = false, for a codeunit: IsEmpty and Count.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Codeunit);
        ApiWebService.SetRange("Object ID", Codeunit::"TBL AWS Tests");
        ApiWebService.SetRange(Published, true);
        Observer.Observe('published', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange(Published, false);
        Observer.Observe('not published', EmptyAndCount(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_ObjectTypeFilter_Text()
    // CLAIM: GetFilter and Format of the Object Type option for Page, Query and Codeunit.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_WrongObjectType_Page()
    // CLAIM: the id of an API page under the types Query and Codeunit.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        Observer.Observe('query', EmptyAndCount(ApiWebService));
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Codeunit);
        Observer.Observe('codeunit', EmptyAndCount(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_RangeOverAllObjects_NoSort()
    // CLAIM: an id range over all objects of the probe, no type filter: which rows, in which order.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        Observer.Observe('rows', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_RangeOverAllObjects_Descending()
    // CLAIM: the same range with Ascending(false).
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.Ascending(false);
        Observer.Observe('rows', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_RangeOverAllObjects_SortedByVersion()
    // CLAIM: the same range with SetCurrentKey(Version), a field that is no key of its own.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetCurrentKey(Version);
        Observer.Observe('rows', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_SetRange_ServiceName()
    // CLAIM: SetRange on Service Name over the objects of the probe.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange("Service Name", 'awsOnes');
        Observer.Observe('awsOnes', Keys(ApiWebService));
        ApiWebService.SetRange("Service Name", 'awsOne');
        Observer.Observe('awsOne', Keys(ApiWebService));
        ApiWebService.SetRange("Service Name", 'AWSONES');
        Observer.Observe('AWSONES', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_SetRange_Version()
    // CLAIM: SetRange on Version over the objects of the probe.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Version, 'v1.0');
        Observer.Observe('v1.0', Keys(ApiWebService));
        ApiWebService.SetRange(Version, 'beta');
        Observer.Observe('beta', Keys(ApiWebService));
        ApiWebService.SetRange(Version, 'v2.0,beta,v1.0');
        Observer.Observe('v2.0,beta,v1.0', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_SetRange_Publisher()
    // CLAIM: SetRange on Publisher over the objects of the probe.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Publisher, 'awsprobe');
        Observer.Observe('awsprobe', Keys(ApiWebService));
        ApiWebService.SetRange(Publisher, 'AWSPROBE');
        Observer.Observe('AWSPROBE', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_SetRange_Group()
    // CLAIM: SetRange on Group over the objects of the probe.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetRange(Group, 'awsGroup');
        Observer.Observe('awsGroup', Keys(ApiWebService));
        ApiWebService.SetRange(Group, 'awsgroup');
        Observer.Observe('awsgroup', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_SetFilter_WildcardAndCase()
    // CLAIM: SetFilter with a wildcard and with @ on Service Name.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version", Query::"TBL AWS Query Normal");
        ApiWebService.SetFilter("Service Name", 'awsT*');
        Observer.Observe('wildcard', Keys(ApiWebService));
        ApiWebService.SetFilter("Service Name", '@AWSTHREE*');
        Observer.Observe('case', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_FindFirst_FindLast_Next()
    // CLAIM: FindFirst, FindLast and Next on the page with three versions.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Three Versions");
        Observer.Observe('first', Format(ApiWebService.FindFirst()) + '|' + ApiWebService.Version);
        Observer.Observe('next', Format(ApiWebService.Next()) + '|' + ApiWebService.Version);
        Observer.Observe('last', Format(ApiWebService.FindLast()) + '|' + ApiWebService.Version);
        Observer.Observe('next after last', Format(ApiWebService.Next()) + '|' + ApiWebService.Version);
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Get_FullKey()
    // CLAIM: Get with the key of a row that was read, with another version, and with a blank package id.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_PackageId_AgainstAllObj()
    // CLAIM: the Package ID of a row against AllObj App Package ID of the same object, for the own app and for another app.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        Observer.Observe('own', PackageOf(ApiWebService));
        ApiWebService.SetRange("Object ID", Page::"LT PMI XA Row API");
        Observer.Observe('other app', PackageOf(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_SystemFields()
    // CLAIM: SystemId and SystemCreatedAt of a row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('null id', Format(IsNullGuid(ApiWebService.SystemId)));
        Observer.Observe('created', Format(ApiWebService.SystemCreatedAt = 0DT));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_RecordRef_Read()
    // CLAIM: the rows through RecordRef: Count, FieldCount and the values of the first row.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Write_Insert()
    // CLAIM: Insert of a row raises.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Write_Modify()
    // CLAIM: Modify of a row that was read raises.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        ApiWebService.FindFirst();
        ApiWebService.Published := false;
        asserterror ApiWebService.Modify();
        Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Write_Delete()
    // CLAIM: Delete of a row that was read raises.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        ApiWebService.FindFirst();
        asserterror ApiWebService.Delete();
        Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Write_DeleteAll()
    // CLAIM: DeleteAll over one row raises.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        asserterror ApiWebService.DeleteAll();
        Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Write_ModifyAll()
    // CLAIM: ModifyAll over one row raises.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        asserterror ApiWebService.ModifyAll(Published, false);
        Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Write_Rename()
    // CLAIM: Rename of a row that was read raises.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS One Version");
        ApiWebService.FindFirst();
        asserterror ApiWebService.Rename(ApiWebService."Object Type", ApiWebService."Object ID", 'awsOther', ApiWebService.Publisher, ApiWebService.Group, ApiWebService.Version, ApiWebService."Package ID");
        Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_Temporary_InsertAndRead()
    // CLAIM: a temporary record of the table holds only its own rows.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_TenantWebService_CardPage()
    // CLAIM: a Card page published in Tenant Web Service by the test: the rows of that object before and after.
    var
        ApiWebService: Record "Api Web Service";
        TenantWebService: Record "Tenant Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Page::"TBL AWS Card");
        Observer.Observe('before', Keys(ApiWebService));
        TenantWebService."Object Type" := TenantWebService."Object Type"::Page;
        TenantWebService."Object ID" := Page::"TBL AWS Card";
        TenantWebService."Service Name" := 'awsTenantCard';
        TenantWebService.Published := true;
        TenantWebService.Insert();
        Observer.Observe('after', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_TenantWebService_OnePage()
    // CLAIM: an API page published in Tenant Web Service by the test: the rows of that object before and after.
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
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_TenantWebService_NormalQuery()
    // CLAIM: a Normal query published in Tenant Web Service by the test: the rows of that object before and after.
    var
        ApiWebService: Record "Api Web Service";
        TenantWebService: Record "Tenant Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Query::"TBL AWS Query Normal");
        Observer.Observe('before', Keys(ApiWebService));
        TenantWebService."Object Type" := TenantWebService."Object Type"::Query;
        TenantWebService."Object ID" := Query::"TBL AWS Query Normal";
        TenantWebService."Service Name" := 'awsTenantQuery';
        TenantWebService.Published := true;
        TenantWebService.Insert();
        Observer.Observe('after', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_TenantWebService_Codeunit()
    // CLAIM: a codeunit published in Tenant Web Service by the test: the rows of that object before and after.
    var
        ApiWebService: Record "Api Web Service";
        TenantWebService: Record "Tenant Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", Codeunit::"TBL AWS Tests");
        Observer.Observe('before', Keys(ApiWebService));
        TenantWebService."Object Type" := TenantWebService."Object Type"::Codeunit;
        TenantWebService."Object ID" := Codeunit::"TBL AWS Tests";
        TenantWebService."Service Name" := 'awsTenantCodeunit';
        TenantWebService.Published := true;
        TenantWebService.Insert();
        Observer.Observe('after', Keys(ApiWebService));
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_OnePage()
    // CLAIM: "MCP Config".CreateAPITool with an API page with one version: accepted or the error.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::"TBL AWS One Version");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_ThreeVersionsPage()
    // CLAIM: "MCP Config".CreateAPITool with an API page with APIVersion 'v2.0', 'beta', 'v1.0': accepted or the error.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::"TBL AWS Three Versions");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_BetaPage()
    // CLAIM: "MCP Config".CreateAPITool with an API page with only APIVersion 'beta': accepted or the error.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::"TBL AWS Beta");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_CardPage()
    // CLAIM: "MCP Config".CreateAPITool with a Card page: accepted or the error.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::"TBL AWS Card");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_MissingPage()
    // CLAIM: "MCP Config".CreateAPITool with the id of a page that does not exist: accepted or the error.
    begin
        Initialize();
        asserterror CreateToolThenError(83999);
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;
}
