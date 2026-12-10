// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// local object: the host owns the linked list part and read-only fact boxes, and opens a separate modal Document.

page 69913 "Neutral Action Lines"
{
    PageType = ListPart;
    SourceTable = "Neutral Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }
}

page 69914 "Neutral Action Facts"
{
    PageType = CardPart;
    SourceTable = "Neutral Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(LabelText; Rec.LabelText) { }
        }
    }
}

page 69915 "Neutral Action Host"
{
    PageType = Document;
    SourceTable = "Neutral Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "Neutral Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
        area(FactBoxes)
        {
            part(Details; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra1; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra2; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra3; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra4; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra5; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra6; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra7; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra8; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
                Visible = false;
            }
            part(Extra9; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
                Visible = false;
            }
            part(Extra10; "Neutral Action Facts")
            {
                SubPageLink = Id = field(Id);
                Visible = false;
            }
        }
    }
}

page 69916 "Neutral Action Modal"
{
    PageType = Document;
    SourceTable = "Neutral Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }
}
