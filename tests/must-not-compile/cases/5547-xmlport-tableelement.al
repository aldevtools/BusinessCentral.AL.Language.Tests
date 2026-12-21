// @expect AL0797 | Table 'MNC Moved 5547' is moved. Reason: Moved to another app.. Tag: 1.0.
// An XmlPort table element over a Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 56600 "MNC Moved 5547"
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

xmlport 56601 "MNC XmlPort 5547"
{
    schema
    {
        textelement(Root)
        {
            tableelement(E; "MNC Moved 5547") { fieldelement(C; E.Code) { } }
        }
    }
}
