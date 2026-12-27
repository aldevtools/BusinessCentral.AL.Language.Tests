// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: the Document key supplies the link while the first line is entered.
table 69982 "REC Caption Header"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Active; Boolean) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
