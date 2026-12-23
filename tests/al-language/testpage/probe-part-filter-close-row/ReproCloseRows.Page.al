// A list with OnAfterGetRecord whose action walks Rec to the last row and closes the page.
namespace Repro.CloseOtherRow;

page 69861 "Repro Close Rows"
{
    PageType = List;
    SourceTable = "Repro Close Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkAndClose)
            {
                ApplicationArea = All;
                Caption = 'Walk and close';

                trigger OnAction()
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Reads += 1;
    end;

    var
        Walked: Integer;
        Reads: Integer;
}
