table 99791 "Repro Setup"
{
    fields
    {
        field(1; "Primary Key"; Code[10]) { }
        field(2; "Default Place"; Code[20])
        {
            TableRelation = if ("Default Place" = filter(<> '''''''''''''')) "Repro Place".Code;
        }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}
