// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+

// local object: the CaptionClass properties of its own fields, pages and subscribers are what is under test.
page 90222 "REC CapOpen Hidden Doc"
{
    PageType = Document;
    SourceTable = "REC CapOpen Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
            part(Lines; "REC CapOpen Lines")
            {
                ApplicationArea = All;
                Visible = false;
                SubPageLink = HeaderId = field(Id);
            }
        }
    }
}
