// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// A page whose PageType is card or WORKSHEET declares a view, and a page extension of the card page adds one: AL0537 at each views keyword; the page whose PageType is LIST declares a view and compiles (the type in lower and upper case).
table 54026 "MNC PM T"
{
    fields
    {
        field(1; No; Code[20]) { }
        field(2; Amount; Decimal) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

page 54052 "MNC PM P0"
{
    PageType = card;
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

    views
    {
        view(V1)
        {
            Filters = where(Amount = filter(> 0));
        }
    }
}

page 54053 "MNC PM P1"
{
    PageType = WORKSHEET;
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

    views
    {
        view(V1)
        {
            Filters = where(Amount = filter(> 0));
        }
    }
}

page 54054 "MNC PM P2"
{
    PageType = LIST;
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

    views
    {
        view(V1)
        {
            Filters = where(Amount = filter(> 0));
        }
    }
}

pageextension 54224 "MNC PM PE0" extends "MNC PM P0"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}
