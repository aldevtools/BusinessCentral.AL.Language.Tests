table 99948 "Repro Mand Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Needs Code"; Boolean) { }
        field(3; "Extra Code"; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
