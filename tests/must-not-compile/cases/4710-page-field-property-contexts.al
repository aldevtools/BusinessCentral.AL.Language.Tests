// @expect AL0124 | The property 'subpageview' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// Two property names a field control does not take (one in lower case) in a field of a repeater, a group, a cuegroup, a fixed group, an API page and a field over a variable: AL0124 at each.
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
    PageType = List;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No)
                {
                    subpageview = sorting(No);
                    ShowAsTree = true;
                }
            }
        }
    }
}

page 54029 "MNC PM P2"
{
    PageType = Card;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(No; Rec.No)
                {
                    SubPageView = sorting(No);
                    ShowAsTree = true;
                }
            }
            fixed(Fx)
            {
                group(FG)
                {
                    field(No; Rec.No)
                    {
                        SubPageView = sorting(No);
                        ShowAsTree = true;
                    }
                }
            }
            field(V; V)
            {
                SubPageView = sorting(No);
                ShowAsTree = true;
            }
        }
    }

    var
        V: Integer;
}

page 54030 "MNC PM P3"
{
    PageType = CardPart;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            cuegroup(C)
            {
                field(Amount; Rec.Amount)
                {
                    SubPageView = sorting(No);
                    ShowAsTree = true;
                }
            }
        }
    }
}

page 54031 "MNC PM P4"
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
                field(no; Rec.No)
                {
                    SubPageView = sorting(No);
                    ShowAsTree = true;
                }
            }
        }
    }
}
