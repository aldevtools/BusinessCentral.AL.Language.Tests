// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: none. The tables of OpenNewRowDbSource.al, OpenNewRowCount.al and OpenNewRowPageFacts.al (tables 57200 to 57207):
//   an Integer key, a Code key, a Guid key, the Guid key table with a table Caption, with a field InitValue and with a field
//   Caption, a two-field key, and a Guid key table with Boolean, Decimal and Option fields.
// local object: the key types and the table and field properties are what the tests check
// BC versions: 27, 28, 29

table 57200 "PGOR Numbered"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Integer) { DataClassification = SystemMetadata; }
        field(2; Label; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; No) { Clustered = true; } }
}

table 57201 "PGOR Coded"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Label; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

table 57202 "PGOR Setting"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Label; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 57203 "PGOR Setting Cap"
{
    Caption = 'Account Setup';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Label; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 57204 "PGOR Setting Init"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Label; Text[30]) { DataClassification = SystemMetadata; InitValue = 'Init'; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 57205 "PGOR Setting FieldCap"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Label; Text[30]) { DataClassification = SystemMetadata; Caption = 'Display Name'; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 57206 "PGOR Pair"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Line; Integer) { DataClassification = SystemMetadata; }
        field(3; Label; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; Code, Line) { Clustered = true; } }
}

table 57207 "PGOR Typed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Label; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Active; Boolean) { DataClassification = SystemMetadata; }
        field(4; Amount; Decimal) { DataClassification = SystemMetadata; }
        field(5; Kind; Option) { DataClassification = SystemMetadata; OptionMembers = " ",First,Second; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}
