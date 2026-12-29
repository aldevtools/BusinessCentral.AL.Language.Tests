// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// local object: the host owns the linked list part and read-only fact boxes, and opens a separate modal Document.

page 69847 "PAG Doc Action Lines"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Detail";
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

page 69848 "PAG Doc Action Facts"
{
    PageType = CardPart;
    SourceTable = "PAG Doc Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(LabelText; Rec.LabelText) { }
        }
    }
}

page 69849 "PAG Doc Action Host"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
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
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra1; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra2; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra3; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra4; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra5; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra6; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra7; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra8; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
                Visible = false;
            }
            part(Extra9; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
                Visible = false;
            }
            part(Extra10; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
                Visible = false;
            }
        }
    }
}

page 69850 "PAG Doc Action Modal"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Detail";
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
