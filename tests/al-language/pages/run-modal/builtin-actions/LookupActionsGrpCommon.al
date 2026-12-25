// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope (Cloud). Objects only, no tests: what the LookupActionsGrp*.al files share.
// Fixtures used: none.
// The row table of the cells that need no table of their own.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 76388 "BG Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BG P1";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

