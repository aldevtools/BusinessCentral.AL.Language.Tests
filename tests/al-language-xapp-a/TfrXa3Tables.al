// Objects of cross-app fixture A for the third TransferFields probe with a field declared ObsoleteState = Removed (al-runner issue 6924).
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp3.al. Source and target tables whose field comes from a table extension of another app.
// local object: the owner app of the table and of the field are under test.

table 76400 "REC TFR3 H1_BoolCode5 Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76401 "REC TFR3 H1_BoolCode5 Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76405 "REC TFR3 Sdt_Bool Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76416 "REC TFR3 TdsThird_Bool Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76420 "REC TFR3 TdsThird_Int Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76424 "REC TFR3 TdsMainExt_Int Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76427 "REC TFR3 TdsThird_Code Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76431 "REC TFR3 TdsMainExt_Code Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76434 "REC TFR3 TdsThird_Text Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76438 "REC TFR3 TdsMainExt_Text Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76441 "REC TFR3 TdsThird_Dec Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76445 "REC TFR3 TdsMainExt_Dec Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76448 "REC TFR3 TdsThird_Opt Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76452 "REC TFR3 TdsMainExt_Opt Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76455 "REC TFR3 TdsThird_Enum Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76459 "REC TFR3 TdsMainExt_Enum Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76462 "REC TFR3 TdsThird_Date Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76466 "REC TFR3 TdsMainExt_Date Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76469 "REC TFR3 TdsThird_DateTime Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76473 "REC TFR3 TdsMainExt_DateTime Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
