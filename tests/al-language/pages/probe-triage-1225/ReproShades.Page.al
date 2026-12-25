page 99953 "Repro Shades"
{
    PageType = List;
    SourceTable = "Repro Shade";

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
