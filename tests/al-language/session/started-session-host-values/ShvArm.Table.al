// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionHostValuesTests.al. Used by no other test.
table 96020 "LT SHV Arm"
{
    DataPerCompany = false;
    DataClassification = SystemMetadata;
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; CaseNo; Code[20]) { }
        field(3; TestSession; Integer) { }
        field(4; Depth; Integer) { }
        field(5; TestCompany; Text[50]) { }
        field(6; TestUser; Text[132]) { }
        field(7; TestUserSid; Guid) { }
        field(8; TestToday; Date) { }
        field(9; OtherCompany; Text[50]) { }
        field(10; TestWorkDate; Date) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}
