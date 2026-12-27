// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: the second write follows New on a delayed-insert ListPart.
page 69987 "REC Mixed Lines"
{
    PageType = ListPart;
    SourceTable = "REC Mixed Line";
    DelayedInsert = true;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Token; Rec.Token) { ApplicationArea = All; }
                field(Base1; Rec.Base1) { ApplicationArea = All; }
                field(Base2; Rec.Base2) { ApplicationArea = All; }
                field(Base3; Rec.Base3) { ApplicationArea = All; }
                field(Base4; Rec.Base4) { ApplicationArea = All; }
                field(Base5; Rec.Base5) { ApplicationArea = All; }
                field(Base6; Rec.Base6) { ApplicationArea = All; }
                field(Entry1; Rec.Entry1) { ApplicationArea = All; }
                field(Entry2; Rec.Entry2) { ApplicationArea = All; }
                field(Entry3; Rec.Entry3) { ApplicationArea = All; }
                field(Entry4; Rec.Entry4) { ApplicationArea = All; }
                field(Entry5; Rec.Entry5) { ApplicationArea = All; }
                field(Entry6; Rec.Entry6) { ApplicationArea = All; }
                field(Flag1; Rec.Flag1) { ApplicationArea = All; }
                field(Flag2; Rec.Flag2) { ApplicationArea = All; }
                field(Flag3; Rec.Flag3) { ApplicationArea = All; }
                field(Flag4; Rec.Flag4) { ApplicationArea = All; }
                field(Flag5; Rec.Flag5) { ApplicationArea = All; }
                field(Flag6; Rec.Flag6) { ApplicationArea = All; }
            }
        }
    }
}
