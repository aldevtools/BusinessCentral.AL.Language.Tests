// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-tables
// Scope: in-scope
// Fixtures used: Probe Observer (69160); of FieldRelationFieldNo.al: 75920 "RFN Target One" (key Code[20]), 75921 "RFN Target Key
//   Five" (key Integer, field 5), 75927 "RFN Target Int Code" (key Integer, Code[20]), 75928 "RFN Target Code Int" (key Code[20],
//   Integer); own objects 75935 (MD RelFieldNo IntKey Src), 75936 (MD RelFieldNo IntKey Tests), 75937-75943 (key-field tables)
// Probe (AL Runner issue 8592, a follow-up of corpus pull requests 1546 and 1688): Field.RelationTableNo and RelationFieldNo, read
//   as in FieldRelationFieldNo.al ('<RelationTableNo>/<RelationFieldNo>'), of fields whose SOURCE table is keyed by one Integer
//   field. FieldRelationFieldNo.al measures the mixed-type targets only from sources keyed by (Integer, Code[20]), (Code[20],
//   Integer) or Code[20]; from the Integer-keyed "RFN Source" only one-field and (Code[10], Code[10]) targets. Cells, one test each:
//   - a Code[20] field whose TableRelation names a table and no field, onto the (Integer, Code[20]) and the (Code[20], Integer)
//     target; controls: the same onto the one-field Code[20] target, and relations that name K2 of (Integer, Code[20]) and K1 of
//     (Code[20], Integer); neighbors: an Integer and a Code[10] field, no field named, onto both mixed-type targets;
//   - key fields (tables 75937-75943, at the end): the table's only key field, related with no field named: an Integer key onto
//     75927 and 75928, plain and NotBlank; an Integer key onto 75921 (the control); a Code[20] key onto 75927 and 75928. Each reads
//     RelationFieldNo 0: 75927/0 and 75928/0, and 75921/0 for the control.
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session). CI on 27.5 gave the same readings, both 27.5 legs alike, so
//   they hold on every version with no version guard.
// BC versions: 27, 28, 29 by CI

// local object: the source table keyed by one Integer field; its related fields are what is under test.
table 75935 "MD RelFieldNo IntKey Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(10; CodeToIntCode; Code[20]) { TableRelation = "RFN Target Int Code"; }
        field(11; CodeToCodeInt; Code[20]) { TableRelation = "RFN Target Code Int"; }
        field(12; ControlCodeKey; Code[20]) { TableRelation = "RFN Target One"; }
        field(13; NamedIntCodeK2; Code[20]) { TableRelation = "RFN Target Int Code".K2; }
        field(14; IntToIntCode; Integer) { TableRelation = "RFN Target Int Code"; }
        field(15; IntToCodeInt; Integer) { TableRelation = "RFN Target Code Int"; }
        field(16; Code10ToIntCode; Code[10]) { TableRelation = "RFN Target Int Code"; }
        field(17; Code10ToCodeInt; Code[10]) { TableRelation = "RFN Target Code Int"; }
        field(18; NamedCodeIntK1; Code[20]) { TableRelation = "RFN Target Code Int".K1; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 75936 "MD RelFieldNo IntKey Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure SourceRow(FieldNo: Integer): Text
    var
        FieldRec: Record Field;
    begin
        FieldRec.Get(Database::"MD RelFieldNo IntKey Src", FieldNo);
        exit(Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo));
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_CodeToIntegerCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] to (integer, code[20])', SourceRow(10));
        Observer.Expect('code[20] to (integer, code[20])', '75927/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_CodeToCodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] to (code[20], integer)', SourceRow(11));
        Observer.Expect('code[20] to (code[20], integer)', '75928/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_ControlCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] to (code[20])', SourceRow(12));
        Observer.Expect('code[20] to (code[20])', '75920/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_IntKeySource_NamedField_CodeToIntegerCodeKeySecondField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] to (integer, code[20]).K2', SourceRow(13));
        Observer.Expect('code[20] to (integer, code[20]).K2', '75927/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_IntKeySource_NamedField_CodeToCodeIntegerKeyFirstField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] to (code[20], integer).K1', SourceRow(18));
        Observer.Expect('code[20] to (code[20], integer).K1', '75928/1');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_IntegerToIntegerCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('integer to (integer, code[20])', SourceRow(14));
        Observer.Expect('integer to (integer, code[20])', '75927/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_IntegerToCodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('integer to (code[20], integer)', SourceRow(15));
        Observer.Expect('integer to (code[20], integer)', '75928/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_Code10ToIntegerCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[10] to (integer, code[20])', SourceRow(16));
        Observer.Expect('code[10] to (integer, code[20])', '75927/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_Code10ToCodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[10] to (code[20], integer)', SourceRow(17));
        Observer.Expect('code[10] to (code[20], integer)', '75928/0');
        Observer.Verify();
    end;

    // Review of corpus pull request 1745: the related field IS its table's only key field (field 1), with a relation that names
    // no field: an Integer key onto the (Integer, Code[20]) and the (Code[20], Integer) target, plain and with NotBlank = true;
    // an Integer key onto "RFN Target Key Five" (key Integer on field 5) as the control; and a Code[20] key onto both targets.
    // Tables 75937-75943 at the end of this file. Same reading as above: '<RelationTableNo>/<RelationFieldNo>' of field 1.
    // Measured on a local BC 29.0.54011.57673; CI on 27.5 gave the same readings, so they hold with no version guard.
    local procedure KeyFieldRow(TableNo: Integer): Text
    var
        FieldRec: Record Field;
    begin
        FieldRec.Get(TableNo, 1);
        exit(Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo));
    end;

    [Test]
    procedure FieldTable_KeyField_Integer_NoField_ToIntegerCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('integer key field to (integer, code[20])', KeyFieldRow(Database::"MD RelFieldNo IntPK IntCode"));
        Observer.Expect('integer key field to (integer, code[20])', '75927/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_KeyField_Integer_NoField_ToCodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('integer key field to (code[20], integer)', KeyFieldRow(Database::"MD RelFieldNo IntPK CodeInt"));
        Observer.Expect('integer key field to (code[20], integer)', '75928/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_KeyField_IntegerNotBlank_NoField_ToIntegerCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('integer key field, NotBlank, to (integer, code[20])', KeyFieldRow(Database::"MD RelFieldNo IntPK IntCode NB"));
        Observer.Expect('integer key field, NotBlank, to (integer, code[20])', '75927/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_KeyField_IntegerNotBlank_NoField_ToCodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('integer key field, NotBlank, to (code[20], integer)', KeyFieldRow(Database::"MD RelFieldNo IntPK CodeInt NB"));
        Observer.Expect('integer key field, NotBlank, to (code[20], integer)', '75928/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_KeyField_Integer_NoField_ControlKeyFive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('integer key field to (integer) on field 5, control', KeyFieldRow(Database::"MD RelFieldNo IntPK KeyFive"));
        Observer.Expect('integer key field to (integer) on field 5, control', '75921/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_KeyField_Code_NoField_ToIntegerCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] key field to (integer, code[20])', KeyFieldRow(Database::"MD RelFieldNo CodePK IntCode"));
        Observer.Expect('code[20] key field to (integer, code[20])', '75927/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_KeyField_Code_NoField_ToCodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] key field to (code[20], integer)', KeyFieldRow(Database::"MD RelFieldNo CodePK CodeInt"));
        Observer.Expect('code[20] key field to (code[20], integer)', '75928/0');
        Observer.Verify();
    end;
}

// local object: its only key field (field 1, Integer) is the related field under test.
table 75937 "MD RelFieldNo IntPK IntCode"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; KeyField; Integer) { TableRelation = "RFN Target Int Code"; }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; KeyField) { Clustered = true; }
    }
}

// local object: its only key field (field 1, Integer) is the related field under test.
table 75938 "MD RelFieldNo IntPK CodeInt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; KeyField; Integer) { TableRelation = "RFN Target Code Int"; }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; KeyField) { Clustered = true; }
    }
}

// local object: its only key field (field 1, Integer) is the related field under test, with NotBlank = true.
table 75939 "MD RelFieldNo IntPK IntCode NB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; KeyField; Integer) { NotBlank = true; TableRelation = "RFN Target Int Code"; }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; KeyField) { Clustered = true; }
    }
}

// local object: its only key field (field 1, Integer) is the related field under test, with NotBlank = true.
table 75940 "MD RelFieldNo IntPK CodeInt NB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; KeyField; Integer) { NotBlank = true; TableRelation = "RFN Target Code Int"; }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; KeyField) { Clustered = true; }
    }
}

// local object: its only key field (field 1, Integer) is the related field under test.
table 75941 "MD RelFieldNo IntPK KeyFive"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; KeyField; Integer) { TableRelation = "RFN Target Key Five"; }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; KeyField) { Clustered = true; }
    }
}

// local object: its only key field (field 1, Code[20]) is the related field under test.
table 75942 "MD RelFieldNo CodePK IntCode"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; KeyField; Code[20]) { TableRelation = "RFN Target Int Code"; }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; KeyField) { Clustered = true; }
    }
}

// local object: its only key field (field 1, Code[20]) is the related field under test.
table 75943 "MD RelFieldNo CodePK CodeInt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; KeyField; Code[20]) { TableRelation = "RFN Target Code Int"; }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; KeyField) { Clustered = true; }
    }
}
