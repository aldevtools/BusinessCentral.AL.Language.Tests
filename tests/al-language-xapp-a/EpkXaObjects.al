// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Base objects of the EPK cells (al-runner issue 8557): one page per PageType, a table and a ProcessingOnly report. They declare no event.
//   The extensions that declare the events are in the main app and in cross-app fixture B; the tests are in tests/al-language/events/general/ExtensionEventRowBaseKinds.al.
// local object: the kind of the base object and the app it is in are what the tests check.

table 79960 "XA EPK Rec"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 79958 "XA EPK Card"
{
    PageType = Card;
    SourceTable = "XA EPK Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

page 79959 "XA EPK Document"
{
    PageType = Document;
    SourceTable = "XA EPK Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

page 79960 "XA EPK Worksheet"
{
    PageType = Worksheet;
    SourceTable = "XA EPK Rec";
    ApplicationArea = All;
    UsageCategory = None;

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

page 79961 "XA EPK List"
{
    PageType = List;
    SourceTable = "XA EPK Rec";
    ApplicationArea = All;
    UsageCategory = None;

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

page 79962 "XA EPK ListPart"
{
    PageType = ListPart;
    SourceTable = "XA EPK Rec";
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

page 79963 "XA EPK ListPlus"
{
    PageType = ListPlus;
    SourceTable = "XA EPK Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

page 79964 "XA EPK CardPart"
{
    PageType = CardPart;
    SourceTable = "XA EPK Rec";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

page 79965 "XA EPK StandardDialog"
{
    PageType = StandardDialog;
    SourceTable = "XA EPK Rec";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

page 79966 "XA EPK NavigatePage"
{
    PageType = NavigatePage;
    SourceTable = "XA EPK Rec";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

report 79961 "XA EPK Report"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    UsageCategory = None;

    dataset
    {
        dataitem(EpkRec; "XA EPK Rec") { }
    }
}
