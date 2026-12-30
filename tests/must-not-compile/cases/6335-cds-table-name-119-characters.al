// @expect AL0304 | Length of the identifier '"MNC U 6335 ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGH"' cannot exceed 120 characters
// A TableType = CDS table name of 118 characters compiles (tests/al-language/_fixtures/tables/ALTCdsLongNames.al); 119 does not.
table 59700 "MNC U 6335 ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGH"
{
    TableType = CDS;
    ExternalName = 'x';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
