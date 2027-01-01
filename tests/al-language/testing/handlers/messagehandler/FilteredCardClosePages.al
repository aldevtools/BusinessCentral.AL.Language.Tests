// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: Cloud-compatible
// BC versions: 27, 28, 29
// local object: The temporary source, close trigger, linked ListPart and differing view filters are the conditions under test.

page 69694 "PAG Filtered Close Card"
{
    PageType = Card;
    SourceTable = "PAG Filtered Close Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    RefreshOnActivate = true;
    SourceTableView = where(RowKind = const(7), Posted = const(false));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
            part(Related; "PAG Filtered Close Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Rec.Posted);
    end;
}

page 69697 "PAG Filtered Close Part"
{
    PageType = ListPart;
    SourceTable = "PAG Filtered Close Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

page 69698 "PAG Retained Close Card"
{
    PageType = Card;
    SourceTable = "PAG Filtered Close Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    RefreshOnActivate = true;
    SourceTableView = where(RowKind = const(7));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
            part(Related; "PAG Filtered Close Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Rec.Posted);
    end;
}
