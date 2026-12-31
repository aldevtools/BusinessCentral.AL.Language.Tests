// A Card whose OnAfterGetRecord fills its part, before the part has read any row.
page 99949 "Repro Mid Card"
{
    PageType = Card;
    SourceTable = "Repro Mid Host";
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Lines; "Repro Mid Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Fill();
    end;
}
