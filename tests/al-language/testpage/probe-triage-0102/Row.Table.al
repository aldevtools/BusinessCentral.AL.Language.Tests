table 99950 "Repro Explode Row"
{
    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Component No."; Code[20]) { }
        field(3; Selected; Boolean) { }
        field(4; "Show Line"; Boolean) { }
        field(5; Level; Integer) { }
    }
    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}
