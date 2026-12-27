// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose layout section comes right after its protected var section (al-runner issue 10466): AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4931.
table 58736 "MNC SO4930 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58737 "MNC SO4930 X"
{
    PageType = List;
    SourceTable = "MNC SO4930 T";
    protected var
        X: Integer;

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
