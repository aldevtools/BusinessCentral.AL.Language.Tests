// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V2' cannot define layout changes because its property 'SharedLayout' is not set to false.
// Three views with a layout: SharedLayout absent, true and false. AL0577 on the first two only; the name and the value are not case-sensitive (sharedlayout = TRUE).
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
            layout
            {
                modify(Amount) { Visible = false; }
            }
        }
        view(V2)
        {
            sharedlayout = TRUE;
            layout
            {
                modify(Amount) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = false;
            layout
            {
                modify(Amount) { Visible = false; }
            }
        }
    }
}
