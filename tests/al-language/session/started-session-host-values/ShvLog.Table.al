// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionHostValuesTests.al. Used by no other test.
table 96021 "LT SHV Log"
{
    DataPerCompany = false;
    DataClassification = SystemMetadata;
    fields
    {
        field(1; EntryNo; Integer) { AutoIncrement = true; }
        field(2; CaseNo; Code[20]) { }
        field(3; Place; Code[20]) { }
        field(4; Fn; Code[20]) { }
        field(5; Val; Text[250]) { }
    }
    keys { key(PK; EntryNo) { Clustered = true; } }
}
