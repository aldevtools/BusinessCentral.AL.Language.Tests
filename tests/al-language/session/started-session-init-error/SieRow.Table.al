// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionInitErrorTests.al. Used by no other test.
table 96151 "LT SIE Row"
{
    DataPerCompany = false;
    DataClassification = SystemMetadata;
    fields
    {
        field(1; EntryNo; Integer) { AutoIncrement = true; }
        field(2; Kind; Code[10]) { }
        field(3; Sid; Integer) { }
        field(4; OutId; Integer) { }
        field(5; Ok; Boolean) { }
        field(6; Lvl; Integer) { }
    }
    keys { key(PK; EntryNo) { Clustered = true; } key(K; Kind) { } }
}
