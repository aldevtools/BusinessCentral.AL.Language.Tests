// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+

// local object: the CaptionClass properties of its own fields, pages and subscribers are what is under test.
table 91110 "REC CapOpen Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[10]) { }
        field(2; Note; Text[30]) { }
        field(3; HLit; Text[30]) { CaptionClass = 'CCL,H1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
