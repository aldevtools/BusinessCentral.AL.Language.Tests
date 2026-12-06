// @expect AL0124 | The property 'caption' cannot be used in this context.
// @expect AL0124 | The property 'Visible' cannot be used in this context.
// @expect AL0124 | The property 'Caption' cannot be used in this context.
// @expect AL0124 | The property 'Visible' cannot be used in this context.
// @expect AL0124 | The property 'Caption' cannot be used in this context.
// @expect AL0124 | The property 'Visible' cannot be used in this context.
// @expect AL0124 | The property 'Caption' cannot be used in this context.
// @expect AL0124 | The property 'Visible' cannot be used in this context.
// @expect AL0124 | The property 'Caption' cannot be used in this context.
// @expect AL0124 | The property 'Visible' cannot be used in this context.
// Caption and Visible in each kind of layout area (Content on a Card and an empty one, FactBoxes, RoleCenter, Prompt) and in lower case: AL0124 at each, whatever the page type.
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
            caption = 'x';
            Visible = true;
            field(No; Rec.No) { }
        }
        area(FactBoxes)
        {
            Caption = 'x';
            Visible = true;
            part(Lines; "MNC PM L")
            {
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
            Caption = 'x';
            Visible = true;
        }
    }
}

page 54030 "MNC PM P3"
{
    PageType = RoleCenter;

    layout
    {
        area(RoleCenter)
        {
            Caption = 'x';
            Visible = true;
            part(Lines; "MNC PM L")
            {
            }
        }
    }
}

page 54031 "MNC PM P4"
{
    PageType = PromptDialog;
    SourceTable = "MNC PM T";
    Extensible = false;
    SourceTableTemporary = true;

    layout
    {
        area(Prompt)
        {
            Caption = 'x';
            Visible = true;
            field(No; Rec.No) { }
        }
        area(Content)
        {
            field(No; Rec.No) { }
        }
    }
}
