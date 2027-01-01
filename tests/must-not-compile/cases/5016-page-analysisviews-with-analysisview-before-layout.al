// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose analysisviews section, with an analysisview in it, comes before its layout section (al-runner issue 10466): AL0926 at layout, as 4204 gives with the section empty.
// BC 29's compiler (AL 18.0) gives this; BC 28: case 5015; BC 27: case 5014.
table 58932 "MNC SO5016 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58933 "MNC SO5016 P"
{
    PageType = List;
    SourceTable = "MNC SO5016 T";

    analysisviews
    {
        analysisview(V)
        {
            Caption = 'V';
        }
    }
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
        }
    }
}
