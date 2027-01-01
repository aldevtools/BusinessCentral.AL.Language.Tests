// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: a new Document hosts the linked ListPart during writes.
page 69983 "REC Caption Document"
{
    PageType = Document;
    PopulateAllFields = true;
    SourceTableView = where(Active = const(true));
    SourceTable = "REC Caption Header";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
            part(Lines; "REC Caption Lines")
            {
                ApplicationArea = All;
                SubPageLink = Parent = field(Id);
            }
        }
    }
}
