// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C2' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// A page customization of a List page adds views that change the layout without SharedLayout with addlast, addafter and addbefore: AL0577 at each layout.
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

pagecustomization "MNC PM PC" customizes "MNC PM P"
{
    views
    {
        addlast
        {
            view(C1)
            {
                layout
                {
                    modify(Amount) { Visible = false; }
                }
            }
        }
        addafter(V1)
        {
            view(C2)
            {
                layout
                {
                    modify(Amount) { Visible = false; }
                }
            }
        }
        addbefore(V1)
        {
            view(C3)
            {
                layout
                {
                    modify(Amount) { Visible = false; }
                }
            }
        }
    }
}
