table 99950 "Repro Unit"
{
    LookupPageId = "Repro Units";

    fields
    {
        field(1; "Item No."; Code[20]) { }
        field(2; "Code"; Code[10]) { }
    }
    keys
    {
        key(PK; "Item No.", "Code") { Clustered = true; }
    }
}
