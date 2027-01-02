// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// al-runner issue 12957: the same for an action group a page customization adds.
page 50000 "MNC AA Cust Base"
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

pagecustomization "MNC AA Cust" customizes "MNC AA Cust Base"
{
    actions
    {
        addlast(Processing)
        {
            group(NG) { ApplicationArea = All; }
        }
    }
}
