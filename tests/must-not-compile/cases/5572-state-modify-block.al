// @expect AL0797 | Table 'MNC Moved 5572' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5572' is moved. Reason: Moved to another app.. Tag: 1.0.
// The modify block that sets the relation is Pending or Removed. Only AL0797 is reported: the ObsoleteState of a modify block is itself AL0246 (case 5620 to 5622), which the AL0797 hides here. For the state of the field a modify block changes, see 5623 to 5628.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57350 "MNC Moved 5572"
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

table 57351 "MNC Host 5572P"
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

tableextension 57352 "MNC Ext 5572P" extends "MNC Host 5572P"
{
    fields
    {
        modify(Rel) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; TableRelation = "MNC Moved 5572"; }
    }
}

table 57361 "MNC Host 5572R"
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

tableextension 57362 "MNC Ext 5572R" extends "MNC Host 5572R"
{
    fields
    {
        modify(Rel) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; TableRelation = "MNC Moved 5572"; }
    }
}
