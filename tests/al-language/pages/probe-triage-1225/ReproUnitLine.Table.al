table 99951 "Repro Unit Line"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Item No."; Code[20]) { }
        field(3; "Unit Code"; Code[10])
        {
            TableRelation = "Repro Unit"."Code" where("Item No." = field("Item No."));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
