// @expect AL0124 | The property 'AssistEdit' cannot be used in this context.
// @expect AL0124 | The property 'AutoFormatExpression' cannot be used in this context.
// @expect AL0124 | The property 'AutoFormatType' cannot be used in this context.
// @expect AL0124 | The property 'BlankNumbers' cannot be used in this context.
// @expect AL0124 | The property 'BlankZero' cannot be used in this context.
// @expect AL0124 | The property 'CaptionClass' cannot be used in this context.
// @expect AL0124 | The property 'CharAllowed' cannot be used in this context.
// @expect AL0124 | The property 'ClosingDates' cannot be used in this context.
// @expect AL0124 | The property 'ColumnSpan' cannot be used in this context.
// @expect AL0124 | The property 'CuegroupLayout' cannot be used in this context.
// @expect AL0124 | The property 'DateFormula' cannot be used in this context.
// @expect AL0124 | The property 'DecimalPlaces' cannot be used in this context.
// @expect AL0124 | The property 'DrillDown' cannot be used in this context.
// @expect AL0124 | The property 'DrillDownPageId' cannot be used in this context.
// @expect AL0124 | The property 'ExtendedDatatype' cannot be used in this context.
// @expect AL0124 | The property 'FileUploadRowAction' cannot be used in this context.
// @expect AL0124 | The property 'FreezeColumn' cannot be used in this context.
// @expect AL0124 | The property 'GridLayout' cannot be used in this context.
// @expect AL0124 | The property 'HideValue' cannot be used in this context.
// @expect AL0124 | The property 'Image' cannot be used in this context.
// @expect AL0124 | The property 'Importance' cannot be used in this context.
// @expect AL0124 | The property 'IndentationColumn' cannot be used in this context.
// @expect AL0124 | The property 'IndentationControls' cannot be used in this context.
// @expect AL0124 | The property 'InstructionalText' cannot be used in this context.
// @expect AL0124 | The property 'InstructionalTextML' cannot be used in this context.
// @expect AL0124 | The property 'Lookup' cannot be used in this context.
// @expect AL0124 | The property 'LookupPageId' cannot be used in this context.
// @expect AL0124 | The property 'MaskType' cannot be used in this context.
// @expect AL0124 | The property 'MaxValue' cannot be used in this context.
// @expect AL0124 | The property 'MinValue' cannot be used in this context.
// @expect AL0124 | The property 'MultiLine' cannot be used in this context.
// @expect AL0124 | The property 'NavigationPageId' cannot be used in this context.
// @expect AL0124 | The property 'NotBlank' cannot be used in this context.
// @expect AL0124 | The property 'Numeric' cannot be used in this context.
// @expect AL0124 | The property 'ODataEDMType' cannot be used in this context.
// @expect AL0124 | The property 'OptionCaption' cannot be used in this context.
// @expect AL0124 | The property 'OptionCaptionML' cannot be used in this context.
// @expect AL0124 | The property 'QuickEntry' cannot be used in this context.
// @expect AL0124 | The property 'RowSpan' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowCaption' cannot be used in this context.
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context.
// @expect AL0124 | The property 'SignDisplacement' cannot be used in this context.
// @expect AL0124 | The property 'Style' cannot be used in this context.
// @expect AL0124 | The property 'StyleExpr' cannot be used in this context.
// @expect AL0124 | The property 'TableRelation' cannot be used in this context.
// @expect AL0124 | The property 'Title' cannot be used in this context.
// @expect AL0124 | The property 'TreeInitialState' cannot be used in this context.
// @expect AL0124 | The property 'ValuesAllowed' cannot be used in this context.
// @expect AL0124 | The property 'Width' cannot be used in this context.
// @expect AL0124 | The property 'showastree' cannot be used in this context.
// @expect AL0124 | The property 'CuegroupLayout' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'CuegroupLayout' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'CuegroupLayout' cannot be used in this context.
// Every property name of a page layout member that a part does not take, in a part of a Card page, and two of them (one in lower case) in a part of FactBoxes, of a group and of a Role Center: AL0124 at each.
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
            part(Lines; "MNC PM L")
            {
                AssistEdit = true;
                AutoFormatExpression = 'x';
                AutoFormatType = 1;
                BlankNumbers = BlankNeg;
                BlankZero = true;
                CaptionClass = 'x';
                CharAllowed = 'AZ';
                ClosingDates = true;
                ColumnSpan = 1;
                CuegroupLayout = Wide;
                DateFormula = true;
                DecimalPlaces = 0 : 2;
                DrillDown = true;
                DrillDownPageId = "MNC PM L";
                ExtendedDatatype = EMail;
                FileUploadRowAction = Up;
                FreezeColumn = No;
                GridLayout = Rows;
                HideValue = true;
                Image = Calendar;
                Importance = Promoted;
                IndentationColumn = Indent;
                IndentationControls = No;
                InstructionalText = 'x';
                InstructionalTextML = ENU = 'x';
                Lookup = true;
                LookupPageId = "MNC PM L";
                MaskType = Concealed;
                MaxValue = 10;
                MinValue = 0;
                MultiLine = true;
                NavigationPageId = "MNC PM L";
                NotBlank = true;
                Numeric = true;
                ODataEDMType = 'x';
                OptionCaption = 'x';
                OptionCaptionML = ENU = 'x';
                QuickEntry = true;
                RowSpan = 1;
                ShowAsTree = true;
                ShowCaption = true;
                ShowMandatory = true;
                SignDisplacement = 0;
                Style = Strong;
                StyleExpr = true;
                TableRelation = "MNC PM T";
                Title = true;
                TreeInitialState = ExpandAll;
                ValuesAllowed = 1;
                Width = 10;
            }
        }
        area(FactBoxes)
        {
            part(Lines; "MNC PM L")
            {
                showastree = true;
                CuegroupLayout = Wide;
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
                part(Lines; "MNC PM L")
                {
                    ShowAsTree = true;
                    CuegroupLayout = Wide;
                }
            }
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
            part(Lines; "MNC PM L")
            {
                ShowAsTree = true;
                CuegroupLayout = Wide;
            }
        }
    }
}
