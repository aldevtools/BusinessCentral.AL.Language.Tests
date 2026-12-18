// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app). Own objects 57140..57142 and 57210: the enum 57140, the related table 57141, the
//   source table 57142, the test codeunit 57210.
// local object: the source fields, their TableRelation and the type of the condition fields are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of a TableRelation of one if branch without an else whose
//   condition is a const() of a kind that FieldRelationFieldNoMoreShapes.al and FieldRelationFieldNoTypePairs.al do not have, and of one with
//   three conditions. A companion of the FieldRelationFieldNo*.al files in this folder.
// Each cell reads one field with Record.Get on the Field table and gives RelationTableNo/RelationFieldNo; "no row": Get found none.
// PREDICTED, not measured yet: 0/0, as for every other conditional relation.
// Cells, by the name of the test FieldTable_<Group>:
//   ConstKinds   an if branch with a const condition on the blank first member of an Option, on an Enum, a Boolean, a Code and a Text
//                field; each plain and with a named field.
//   ConstFilter  a Code const beside a filter condition, and an Enum const beside a filter condition.
//   Conditions   three filter conditions; a const and two filter conditions.
// Ground: one and two conditions, a filter and a const on an Option member, a blank Option member that is not the first, and a DateTime
//   (corpus pull requests 2287 and 2324).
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
        Observer.Verify();
    end;

    // A Code const and an Enum const beside a filter condition.
    [Test]
    procedure FieldTable_ConstFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'constfilter_code', 20);
        ObserveRelation(Observer, 'constfilter_enum', 21);
        Observer.Expect('constfilter_code', '0/0');
        Observer.Expect('constfilter_enum', '0/0');
        Observer.Verify();
    end;

    // Three conditions: three filters, and a const with two filters.
    [Test]
    procedure FieldTable_Conditions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'conditions_threefilters', 22);
        ObserveRelation(Observer, 'conditions_consttwofilters', 23);
        Observer.Expect('conditions_threefilters', '0/0');
        Observer.Expect('conditions_consttwofilters', '0/0');
        Observer.Verify();
    end;
}
