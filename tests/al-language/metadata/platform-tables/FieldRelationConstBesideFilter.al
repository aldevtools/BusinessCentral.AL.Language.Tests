// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app). Own objects: enums 57141..57143, tables 57143 (related) and 57144 (source),
//   test codeunit 57197.
// Probe (AL Runner issue 10396, pull request 10864): Field.RelationTableNo and Field.RelationFieldNo of a TableRelation of one if branch without
//   an else whose conditions are a const() and a filter(), for the const values that FieldRelationConstKinds.al (corpus PR 2370) has only
//   alone, or has not at all. A companion of that file: the same method and controls.
// Each cell reads one field with Record.Get on the Field table and gives RelationTableNo/RelationFieldNo; "no row": Get found none.
// MEASURED in run 51052632954, the same on BC 27.5, 28.5 and 29.0: every conditional cell gives 0/0, as the conditional relations of
//   FieldRelationConstKinds.al do, and the controls as measured there: a plain relation gives the related table and 0, a named one the table
//   and the field's number.
// Nothing is written and no row is read but those of the Field table.
// BC versions: 27, 28, 29 by CI

// local object: an enum whose first value is blank.
enum 57141 "MD Cbf First"
{
    Extensible = false;

    value(0; " ") { }
    value(1; Y) { }
}

// local object: an enum whose blank value is not the first.
enum 57142 "MD Cbf Later"
{
    Extensible = false;

    value(0; X) { }
    value(1; " ") { }
}

// local object: the enum of the cell with two const conditions.
enum 57143 "MD Cbf Sort"
{
    Extensible = false;

    value(0; X) { }
    value(1; Y) { }
}

// local object: the related table.
table 57143 "MD Cbf Target"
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

// local object: the fields whose relations are read.
table 57144 "MD Cbf Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = A,B,C; }
        field(3; Level; Integer) { }
        field(4; Slot; Option) { OptionMembers = " ",A,B; }
        field(5; Mid; Option) { OptionMembers = A," ",B; }
        field(6; First; Enum "MD Cbf First") { }
        field(7; Later; Enum "MD Cbf Later") { }
        field(8; Flag; Boolean) { }
        field(9; Tag; Code[20]) { }
        field(40; Label; Text[20]) { }
        field(41; Moment; DateTime) { }
        field(42; Amount; Decimal) { }
        field(43; Day; Date) { }
        field(44; Ref; Guid) { }
        field(45; Sort; Enum "MD Cbf Sort") { }
        field(10; CodeBlank; Code[20]) { TableRelation = if (Tag = const(''), Kind = filter(A | B)) "MD Cbf Target"; }
        field(11; CodeBlankNamed; Code[20]) { TableRelation = if (Tag = const(''), Kind = filter(A | B)) "MD Cbf Target".Aisle; }
        field(12; EnumBlankFirst; Code[20]) { TableRelation = if (First = const(" "), Kind = filter(A | B)) "MD Cbf Target"; }
        field(13; EnumBlankFirstNamed; Code[20]) { TableRelation = if (First = const(" "), Kind = filter(A | B)) "MD Cbf Target".Aisle; }
        field(14; EnumBlankLater; Code[20]) { TableRelation = if (Later = const(" "), Kind = filter(A | B)) "MD Cbf Target"; }
        field(15; OptionBlankFirst; Code[20]) { TableRelation = if (Slot = const(" "), Kind = filter(A | B)) "MD Cbf Target"; }
        field(16; OptionBlankLater; Code[20]) { TableRelation = if (Mid = const(" "), Kind = filter(A | B)) "MD Cbf Target"; }
        field(17; BooleanTrue; Code[20]) { TableRelation = if (Flag = const(true), Kind = filter(A | B)) "MD Cbf Target"; }
        field(18; BooleanFalse; Code[20]) { TableRelation = if (Flag = const(false), Kind = filter(A | B)) "MD Cbf Target"; }
        field(19; TextX; Code[20]) { TableRelation = if (Label = const('X'), Kind = filter(A | B)) "MD Cbf Target"; }
        field(20; TextBlank; Code[20]) { TableRelation = if (Label = const(''), Kind = filter(A | B)) "MD Cbf Target"; }
        field(21; DateTimeZero; Code[20]) { TableRelation = if (Moment = const(0DT), Kind = filter(A | B)) "MD Cbf Target"; }
        field(22; IntegerZero; Code[20]) { TableRelation = if (Level = const(0), Kind = filter(A | B)) "MD Cbf Target"; }
        field(23; IntegerFive; Code[20]) { TableRelation = if (Level = const(5), Kind = filter(A | B)) "MD Cbf Target"; }
        field(24; DecimalZero; Code[20]) { TableRelation = if (Amount = const(0), Kind = filter(A | B)) "MD Cbf Target"; }
        field(25; DateZero; Code[20]) { TableRelation = if (Day = const(0D), Kind = filter(A | B)) "MD Cbf Target"; }
        field(26; GuidZero; Code[20])
        {
            TableRelation = if (Ref = const('{00000000-0000-0000-0000-000000000000}'), Kind = filter(A | B)) "MD Cbf Target";
        }
        field(27; FilterFirstCode; Code[20]) { TableRelation = if (Kind = filter(A | B), Tag = const('X')) "MD Cbf Target"; }
        field(28; TwoConsts; Code[20]) { TableRelation = if (Tag = const('X'), Sort = const(Y), Kind = filter(A | B)) "MD Cbf Target"; }
        field(30; Control_Plain; Code[20]) { TableRelation = "MD Cbf Target"; }
        field(31; Control_Named; Code[20]) { TableRelation = "MD Cbf Target".Aisle; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 57197 "MD Cbf Tests"
{
    Subtype = Test;

    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; FieldNo: Integer)
    var
        FieldRec: Record Field;
    begin
        if FieldRec.Get(Database::"MD Cbf Source", FieldNo) then
            Observer.Observe(Cell, Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo))
        else
            Observer.Observe(Cell, 'no row');
    end;

    [Test]
    procedure FieldTable_CodeConstBesideFilter_GivesNoRelation()
    // CLAIM: a const('') on a Code field beside a filter condition, plain and with a named field, gives RelationTableNo and RelationFieldNo
    //   0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'codeblank', 10);
        ObserveRelation(Observer, 'codeblanknamed', 11);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('codeblank', '0/0');
        Observer.Expect('codeblanknamed', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_EnumBlankFirstConstBesideFilter_GivesNoRelation()
    // CLAIM: a const(" ") on an Enum whose first value is blank, beside a filter condition, plain and named, gives 0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'enumblankfirst', 12);
        ObserveRelation(Observer, 'enumblankfirstnamed', 13);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('enumblankfirst', '0/0');
        Observer.Expect('enumblankfirstnamed', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_EnumBlankLaterConstBesideFilter_GivesNoRelation()
    // CLAIM: a const(" ") on an Enum whose blank value is not the first, beside a filter condition, gives 0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'enumblanklater', 14);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('enumblanklater', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_OptionBlankConstBesideFilter_GivesNoRelation()
    // CLAIM: a const(" ") on an Option blank member, first or not, beside a filter condition, gives 0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'optionblankfirst', 15);
        ObserveRelation(Observer, 'optionblanklater', 16);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('optionblankfirst', '0/0');
        Observer.Expect('optionblanklater', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_BooleanConstBesideFilter_GivesNoRelation()
    // CLAIM: a const(true) and a const(false) on a Boolean beside a filter condition give 0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'booleantrue', 17);
        ObserveRelation(Observer, 'booleanfalse', 18);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('booleantrue', '0/0');
        Observer.Expect('booleanfalse', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_TextConstBesideFilter_GivesNoRelation()
    // CLAIM: a const('X') and a const('') on a Text field beside a filter condition give 0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'textx', 19);
        ObserveRelation(Observer, 'textblank', 20);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('textx', '0/0');
        Observer.Expect('textblank', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_DateTimeConstBesideFilter_GivesNoRelation()
    // CLAIM: a const(0DT) on a DateTime field beside a filter condition gives 0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'datetimezero', 21);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('datetimezero', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_NumbersConstBesideFilter_GivesNoRelation()
    // CLAIM: a const on an Integer (0 and 5), a Decimal, a Date and a Guid field beside a filter condition gives 0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'integerzero', 22);
        ObserveRelation(Observer, 'integerfive', 23);
        ObserveRelation(Observer, 'decimalzero', 24);
        ObserveRelation(Observer, 'datezero', 25);
        ObserveRelation(Observer, 'guidzero', 26);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('integerzero', '0/0');
        Observer.Expect('integerfive', '0/0');
        Observer.Expect('decimalzero', '0/0');
        Observer.Expect('datezero', '0/0');
        Observer.Expect('guidzero', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_FilterBeforeConst_GivesNoRelation()
    // CLAIM: a filter condition written before the const gives 0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'filterfirstcode', 27);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('filterfirstcode', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_TwoConstsBesideFilter_GivesNoRelation()
    // CLAIM: two const conditions and a filter condition give 0/0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'twoconsts', 28);
        ObserveRelation(Observer, 'control_plain', 30);
        ObserveRelation(Observer, 'control_named', 31);
        Observer.Expect('twoconsts', '0/0');
        Observer.Expect('control_plain', '57143/0');
        Observer.Expect('control_named', '57143/2');
        Observer.Verify();
    end;
}
