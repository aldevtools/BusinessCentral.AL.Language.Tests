// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: the second write follows New on a delayed-insert ListPart.
page 69984 "REC Caption Lines"
{
    PageType = ListPart;
    SourceTable = "REC Caption Line";
    DelayedInsert = true;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Token; Rec.Token) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Price; Rec.Price) { ApplicationArea = All; }
            }
        }
    }
}
