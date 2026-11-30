// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-tables
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the target tables of FieldRelationFieldNo.al: 75920 "RFN Target One" (key Code[20]),
//   75927 "RFN Target Int Code" (key Integer, Code[20]) and 75928 "RFN Target Code Int" (key Code[20], Integer); own objects 75935
//   (MD RelFieldNo IntKey Src) and 75936 (MD RelFieldNo IntKey Tests)
// Probe (AL Runner issue 8592, a follow-up of corpus pull requests 1546 and 1688): Field.RelationTableNo and RelationFieldNo, read
//   as in FieldRelationFieldNo.al ('<RelationTableNo>/<RelationFieldNo>' from the Field table), of fields whose SOURCE table is
//   keyed by one Integer field. FieldRelationFieldNo.al measures the mixed-type targets only from a source keyed by (Integer,
//   Code[20]) ("RFN Source Keyed") and from sources keyed by (Code[20], Integer) or Code[20]; from the Integer-keyed "RFN Source" it
//   measures only one-field and (Code[10], Code[10]) targets. Cells, each in a test of its own:
//   - a Code[20] field whose TableRelation names a table and no field, onto the (Integer, Code[20]) and the (Code[20], Integer)
//     target;
//   - controls: the same onto the one-field Code[20] target, and relations that name a field of each mixed-type target (K2 of
//     (Integer, Code[20]), K1 of (Code[20], Integer));
//   - neighbors: an Integer field and a Code[10] field, with no field named, onto both mixed-type targets.
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session); asserted for BC 28 and later, and BC 27.5 observes them
//   until CI has measured it.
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
#if BC28PLUS
        Observer.Expect('code[20] to (integer, code[20])', '75927/0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_CodeToCodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] to (code[20], integer)', SourceRow(11));
#if BC28PLUS
        Observer.Expect('code[20] to (code[20], integer)', '75928/0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_ControlCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] to (code[20])', SourceRow(12));
#if BC28PLUS
        Observer.Expect('code[20] to (code[20])', '75920/0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FieldTable_IntKeySource_NamedField_CodeToIntegerCodeKeySecondField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] to (integer, code[20]).K2', SourceRow(13));
#if BC28PLUS
        Observer.Expect('code[20] to (integer, code[20]).K2', '75927/2');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FieldTable_IntKeySource_NamedField_CodeToCodeIntegerKeyFirstField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[20] to (code[20], integer).K1', SourceRow(18));
#if BC28PLUS
        Observer.Expect('code[20] to (code[20], integer).K1', '75928/1');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_IntegerToIntegerCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('integer to (integer, code[20])', SourceRow(14));
#if BC28PLUS
        Observer.Expect('integer to (integer, code[20])', '75927/0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_IntegerToCodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('integer to (code[20], integer)', SourceRow(15));
#if BC28PLUS
        Observer.Expect('integer to (code[20], integer)', '75928/0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_Code10ToIntegerCodeKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[10] to (integer, code[20])', SourceRow(16));
#if BC28PLUS
        Observer.Expect('code[10] to (integer, code[20])', '75927/0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FieldTable_IntKeySource_NoField_Code10ToCodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('code[10] to (code[20], integer)', SourceRow(17));
#if BC28PLUS
        Observer.Expect('code[10] to (code[20], integer)', '75928/0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;
}
