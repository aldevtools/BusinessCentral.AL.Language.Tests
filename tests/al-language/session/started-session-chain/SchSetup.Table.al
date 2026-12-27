// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionChainTests.al. Used by no other test.
table 96023 "LT SCH Setup"
{
    DataPerCompany = false;
    DataClassification = SystemMetadata;
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Ev; Code[10]) { }
        field(3; Mode; Code[10]) { }
        field(4; N; Integer) { }
        field(5; Kids; Integer) { }
        field(6; NextDepth; Integer) { }
        field(7; TestSession; Integer) { }
        field(8; TestCompany; Text[30]) { }
        field(9; Deadline; DateTime) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}
