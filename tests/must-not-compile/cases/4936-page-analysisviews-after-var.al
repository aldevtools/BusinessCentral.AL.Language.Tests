// @from 29
// @expect AL0926 | The 'analysisviews' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose analysisviews section comes right after its var section (al-runner issue 10466): AL0926 at analysisviews.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4937.
table 58748 "MNC SO4936 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58749 "MNC SO4936 X"
{
    PageType = List;
    SourceTable = "MNC SO4936 T";
    var
        X: Integer;

    analysisviews
    {
    }
}
