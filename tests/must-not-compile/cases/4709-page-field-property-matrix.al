// @expect AL0124 | The property 'CuegroupLayout' cannot be used in this context.
// @expect AL0124 | The property 'EntityName' cannot be used in this context.
// @expect AL0124 | The property 'EntitySetName' cannot be used in this context.
// @expect AL0124 | The property 'FileUploadRowAction' cannot be used in this context.
// @expect AL0124 | The property 'FreezeColumn' cannot be used in this context.
// @expect AL0124 | The property 'GridLayout' cannot be used in this context.
// @expect AL0124 | The property 'IndentationColumn' cannot be used in this context.
// @expect AL0124 | The property 'IndentationControls' cannot be used in this context.
// @expect AL0124 | The property 'Multiplicity' cannot be used in this context.
// @expect AL0124 | The property 'Provider' cannot be used in this context.
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context.
// @expect AL0124 | The property 'ShowFilter' cannot be used in this context.
// @expect AL0124 | The property 'SubPageView' cannot be used in this context.
// @expect AL0124 | The property 'TreeInitialState' cannot be used in this context.
// @expect AL0124 | The property 'UpdatePropagation' cannot be used in this context.
// Every property name of a page layout member that a field control does not take, in a field of a Card page: AL0124 at each.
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

page 54028 "MNC PM P"
{
    PageType = Card;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            field(No; Rec.No)
            {
                CuegroupLayout = Wide;
                EntityName = 'x';
                EntitySetName = 'x';
                FileUploadRowAction = Up;
                FreezeColumn = No;
                GridLayout = Rows;
                IndentationColumn = Indent;
                IndentationControls = No;
                Multiplicity = ZeroOrOne;
                Provider = Lines;
                ShowAsTree = true;
                ShowFilter = true;
                SubPageView = sorting(No);
                TreeInitialState = ExpandAll;
                UpdatePropagation = Both;
            }
        }
    }
}
