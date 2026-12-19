// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// A page customization adds a view that changes the layout without SharedLayout: AL0577 at its layout.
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
}

pagecustomization "MNC PM PC" customizes "MNC PM P"
{
    views
    {
        addfirst
        {
            view(C1)
            {
                layout
                {
                    modify(Amount) { Visible = false; }
                }
            }
        }
    }
}
