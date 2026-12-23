// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose actions section comes right after its var section (al-runner issue 10466): AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4933.
table 58740 "MNC SO4932 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58741 "MNC SO4932 X"
{
    PageType = List;
    SourceTable = "MNC SO4932 T";
    var
        X: Integer;

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                begin
                end;
            }
        }
    }
}
