// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'applicationarea' cannot be used in this context
// al-runner issue 12957: ApplicationArea on an action group is AL0124: nested, empty, in any letter case and with any value.
page 50000 "MNC AA Group Card"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            group(G1)
            {
                ApplicationArea = All;
                group(G2)
                {
                    ApplicationArea = All;
                    action(A1) { trigger OnAction() begin end; }
                }
            }
            group(G3)
            {
                ApplicationArea = All;
            }
            group(G4)
            {
                applicationarea = Basic, Suite;
            }
            group(G5)
            {
                ApplicationArea = NoSuchName + 1;
            }
        }
        area(Promoted)
        {
            group(G6)
            {
                ApplicationArea = All;
            }
        }
    }
}

page 50001 "MNC AA Group RoleCenter"
{
    PageType = RoleCenter;

    actions
    {
        area(Sections)
        {
            group(G1)
            {
                ApplicationArea = All;
                action(A1) { trigger OnAction() begin end; }
            }
        }
        area(Embedding)
        {
            group(G2)
            {
                ApplicationArea = All;
                action(A2) { trigger OnAction() begin end; }
            }
        }
    }
}
