// @expect AL0124 | The property 'Caption' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// Caption on the PromptOptions area of a PromptDialog page and ShowAsTree on a field in it: AL0124 at each.
table 54026 "MNC PM T"
{
    fields
    {
        field(1; No; Code[20]) { }
        field(2; Amount; Decimal) { }
        field(3; Opt; Option) { OptionMembers = A,B; }
    }
    keys { key(PK; No) { Clustered = true; } }
}

page 54032 "MNC PM P"
{
    PageType = PromptDialog;
    SourceTable = "MNC PM T";
    Extensible = false;
    SourceTableTemporary = true;

    layout
    {
        area(Prompt)
        {
            field(No; Rec.No) { }
        }
        area(Content)
        {
            field(Amount; Rec.Amount) { }
        }
        area(PromptOptions)
        {
            Caption = 'x';
            field(Opt; Rec.Opt)
            {
                ShowAsTree = true;
            }
        }
    }
}
