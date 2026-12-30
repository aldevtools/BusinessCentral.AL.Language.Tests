// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Base objects of the EVR event row cells (al-runner issue 8557) whose extensions are in another app: a table and one page of each
// page type. The extensions are in cross-app fixture B, the tests in the main app: tests/al-language/events/general/ExtensionEventRowCells.al.

table 54074 "XA EVR Rec"
{
    fields
    {
        field(1; Id; Integer) { DataClassification = CustomerContent; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 54075 "XA EVR Card"
{
    PageType = Card;
    SourceTable = "XA EVR Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }
}

page 54076 "XA EVR List"
{
    PageType = List;
    SourceTable = "XA EVR Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

page 54077 "XA EVR Part"
{
    PageType = ListPart;
    SourceTable = "XA EVR Rec";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}
