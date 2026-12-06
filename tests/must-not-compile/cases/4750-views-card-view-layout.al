// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// A Card page declares a view that changes the layout without SharedLayout: AL0537 at views and AL0577 at the layout.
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(Amount) { Visible = false; }
            }
        }
    }
}
