// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope
// Objects of SystemTableReadsNarrowSet.al that SystemTableReadsNarrowSetOnPrem.al (OnPrem app) uses too. They have a file of their
// own so that the OnPrem legs can publish a slim app without the test codeunit, which reads listings of the whole app
// (CONTRIBUTING.md, "Slim app in pull requests").

// local object: the own table the narrow sets grant, so a set grants something besides the system tables.
table 75450 "LT SR Row"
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

// local object: the narrow set: the own table only.
permissionset 75451 "LT SR Own Only"
{
    Assignable = true;
    Permissions = tabledata "LT SR Row" = R;
}
