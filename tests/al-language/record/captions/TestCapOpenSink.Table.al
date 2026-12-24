// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+

// local object: the CaptionClass properties of its own fields, pages and subscribers are what is under test.
table 90222 "REC CapOpen Sink"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntryNo; Integer) { }
        field(2; Expr; Text[30]) { }
    }
    keys { key(PK; EntryNo) { Clustered = true; } }
}
