// @expect AL0797 | Table 'MNC Moved 5530' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page names a Moved table as its SourceTable.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 56090 "MNC Moved 5530"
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

page 56091 "MNC Page 5530"
{
    PageType = Card;
    SourceTable = "MNC Moved 5530";

    layout
    {
        area(Content) { field(Code; Rec.Code) { } }
    }
}
