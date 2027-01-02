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
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// al-runner issue 12957: the same for the action groups, separators and actionrefs a page extension adds, with each add block.
page 50000 "MNC AA Ext Base"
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
        }
        area(Promoted) { }
    }
}

pageextension 50000 "MNC AA Ext" extends "MNC AA Ext Base"
{
    actions
    {
        addfirst(Processing)
        {
            group(NG1) { ApplicationArea = All; action(NA1) { } }
        }
        addlast(Processing)
        {
            group(NG2) { ApplicationArea = All; action(NA2) { } }
        }
        addfirst(BG)
        {
            group(NG3) { ApplicationArea = All; action(NA3) { } }
        }
        addlast(BG)
        {
            group(NG4) { ApplicationArea = All; action(NA4) { } }
        }
        addbefore(BG)
        {
            group(NG5) { ApplicationArea = All; action(NA5) { } }
        }
        addafter(BG)
        {
            group(NG6) { ApplicationArea = All; action(NA6) { } }
        }
        addbefore(BA)
        {
            group(NG7) { ApplicationArea = All; action(NA7) { } }
        }
        addafter(BA)
        {
            group(NG8) { ApplicationArea = All; action(NA8) { } }
        }
        addlast(Processing)
        {
            group(Outer) { group(Inner) { ApplicationArea = All; action(NB) { } } }
            separator(NS) { ApplicationArea = All; }
        }
        addlast(Promoted)
        {
            group(NP) { ApplicationArea = All; actionref(NR1; BA) { } }
            actionref(NR2; BA) { ApplicationArea = All; }
        }
    }
}
