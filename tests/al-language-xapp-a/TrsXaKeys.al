// Tables of cross-app fixture A for the TransferFields probe of a removed source field with further primary key shapes
// (tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedStateMore.al). Each shape is a source table and a target table;
// fixture B adds the removed Code[10] field to the source and the live Code[20] field of the same number to the target.
// local object: the primary key of each table is under test.

table 50330 "REC TRS K Code10 Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 50331 "REC TRS K Code10 Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 50332 "REC TRS K Code50 Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[50]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 50333 "REC TRS K Code50 Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[50]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 50334 "REC TRS K C10C20 Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 50335 "REC TRS K C10C20 Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 50336 "REC TRS K Text Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Text[30]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 50337 "REC TRS K Text Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Text[30]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 50338 "REC TRS K Guid Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 50339 "REC TRS K Guid Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 50340 "REC TRS K Option Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Option) { OptionMembers = Alpha,Beta,Gamma; }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; Kind) { Clustered = true; } }
}

table 50341 "REC TRS K Option Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Option) { OptionMembers = Alpha,Beta,Gamma; }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; Kind) { Clustered = true; } }
}

table 50342 "REC TRS K Date Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Posting Date"; Date) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "Posting Date") { Clustered = true; } }
}

table 50343 "REC TRS K Date Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Posting Date"; Date) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "Posting Date") { Clustered = true; } }
}

table 50344 "REC TRS K Two Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; "Line No."; Integer) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.", "Line No.") { Clustered = true; } }
}

table 50345 "REC TRS K Two Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; "Line No."; Integer) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.", "Line No.") { Clustered = true; } }
}

table 50346 "REC TRS K Three Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; "Line No."; Integer) { }
        field(4; "Posting Date"; Date) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.", "Line No.", "Posting Date") { Clustered = true; } }
}

table 50347 "REC TRS K Three Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; "Line No."; Integer) { }
        field(4; "Posting Date"; Date) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.", "Line No.", "Posting Date") { Clustered = true; } }
}
