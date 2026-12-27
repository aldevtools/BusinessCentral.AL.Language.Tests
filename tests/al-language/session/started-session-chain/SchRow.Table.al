// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionChainTests.al. Used by no other test.
table 96024 "LT SCH Row"
{
    DataPerCompany = false;
    DataClassification = SystemMetadata;
    fields
    {
        field(1; EntryNo; Integer) { AutoIncrement = true; }
        field(2; Kind; Code[10]) { }
        field(3; Pos; Integer) { }
        field(4; Ok; Boolean) { }
        field(5; Sid; Integer) { }
        field(6; Txt; Text[250]) { }
        // the two ids of the recursion error, 0 when the last error is another one
        field(7; OriginalId; Integer) { }
        field(8; CurrentId; Integer) { }
    }
    keys { key(PK; EntryNo) { Clustered = true; } key(K; Kind, Pos) { } }
}
