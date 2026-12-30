// @expect AL0305 | The length of the application object identifier 'MNC U 6331 ABCDEFGHIJABCDEFGHIJ' cannot exceed 30 characters.
// Only a TableType = CDS table may have a name longer than 30 characters; a CRM table may not.
table 59700 "MNC U 6331 ABCDEFGHIJABCDEFGHIJ"
{
    TableType = CRM;
    ExternalName = 'x';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
