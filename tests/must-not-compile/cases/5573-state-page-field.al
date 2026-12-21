// @expect AL0797 | Table 'MNC Moved 5573' is moved. Reason: Moved to another app.. Tag: 1.0.
// The page control that holds the relation is Pending (Removed is not valid on a page control: AL0169).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57380 "MNC Moved 5573"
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

table 57381 "MNC Host 5573P"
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

page 57382 "MNC Page 5573P"
{
    PageType = Card;
    SourceTable = "MNC Host 5573P";

    layout
    {
        area(Content) { field(Rel; Rec.Rel) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; TableRelation = "MNC Moved 5573"; } }
    }
}
