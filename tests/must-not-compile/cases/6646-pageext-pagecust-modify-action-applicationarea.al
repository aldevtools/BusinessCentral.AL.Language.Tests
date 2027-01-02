// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// al-runner issue 12957: the same for a modify of an action group, separator or actionref. The compilers report these only
// when the file has no other error, so they have a case of their own.
page 50000 "MNC AA Mod Base"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            group(BG)
            {
                action(BA) { }
            }
            separator(BS) { }
        }
        area(Promoted)
        {
            actionref(BR; BA) { }
        }
    }
}

pageextension 50000 "MNC AA Mod Ext" extends "MNC AA Mod Base"
{
    actions
    {
        modify(BG) { ApplicationArea = All; }
        modify(BS) { ApplicationArea = All; }
        modify(BR) { ApplicationArea = All; }
    }
}

page 50001 "MNC AA Mod Cust Base"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            group(BG)
            {
                action(BA) { }
            }
            separator(BS) { }
        }
        area(Promoted)
        {
            actionref(BR; BA) { }
        }
    }
}

pagecustomization "MNC AA Mod Cust" customizes "MNC AA Mod Cust Base"
{
    actions
    {
        modify(BG) { ApplicationArea = All; }
        modify(BS) { ApplicationArea = All; }
        modify(BR) { ApplicationArea = All; }
    }
}
