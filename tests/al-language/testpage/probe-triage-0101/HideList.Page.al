page 99950 "Repro Hide List"
{
    PageType = List;
    SourceTable = "Repro Hide Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                    HideValue = Rec."Is Header";
                }
            }
        }
    }
}
