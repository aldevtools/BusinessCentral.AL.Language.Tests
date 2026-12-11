// @from 29
// @expect AL0926 | The 'views' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose views section comes right after its var section (al-runner issue 10466): AL0926 at views.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4949.
table 58780 "MNC SO4948 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58781 "MNC SO4948 P"
{
    PageType = List;
    SourceTable = "MNC SO4948 T";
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

pageextension 58782 "MNC SO4948 X" extends "MNC SO4948 P"
{
    var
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
