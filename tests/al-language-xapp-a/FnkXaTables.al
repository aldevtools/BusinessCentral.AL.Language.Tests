// Objects of cross-app fixture A for record/filters/FieldNoGlobalFilterMatrixKeys.al (corpus PR 2363): base tables (7) whose table extensions come
//   from fixture B, fixture C and the corpus app. Tables only; the cells are in the test file.

table 88537 "REC FNK XM Base"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 88538 "REC FNK XM B"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 88539 "REC FNK XM C"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 88540 "REC FNK XM Late"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 88541 "REC FNK XM All"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 88542 "REC FNK X2 Base"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3) { Clustered = true; }
    }
}

table 88543 "REC FNK X2 Late"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3) { Clustered = true; }
    }
}

