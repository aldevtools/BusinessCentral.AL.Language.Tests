// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope
// Objects of SystemTableValuesNarrowSet.al that SystemTableValuesNarrowSetOnPrem.al (OnPrem app) uses too. They have a file of their
// own so that the OnPrem legs can publish a slim app without the test codeunit, which reads listings of the whole app
// (CONTRIBUTING.md, "Slim app in pull requests").

// local object: the own table the narrow sets grant, so a set grants something besides the system tables.
table 75490 "MD SysTblVal Row"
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
permissionset 75491 "MD SysTblVal Narrow"
{
    Assignable = true;
    Permissions = tabledata "MD SysTblVal Row" = R;
}
