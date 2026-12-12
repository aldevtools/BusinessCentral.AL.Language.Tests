// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onopenpage
// Scope: in-scope
// Fixtures used: none; own object 80524 (table)
// local object: the table of the opening-row probes of runner pull request 10212, round 8 (Id 1 B, 2 A, 3 A, 4 A, 5 B; Descr d<Id>)
// Probe: al-runner issue 10012; the table carries no behaviour of its own
// BC versions: 27, 28, 29

table 80524 "PG OR8 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Code[10]) { }
        field(3; Descr; Text[50]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByGrp; Grp, Id) { }
    }
}
