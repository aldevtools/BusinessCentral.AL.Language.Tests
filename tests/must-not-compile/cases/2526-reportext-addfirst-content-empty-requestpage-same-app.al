// @expect AL0270 | The control 'Content' is not found in the target 'RequestOptionsPage'
// A reportextension does addfirst(Content) on the request page of a report IN THE SAME APP whose request page declares an empty
// `layout { }` (no Content area). The same extension compiles when the report comes from another app (positive test: tests/al-language/objects/report/
// properties/savevalues/Y42ReportExtRequestPage.al). The addlast(Content) form is case 2525.
report 50000 "MNC Y42 Empty Rp"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
        }

        actions
        {
        }
    }
}

reportextension 50001 "MNC Y42 Empty Rp Ext" extends "MNC Y42 Empty Rp"
{
    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(G) { field(FlagCtl; Flag) { ApplicationArea = All; } }
            }
        }
    }

    var
        Flag: Boolean;
}
