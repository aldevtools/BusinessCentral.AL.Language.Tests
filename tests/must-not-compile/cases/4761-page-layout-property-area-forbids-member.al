// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'Caption' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'Caption' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ToolTip' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'Caption' cannot be used in this context.
// ToolTip on a group, repeater, cuegroup, fixed and grid, ShowAsTree on a field, part, systempart and label, and Caption on a usercontrol, each where the area does not take the member (all but a part and a systempart in FactBoxes, all but a group, a part and a systempart in RoleCenter, a repeater in Prompt, all but an Option field in PromptOptions): AL0124 at each property and nothing else. Without the properties the file gives AL0216, AL0217, AL0429, AL0812 and AL0817 instead.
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
            group(Ga) { ToolTip = 'x'; field(GFa; Rec.No) { } }
            repeater(Ra) { ToolTip = 'x'; field(RFa; Rec.No) { } }
            cuegroup(Ca) { ToolTip = 'x'; field(CFa; Rec.Amount) { } }
            fixed(Xa) { ToolTip = 'x'; group(XGa) { field(XFa; Rec.No) { } } }
            grid(Da) { ToolTip = 'x'; field(DFa; Rec.No) { } }
            field(Fa; Rec.No) { ShowAsTree = true; }
            label(La) { ShowAsTree = true; }
            usercontrol(Ua; "MNC PM CA") { Caption = 'x'; }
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
            repeater(Rb) { ToolTip = 'x'; field(RFb; Amount) { } }
            cuegroup(Cb) { ToolTip = 'x'; field(CFb; Amount) { } }
            fixed(Xb) { ToolTip = 'x'; group(XGb) { field(XFb; Amount) { } } }
            grid(Db) { ToolTip = 'x'; field(DFb; Amount) { } }
            field(Fb; Amount) { ShowAsTree = true; }
            label(Lb) { ShowAsTree = true; }
            usercontrol(Ub; "MNC PM CA") { Caption = 'x'; }
        }
    }
    var
        Amount: Decimal;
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
            repeater(Rc) { ToolTip = 'x'; field(RFc; Rec.No) { } }
        }
        area(Content)
        {
            field(No; Rec.No) { }
        }
        area(PromptOptions)
        {
            group(Gd) { ToolTip = 'x'; field(GFd; Rec.Opt) { } }
            repeater(Rd) { ToolTip = 'x'; field(RFd; Rec.Opt) { } }
            cuegroup(Cd) { ToolTip = 'x'; field(CFd; Rec.Amount) { } }
            fixed(Xd) { ToolTip = 'x'; group(XGd) { field(XFd; Rec.Opt) { } } }
            grid(Dd) { ToolTip = 'x'; field(DFd; Rec.Opt) { } }
            field(Fd; Rec.No) { ShowAsTree = true; }
            part(Pd; "MNC PM L") { ShowAsTree = true; }
            systempart(Sd; Notes) { ShowAsTree = true; }
            label(Ld) { ShowAsTree = true; }
            usercontrol(Ud; "MNC PM CA") { Caption = 'x'; }
        }
    }
}
