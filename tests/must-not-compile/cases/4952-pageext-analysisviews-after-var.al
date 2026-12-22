// @from 29
// @expect AL0926 | The 'analysisviews' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose analysisviews section comes right after its var section (al-runner issue 10466): AL0926 at analysisviews.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4953.
table 58792 "MNC SO4952 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58793 "MNC SO4952 P"
{
    PageType = List;
    SourceTable = "MNC SO4952 T";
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

pageextension 58794 "MNC SO4952 X" extends "MNC SO4952 P"
{
    var
        X: Integer;

    analysisviews
    {
    }
}
