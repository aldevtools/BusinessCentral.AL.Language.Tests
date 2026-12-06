// @expect AL0537 | Declaring views is only supported on pages of type List.
// A page customization of a Card page adds a view with addlast: AL0537 at its views keyword.
table 54026 "MNC PM T"
{
    fields
    {
        field(1; No; Code[20]) { }
        field(2; Amount; Decimal) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

page 54028 "MNC PM P"
{
    PageType = Card;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC" customizes "MNC PM P"
{
    views
    {
        addlast
        {
            view(C1)
            {
                Filters = where(Amount = filter(> 0));
            }
        }
    }
}
