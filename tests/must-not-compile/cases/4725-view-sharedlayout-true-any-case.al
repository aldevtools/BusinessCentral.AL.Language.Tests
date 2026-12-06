// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// A view with a layout and `sharedlayout = TRUE`: the property name and its value are not case-sensitive, so this is AL0577 like
// `SharedLayout = true` (4721).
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
            sharedlayout = TRUE;
            layout
            {
                modify(Amount) { Visible = false; }
            }
        }
    }
}
