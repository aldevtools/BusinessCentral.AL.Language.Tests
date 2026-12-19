// @expect AL0124 | The property 'StyleExpr' cannot be used in this context
// @expect AL0124 | The property 'HideValue' cannot be used in this context
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context
// @expect AL0124 | The property 'Style' cannot be used in this context
// @expect AL0124 | The property 'CaptionClass' cannot be used in this context
// @expect AL0124 | The property 'Title' cannot be used in this context
// @expect AL0124 | The property 'HideValue' cannot be used in this context
// @expect AL0124 | The property 'StyleExpr' cannot be used in this context
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context
// @expect AL0124 | The property 'Title' cannot be used in this context
// @expect AL0124 | The property 'Style' cannot be used in this context
// @expect AL0124 | The property 'CaptionClass' cannot be used in this context
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context
// @expect AL0124 | The property 'Title' cannot be used in this context
// @expect AL0124 | The property 'StyleExpr' cannot be used in this context
// @expect AL0124 | The property 'CaptionClass' cannot be used in this context
// @expect AL0124 | The property 'HideValue' cannot be used in this context
// @expect AL0124 | The property 'Style' cannot be used in this context
// @expect AL0124 | The property 'CaptionClass' cannot be used in this context
// @expect AL0124 | The property 'Style' cannot be used in this context
// @expect AL0124 | The property 'Title' cannot be used in this context
// @expect AL0124 | The property 'HideValue' cannot be used in this context
// @expect AL0124 | The property 'StyleExpr' cannot be used in this context
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context
// @expect AL0124 | The property 'SubPageView' cannot be used in this context
// @expect AL0124 | The property 'TableRelation' cannot be used in this context
// @expect AL0124 | The property 'DrillDownPageId' cannot be used in this context
// @expect AL0124 | The property 'OptionCaption' cannot be used in this context
// @expect AL0124 | The property 'DecimalPlaces' cannot be used in this context
// @expect AL0124 | The property 'Importance' cannot be used in this context
// @expect AL0124 | The property 'Image' cannot be used in this context
// @expect AL0124 | The property 'BlankNumbers' cannot be used in this context
// @expect AL0124 | The property 'ExtendedDatatype' cannot be used in this context
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context
// @expect AL0124 | The property 'FreezeColumn' cannot be used in this context
// @expect AL0124 | The property 'IndentationColumn' cannot be used in this context
// @expect AL0124 | The property 'ShowFilter' cannot be used in this context
// @expect AL0124 | The property 'UpdatePropagation' cannot be used in this context
// @expect AL0124 | The property 'TreeInitialState' cannot be used in this context
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context
// @expect AL0124 | The property 'ShowFilter' cannot be used in this context
// @expect AL0124 | The property 'Title' cannot be used in this context
// @expect AL0124 | The property 'BlankZero' cannot be used in this context
// @expect AL0124 | The property 'Lookup' cannot be used in this context
// @expect AL0124 | The property 'StyleExpr' cannot be used in this context
// @expect AL0124 | The property 'HideValue' cannot be used in this context
// @expect AL0124 | The property 'ShowCaption' cannot be used in this context
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context
// @expect AL0124 | The property 'Title' cannot be used in this context
// @expect AL0124 | The property 'ShowCaption' cannot be used in this context
// @expect AL0124 | The property 'StyleExpr' cannot be used in this context
// @expect AL0124 | The property 'HideValue' cannot be used in this context
// @expect AL0124 | The property 'CaptionClass' cannot be used in this context
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context
// @expect AL0124 | The property 'ShowAsTree' cannot be used in this context
// Property names a repeater, a cuegroup, a fixed, a grid, a field, a part, a systempart and a label do not take, each set to an expression instead of a literal: a page variable, a comparison of a Rec field, a name and a Rec field that do not exist, a negation and a procedure call; on the group, names whose literal values have a syntax of their own (a table view, a table relation, a page, a decimal range, an enum word) set to a page variable, a Rec field, a name that does not exist, a comparison or a procedure call. AL0124 at each and nothing else.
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
    PageType = List;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                StyleExpr = StyleTxt;
                HideValue = Rec.Amount > 0;
                ShowMandatory = UnknownName;
                Style = Rec.Unknown = '';
                CaptionClass = not ShowDetails;
                Title = IsShown();
                field(No; Rec.No) { }
            }
        }
    }

    var
        ShowDetails: Boolean;
        StyleTxt: Text;

    local procedure IsShown(): Boolean
    begin
        exit(true);
    end;
}

page 54028 "MNC PM P"
{
    PageType = Card;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            cuegroup(C)
            {
                HideValue = ShowDetails;
                StyleExpr = Rec.Amount > 0;
                ShowMandatory = UnknownName;
                Title = Rec.Unknown <> 0;
                Style = not ShowDetails;
                CaptionClass = IsShown();
            }
            fixed(Fx)
            {
                ShowMandatory = ShowDetails;
                Title = Rec.Amount > 0;
                StyleExpr = UnknownName;
                CaptionClass = Rec.Unknown = '';
                HideValue = not ShowDetails;
                Style = IsShown();
            }
            grid(Gr)
            {
                CaptionClass = StyleTxt;
                Style = Rec.Amount > 0;
                Title = UnknownName;
                HideValue = Rec.Unknown = '';
                StyleExpr = not ShowDetails;
                ShowMandatory = IsShown();
            }
            group(G)
            {
                SubPageView = ShowDetails;
                TableRelation = Rec.No;
                DrillDownPageId = UnknownName;
                OptionCaption = StyleTxt;
                DecimalPlaces = IsShown();
                Importance = ShowDetails;
                Image = UnknownName;
                BlankNumbers = Rec.Amount > 0;
                ExtendedDatatype = StyleTxt;
                field(No; Rec.No)
                {
                    ShowAsTree = ShowDetails;
                    FreezeColumn = Rec.Amount > 0;
                    IndentationColumn = UnknownName;
                    ShowFilter = Rec.Unknown = '';
                    UpdatePropagation = not ShowDetails;
                    TreeInitialState = IsShown();
                }
                label(Lbl)
                {
                    ShowMandatory = ShowDetails;
                    ShowAsTree = Rec.Amount > 0;
                    ShowFilter = UnknownName;
                    Title = Rec.Unknown <> 0;
                    BlankZero = not ShowDetails;
                    Lookup = IsShown();
                }
            }
            part(Lines; "MNC PM L")
            {
                StyleExpr = StyleTxt;
                HideValue = Rec.Amount > 0;
                ShowCaption = UnknownName;
                ShowMandatory = Rec.Unknown = '';
                ShowAsTree = not ShowDetails;
                Title = IsShown();
            }
        }
        area(FactBoxes)
        {
            systempart(Notes; Notes)
            {
                ShowCaption = ShowDetails;
                StyleExpr = Rec.Amount > 0;
                HideValue = UnknownName;
                CaptionClass = Rec.Unknown = '';
                ShowMandatory = not ShowDetails;
                ShowAsTree = IsShown();
            }
        }
    }

    var
        ShowDetails: Boolean;
        StyleTxt: Text;

    local procedure IsShown(): Boolean
    begin
        exit(true);
    end;
}
