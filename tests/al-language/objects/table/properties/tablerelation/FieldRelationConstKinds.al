// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app). Own objects 57140..57142 and 57210: the enum 57140, the related table 57141, the
//   source table 57142, the test codeunit 57210.
// local object: the source fields, their TableRelation and the type of the condition fields are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of a TableRelation of one if branch without an else whose
//   condition is a const() of a kind that FieldRelationFieldNoMoreShapes.al and FieldRelationFieldNoTypePairs.al do not have, and of one with
//   three conditions. A companion of the FieldRelationFieldNo*.al files in this folder. One kind is there already: a const() on a Text field,
//   in the TypePairs file (field 59253 of a table extension of "Item Category", cell extensionfilter_baseapp_oneconst: 0/0). Here it is on a
//   plain table (field 18), and with a named field (field 19).
// Each cell reads one field with Record.Get on the Field table and gives RelationTableNo/RelationFieldNo; "no row": Get found none.
// MEASURED in run 50650682884, the same on BC 27.5, 28.5 and 29.0: the 14 conditional cells gave 0/0, as every other conditional
//   relation does, and the controls (fields 30 and 31) gave 57141/0 for the relation onto the table without a field and 57141/2 for the
//   one onto its field Aisle, so a reading that gives 0/0 for every field of table 57142 fails them. Ground of the controls: the measured
//   unconditional cells of corpus pull requests 2287, 2324 and 2274 (the related table and 0 for a relation that names no field, the
//   number of the field for one that names one).
// Cells, by the name of the test FieldTable_<Group>:
//   ConstKinds   an if branch with a const condition on the blank first member of an Option, on an Enum, a Boolean, a Code and a Text
//                field; each plain and with a named field.
//   ConstFilter  a Code const beside a filter condition, and an Enum const beside a filter condition.
//   Conditions   three filter conditions; a const and two filter conditions.
//   Controls     in each test: Control_Plain (field 30, onto the table) and Control_Named (field 31, onto its field Aisle). Each
//                const-kind field is one of them with an if branch around it (the Named fields onto Aisle), so the two controls are also the
//                unconditional twins of every kind: each pair differs only in the if branch.
// Ground: one and two conditions, a filter and a const on an Option member, a blank Option member that is not the first, and a DateTime
//   and a const on a Text field of a table extension (corpus pull requests 2287 and 2324): 0/0 on BC 27.5, 28.5 and 29.0, as the 14 cells here.
// Nothing is written and no row is read but those of the Field table.
// BC versions: 27, 28, 29 by CI

enum 57140 "MD RelKind Sort"
{
    Extensible = false;

    value(0; X) { }
    value(1; Y) { }
}

table 57141 "MD RelKind Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Aisle; Code[20]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57142 "MD RelKind Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = A,B,C; }
        field(3; Level; Integer) { }
        field(4; Slot; Option) { OptionMembers = " ",A,B; }
        field(5; Sort; Enum "MD RelKind Sort") { }
        field(6; Flag; Boolean) { }
        field(7; Tag; Code[20]) { }
        field(8; Label; Text[20]) { }
        field(10; ConstKinds_BlankFirst; Code[20]) { TableRelation = if (Slot = const(" ")) "MD RelKind Target"; }
        field(11; ConstKinds_BlankFirstNamed; Code[20]) { TableRelation = if (Slot = const(" ")) "MD RelKind Target".Aisle; }
        field(12; ConstKinds_Enum; Code[20]) { TableRelation = if (Sort = const(Y)) "MD RelKind Target"; }
        field(13; ConstKinds_EnumNamed; Code[20]) { TableRelation = if (Sort = const(Y)) "MD RelKind Target".Aisle; }
        field(14; ConstKinds_Boolean; Code[20]) { TableRelation = if (Flag = const(true)) "MD RelKind Target"; }
        field(15; ConstKinds_BooleanNamed; Code[20]) { TableRelation = if (Flag = const(true)) "MD RelKind Target".Aisle; }
        field(16; ConstKinds_Code; Code[20]) { TableRelation = if (Tag = const('X')) "MD RelKind Target"; }
        field(17; ConstKinds_CodeNamed; Code[20]) { TableRelation = if (Tag = const('X')) "MD RelKind Target".Aisle; }
        field(18; ConstKinds_Text; Code[20]) { TableRelation = if (Label = const('X')) "MD RelKind Target"; }
        field(19; ConstKinds_TextNamed; Code[20]) { TableRelation = if (Label = const('X')) "MD RelKind Target".Aisle; }
        field(20; ConstFilter_Code; Code[20]) { TableRelation = if (Tag = const('X'), Kind = filter(A | B)) "MD RelKind Target"; }
        field(21; ConstFilter_Enum; Code[20]) { TableRelation = if (Sort = const(Y), Kind = filter(A | B)) "MD RelKind Target"; }
        field(22; Conditions_ThreeFilters; Code[20]) { TableRelation = if (Kind = filter(A | B), Level = filter(1 .. 5), Tag = filter(<> '')) "MD RelKind Target"; }
        field(23; Conditions_ConstTwoFilters; Code[20]) { TableRelation = if (Kind = const(A), Level = filter(1 .. 5), Tag = filter(<> '')) "MD RelKind Target"; }
        field(30; Control_Plain; Code[20]) { TableRelation = "MD RelKind Target"; }
        field(31; Control_Named; Code[20]) { TableRelation = "MD RelKind Target".Aisle; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 57210 "MD RelKind Tests"
{
    Subtype = Test;

    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; FieldNo: Integer)
    var
        FieldRec: Record Field;
    begin
        if FieldRec.Get(Database::"MD RelKind Source", FieldNo) then
            Observer.Observe(Cell, Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo))
        else
            Observer.Observe(Cell, 'no row');
    end;

    // An if branch with a const condition on the blank first member of an Option, on an Enum, a Boolean, a Code and a Text field.
    // Controls (measured): the two plain relations give the table, and the field when it is named.
    [Test]
    procedure FieldTable_ConstKinds()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'constkinds_blankfirst', 10);
        ObserveRelation(Observer, 'constkinds_blankfirstnamed', 11);
        ObserveRelation(Observer, 'constkinds_enum', 12);
        ObserveRelation(Observer, 'constkinds_enumnamed', 13);
        ObserveRelation(Observer, 'constkinds_boolean', 14);
        ObserveRelation(Observer, 'constkinds_booleannamed', 15);
        ObserveRelation(Observer, 'constkinds_code', 16);
        ObserveRelation(Observer, 'constkinds_codenamed', 17);
        ObserveRelation(Observer, 'constkinds_text', 18);
        ObserveRelation(Observer, 'constkinds_textnamed', 19);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('constkinds_blankfirst', '0/0');
        Observer.Expect('constkinds_blankfirstnamed', '0/0');
        Observer.Expect('constkinds_enum', '0/0');
        Observer.Expect('constkinds_enumnamed', '0/0');
        Observer.Expect('constkinds_boolean', '0/0');
        Observer.Expect('constkinds_booleannamed', '0/0');
        Observer.Expect('constkinds_code', '0/0');
        Observer.Expect('constkinds_codenamed', '0/0');
        Observer.Expect('constkinds_text', '0/0');
        Observer.Expect('constkinds_textnamed', '0/0');
        Observer.Expect('control_plain', '57141/0');
        Observer.Expect('control_named', '57141/2');
        Observer.Verify();
    end;

    // A Code const and an Enum const beside a filter condition. Controls (measured): fields 30 and 31.
    [Test]
    procedure FieldTable_ConstFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'constfilter_code', 20);
        ObserveRelation(Observer, 'constfilter_enum', 21);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('constfilter_code', '0/0');
        Observer.Expect('constfilter_enum', '0/0');
        Observer.Expect('control_plain', '57141/0');
        Observer.Expect('control_named', '57141/2');
        Observer.Verify();
    end;

    // Three conditions: three filters, and a const with two filters. Controls (measured): fields 30 and 31.
    [Test]
    procedure FieldTable_Conditions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'conditions_threefilters', 22);
        ObserveRelation(Observer, 'conditions_consttwofilters', 23);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('conditions_threefilters', '0/0');
        Observer.Expect('conditions_consttwofilters', '0/0');
        Observer.Expect('control_plain', '57141/0');
        Observer.Expect('control_named', '57141/2');
        Observer.Verify();
    end;
}
