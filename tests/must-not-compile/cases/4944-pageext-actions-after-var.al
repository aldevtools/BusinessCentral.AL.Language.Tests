// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose actions section comes right after its var section (al-runner issue 10466): AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4945.
table 58768 "MNC SO4944 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58769 "MNC SO4944 P"
{
    PageType = List;
    SourceTable = "MNC SO4944 T";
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

pageextension 58770 "MNC SO4944 X" extends "MNC SO4944 P"
{
    var
        X: Integer;

    actions
    {
        addlast(Processing)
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
