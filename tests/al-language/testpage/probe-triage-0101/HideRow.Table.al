table 99950 "Repro Hide Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Is Header"; Boolean) { }
        field(3; Quantity; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
