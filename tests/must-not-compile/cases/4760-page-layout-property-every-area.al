// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'Caption' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// In the FactBoxes area of a Card page, the RoleCenter area of a Role Center and the Prompt and PromptOptions areas of a PromptDialog page, each member the area takes gets a property the member does not take: ShowAsTree on a part and a systempart (all but PromptOptions), ToolTip on a group (RoleCenter, Prompt), ToolTip on a cuegroup, fixed and grid, ShowAsTree on a field and a label and Caption on a usercontrol (Prompt), and ShowAsTree on an Option field (PromptOptions): AL0124 at each. Without the properties the file compiles.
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

controladdin "MNC PM CA"
{
}
page 54028 "MNC PM FB"
{
    PageType = Card;
    SourceTable = "MNC PM T";
    layout
    {
        area(Content)
        {
            field(No; Rec.No) { }
        }
        area(FactBoxes)
        {
            part(Pa; "MNC PM L") { ShowAsTree = true; }
            systempart(Sa; Notes) { ShowAsTree = true; }
        }
    }
}

page 54029 "MNC PM RC"
{
    PageType = RoleCenter;
    layout
    {
        area(RoleCenter)
        {
            group(Gb) { ToolTip = 'x'; part(GPb; "MNC PM L") { } }
            part(Pb; "MNC PM L") { ShowAsTree = true; }
            systempart(Sb; Notes) { ShowAsTree = true; }
        }
    }
}

page 54030 "MNC PM PD"
{
    PageType = PromptDialog;
    SourceTable = "MNC PM T";
    SourceTableTemporary = true;
    Extensible = false;
    layout
    {
        area(Prompt)
        {
            group(Gc) { ToolTip = 'x'; field(GFc; Rec.No) { } }
            cuegroup(Cc) { ToolTip = 'x'; field(CFc; Rec.Amount) { } }
            fixed(Xc) { ToolTip = 'x'; group(XGc) { field(XFc; Rec.No) { } } }
            grid(Dc) { ToolTip = 'x'; field(DFc; Rec.No) { } }
            field(Fc; Rec.No) { ShowAsTree = true; }
            part(Pc; "MNC PM L") { ShowAsTree = true; }
            systempart(Sc; Notes) { ShowAsTree = true; }
            label(Lc) { ShowAsTree = true; }
            usercontrol(Uc; "MNC PM CA") { Caption = 'x'; }
        }
        area(Content)
        {
            field(No; Rec.No) { }
        }
        area(PromptOptions)
        {
            field(Fd; Rec.Opt) { ShowAsTree = true; }
        }
    }
}