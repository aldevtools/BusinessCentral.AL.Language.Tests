table 66874 "LT NZ Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; T; Text[30]) { }
        field(3; N; Integer) { }
        field(4; D; Date) { }
        field(5; M; Text[30]) { }
        field(6; L; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 66875 "LT NZ Sub"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; No; Integer) { }
        field(3; V; Text[30]) { }
    }
    keys { key(PK; Id, No) { Clustered = true; } }
}

table 66876 "LT NZ Buf"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Body; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
