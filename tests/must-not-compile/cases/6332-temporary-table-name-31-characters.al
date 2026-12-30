// @expect AL0305 | The length of the application object identifier 'MNC U 6332 ABCDEFGHIJABCDEFGHIJ' cannot exceed 30 characters.
// Only a TableType = CDS table may have a name longer than 30 characters; a temporary table may not.
table 57742 "MNC U 6332 ABCDEFGHIJABCDEFGHIJ"
{
    TableType = Temporary;
    fields { field(1; Id; Guid) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
