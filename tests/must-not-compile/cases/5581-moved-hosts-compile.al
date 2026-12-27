// @expect AL0797 | Table 'MNC Moved 5581' is moved. Reason: Moved to another app.. Tag: 1.0.
// A Moved table and a Moved field that relate to a Moved table compile; only the plain Record variable at the end is AL0797.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57620 "MNC Moved 5581"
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

table 57621 "MNC Moved Host 5581"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Rel; Code[20]) { TableRelation = "MNC Moved 5581"; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57622 "MNC Host 5581"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Rel; Code[20]) { ObsoleteState = Moved; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8'; TableRelation = "MNC Moved 5581"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 57623 "MNC Anchor 5581"
{
    procedure P()
    var
        R: Record "MNC Moved 5581";
    begin
        R.Init();
    end;
}
