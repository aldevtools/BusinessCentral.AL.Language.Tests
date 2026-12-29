// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-api-pagetype
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PMI XA Row API (page 54505, app XApp A); ApiWebServiceNsFixtures.al, ApiWebServiceV1Fixtures.al
// local object: the page and query types, their API properties and the namespace are under test.
// Probe (al-runner issue 8259): the fields that BC 29 added to the virtual table "Api Web Service", and "MCP Config".CreateQueryAPITool.
//   On BC 29 CreateAPITool and CreateQueryAPITool read this table with the field AL Namespace; on BC 28 they read Page Metadata and Query Metadata.
//   The fields that every version has are measured in ApiWebServiceRows.al (corpus PR 2965).
// Cells: ApiWebService_<Read>_<Object>.
// Results (measured on every version that has the field or the procedure):
//   BC 29 added Object Name (22), AL Namespace (23), Insert Allowed (24), Modify Allowed (25) and Delete Allowed (26).
//   A page: each write field follows its own property (default true); Editable = false changes none of them. A query: all three are false.
//   AL Namespace is the full namespace, blank for an object without one. SetRange on it is case-sensitive.
//   An API query without APIPublisher, APIGroup and APIVersion has blank Publisher and Group and the Version beta.
//   CreateQueryAPITool accepts an API query, also without a publisher. It refuses the namespace Microsoft.API.V1 and a Normal query.
//     A missing query and the id of a page give "Query not found.". 28.5 and 29.0 answer alike.
// Not measured: an API codeunit, a read in an install or upgrade session, a session with restricted permissions.
// BC versions: 27.5, 28.5, 29.0

table 85338 "TBL AWF Row"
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

page 85339 "TBL AWF Plain"
{
    PageType = API;
    SourceTable = "TBL AWF Row";
    APIPublisher = 'awfprobe';
    APIGroup = 'awfGroup';
    APIVersion = 'v1.0';
    EntityName = 'awfPlain';
    EntitySetName = 'awfPlains';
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

page 85340 "TBL AWF No Insert"
{
    PageType = API;
    SourceTable = "TBL AWF Row";
    APIPublisher = 'awfprobe';
    APIGroup = 'awfGroup';
    APIVersion = 'v1.0';
    EntityName = 'awfNoInsert';
    EntitySetName = 'awfNoInserts';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    InsertAllowed = false;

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

page 85341 "TBL AWF No Modify"
{
    PageType = API;
    SourceTable = "TBL AWF Row";
    APIPublisher = 'awfprobe';
    APIGroup = 'awfGroup';
    APIVersion = 'v1.0';
    EntityName = 'awfNoModify';
    EntitySetName = 'awfNoModifys';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ModifyAllowed = false;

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

page 85342 "TBL AWF No Delete"
{
    PageType = API;
    SourceTable = "TBL AWF Row";
    APIPublisher = 'awfprobe';
    APIGroup = 'awfGroup';
    APIVersion = 'v1.0';
    EntityName = 'awfNoDelete';
    EntitySetName = 'awfNoDeletes';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    DeleteAllowed = false;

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

page 85343 "TBL AWF Not Editable"
{
    PageType = API;
    SourceTable = "TBL AWF Row";
    APIPublisher = 'awfprobe';
    APIGroup = 'awfGroup';
    APIVersion = 'v1.0';
    EntityName = 'awfNotEditable';
    EntitySetName = 'awfNotEditables';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Editable = false;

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

page 85344 "TBL AWF All False"
{
    PageType = API;
    SourceTable = "TBL AWF Row";
    APIPublisher = 'awfprobe';
    APIGroup = 'awfGroup';
    APIVersion = 'v1.0';
    EntityName = 'awfAllFalse';
    EntitySetName = 'awfAllFalses';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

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

query 85345 "TBL AWF Query"
{
    QueryType = API;
    APIPublisher = 'awfprobe';
    APIGroup = 'awfGroup';
    APIVersion = 'v1.0';
    EntityName = 'awfQuery';
    EntitySetName = 'awfQuerys';

    elements
    {
        dataitem(Row; "TBL AWF Row")
        {
            column(id; Id) { }
        }
    }
}

query 85346 "TBL AWF Query Normal"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "TBL AWF Row")
        {
            column(id; Id) { }
        }
    }
}

codeunit 85352 "TBL AWF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    begin
        Clear(Observer);
    end;

#if BC29PLUS // only the tests of the new fields use it
    local procedure Ids(var ApiWebService: Record "Api Web Service") Result: Text
    begin
        if ApiWebService.FindSet() then
            repeat
                Result += Format(ApiWebService."Object Type") + ':' + Format(ApiWebService."Object ID" - 85338, 0, 9) + ';';
            until ApiWebService.Next() = 0;
    end;
#endif

    // Ends with an error on purpose: asserterror rolls the configuration back.
    local procedure CreateToolThenError(PageId: Integer)
    var
        MCPConfig: Codeunit "MCP Config";
        ToolId: Guid;
    begin
        ToolId := MCPConfig.CreateAPITool(MCPConfig.CreateConfiguration('AWF probe', ''), PageId);
        Error('accepted, tool id blank=%1', IsNullGuid(ToolId));
    end;

#if BC28PLUS // 28.5 has CreateQueryAPITool, 27.5 does not
    // Ends with an error on purpose: asserterror rolls the configuration back.
    local procedure CreateQueryToolThenError(QueryId: Integer)
    var
        MCPConfig: Codeunit "MCP Config";
        ToolId: Guid;
    begin
        ToolId := MCPConfig.CreateQueryAPITool(MCPConfig.CreateConfiguration('AWF probe', ''), QueryId);
        Error('accepted, tool id blank=%1', IsNullGuid(ToolId));
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_Plain_AllAllowed()
    // CLAIM: an API page without write properties has Insert Allowed, Modify Allowed and Delete Allowed = true, its name in Object Name and a blank AL Namespace.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWF Plain");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'TBL AWF Plain');
        Observer.Expect('namespace', '');
        Observer.Expect('insert modify delete', 'Yes|Yes|Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NoInsert_OnlyInsertFalse()
    // CLAIM: an API page with InsertAllowed = false has only Insert Allowed = false.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWF No Insert");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'TBL AWF No Insert');
        Observer.Expect('namespace', '');
        Observer.Expect('insert modify delete', 'No|Yes|Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NoModify_OnlyModifyFalse()
    // CLAIM: an API page with ModifyAllowed = false has only Modify Allowed = false.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWF No Modify");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'TBL AWF No Modify');
        Observer.Expect('namespace', '');
        Observer.Expect('insert modify delete', 'Yes|No|Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NoDelete_OnlyDeleteFalse()
    // CLAIM: an API page with DeleteAllowed = false has only Delete Allowed = false.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWF No Delete");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'TBL AWF No Delete');
        Observer.Expect('namespace', '');
        Observer.Expect('insert modify delete', 'Yes|Yes|No');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NotEditable_AllAllowed()
    // CLAIM: Editable = false on an API page does not change Insert Allowed, Modify Allowed and Delete Allowed: all three are true.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWF Not Editable");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'TBL AWF Not Editable');
        Observer.Expect('namespace', '');
        Observer.Expect('insert modify delete', 'Yes|Yes|Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_AllFalse_NoneAllowed()
    // CLAIM: an API page with all four properties false has Insert Allowed, Modify Allowed and Delete Allowed = false.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWF All False");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'TBL AWF All False');
        Observer.Expect('namespace', '');
        Observer.Expect('insert modify delete', 'No|No|No');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_Query_NoneAllowed()
    // CLAIM: an API query has Insert Allowed, Modify Allowed and Delete Allowed = false.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWF Query");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'TBL AWF Query');
        Observer.Expect('namespace', '');
        Observer.Expect('insert modify delete', 'No|No|No');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NamespacePage_FullNamespace()
    // CLAIM: AL Namespace of an API page is its full namespace, and Object Name has no namespace.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::AwfProbe.Names."TBL AWF Ns Page");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'TBL AWF Ns Page');
        Observer.Expect('namespace', 'AwfProbe.Names');
        Observer.Expect('insert modify delete', 'Yes|Yes|Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NamespaceQuery_FullNamespace()
    // CLAIM: AL Namespace of an API query is its full namespace, and Object Name has no namespace.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::AwfProbe.Names."TBL AWF Ns Query");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'TBL AWF Ns Query');
        Observer.Expect('namespace', 'AwfProbe.Names');
        Observer.Expect('insert modify delete', 'No|No|No');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_OtherAppPage_SameAsOwnApp()
    // CLAIM: an API page of another app has its name, a blank AL Namespace and all three write fields true.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"LT PMI XA Row API");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'LT PMI XA Row API');
        Observer.Expect('namespace', '');
        Observer.Expect('insert modify delete', 'Yes|Yes|Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_MicrosoftQuery_FullNamespace()
    // CLAIM: Microsoft's API query 5480 has its object name and its full namespace, and all three write fields are false.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::Microsoft.Sales.Customer."Customer Sales Entity");
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('name', ApiWebService."Object Name");
        Observer.Observe('namespace', ApiWebService."AL Namespace");
        Observer.Observe('insert modify delete', Format(ApiWebService."Insert Allowed") + '|' + Format(ApiWebService."Modify Allowed") + '|' + Format(ApiWebService."Delete Allowed"));
        Observer.Expect('find', 'Yes');
        Observer.Expect('name', 'Customer Sales Entity');
        Observer.Expect('namespace', 'Microsoft.Sales.Customer');
        Observer.Expect('insert modify delete', 'No|No|No');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure ApiWebService_MicrosoftQuery_Row_BlankPublisherAndGroup()
    // CLAIM: Microsoft's API query 5480 without APIPublisher, APIGroup and APIVersion has one row: Publisher and Group are blank, Version is beta and Published is true.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::Microsoft.Sales.Customer."Customer Sales Entity");
        Observer.Observe('count', Format(ApiWebService.Count()));
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('row', ApiWebService."Service Name" + '|' + Format(ApiWebService.Published) + '|' + ApiWebService.Publisher + '|' + ApiWebService.Group + '|' + ApiWebService.Version);
        Observer.Expect('count', '1');
        Observer.Expect('find', 'Yes');
        Observer.Expect('row', 'customerSales|Yes|||beta');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_FieldList_EightOrThirteenFields()
    // CLAIM: the table has 8 fields before BC 29 and 13 from BC 29; Published (12) comes after Package ID (21) in the field order.
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Fields: Text;
        i: Integer;
    begin
        Initialize();
        RecRef.Open(Database::"Api Web Service");
        for i := 1 to RecRef.FieldCount() do begin
            FldRef := RecRef.FieldIndex(i);
            Fields += Format(FldRef.Number()) + ':' + FldRef.Name() + ':' + Format(FldRef.Type()) + ';';
        end;
        Observer.Observe('fields', Fields);
#if BC29PLUS // BC 29 answers differently
        Observer.Expect('fields', '3:Object Type:Option;6:Object ID:Integer;9:Service Name:Text;14:Publisher:Text;15:Group:Text;18:Version:Text;21:Package ID:GUID;12:Published:Boolean;22:Object Name:Text;23:AL Namespace:Text;24:Insert Allowed:Boolean;25:Modify Allowed:Boolean;26:Delete Allowed:Boolean;');
#else
        Observer.Expect('fields', '3:Object Type:Option;6:Object ID:Integer;9:Service Name:Text;14:Publisher:Text;15:Group:Text;18:Version:Text;21:Package ID:GUID;12:Published:Boolean;');
#endif
        Observer.Verify();
    end;

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_SetRange_ALNamespace_CaseSensitive()
    // CLAIM: SetRange on AL Namespace is case-sensitive, a blank value finds the objects without a namespace, and a not-equal filter works.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetFilter("Object Name", 'TBL AWF Plain|TBL AWF No Insert|TBL AWF No Modify|TBL AWF No Delete|TBL AWF Not Editable|TBL AWF All False|TBL AWF Query|TBL AWF Ns Page|TBL AWF Ns Query|TBL AWF V1 Page|TBL AWF V1 Query');
        ApiWebService.SetRange(Publisher, 'awfprobe');
        ApiWebService.SetRange("AL Namespace", 'AwfProbe.Names');
        Observer.Observe('same', Ids(ApiWebService));
        ApiWebService.SetRange("AL Namespace", 'AWFPROBE.NAMES');
        Observer.Observe('other case', Ids(ApiWebService));
        ApiWebService.SetRange("AL Namespace", '');
        Observer.Observe('blank', Ids(ApiWebService));
        ApiWebService.SetFilter("AL Namespace", '<>%1', 'Microsoft.API.V1');
        Observer.Observe('not V1', Ids(ApiWebService));
        Observer.Expect('same', 'Page:9;Query:10;');
        Observer.Expect('other case', '');
        Observer.Expect('blank', 'Page:1;Page:2;Page:3;Page:4;Page:5;Page:6;Query:7;');
        Observer.Expect('not V1', 'Page:1;Page:2;Page:3;Page:4;Page:5;Page:6;Page:9;Query:7;Query:10;');
        Observer.Verify();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_SetRange_WriteFields_FindsPagesAndQueries()
    // CLAIM: SetRange on a write field = false finds the pages with that property false and every API query.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetFilter("Object Name", 'TBL AWF Plain|TBL AWF No Insert|TBL AWF No Modify|TBL AWF No Delete|TBL AWF Not Editable|TBL AWF All False|TBL AWF Query|TBL AWF Ns Page|TBL AWF Ns Query|TBL AWF V1 Page|TBL AWF V1 Query');
        ApiWebService.SetRange(Publisher, 'awfprobe');
        ApiWebService.SetRange("Insert Allowed", false);
        Observer.Observe('insert false', Ids(ApiWebService));
        ApiWebService.SetRange("Insert Allowed");
        ApiWebService.SetRange("Modify Allowed", false);
        Observer.Observe('modify false', Ids(ApiWebService));
        ApiWebService.SetRange("Modify Allowed");
        ApiWebService.SetRange("Delete Allowed", false);
        Observer.Observe('delete false', Ids(ApiWebService));
        ApiWebService.SetRange("Delete Allowed");
        Observer.Expect('insert false', 'Page:2;Page:6;Query:7;Query:10;Query:12;');
        Observer.Expect('modify false', 'Page:3;Page:6;Query:7;Query:10;Query:12;');
        Observer.Expect('delete false', 'Page:4;Page:6;Query:7;Query:10;Query:12;');
        Observer.Verify();
    end;
#endif

#if BC28PLUS // 28.5 has CreateQueryAPITool, 27.5 does not
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_Query_Accepted()
    // CLAIM: "MCP Config".CreateQueryAPITool accepts an API query and returns an id.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::"TBL AWF Query");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'accepted, tool id blank=No');
        Observer.Verify();
    end;
#endif

#if BC28PLUS // 28.5 has CreateQueryAPITool, 27.5 does not
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_NamespaceQuery_Accepted()
    // CLAIM: "MCP Config".CreateQueryAPITool accepts an API query in a namespace and returns an id.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::AwfProbe.Names."TBL AWF Ns Query");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'accepted, tool id blank=No');
        Observer.Verify();
    end;
#endif

#if BC28PLUS // 28.5 has CreateQueryAPITool, 27.5 does not
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_V1NamespaceQuery_Refused()
    // CLAIM: "MCP Config".CreateQueryAPITool refuses an API query in the namespace Microsoft.API.V1.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::Microsoft.API.V1."TBL AWF V1 Query");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'Only API v2.0 objects are supported.');
        Observer.Verify();
    end;
#endif

#if BC28PLUS // 28.5 has CreateQueryAPITool, 27.5 does not
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_MicrosoftQuery_Accepted()
    // CLAIM: "MCP Config".CreateQueryAPITool accepts Microsoft's API query 5480 and returns an id.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::Microsoft.Sales.Customer."Customer Sales Entity");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'accepted, tool id blank=No');
        Observer.Verify();
    end;
#endif

#if BC28PLUS // 28.5 has CreateQueryAPITool, 27.5 does not
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_NormalQuery_Refused()
    // CLAIM: "MCP Config".CreateQueryAPITool refuses a Normal query.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::"TBL AWF Query Normal");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'Only API queries are supported.');
        Observer.Verify();
    end;
#endif

#if BC28PLUS // 28.5 has CreateQueryAPITool, 27.5 does not
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_MissingQuery_NotFound()
    // CLAIM: "MCP Config".CreateQueryAPITool with the id of a query that does not exist raises "Query not found.".
    begin
        Initialize();
        asserterror CreateQueryToolThenError(85357);
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'Query not found.');
        Observer.Verify();
    end;
#endif

#if BC28PLUS // 28.5 has CreateQueryAPITool, 27.5 does not
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_PageId_NotFound()
    // CLAIM: "MCP Config".CreateQueryAPITool with the id of an API page raises "Query not found.".
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Page::"TBL AWF Plain");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'Query not found.');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_NamespacePage_Accepted()
    // CLAIM: "MCP Config".CreateAPITool accepts an API page in a namespace and returns an id.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::AwfProbe.Names."TBL AWF Ns Page");
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'accepted, tool id blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_V1NamespacePage_Refused()
    // CLAIM: "MCP Config".CreateAPITool refuses an API page in the namespace Microsoft.API.V1; the text of BC 27 differs from BC 28 and BC 29.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::Microsoft.API.V1."TBL AWF V1 Page");
        Observer.Observe('result', GetLastErrorText());
#if BC28PLUS // BC 27 answers differently
        Observer.Expect('result', 'This API page is not available for MCP configuration.');
#else
        Observer.Expect('result', 'Only API v2.0 pages are supported.');
#endif
        Observer.Verify();
    end;
}
