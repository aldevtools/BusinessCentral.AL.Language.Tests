// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// al-runner issue 12957: ApplicationArea on an action area is AL0124, one diagnostic per property, for every area kind.
page 50000 "MNC AA Area Card"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            ApplicationArea = All;
            action(AProcessing) { trigger OnAction() begin end; }
        }
        area(Creation)
        {
            ApplicationArea = All;
            action(ACreation) { trigger OnAction() begin end; }
        }
        area(Navigation)
        {
            ApplicationArea = All;
            action(ANavigation) { trigger OnAction() begin end; }
        }
        area(Reporting)
        {
            ApplicationArea = All;
            action(AReporting) { trigger OnAction() begin end; }
        }
        area(Promoted)
        {
            ApplicationArea = All;
        }
    }
}

page 50001 "MNC AA Area RoleCenter"
{
    PageType = RoleCenter;

    actions
    {
        area(Sections)
        {
            ApplicationArea = All;
        }
        area(Embedding)
        {
            ApplicationArea = All;
        }
        area(Creation)
        {
            ApplicationArea = All;
        }
    }
}

page 50002 "MNC AA Area Prompt"
{
    PageType = PromptDialog;

    actions
    {
        area(SystemActions)
        {
            ApplicationArea = All;
        }
        area(Prompt)
        {
            ApplicationArea = All;
        }
        area(PromptGuide)
        {
            ApplicationArea = All;
        }
    }
}
