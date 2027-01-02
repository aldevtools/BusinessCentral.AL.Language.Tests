// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope
// Fixtures used: LT FFD Row (68003), LT FFD List (68000), LT FFD Card (68001)
// local object: the card and the list are what the tests move on after their row was deleted (table 68003, pages 68000 and 68001).
// Probe: written against a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.

table 68003 "LT FFD Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Descr; Text[30]) { }
    }
    keys { key(PK; "Code") { } }
}

page 68000 "LT FFD List"
{
    PageType = List;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }
}

page 68001 "LT FFD Card"
{
    PageType = Card;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }
}
