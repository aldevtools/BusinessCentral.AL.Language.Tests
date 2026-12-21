// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: none
// Probe: written against a BC service tier (al-runner pull request 11056).
// local object: the tables and pages the PageRunRecord*.al test codeunits hand to Page.Run and Page.RunModal. Five tables (one
// without a LookupPageId, two whose LookupPageId is a List page without SourceTable, two whose LookupPageId is a List page with
// SourceTable "LT PRR Source") and six pages: List without SourceTable with Editable = false, unset and true, a Card and a
// Worksheet without SourceTable, and a List with SourceTable "LT PRR Source".
// BC versions: 27 to 29 (CI matrix)

table 92660 "LT PRR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 92661 "LT PRR Lookup False"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT PRR List False";

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 92662 "LT PRR Lookup Unset"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT PRR List Unset";

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 92663 "LT PRR Source"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT PRR List Src";

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 92664 "LT PRR Other Source"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT PRR List Src";

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 92660 "LT PRR List False"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(TxtF; Txt) { ApplicationArea = All; }
        }
    }

    var
        Txt: Text;
}

page 92661 "LT PRR List Unset"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(TxtF; Txt) { ApplicationArea = All; }
        }
    }

    var
        Txt: Text;
}

page 92662 "LT PRR List True"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    Editable = true;

    layout
    {
        area(Content)
        {
            field(TxtF; Txt) { ApplicationArea = All; }
        }
    }

    var
        Txt: Text;
}

page 92663 "LT PRR Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(TxtF; Txt) { ApplicationArea = All; }
        }
    }

    var
        Txt: Text;
}

page 92664 "LT PRR Worksheet"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(TxtF; Txt) { ApplicationArea = All; }
        }
    }

    var
        Txt: Text;
}

page 92665 "LT PRR List Src"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Source";

    layout
    {
        area(Content)
        {
            field(TxtF; Txt) { ApplicationArea = All; }
        }
    }

    var
        Txt: Text;
}
