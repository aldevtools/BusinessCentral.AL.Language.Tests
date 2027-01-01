// Tables for "GFS Key Find Form Tests" (FilterOrderBareKeyTests.al): each has a FlowField without a CalcFormula.
table 88905 "GFS Key Two"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; B; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; A, B) { Clustered = true; }
    }
}

table 88907 "GFS Key Five"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; B; Integer) { }
        field(3; C; Integer) { }
        field(4; D; Integer) { }
        field(5; E; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; A, B, C, D, E) { Clustered = true; }
    }
}

table 88909 "GFS Key Sec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; U1; Integer) { }
        field(3; UA; Integer) { }
        field(4; UB; Integer) { }
        field(5; N; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(One; U1) { Unique = true; }
        key(Two; UA, UB) { Unique = true; }
        key(Non; N) { }
    }
}

table 88911 "GFS Key Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Code[10]) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
    }
}
