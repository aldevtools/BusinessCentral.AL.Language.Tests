// @from 29
// @expect AL0926 | The 'views' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose views section comes right after its protected var section (al-runner issue 10466): AL0926 at views.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4935.
table 58744 "MNC SO4934 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58745 "MNC SO4934 X"
{
    PageType = List;
    SourceTable = "MNC SO4934 T";
    protected var
        X: Integer;

    views
    {
        view(Big)
        {
            Caption = 'Big';
            Filters = where(Id = filter(> 10));
        }
    }
}
