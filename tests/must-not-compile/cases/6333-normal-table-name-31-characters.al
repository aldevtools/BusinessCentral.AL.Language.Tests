// @expect AL0305 | The length of the application object identifier 'MNC U 6333 ABCDEFGHIJABCDEFGHIJ' cannot exceed 30 characters.
// Only a TableType = CDS table may have a name longer than 30 characters; a Normal table may not.
table 57743 "MNC U 6333 ABCDEFGHIJABCDEFGHIJ"
{
    fields { field(1; Id; Guid) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
