// @expect AL0533 | The view 'V1' is not found in the target 'MNC PM P'
// @expect AL0537 | Declaring views is only supported on pages of type List.
// A page extension of a Card page adds a view with addbefore: AL0537 at the extension's views keyword, and AL0533 at the anchor, a view the Card page cannot have.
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

pageextension 54029 "MNC PM PE" extends "MNC PM P"
{
    views
    {
        addbefore(V1)
        {
            view(E1)
            {
                Filters = where(Amount = filter(> 0));
            }
        }
    }
}
