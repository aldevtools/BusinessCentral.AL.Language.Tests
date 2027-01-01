// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V2' cannot define layout changes because its property 'SharedLayout' is not set to false.
// Views of a List page move controls (movefirst, moveafter) without SharedLayout: AL0577 at each layout.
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
                movefirst(R; Amount)
            }
        }
        view(V2)
        {
            layout
            {
                moveafter(No; Amount)
            }
        }
    }
}
