// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+

// local object: the CaptionClass properties of its own fields, pages and subscribers are what is under test.
page 90220 "REC CapOpen Lines"
{
    PageType = ListPart;
    SourceTable = "REC CapOpen Line";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field(FDec; Rec.FDec) { ApplicationArea = All; }
                field(FInt; Rec.FInt) { ApplicationArea = All; }
                field(FBool; Rec.FBool) { ApplicationArea = All; }
                field(FText; Rec.FText) { ApplicationArea = All; }
                field(FCode; Rec.FCode) { ApplicationArea = All; }
                field(FDate; Rec.FDate) { ApplicationArea = All; }
                field(FEnum; Rec.FEnum) { ApplicationArea = All; }
                field(FVar; Rec.FVar) { ApplicationArea = All; }
                field(Expr; Rec.Expr) { ApplicationArea = All; }
            }
        }
    }
}
