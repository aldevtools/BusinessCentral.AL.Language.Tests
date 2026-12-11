// @expect AL0537 | Declaring views is only supported on pages of type List.
// A UserControlHost page declares a view: AL0537 at the views keyword (only a List page takes views).
table 54026 "MNC PM T"
{
    fields
    {
        field(1; No; Code[20]) { }
        field(2; Amount; Decimal) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

controladdin "MNC PM CA"
{
}

page 54028 "MNC PM P"
{
    PageType = UserControlHost;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            usercontrol(UC; "MNC PM CA") { }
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
