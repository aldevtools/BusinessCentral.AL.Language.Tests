// The source table of tests/al-language/objects/table/properties/tablerelation/FieldRelationFieldNoAppCombinations.al: fields that cross-app fixture B
// declares on its own table, onto a table of B, of Base Application and of cross-app fixture A (al-runner issue 10396). No code uses it.

table 93989 "LT RAC XB Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; OntoOwnApp; Code[20])
        {
            TableRelation = "LT BW XB Master";
        }
        field(3; OntoBaseApp; Code[20])
        {
            TableRelation = Vendor;
        }
        field(4; OntoXAppA; Code[20])
        {
            TableRelation = "LT BW XA Base";
        }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}
