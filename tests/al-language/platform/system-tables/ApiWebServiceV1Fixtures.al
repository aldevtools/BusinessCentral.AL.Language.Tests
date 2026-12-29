// Scope: in-scope
// Fixtures used: none (read by ApiWebServiceNewFields.al; a namespace holds for a whole file, so these objects have a file of their own)
// local object: the page and query types, their API properties and the namespace are under test.
// BC versions: 27.5, 28.5, 29.0

namespace Microsoft.API.V1;

page 85349 "TBL AWF V1 Page"
{
    PageType = API;
    SourceTable = "TBL AWF Row";
    APIPublisher = 'awfprobe';
    APIGroup = 'awfGroup';
    APIVersion = 'v1.0';
    EntityName = 'awfV1Page';
    EntitySetName = 'awfV1Pages';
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

query 85350 "TBL AWF V1 Query"
{
    QueryType = API;
    APIPublisher = 'awfprobe';
    APIGroup = 'awfGroup';
    APIVersion = 'v1.0';
    EntityName = 'awfV1Query';
    EntitySetName = 'awfV1Querys';

    elements
    {
        dataitem(Row; "TBL AWF Row")
        {
            column(id; Id) { }
        }
    }
}
