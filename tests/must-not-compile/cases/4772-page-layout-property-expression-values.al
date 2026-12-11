// @expect AL0124 | The property 'Visible' cannot be used in this context
// @expect AL0124 | The property 'Editable' cannot be used in this context
// @expect AL0124 | The property 'Enabled' cannot be used in this context
// @expect AL0124 | The property 'StyleExpr' cannot be used in this context
// @expect AL0124 | The property 'HideValue' cannot be used in this context
// @expect AL0124 | The property 'ShowCaption' cannot be used in this context
// @expect AL0124 | The property 'StyleExpr' cannot be used in this context
// @expect AL0124 | The property 'HideValue' cannot be used in this context
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context
// @expect AL0124 | The property 'Style' cannot be used in this context
// @expect AL0124 | The property 'CaptionClass' cannot be used in this context
// @expect AL0124 | The property 'Title' cannot be used in this context
// @expect AL0124 | The property 'Editable' cannot be used in this context
// @expect AL0124 | The property 'Enabled' cannot be used in this context
// @expect AL0124 | The property 'StyleExpr' cannot be used in this context
// @expect AL0124 | The property 'HideValue' cannot be used in this context
// @expect AL0124 | The property 'ShowMandatory' cannot be used in this context
// @expect AL0124 | The property 'ShowCaption' cannot be used in this context
// Property names an area, a group and a usercontrol do not take, each set to an expression instead of a literal: a page variable, a comparison of a Rec field, a name and a Rec field that do not exist, a negation and a procedure call (the usercontrol all six; the area all but the negation; the group a page variable, a comparison, a name that does not exist, a Rec field and a procedure call). AL0124 at each and nothing else: the compiler does not bind the value of a property it rejects.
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

controladdin "MNC PM CA"
{
}

page 54028 "MNC PM P"
{
    PageType = Card;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            Visible = ShowDetails;
            Editable = Rec.Amount > 0;
            Enabled = UnknownName;
            StyleExpr = StyleTxt;
            HideValue = Rec.Unknown = '';
            ShowCaption = IsShown();
            group(G)
            {
                StyleExpr = StyleTxt;
                HideValue = Rec.Amount > 0;
                ShowMandatory = UnknownName;
                Style = ShowDetails;
                CaptionClass = Rec.No;
                Title = IsShown();
                field(No; Rec.No) { }
            }
            usercontrol(UC; "MNC PM CA")
            {
                Editable = ShowDetails;
                Enabled = Rec.Amount > 0;
                StyleExpr = UnknownName;
                HideValue = not ShowDetails;
                ShowMandatory = Rec.Unknown <> 0;
                ShowCaption = IsShown();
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
