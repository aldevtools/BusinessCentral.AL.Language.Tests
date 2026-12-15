// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: two Decimal fields carry different literal classes resolved by CCA Own Log.
table 69984 "REC Caption Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Parent; Code[20]) { }
        field(5; Token; Code[20]) { }
        field(2; Id; Integer) { }
        field(3; Amount; Decimal) { CaptionClass = 'CCAOCDoc,Amount'; }
        field(4; Price; Decimal) { CaptionClass = 'CCAOCDoc,Price'; }
    }
    keys { key(PK; Parent, Id) { Clustered = true; } }
}
