// @from 29
// @expect AL0926 | The 'analysisviews' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose analysisviews section comes right after its protected var section (al-runner issue 10466): AL0926 at analysisviews.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4955.
table 58798 "MNC SO4954 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58799 "MNC SO4954 P"
{
    PageType = List;
    SourceTable = "MNC SO4954 T";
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

pageextension 58800 "MNC SO4954 X" extends "MNC SO4954 P"
{
    protected var
        X: Integer;

    analysisviews
    {
    }
}
