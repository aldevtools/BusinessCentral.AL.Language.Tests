// @expect AL0577 | The view 'E1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// A page extension of a List page adds, with addbefore, a view that changes the layout without SharedLayout: AL0577 at its layout.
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
    PageType = List;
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

pageextension 54029 "MNC PM PE" extends "MNC PM P"
{
    views
    {
        addbefore(V1)
        {
            view(E1)
            {
                layout
                {
                    modify(Amount) { Visible = false; }
                }
            }
        }
    }
}
