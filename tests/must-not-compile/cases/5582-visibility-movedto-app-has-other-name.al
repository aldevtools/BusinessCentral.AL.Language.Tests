// @expect AL0797 | Table 'MNC Moved 5582' is moved. Reason: Moved to another app.. Tag: 1.0.
// @depends AL Language XApp A,Base Application,System Application
// MovedTo names a visible app (fixture A) that declares no table of this name: still AL0797.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57650 "MNC Moved 5582"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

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

codeunit 57651 "MNC CU 5582"
{
    procedure P()
    var
        R: Record "MNC Moved 5582";
    begin
        R.Init();
    end;
}
