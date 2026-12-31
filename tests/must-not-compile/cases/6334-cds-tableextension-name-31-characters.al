// @expect AL0305 | The length of the application object identifier 'MNC U 6334 ABCDEFGHIJABCDEFGHIJ' cannot exceed 30 characters.
// The longer names of a TableType = CDS table do not apply to a tableextension of it.
table 57744 "MNC U 6334"
{
    TableType = CDS;
    ExternalName = 'x';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57745 "MNC U 6334 ABCDEFGHIJABCDEFGHIJ" extends "MNC U 6334"
{
}
