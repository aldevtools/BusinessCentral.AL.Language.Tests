page 99948 "Repro Mand Card"
{
    PageType = Card;
    SourceTable = "Repro Mand Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field("Extra Code"; Rec."Extra Code")
            {
                ApplicationArea = All;
                ShowMandatory = ExtraCodeMandatory;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtraCodeMandatory := Rec."Needs Code";
    end;

    var
        ExtraCodeMandatory: Boolean;
}
