// @expect AL0537 | Declaring views is only supported on pages of type List.
// A RoleCenter page declares a view: AL0537 at the views keyword (only a List page takes views).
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
    PageType = RoleCenter;

    layout
    {
        area(RoleCenter)
        {
        }
    }

    views
    {
        view(V1)
        {
            Caption = 'x';
        }
    }
}
