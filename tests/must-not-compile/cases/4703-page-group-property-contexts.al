// @expect AL0124 | The property 'subpageview' cannot be used in this context.
// @expect AL0124 | The property 'Provider' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'Provider' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'Provider' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'Provider' cannot be used in this context.
// Two property names a group does not take (one in lower case) in a group nested in a group, a group with no member, a group of a Role Center and a group of an API page: AL0124 at each.
table 54026 "MNC PM T"
{
    fields
    {
        field(1; No; Code[20]) { }
        field(2; Indent; Integer) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

page 54027 "MNC PM L"
{
    PageType = ListPart;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
            }
        }
    }
}

page 54028 "MNC PM P1"
{
    PageType = Card;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            group(G1)
            {
                group(G2)
                {
                    subpageview = sorting(No);
                    Provider = Lines;
                    field(No; Rec.No) { }
                }
            }
            group(G3)
            {
                SubPageView = sorting(No);
                Provider = Lines;
            }
        }
    }
}

page 54029 "MNC PM P2"
{
    PageType = RoleCenter;

    layout
    {
        area(RoleCenter)
        {
            group(G)
            {
                SubPageView = sorting(No);
                Provider = Lines;
                part(Lines; "MNC PM L")
                {
                }
            }
        }
    }
}

page 54030 "MNC PM P3"
{
    PageType = API;
    SourceTable = "MNC PM T";
    APIPublisher = 'mnc';
    APIGroup = 'mnc';
    APIVersion = 'v1.0';
    EntityName = 'mncpm';
    EntitySetName = 'mncpms';
    DelayedInsert = true;
    ODataKeyFields = SystemId;

    layout
    {
        area(Content)
        {
            group(G)
            {
                SubPageView = sorting(No);
                Provider = Lines;
                field(No; Rec.No) { }
            }
        }
    }
}
