// A Card with a list part and a FactBox whose Provider is the list part. Hide Lines hides the rows and updates the list part.
page 99955 "Repro Box Card"
{
    PageType = Card;
    SourceTable = "Repro Box Host";
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HideLines; HideLines)
                {
                    ApplicationArea = All;
                    Caption = 'Hide Lines';

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Hide();
                        CurrPage.Lines.Page.Update(false);
                    end;
                }
            }
            part(Lines; "Repro Box Lines")
            {
                ApplicationArea = All;
            }
        }
        area(FactBoxes)
        {
            part(Details; "Repro Box Details")
            {
                Provider = Lines;
                SubPageLink = "Line No." = field("Line No.");
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.Fill();
    end;

    var
        HideLines: Boolean;
}
