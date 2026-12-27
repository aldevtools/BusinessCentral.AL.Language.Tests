// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with layout, then a procedure, then actions: AL0926 at actions; the layout before the procedure is in place.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4790.
table 56420 "MNC SO4210 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56421 "MNC SO4210 P"
{
    PageType = List;
    SourceTable = "MNC SO4210 T";
    ApplicationArea = All;
    UsageCategory = Lists;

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
    procedure P()
    begin
    end;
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
