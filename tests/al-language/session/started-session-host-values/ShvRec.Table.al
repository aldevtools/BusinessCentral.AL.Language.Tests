// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionHostValuesTests.al. Used by no other test.
table 96022 "LT SHV Rec"
{
    DataPerCompany = false;
    DataClassification = SystemMetadata;
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}
