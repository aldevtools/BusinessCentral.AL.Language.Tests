// @expect AL0162 | 'OnNothing' is not a valid trigger
// A trigger name that no page has, in the request page of a reportextension.
// OnInit is pinned there by 5410, OnFindRecord and OnNextRecord by 0948 and 0949.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
table 57730 "MNC RPT Table 6328"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 57731 "MNC RPT Report 6328"
{
    dataset { dataitem(T; "MNC RPT Table 6328") { column(Id; Id) { } } }
    requestpage
    {
        SourceTable = "MNC RPT Table 6328";
        layout { area(Content) { field(Fld; Rec.Name) { ApplicationArea = All; } } }
    }
}

reportextension 57732 "MNC RPT Report Ext 6328" extends "MNC RPT Report 6328"
{
    requestpage
    {
        trigger OnNothing()
        begin
        end;
    }
}
