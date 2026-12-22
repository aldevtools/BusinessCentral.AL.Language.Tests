// @expect AL0246 | The property 'Permissions' cannot be customized.
// A page extension holding Permissions that names a table that is not Moved: the property is not valid on a page extension.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57886 "MNC Plain 5617"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 58249 "MNC Base Page 5617"
{
    PageType = Card;
    layout { }
}

pageextension 58250 "MNC Ext 5617" extends "MNC Base Page 5617"
{
    Permissions = tabledata "MNC Plain 5617" = R;
}
