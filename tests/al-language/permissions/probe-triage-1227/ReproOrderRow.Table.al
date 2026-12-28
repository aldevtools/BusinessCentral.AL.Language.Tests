table 99799 "Repro Order Row 1228"
{
    fields
    {
        field(1; "Order No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Item No."; Code[20]) { }
    }

    keys
    {
        key(PK; "Order No.", "Line No.") { Clustered = true; }
    }
}
