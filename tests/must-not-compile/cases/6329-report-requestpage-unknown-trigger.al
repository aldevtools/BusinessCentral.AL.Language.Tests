// @expect AL0162 | 'OnNothing' is not a valid trigger
// A trigger name that no page has, in the request page of a report.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages-for-reports
table 57733 "MNC RPT Table 6329"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 57734 "MNC RPT Report 6329"
{
    dataset { dataitem(T; "MNC RPT Table 6329") { column(Id; Id) { } } }
    requestpage
    {
        SourceTable = "MNC RPT Table 6329";
        layout { area(Content) { field(Fld; Rec.Name) { ApplicationArea = All; } } }
        trigger OnNothing()
        begin
        end;
    }
}
