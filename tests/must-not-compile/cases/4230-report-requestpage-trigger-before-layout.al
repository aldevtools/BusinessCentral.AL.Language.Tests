// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0926 | The 'actions' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report request page whose OnOpenPage trigger comes before layout and actions: AL0926 at both.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56464 "MNC SO4230 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

report 56465 "MNC SO4230 R"
{
    ProcessingOnly = true;
    Extensible = true;
    dataset
    {
        dataitem(Row; "MNC SO4230 T")
        {
            column(Id; Id) { }
        }
    }
    requestpage
    {
        trigger OnOpenPage()
        begin
        end;
        layout
        {
            area(Content)
            {
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
}
