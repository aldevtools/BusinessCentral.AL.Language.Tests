page 99950 "Repro Units"
{
    PageType = List;
    SourceTable = "Repro Unit";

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
}
