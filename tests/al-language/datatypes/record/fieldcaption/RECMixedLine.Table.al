// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: the field types, literal suffixes and field order define the resolver observations.
table 69987 "REC Mixed Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Parent; Code[20]) { }
        field(5; Token; Code[20]) { }
        field(2; Id; Integer) { }
        field(11; Base1; Decimal) { CaptionClass = 'MixLine,Cell1'; }
        field(12; Base2; Decimal) { CaptionClass = 'MixLine,Cell2'; }
        field(13; Base3; Decimal) { CaptionClass = 'MixLine,Cell3'; }
        field(14; Base4; Decimal) { CaptionClass = 'MixLine,Cell4'; }
        field(15; Base5; Decimal) { CaptionClass = 'MixLine,Cell5'; }
        field(16; Base6; Decimal) { CaptionClass = 'MixLine,Cell6'; }
        field(21; Entry1; Decimal) { CaptionClass = 'MixLine,Cell1,Edited'; }
        field(22; Entry2; Decimal) { CaptionClass = 'MixLine,Cell2,Edited'; }
        field(23; Entry3; Decimal) { CaptionClass = 'MixLine,Cell3,Edited'; }
        field(24; Entry4; Decimal) { CaptionClass = 'MixLine,Cell4,Edited'; }
        field(25; Entry5; Decimal) { CaptionClass = 'MixLine,Cell5,Edited'; }
        field(26; Entry6; Decimal) { CaptionClass = 'MixLine,Cell6,Edited'; }
        field(31; Flag1; Boolean) { CaptionClass = 'MixLine,Cell1,Flag'; }
        field(32; Flag2; Boolean) { CaptionClass = 'MixLine,Cell2,Flag'; }
        field(33; Flag3; Boolean) { CaptionClass = 'MixLine,Cell3,Flag'; }
        field(34; Flag4; Boolean) { CaptionClass = 'MixLine,Cell4,Flag'; }
        field(35; Flag5; Boolean) { CaptionClass = 'MixLine,Cell5,Flag'; }
        field(36; Flag6; Boolean) { CaptionClass = 'MixLine,Cell6,Flag'; }
    }
    keys { key(PK; Parent, Id) { Clustered = true; } }
}
