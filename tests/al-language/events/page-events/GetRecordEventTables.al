// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: none
// Fixture: the row table of the pages with a subscriber (three rows A, B, C) and the table of the host pages of a part.
// local object: the source tables of the local pages, used only by these files.
// Used by: the test codeunits of the four GetRecordEvent*Tests files in this folder

table 78031 "PGE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[50]) { }
        field(3; "Host No."; Code[10]) { }
        field(4; Qty; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 78032 "PGE Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
