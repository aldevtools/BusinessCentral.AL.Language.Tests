// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: none. Table "LT OC Base": the Option fields of another app, read by the LT OC tests of tests/al-language.
// This app ships no translation unit for this table.
// BC versions: 27+

table 54140 "LT OC Base"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; Txt; Text[100]) { }
        field(10; P; Option)
        {
            Caption = 'NP Field';
            OptionMembers = Draft,Posted;
            OptionCaption = 'NP Draft,NP Posted';
        }
        field(15; Md; Option)
        {
            Caption = 'NMd Field';
            OptionMembers = Draft,Posted;
            OptionCaption = 'NMd Draft,NMd Posted';
        }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}
