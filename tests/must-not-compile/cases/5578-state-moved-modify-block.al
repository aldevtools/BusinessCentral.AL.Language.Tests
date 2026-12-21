// @expect AL0797 | Table 'MNC Moved 5578' is moved. Reason: Moved to another app.. Tag: 1.0.
// A modify block that is itself Moved still gets AL0797 (a Moved field or table does not: see the compile anchors). Only AL0797 is reported: the ObsoleteState of a modify block is itself AL0246 (cases 5620 to 5622), which the AL0797 hides here.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57530 "MNC Moved 5578"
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

table 57531 "MNC Host 5578"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Rel; Code[20]) {  }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 57532 "MNC Ext 5578" extends "MNC Host 5578"
{
    fields
    {
        modify(Rel)
        {
            ObsoleteState = Moved;
            ObsoleteReason = 'r';
            ObsoleteTag = '1.0';
            MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';
            TableRelation = "MNC Moved 5578";
        }
    }
}
