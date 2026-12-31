// Fixtures for record/table-properties/TestCdsLongTableNames.al.
// The compiler accepts a name of more than 30 characters only for a TableType = CDS table. Each name starts with its own length
// (P30, P31, P36, C36, P100, P101, P118), so a value cut to 30 characters is visible. C36 alone declares a Caption.
// N30 is the Normal-table control. "Short VTL Cds" is the CDS table with a name under 30 characters.
table 70348 "Short VTL Cds"
{
    TableType = CDS;
    ExternalName = 'short';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Name; Text[100]) { ExternalName = 'n'; ExternalType = 'String'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70340 "P30 ABCDEFGHIJ KLMNOPQRS TUVWX"
{
    TableType = CDS;
    ExternalName = 't30';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Name; Text[100]) { ExternalName = 'n'; ExternalType = 'String'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70341 "P31 ABCDEFGHIJ KLMNOPQRS TUVWXY"
{
    TableType = CDS;
    ExternalName = 't31';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Name; Text[100]) { ExternalName = 'n'; ExternalType = 'String'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70342 "P36 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abc"
{
    TableType = CDS;
    ExternalName = 't36';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Name; Text[100]) { ExternalName = 'n'; ExternalType = 'String'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70343 "C36 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abc"
{
    TableType = CDS;
    ExternalName = 'c36';
    Caption = 'Caption of fifty characters for the CDS probe tabl';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Name; Text[100]) { ExternalName = 'n'; ExternalType = 'String'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70344 "P100 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TUVWX"
{
    TableType = CDS;
    ExternalName = 't100';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Name; Text[100]) { ExternalName = 'n'; ExternalType = 'String'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70345 "P101 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TUVWXY"
{
    TableType = CDS;
    ExternalName = 't101';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Name; Text[100]) { ExternalName = 'n'; ExternalType = 'String'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70346 "P118 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmn"
{
    TableType = CDS;
    ExternalName = 't118';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'id'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Name; Text[100]) { ExternalName = 'n'; ExternalType = 'String'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70347 "N30 ABCDEFGHIJ KLMNOPQRS TUVWX"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; Name; Text[100]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

permissionset 70300 "ALT CDS Long Names"
{
    Assignable = true;
    Permissions =
        tabledata "P36 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abc" = R,
        tabledata "P118 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmn" = R;
}
