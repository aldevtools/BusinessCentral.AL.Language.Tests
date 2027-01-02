// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionInitErrorTests.al. Used by no other test.
table 96150 "LT SIE Setup"
{
    DataPerCompany = false;
    DataClassification = SystemMetadata;
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Ev; Code[10]) { }
        field(3; How; Code[10]) { }
        field(4; Who; Integer) { }
        field(5; Two; Boolean) { }
        field(6; Quiet; Boolean) { }
        field(7; TestSession; Integer) { }
        field(8; TestCompany; Text[30]) { }
        field(9; Deadline; DateTime) { }
        // ids mode: Nest names what starts the next session (RUN or an event), Levels how many sessions the chain holds
        field(10; Nest; Code[10]) { }
        field(11; Levels; Integer) { }
        field(12; FailNext; Boolean) { }
        // ids mode: the level of the session being started
        field(13; Level; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}
