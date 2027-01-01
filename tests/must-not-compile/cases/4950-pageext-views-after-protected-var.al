// @from 29
// @expect AL0926 | The 'views' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose views section comes right after its protected var section (al-runner issue 10466): AL0926 at views.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4951.
table 58786 "MNC SO4950 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58787 "MNC SO4950 P"
{
    PageType = List;
    SourceTable = "MNC SO4950 T";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
            }
        }
    }
}

pageextension 58788 "MNC SO4950 X" extends "MNC SO4950 P"
{
    protected var
        X: Integer;

    views
    {
        addlast
        {
            view(Big)
            {
                Caption = 'Big';
            }
        }
    }
}
