// @expect AL0797 | Table 'MNC Moved 5603' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5603' is moved. Reason: Moved to another app.. Tag: 1.0.
// The OnRun trigger of a codeunit and the OnPreReport trigger of a report: Database::, AL0797 each.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57851 "MNC Moved 5603"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 57852 "MNC CU 5603"
{
    trigger OnRun()
        var I: Integer; begin I := Database::"MNC Moved 5603"; end;
}

report 57853 "MNC Report 5603"
{
    trigger OnPreReport()
        var I: Integer; begin I := Database::"MNC Moved 5603"; end;
}
