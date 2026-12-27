page 99790 "Repro Open Rows"
{
    PageType = List;
    SourceTable = "Repro Open Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Extra: Record "Repro Open Extra";
    begin
        if Extra.Get(Rec."Code") then;
    end;
}
