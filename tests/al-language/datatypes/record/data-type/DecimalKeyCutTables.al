// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: tables DKC Pk (Decimal primary key) and DKC Uq (Decimal unique secondary key, Integer primary key), Probe Observer (69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app); every literal asserted below is what those tiers produced, all three gave identical values.
// Facts: none; this file holds the tables. The measured rules are in the header of DecimalKeyCutPk.al (stored tables) and DecimalKeyCutRefTmp.al and DecimalKeyCutTmpStored.al (temporary tables).
// Version differences: none.
// BC versions: 27, 28, 29
// local object: the probe needs its own tables with a Decimal primary key and a unique Decimal key.


table 76114 "DKC Pk"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 76115 "DKC Uq"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueDc; Dc) { Unique = true; }
    }
}
