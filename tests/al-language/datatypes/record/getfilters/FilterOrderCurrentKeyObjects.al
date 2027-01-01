// Tables for "GFS Key Find Shape Tests" (FilterOrderCurrentKeyTests.al): each has a FlowField without a CalcFormula.
table 88912 "GFS Cur AB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K; A, B) { }
    }
}

table 88913 "GFS Cur ABC"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; C; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K; A, B, C) { }
    }
}

// The secondary key ends in the first primary key field.
table 88914 "GFS Cur AP"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; P; Integer) { }
        field(2; Q; Integer) { }
        field(3; A; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; P, Q) { Clustered = true; }
        key(K; A, P) { }
    }
}

// The secondary key starts with the last primary key field.
table 88915 "GFS Cur QA"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; P; Integer) { }
        field(2; Q; Integer) { }
        field(3; A; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; P, Q) { Clustered = true; }
        key(K; Q, A) { }
    }
}

// Two keys start with A.
table 88916 "GFS Cur Two"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; C; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K1; A, C) { }
        key(K2; A, B) { }
    }
}

// A longer key is declared before the key that is exactly A.
table 88917 "GFS Cur Exact"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K1; A, B) { }
        key(K2; A) { }
    }
}

table 88918 "GFS Cur Guid"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Guid) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
    }
}
