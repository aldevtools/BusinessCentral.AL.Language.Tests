// @expect AL0537 | Declaring views is only supported on pages of type List.
// A page extension of a Card page has an empty addlast block in views: AL0537 (any block counts, not only a view).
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
            repeater(R)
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
        addlast
        {
        }
    }
}
