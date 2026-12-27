// @expect AL0797 | Table 'MNC Moved 5584' is moved. Reason: Moved to another app.. Tag: 1.0.
// @depends AL Language XApp A,AL Language XApp B,Base Application,System Application
// This app depends on fixture A and fixture B: the live table of the same name is visible, so the stub name compiles. The own Moved table below is the one AL0797.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57710 "MNC Moved 5584"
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

codeunit 57711 "MNC CU 5584"
{
    procedure P()
    var
        R: Record "MNC Moved 5584";
    begin
        R.Init();
    end;
}

codeunit 57712 "MNC CU live5584"
{
    procedure P()
    var
        R: Record "LT MV XA Probe Row";
    begin
        R.Init();
    end;
}
