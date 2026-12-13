// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects tables 82986..82990 (RFK Dim, RFK Dim Value, RFK Set Entry, RFK Post Code, RFK Doc
//   Header) and codeunit 82986 "RFK RelationFieldNo Shapes"
// local object: the source and target tables' primary keys are what is under test.
// Probe (al-runner issue 10396; neighbor of FieldRelationFieldNo.al and FieldRelationFieldNoIntKeySource.al, corpus PRs
//   1546, 1688 and 1745): Field.RelationTableNo and Field.RelationFieldNo of a TableRelation that names a table and no
//   field, in three source/target key shapes those files do not have:
//   - a Code[20] field with NotBlank, the FIRST field of its own (Code[20], Code[20]) key, onto a table keyed by one
//     Code[20] field;
//   - an Integer field outside its own (Code[20]) key, onto a table keyed by (Integer, Code[20]);
//   - a Code[20] field outside its own (Code[20]) key, onto a table keyed by (Code[20], Text[30]), with and without
//     ValidateTableRelation = false.
//   These are the key shapes of three Base Application fields (Dimension Value."Dimension Code", Sales Invoice
//   Header."Dimension Set ID" and ."Ship-to Post Code"), here on invented tables. Each cell reads 'RelationTableNo/
//   RelationFieldNo' from the Field table. Nothing is written.
//   Control: a Text[30] field whose TableRelation names field 2 (City) of the table keyed by (Code[20], Text[30]).
// Facts:
//   - RelationFieldNo is 0 in every cell that names no field; RelationTableNo is the target table (measured by this pull
//     request's CI on 27.5, 28.5 and 29.0, the same on all three).
//   - Observe round: the control FieldTable_NamedField_City_Control ends with Observer.Finish() and fails on purpose; the next
//     commit asserts its reading.
// BC versions: 27, 28, 29 by CI
table 82986 "RFK Dim"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 82987 "RFK Dim Value"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Dim Code"; Code[20])
        {
            NotBlank = true;
            TableRelation = "RFK Dim";
        }
        field(2; "Code"; Code[20]) { }
    }
    keys
    {
        key(PK; "Dim Code", "Code") { Clustered = true; }
    }
}

table 82988 "RFK Set Entry"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Set ID"; Integer) { }
        field(2; "Dim Code"; Code[20]) { }
    }
    keys
    {
        key(PK; "Set ID", "Dim Code") { Clustered = true; }
    }
}

table 82989 "RFK Post Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; City; Text[30]) { }
    }
    keys
    {
        key(PK; "Code", City) { Clustered = true; }
    }
}

table 82990 "RFK Doc Header"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Set ID"; Integer)
        {
            TableRelation = "RFK Set Entry";
        }
        field(3; "Ship Post Code"; Code[20])
        {
            TableRelation = "RFK Post Code";
            ValidateTableRelation = false;
        }
        field(4; "Post Code"; Code[20])
        {
            TableRelation = "RFK Post Code";
        }
        field(5; City; Text[30])
        {
            TableRelation = "RFK Post Code".City;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 82986 "RFK RelationFieldNo Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure FieldRow(TableNo: Integer; FieldNo: Integer): Text
    var
        FieldRec: Record Field;
    begin
        FieldRec.Get(TableNo, FieldNo);
        exit(Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo));
    end;

    [Test]
    procedure FieldTable_NoField_FirstOfCodeCodeKey_NotBlank_OntoCodeKey()
    var
        Row: Record "RFK Dim Value";
    begin
        if FieldRow(Database::"RFK Dim Value", Row.FieldNo("Dim Code")) <> '82986/0' then
            Error('RelationTableNo/RelationFieldNo: %1', FieldRow(Database::"RFK Dim Value", Row.FieldNo("Dim Code")));
    end;

    [Test]
    procedure FieldTable_NoField_IntegerOutsideCodeKey_OntoIntegerCodeKey()
    var
        Row: Record "RFK Doc Header";
    begin
        if FieldRow(Database::"RFK Doc Header", Row.FieldNo("Set ID")) <> '82988/0' then
            Error('RelationTableNo/RelationFieldNo: %1', FieldRow(Database::"RFK Doc Header", Row.FieldNo("Set ID")));
    end;

    [Test]
    procedure FieldTable_NoField_CodeOutsideCodeKey_OntoCodeTextKey_NoValidate()
    var
        Row: Record "RFK Doc Header";
    begin
        if FieldRow(Database::"RFK Doc Header", Row.FieldNo("Ship Post Code")) <> '82989/0' then
            Error('RelationTableNo/RelationFieldNo: %1', FieldRow(Database::"RFK Doc Header", Row.FieldNo("Ship Post Code")));
    end;

    [Test]
    procedure FieldTable_NoField_CodeOutsideCodeKey_OntoCodeTextKey()
    var
        Row: Record "RFK Doc Header";
    begin
        if FieldRow(Database::"RFK Doc Header", Row.FieldNo("Post Code")) <> '82989/0' then
            Error('RelationTableNo/RelationFieldNo: %1', FieldRow(Database::"RFK Doc Header", Row.FieldNo("Post Code")));
    end;

    [Test]
    procedure FieldTable_NamedField_City_Control()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "RFK Doc Header";
    begin
        Observer.Observe('city', FieldRow(Database::"RFK Doc Header", Row.FieldNo(City)));
        Observer.Finish();
    end;
}
