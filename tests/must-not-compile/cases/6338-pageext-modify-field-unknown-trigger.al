// @expect AL0162 | 'OnValidate' is not a valid trigger
// A modify of a field control in a page extension does not take OnValidate.
table 59613 "MNC TN Table 6338"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 59614 "MNC TN Page 6338"
{
    SourceTable = "MNC TN Table 6338";
    layout { area(Content) { group(Grp) { field(Fld; Rec.Id) { ApplicationArea = All; } } } }
}

pageextension 59615 "MNC TN Page Ext 6338" extends "MNC TN Page 6338"
{
    layout
    {
        modify(Fld)
        {
            trigger OnValidate()
            begin
            end;
        }
    }
}
