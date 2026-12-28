// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-obsoletestate-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: the ObsoleteState of an API page and an API query is under test.
// Probe (al-runner issue 8259): whether the virtual table "Api Web Service" lists an API page and an API query that have
//   ObsoleteState = Pending.
// Cells: ApiWebService_ObsoletePending_<Object>.
// Results: both have one row with the same values as an object without ObsoleteState.
// Not measured: ObsoleteState = Removed, which does not compile on a page or a query (AL0169).
table 95300 "TBL AWO Row"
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

page 95300 "TBL AWO Pending"
{
    PageType = API;
    SourceTable = "TBL AWO Row";
    APIPublisher = 'awoProbe';
    APIGroup = 'awoGroup';
    APIVersion = 'v1.0';
    EntityName = 'awoPending';
    EntitySetName = 'awoPendings';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ObsoleteState = Pending;
    ObsoleteReason = 'probe';
    ObsoleteTag = '1.0';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { }
            }
        }
    }
}

query 95300 "TBL AWO Query Pending"
{
    QueryType = API;
    APIPublisher = 'awoProbe';
    APIGroup = 'awoGroup';
    APIVersion = 'v1.0';
    EntityName = 'awoQueryPending';
    EntitySetName = 'awoQueryPendings';
    ObsoleteState = Pending;
    ObsoleteReason = 'probe';
    ObsoleteTag = '1.0';

    elements
    {
        dataitem(Row; "TBL AWO Row")
        {
            column(id; Id) { }
        }
    }
}

codeunit 95308 "TBL AWO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ApiWebService_ObsoletePending_Page()
    // CLAIM: an API page with ObsoleteState = Pending has one published row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Clear(Observer);
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Page);
        ApiWebService.SetRange("Object ID", Page::"TBL AWO Pending");
        Observer.Observe('count', Format(ApiWebService.Count()));
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('row', ApiWebService."Service Name" + '|' + Format(ApiWebService.Published) + '|' + ApiWebService.Publisher + '|' + ApiWebService.Group + '|' + ApiWebService.Version);
        Observer.Expect('count', '1');
        Observer.Expect('find', 'Yes');
        Observer.Expect('row', 'awoPendings|Yes|awoProbe|awoGroup|v1.0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiWebService_ObsoletePending_Query()
    // CLAIM: an API query with ObsoleteState = Pending has one published row.
    var
        ApiWebService: Record "Api Web Service";
    begin
        Clear(Observer);
        ApiWebService.SetRange("Object Type", ApiWebService."Object Type"::Query);
        ApiWebService.SetRange("Object ID", Query::"TBL AWO Query Pending");
        Observer.Observe('count', Format(ApiWebService.Count()));
        Observer.Observe('find', Format(ApiWebService.FindFirst()));
        Observer.Observe('row', ApiWebService."Service Name" + '|' + Format(ApiWebService.Published) + '|' + ApiWebService.Publisher + '|' + ApiWebService.Group + '|' + ApiWebService.Version);
        Observer.Expect('count', '1');
        Observer.Expect('find', 'Yes');
        Observer.Expect('row', 'awoQueryPendings|Yes|awoProbe|awoGroup|v1.0');
        Observer.Verify();
    end;
}
