// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-api-pagetype
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PMI XA Row API (page 54505, app XApp A); ApiWebServiceNsFixtures.al, ApiWebServiceV1Fixtures.al
// local object: the page and query types, their API properties and the namespace are under test.
// Probe (al-runner issue 8259): the fields that BC 29 added to the virtual table "Api Web Service", and "MCP Config".CreateQueryAPITool.
//   On BC 29 CreateAPITool and CreateQueryAPITool read this table with the field AL Namespace; on BC 28 they read Page Metadata and Query Metadata.
//   The fields that every version has are measured in ApiWebServiceRows.al (corpus PR 2965).
// Cells: ApiWebService_<Read>_<Object>.
// Results: still measuring; every test ends with Observer.Finish, so it fails and prints what BC answers.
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

#if BC28PLUS // CreateQueryAPITool exists from BC 28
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
    procedure ApiWebService_NewFields_Plain()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API page without write properties.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NoInsert()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API page with InsertAllowed = false.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NoModify()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API page with ModifyAllowed = false.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NoDelete()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API page with DeleteAllowed = false.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NotEditable()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API page with only Editable = false.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_AllFalse()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API page with all four properties false.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_Query()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API query.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NamespacePage()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API page in a namespace.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_NamespaceQuery()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API query in a namespace.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_OtherAppPage()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of an API page of another app.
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
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_NewFields_MicrosoftQuery()
    // CLAIM: Object Name, AL Namespace, Insert Allowed, Modify Allowed and Delete Allowed of Microsoft's API query 5480, which has a namespace and no APIPublisher.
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
        Observer.Finish();
    end;
#endif

    [Test]
    procedure ApiWebService_MicrosoftQuery_Row()
    // CLAIM: the fields that every version has, of Microsoft's API query 5480 without APIPublisher, APIGroup and APIVersion.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::Microsoft.Sales.Customer."Customer Sales Entity");
        Observer.Observe('count', Format(ApiWebService.Count()));
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('row', ApiWebService."Service Name" + '|' + Format(ApiWebService.Published) + '|' + ApiWebService.Publisher + '|' + ApiWebService.Group + '|' + ApiWebService.Version);
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_FieldList()
    // CLAIM: number, name and type of every field through RecordRef.FieldIndex.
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
        Observer.Finish();
    end;

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_SetRange_ALNamespace()
    // CLAIM: SetRange and SetFilter on AL Namespace over the objects of the probe.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", 85338, 85352);
        ApiWebService.SetRange(Publisher, 'awfprobe');
        ApiWebService.SetRange("AL Namespace", 'AwfProbe.Names');
        Observer.Observe('same', Ids(ApiWebService));
        ApiWebService.SetRange("AL Namespace", 'AWFPROBE.NAMES');
        Observer.Observe('other case', Ids(ApiWebService));
        ApiWebService.SetRange("AL Namespace", '');
        Observer.Observe('blank', Ids(ApiWebService));
        ApiWebService.SetFilter("AL Namespace", '<>%1', 'Microsoft.API.V1');
        Observer.Observe('not V1', Ids(ApiWebService));
        Observer.Finish();
    end;
#endif

#if BC29PLUS // these fields exist from BC 29
    [Test]
    procedure ApiWebService_SetRange_WriteFields()
    // CLAIM: SetRange on Insert Allowed, Modify Allowed and Delete Allowed over the objects of the probe.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Initialize();
        ApiWebService.SetRange("Object ID", 85338, 85352);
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
        Observer.Finish();
    end;
#endif

#if BC28PLUS // CreateQueryAPITool exists from BC 28
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_Query()
    // CLAIM: "MCP Config".CreateQueryAPITool with an API query: accepted or the error.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::"TBL AWF Query");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;
#endif

#if BC28PLUS // CreateQueryAPITool exists from BC 28
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_NamespaceQuery()
    // CLAIM: "MCP Config".CreateQueryAPITool with an API query in a namespace: accepted or the error.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::AwfProbe.Names."TBL AWF Ns Query");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;
#endif

#if BC28PLUS // CreateQueryAPITool exists from BC 28
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_V1NamespaceQuery()
    // CLAIM: "MCP Config".CreateQueryAPITool with an API query in the namespace Microsoft.API.V1: accepted or the error.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::Microsoft.API.V1."TBL AWF V1 Query");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;
#endif

#if BC28PLUS // CreateQueryAPITool exists from BC 28
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_MicrosoftQuery()
    // CLAIM: "MCP Config".CreateQueryAPITool with Microsoft's API query 5480: accepted or the error.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::Microsoft.Sales.Customer."Customer Sales Entity");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;
#endif

#if BC28PLUS // CreateQueryAPITool exists from BC 28
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_NormalQuery()
    // CLAIM: "MCP Config".CreateQueryAPITool with a Normal query: accepted or the error.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Query::"TBL AWF Query Normal");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;
#endif

#if BC28PLUS // CreateQueryAPITool exists from BC 28
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_MissingQuery()
    // CLAIM: "MCP Config".CreateQueryAPITool with the id of a query that does not exist: accepted or the error.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(85357);
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;
#endif

#if BC28PLUS // CreateQueryAPITool exists from BC 28
    [Test]
    procedure ApiWebService_McpConfig_CreateQueryAPITool_PageId()
    // CLAIM: "MCP Config".CreateQueryAPITool with the id of an API page: accepted or the error.
    begin
        Initialize();
        asserterror CreateQueryToolThenError(Page::"TBL AWF Plain");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;
#endif

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_NamespacePage()
    // CLAIM: "MCP Config".CreateAPITool with an API page in a namespace: accepted or the error.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::AwfProbe.Names."TBL AWF Ns Page");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;

    [Test]
    procedure ApiWebService_McpConfig_CreateAPITool_V1NamespacePage()
    // CLAIM: "MCP Config".CreateAPITool with an API page in the namespace Microsoft.API.V1: accepted or the error.
    begin
        Initialize();
        asserterror CreateToolThenError(Page::Microsoft.API.V1."TBL AWF V1 Page");
        Observer.Observe('result', GetLastErrorText());
        Observer.Finish();
    end;
}
