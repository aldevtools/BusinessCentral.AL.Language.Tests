// @expect AL0162 | 'OnNothing' is not a valid trigger
// A trigger name that no page has, in the request page of an XMLport.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
table 57735 "MNC RPT Table 6330"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 57736 "MNC RPT XmlPort 6330"
{
    schema { textelement(Root) { } }
    requestpage
    {
        SourceTable = "MNC RPT Table 6330";
        layout { area(Content) { field(Fld; Rec.Name) { ApplicationArea = All; } } }
        trigger OnNothing()
        begin
        end;
    }
}
