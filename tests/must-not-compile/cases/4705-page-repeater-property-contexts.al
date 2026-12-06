// @expect AL0124 | The property 'subpageview' cannot be used in this context.
// @expect AL0124 | The property 'Provider' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'Provider' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'Provider' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'Provider' cannot be used in this context.
// Two property names a repeater does not take (one in lower case) in the repeater of a ListPart, a Worksheet, an API page and in a group of a Document page: AL0124 at each.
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
    PageType = ListPart;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                subpageview = sorting(No);
                Provider = Lines;
                field(No; Rec.No) { }
            }
        }
    }
}

page 54029 "MNC PM P2"
{
    PageType = Worksheet;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                SubPageView = sorting(No);
                Provider = Lines;
                field(No; Rec.No) { }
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
            repeater(R)
            {
                SubPageView = sorting(No);
                Provider = Lines;
                field(No; Rec.No) { }
            }
        }
    }
}

page 54031 "MNC PM P4"
{
    PageType = Document;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            group(G)
            {
                repeater(R)
                {
                    SubPageView = sorting(No);
                    Provider = Lines;
                    field(No; Rec.No) { }
                }
            }
        }
    }
}
