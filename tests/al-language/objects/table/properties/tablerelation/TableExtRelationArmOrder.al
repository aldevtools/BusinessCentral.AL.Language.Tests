// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160, support app); for the second codeunit "MD RelTwo XA Host" (93969, XApp A) and its table extensions
//   93986 (XApp B), 54151 (XApp C), 54171 (XApp D) and 59250, 59251, 59255 (this app). Own objects 86942..86954.
// local object: the TableRelation of each field and the modify() blocks that add to it are what the tests measure.
// BC versions: 27, 28, 29 by CI
// Probe (AL Runner issue 11752): a field whose TableRelation several objects set, the table itself and table extensions with modify(). Companion of
//   PydRelationObjects.al (Validate of four such fields) and FieldRelationFieldNoModifyTwoApps.al (Field.RelationTableNo).
// Area: every mix of a relation with and without an if condition, over who reads the relation.
//   Fields (rows of the matrix), A and B the two related tables, X, Y, Z the members of Kind; "+" is a modify() of an extension, the lower object id first:
//     CondPlain       if X A + B                     PlainCond       A + if X B
//     ElseCond        if X A else B + if Z A         PlainElse       B + if X A else B
//     CondPlainPlain  if X A + B + A                 NoneCondPlain   no own relation + if X A + B
//     NonePlainCond   no own relation + A + if X B   OrderPlain      no own relation + A + B
//     OrderCond       no own relation + if X A + if X B              OrderAfterOwn   if Y A + if X A + if X B
//     ConstWhere      if X A where(const) + B        LinkWhere       if X A where(field) + B
//     PlainWhere      if X B + A where(const)        FilterCond      if filter(X | Y) A + B
//     NamedKey        if X A.Code + B                TextField       CondPlain on a Text field
//     NotValidated    CondPlain with ValidateTableRelation = false   FlowFilterCond  the condition is on a FlowFilter + B
//     SecondKey       if X Keyed.Code (second key field) + B         ThreeExtensions no own relation + if X A + if Y B + A
//     EnumCond, NumberCond, FlowFieldCond, TwoConditions: another condition (on an Enum, Integer or FlowField, two conditions) + B
//     CountCond, ExistCond, LookupCond, SumCond, CountFilterCond: if <a FlowField that is not blank for kind X alone> A + B
//     CountOneText    CountCond in one text, if .. A else B, without an extension
//     ShortField, ShortText   if X A + B on a Code[10] and a Text[10] field, A.Code is Code[20]
//     TextKey, NumberKey      if X <a table with a Text[20] or an Integer key> + B
//     TargetCount     if <a FlowField that counts the row BOTH of A is 0> A + B     LinkFlow   A where(Grp = field(<a FlowField>)), one text
//   Readers (columns): Record field Validate through a FieldRef, FieldRef.Relation, an XmlPort with FieldValidate, TestPage SetValue (also of a part of a
//     key), TestPage Lookup, Record.Relation,
//     Rename of a related row, the Table Relations Metadata table.
// MEASURED on a local BC 28.5: the arms of all relations stand in one list, the table's own first, then each extension's. The first arm whose condition
//   holds is the one that Validate, Relation, the import, SetValue and Lookup use. A Rename changes the rows of every arm whose own condition and
//   where() hold, whatever arm stands before it (ElseCond, kind Z: the row follows a rename in A and one in B). Of two extensions of one app the
//   lower object id comes first; "MAO Line Ext One" has it and stands later in this file.
//   Lookup_FlowFilterCond opens the list of B: a lookup does not pass over the condition on the FlowFilter, the other readers do.
//   A condition on a FlowField is calculated by all of them but the lookup (which calculates it under filter(), not under const()), without a CalcFields, for a relation in one text too. Relation leaves the
//   value on the record. A Rename calculates it once the related row has its new key.
// The second codeunit reads fields that several apps modify; run locally in an app of these files and the
//   RelationModifyTwoApps files of XApp A to D alone. The order is the one FieldRelationFieldNoModifyTwoApps.al measures. XApp B and D do not
//   depend on each other.
// Skipped: Lookup_SecondKey ("MAO Keyed" has no lookup page). Not measured: a rename to or from a blank key; a page control
//   whose related field is longer than the field or no Code field; a Validate, an import and a Rename with an Integer key. Table Relations Metadata of CountOneText
//   is not asserted.

enum 86942 "MAO Shade"
{
    value(0; Light) { }
    value(1; Dark) { }
}

table 86942 "MAO Target A"
{
    DataClassification = SystemMetadata;
    LookupPageId = "MAO List A";

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Blocked; Boolean) { }
        field(3; Grp; Code[20]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 86943 "MAO Target B"
{
    DataClassification = SystemMetadata;
    LookupPageId = "MAO List B";

    fields
    {
        field(1; Code; Code[20]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 86944 "MAO Keyed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[20]) { }
        field(2; Code; Code[20]) { }
        field(3; Kind; Option) { OptionMembers = X,Y,Z; }
        field(4; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Grp, Code) { Clustered = true; }
    }
}

table 86946 "MAO Text Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Text[20]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 86947 "MAO Number Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Integer) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 86945 "MAO Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = X,Y,Z; }
        field(3; Grp; Code[20]) { }
        field(4; "Kind Filter"; Option) { OptionMembers = X,Y,Z; FieldClass = FlowFilter; }
        field(5; Shade; Enum "MAO Shade") { }
        field(6; Number; Integer) { }
        field(7; "Keyed Rows"; Integer) { FieldClass = FlowField; CalcFormula = count("MAO Keyed" where(Grp = const('NONE'))); }
        field(8; "Kind Rows"; Integer) { FieldClass = FlowField; CalcFormula = count("MAO Keyed" where(Kind = field(Kind), Grp = field("Grp Filter"))); }
        field(9; "Kind Exists"; Boolean) { FieldClass = FlowField; CalcFormula = exist("MAO Keyed" where(Kind = field(Kind))); }
        field(50; "Kind Code"; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("MAO Keyed".Code where(Kind = field(Kind))); }
        field(51; "Kind Amount"; Decimal) { FieldClass = FlowField; CalcFormula = sum("MAO Keyed".Amount where(Kind = field(Kind))); }
        field(52; "Grp Filter"; Code[20]) { FieldClass = FlowFilter; }
        field(53; "Kind Grp"; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("MAO Keyed".Grp where(Kind = field(Kind))); }
        field(54; "Both In A"; Integer) { FieldClass = FlowField; CalcFormula = count("MAO Target A" where(Code = const('BOTH'))); }
        field(55; TargetCount; Code[20]) { TableRelation = if ("Both In A" = const(0)) "MAO Target A"; }
        field(56; LinkFlow; Code[20]) { TableRelation = "MAO Target A" where(Grp = field("Kind Grp")); }
        field(10; CondPlain; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Target A"; }
        field(11; PlainCond; Code[20]) { TableRelation = "MAO Target A"; }
        field(12; ElseCond; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Target A" else "MAO Target B"; }
        field(13; PlainElse; Code[20]) { TableRelation = "MAO Target B"; }
        field(14; CondPlainPlain; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Target A"; }
        field(15; NoneCondPlain; Code[20]) { }
        field(16; NonePlainCond; Code[20]) { }
        field(17; OrderPlain; Code[20]) { }
        field(18; OrderCond; Code[20]) { }
        field(19; OrderAfterOwn; Code[20]) { TableRelation = if (Kind = const(Y)) "MAO Target A"; }
        field(20; ConstWhere; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Target A" where(Blocked = const(false)); }
        field(21; LinkWhere; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Target A" where(Grp = field(Grp)); }
        field(22; PlainWhere; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Target B"; }
        field(23; FilterCond; Code[20]) { TableRelation = if (Kind = filter(X | Y)) "MAO Target A"; }
        field(24; NamedKey; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Target A".Code; }
        field(25; TextField; Text[20]) { TableRelation = if (Kind = const(X)) "MAO Target A"; }
        field(26; NotValidated; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Target A"; ValidateTableRelation = false; }
        field(27; FlowFilterCond; Code[20]) { TableRelation = if ("Kind Filter" = const(X)) "MAO Target A"; }
        field(28; SecondKey; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Keyed".Code; }
        field(29; EnumCond; Code[20]) { TableRelation = if (Shade = const(Dark)) "MAO Target A"; }
        field(30; NumberCond; Code[20]) { TableRelation = if (Number = const(0)) "MAO Target A"; }
        field(31; FlowFieldCond; Code[20]) { TableRelation = if ("Keyed Rows" = const(0)) "MAO Target A"; }
        field(32; TwoConditions; Code[20]) { TableRelation = if (Kind = const(X), Number = const(0)) "MAO Target A"; }
        field(34; CountCond; Code[20]) { TableRelation = if ("Kind Rows" = const(1)) "MAO Target A"; }
        field(35; ExistCond; Code[20]) { TableRelation = if ("Kind Exists" = const(true)) "MAO Target A"; }
        field(36; LookupCond; Code[20]) { TableRelation = if ("Kind Code" = const('ONLYK')) "MAO Target A"; }
        field(37; SumCond; Code[20]) { TableRelation = if ("Kind Amount" = const(1.5)) "MAO Target A"; }
        field(38; CountFilterCond; Code[20]) { TableRelation = if ("Kind Rows" = filter(<> 0)) "MAO Target A"; }
        field(39; CountOneText; Code[20]) { TableRelation = if ("Kind Rows" = const(1)) "MAO Target A" else "MAO Target B"; }
        field(40; ShortField; Code[10]) { TableRelation = if (Kind = const(X)) "MAO Target A"; }
        field(41; ShortText; Text[10]) { TableRelation = if (Kind = const(X)) "MAO Target A"; }
        field(42; TextKey; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Text Key"; }
        field(43; NumberKey; Code[20]) { TableRelation = if (Kind = const(X)) "MAO Number Key"; }
        field(33; ThreeExtensions; Code[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The higher object id comes first in the file.
tableextension 86947 "MAO Line Ext Two" extends "MAO Line"
{
    fields
    {
        modify(CondPlainPlain) { TableRelation = "MAO Target A"; }
        modify(NoneCondPlain) { TableRelation = "MAO Target B"; }
        modify(NonePlainCond) { TableRelation = if (Kind = const(X)) "MAO Target B"; }
        modify(OrderPlain) { TableRelation = "MAO Target B"; }
        modify(OrderCond) { TableRelation = if (Kind = const(X)) "MAO Target B"; }
        modify(OrderAfterOwn) { TableRelation = if (Kind = const(X)) "MAO Target B"; }
        modify(ThreeExtensions) { TableRelation = if (Kind = const(Y)) "MAO Target B"; }
        modify(TargetCount) { TableRelation = "MAO Target B"; }
    }
}

tableextension 86946 "MAO Line Ext One" extends "MAO Line"
{
    fields
    {
        modify(CondPlain) { TableRelation = "MAO Target B"; }
        modify(PlainCond) { TableRelation = if (Kind = const(X)) "MAO Target B"; }
        modify(ElseCond) { TableRelation = if (Kind = const(Z)) "MAO Target A"; }
        modify(PlainElse) { TableRelation = if (Kind = const(X)) "MAO Target A" else "MAO Target B"; }
        modify(CondPlainPlain) { TableRelation = "MAO Target B"; }
        modify(NoneCondPlain) { TableRelation = if (Kind = const(X)) "MAO Target A"; }
        modify(NonePlainCond) { TableRelation = "MAO Target A"; }
        modify(OrderPlain) { TableRelation = "MAO Target A"; }
        modify(OrderCond) { TableRelation = if (Kind = const(X)) "MAO Target A"; }
        modify(OrderAfterOwn) { TableRelation = if (Kind = const(X)) "MAO Target A"; }
        modify(ConstWhere) { TableRelation = "MAO Target B"; }
        modify(LinkWhere) { TableRelation = "MAO Target B"; }
        modify(PlainWhere) { TableRelation = "MAO Target A" where(Blocked = const(false)); }
        modify(FilterCond) { TableRelation = "MAO Target B"; }
        modify(NamedKey) { TableRelation = "MAO Target B"; }
        modify(TextField) { TableRelation = "MAO Target B"; }
        modify(NotValidated) { TableRelation = "MAO Target B"; }
        modify(FlowFilterCond) { TableRelation = "MAO Target B"; }
        modify(SecondKey) { TableRelation = "MAO Target B"; }
        modify(EnumCond) { TableRelation = "MAO Target B"; }
        modify(NumberCond) { TableRelation = "MAO Target B"; }
        modify(FlowFieldCond) { TableRelation = "MAO Target B"; }
        modify(TwoConditions) { TableRelation = "MAO Target B"; }
        modify(CountCond) { TableRelation = "MAO Target B"; }
        modify(ExistCond) { TableRelation = "MAO Target B"; }
        modify(LookupCond) { TableRelation = "MAO Target B"; }
        modify(SumCond) { TableRelation = "MAO Target B"; }
        modify(CountFilterCond) { TableRelation = "MAO Target B"; }
        modify(ShortField) { TableRelation = "MAO Target B"; }
        modify(ShortText) { TableRelation = "MAO Target B"; }
        modify(TextKey) { TableRelation = "MAO Target B"; }
        modify(NumberKey) { TableRelation = "MAO Target B"; }
        modify(ThreeExtensions) { TableRelation = if (Kind = const(X)) "MAO Target A"; }
    }
}

tableextension 86954 "MAO Line Ext Three" extends "MAO Line"
{
    fields
    {
        modify(ThreeExtensions) { TableRelation = "MAO Target A"; }
    }
}

page 86948 "MAO List A"
{
    PageType = List;
    SourceTable = "MAO Target A";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { }
            }
        }
    }
}

page 86949 "MAO List B"
{
    PageType = List;
    SourceTable = "MAO Target B";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { }
            }
        }
    }
}

page 86950 "MAO Card"
{
    PageType = Card;
    SourceTable = "MAO Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(CondPlain; Rec.CondPlain) { }
            field(PlainCond; Rec.PlainCond) { }
            field(ElseCond; Rec.ElseCond) { }
            field(PlainElse; Rec.PlainElse) { }
            field(CondPlainPlain; Rec.CondPlainPlain) { }
            field(NoneCondPlain; Rec.NoneCondPlain) { }
            field(NonePlainCond; Rec.NonePlainCond) { }
            field(OrderPlain; Rec.OrderPlain) { }
            field(OrderCond; Rec.OrderCond) { }
            field(OrderAfterOwn; Rec.OrderAfterOwn) { }
            field(ConstWhere; Rec.ConstWhere) { }
            field(LinkWhere; Rec.LinkWhere) { }
            field(PlainWhere; Rec.PlainWhere) { }
            field(FilterCond; Rec.FilterCond) { }
            field(NamedKey; Rec.NamedKey) { }
            field(TextField; Rec.TextField) { }
            field(NotValidated; Rec.NotValidated) { }
            field(FlowFilterCond; Rec.FlowFilterCond) { }
            field(SecondKey; Rec.SecondKey) { }
            field(EnumCond; Rec.EnumCond) { }
            field(NumberCond; Rec.NumberCond) { }
            field(FlowFieldCond; Rec.FlowFieldCond) { }
            field(TwoConditions; Rec.TwoConditions) { }
            field(CountCond; Rec.CountCond) { }
            field(ExistCond; Rec.ExistCond) { }
            field(LookupCond; Rec.LookupCond) { }
            field(SumCond; Rec.SumCond) { }
            field(CountFilterCond; Rec.CountFilterCond) { }
            field(CountOneText; Rec.CountOneText) { }
            field(ShortField; Rec.ShortField) { }
            field(ShortText; Rec.ShortText) { }
            field(TextKey; Rec.TextKey) { }
            field(NumberKey; Rec.NumberKey) { }
            field(ThreeExtensions; Rec.ThreeExtensions) { }
        }
    }
}

xmlport 86951 "MAO Import"
{
    Direction = Import;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Line; "MAO Line")
            {
                fieldelement(Id; Line.Id) { }
                fieldelement(Kind; Line.Kind) { }
                fieldelement(Shade; Line.Shade) { }
                fieldelement(Number; Line.Number) { }
                fieldelement(Grp; Line.Grp) { }
                fieldelement(CondPlain; Line.CondPlain) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(PlainCond; Line.PlainCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(ElseCond; Line.ElseCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(PlainElse; Line.PlainElse) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(CondPlainPlain; Line.CondPlainPlain) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(NoneCondPlain; Line.NoneCondPlain) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(NonePlainCond; Line.NonePlainCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(OrderPlain; Line.OrderPlain) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(OrderCond; Line.OrderCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(OrderAfterOwn; Line.OrderAfterOwn) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(ConstWhere; Line.ConstWhere) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(LinkWhere; Line.LinkWhere) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(PlainWhere; Line.PlainWhere) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(FilterCond; Line.FilterCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(NamedKey; Line.NamedKey) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(TextField; Line.TextField) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(NotValidated; Line.NotValidated) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(FlowFilterCond; Line.FlowFilterCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(SecondKey; Line.SecondKey) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(EnumCond; Line.EnumCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(NumberCond; Line.NumberCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(FlowFieldCond; Line.FlowFieldCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(TwoConditions; Line.TwoConditions) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(CountCond; Line.CountCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(ExistCond; Line.ExistCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(LookupCond; Line.LookupCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(SumCond; Line.SumCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(CountFilterCond; Line.CountFilterCond) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(CountOneText; Line.CountOneText) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(ShortField; Line.ShortField) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(ShortText; Line.ShortText) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(TextKey; Line.TextKey) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(NumberKey; Line.NumberKey) { MinOccurs = Zero; FieldValidate = Yes; }
                fieldelement(ThreeExtensions; Line.ThreeExtensions) { MinOccurs = Zero; FieldValidate = Yes; }
            }
        }
    }
}

codeunit 86952 "MAO Joined Relation Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Opened: Text;

    [Test]
    procedure Validate_CondPlain()
    // CLAIM: own if (Kind = const(X)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(10);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_PlainCond()
    // CLAIM: own A / if (Kind = const(X)) B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(11);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_ElseCond()
    // CLAIM: own if (Kind = const(X)) A else B / if (Kind = const(Z)) A: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(12);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_PlainElse()
    // CLAIM: own B / if (Kind = const(X)) A else B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(13);
        Observer.Expect('X', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_CondPlainPlain()
    // CLAIM: own if (Kind = const(X)) A / B / A: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(14);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NoneCondPlain()
    // CLAIM: no own relation / if (Kind = const(X)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(15);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NonePlainCond()
    // CLAIM: no own relation / A / if (Kind = const(X)) B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(16);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_OrderPlain()
    // CLAIM: no own relation / A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(17);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_OrderCond()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(X)) B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(18);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Expect('Z', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_OrderAfterOwn()
    // CLAIM: own if (Kind = const(Y)) A / if (Kind = const(X)) A / if (Kind = const(X)) B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(19);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_ConstWhere()
    // CLAIM: own if (Kind = const(X)) A where(Blocked = const(false)) / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(20);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA not in MAO Target A, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_LinkWhere()
    // CLAIM: own if (Kind = const(X)) A where(Grp = field(Grp)) / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(21);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA not in MAO Target A, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_PlainWhere()
    // CLAIM: own if (Kind = const(X)) B / A where(Blocked = const(false)): the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(22);
        Observer.Expect('X', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA not in MAO Target A, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA not in MAO Target A, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_FilterCond()
    // CLAIM: own if (Kind = filter(X | Y)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(23);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NamedKey()
    // CLAIM: own if (Kind = const(X)) A.Code / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(24);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TextField()
    // CLAIM: own if (Kind = const(X)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(25);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NotValidated()
    // CLAIM: own if (Kind = const(X)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(26);
        Observer.Expect('X', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Expect('Y', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Expect('Z', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_FlowFilterCond()
    // CLAIM: own if ("Kind Filter" = const(X)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(27);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_SecondKey()
    // CLAIM: own if (Kind = const(X)) "MAO Keyed".Code / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(28);
        Observer.Expect('X', 'ONLYA not in MAO Keyed, ONLYB not in MAO Keyed, ONLYK taken, OFFA not in MAO Keyed, NONE not in MAO Keyed');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_EnumCond()
    // CLAIM: own if (Shade = const(Dark)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(29);
        Observer.Expect('X', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NumberCond()
    // CLAIM: own if (Number = const(0)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(30);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_FlowFieldCond()
    // CLAIM: own if ("Keyed Rows" = const(0)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(31);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TwoConditions()
    // CLAIM: own if (Kind = const(X), Number = const(0)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(32);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_CountCond()
    // CLAIM: own if ("Kind Rows" = const(1)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(34);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_ExistCond()
    // CLAIM: own if ("Kind Exists" = const(true)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(35);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_LookupCond()
    // CLAIM: own if ("Kind Code" = const('ONLYK')) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(36);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_SumCond()
    // CLAIM: own if ("Kind Amount" = const(1.5)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(37);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_CountFilterCond()
    // CLAIM: own if ("Kind Rows" = filter(<> 0)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(38);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_CountOneText()
    // CLAIM: own if ("Kind Rows" = const(1)) A else B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(39);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_ShortField()
    // CLAIM: own if (Kind = const(X)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(40);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_ShortText()
    // CLAIM: own if (Kind = const(X)) A / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(41);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TextKey()
    // CLAIM: own if (Kind = const(X)) "MAO Text Key" / B: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(42);
        Observer.Expect('X', 'ONLYA not in MAO Text Key, ONLYB not in MAO Text Key, ONLYK taken, OFFA not in MAO Text Key, NONE not in MAO Text Key');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_ThreeExtensions()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(Y)) B / A: the table a Validate checks.
    begin
        Initialize();
        ObserveValidate(33);
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_CondPlain()
    // CLAIM: own if (Kind = const(X)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(10);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_PlainCond()
    // CLAIM: own A / if (Kind = const(X)) B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(11);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86942');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_ElseCond()
    // CLAIM: own if (Kind = const(X)) A else B / if (Kind = const(Z)) A: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(12);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_PlainElse()
    // CLAIM: own B / if (Kind = const(X)) A else B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(13);
        Observer.Expect('X', '86943');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_CondPlainPlain()
    // CLAIM: own if (Kind = const(X)) A / B / A: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(14);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_NoneCondPlain()
    // CLAIM: no own relation / if (Kind = const(X)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(15);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_NonePlainCond()
    // CLAIM: no own relation / A / if (Kind = const(X)) B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(16);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86942');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_OrderPlain()
    // CLAIM: no own relation / A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(17);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86942');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_OrderCond()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(X)) B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(18);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '0');
        Observer.Expect('Z', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_OrderAfterOwn()
    // CLAIM: own if (Kind = const(Y)) A / if (Kind = const(X)) A / if (Kind = const(X)) B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(19);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_ConstWhere()
    // CLAIM: own if (Kind = const(X)) A where(Blocked = const(false)) / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(20);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_LinkWhere()
    // CLAIM: own if (Kind = const(X)) A where(Grp = field(Grp)) / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(21);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_PlainWhere()
    // CLAIM: own if (Kind = const(X)) B / A where(Blocked = const(false)): FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(22);
        Observer.Expect('X', '86943');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86942');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_FilterCond()
    // CLAIM: own if (Kind = filter(X | Y)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(23);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_NamedKey()
    // CLAIM: own if (Kind = const(X)) A.Code / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(24);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_TextField()
    // CLAIM: own if (Kind = const(X)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(25);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_NotValidated()
    // CLAIM: own if (Kind = const(X)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(26);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_FlowFilterCond()
    // CLAIM: own if ("Kind Filter" = const(X)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(27);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86942');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_SecondKey()
    // CLAIM: own if (Kind = const(X)) "MAO Keyed".Code / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(28);
        Observer.Expect('X', '86944');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_EnumCond()
    // CLAIM: own if (Shade = const(Dark)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(29);
        Observer.Expect('X', '86943');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_NumberCond()
    // CLAIM: own if (Number = const(0)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(30);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_FlowFieldCond()
    // CLAIM: own if ("Keyed Rows" = const(0)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(31);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86942');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_TwoConditions()
    // CLAIM: own if (Kind = const(X), Number = const(0)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(32);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_CountCond()
    // CLAIM: own if ("Kind Rows" = const(1)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(34);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_ExistCond()
    // CLAIM: own if ("Kind Exists" = const(true)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(35);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_LookupCond()
    // CLAIM: own if ("Kind Code" = const('ONLYK')) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(36);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_SumCond()
    // CLAIM: own if ("Kind Amount" = const(1.5)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(37);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_CountFilterCond()
    // CLAIM: own if ("Kind Rows" = filter(<> 0)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(38);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_CountOneText()
    // CLAIM: own if ("Kind Rows" = const(1)) A else B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(39);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_ShortField()
    // CLAIM: own if (Kind = const(X)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(40);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_ShortText()
    // CLAIM: own if (Kind = const(X)) A / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(41);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_TextKey()
    // CLAIM: own if (Kind = const(X)) "MAO Text Key" / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(42);
        Observer.Expect('X', '86946');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_NumberKey()
    // CLAIM: own if (Kind = const(X)) "MAO Number Key" / B: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(43);
        Observer.Expect('X', '86947');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_ThreeExtensions()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(Y)) B / A: FieldRef.Relation.
    begin
        Initialize();
        ObserveRelation(33);
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86942');
        Observer.Verify();
    end;

    [Test]
    procedure Import_CondPlain()
    // CLAIM: own if (Kind = const(X)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(10, 'CondPlain');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_PlainCond()
    // CLAIM: own A / if (Kind = const(X)) B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(11, 'PlainCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Import_ElseCond()
    // CLAIM: own if (Kind = const(X)) A else B / if (Kind = const(Z)) A: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(12, 'ElseCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_PlainElse()
    // CLAIM: own B / if (Kind = const(X)) A else B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(13, 'PlainElse');
        Observer.Expect('X', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_CondPlainPlain()
    // CLAIM: own if (Kind = const(X)) A / B / A: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(14, 'CondPlainPlain');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoneCondPlain()
    // CLAIM: no own relation / if (Kind = const(X)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(15, 'NoneCondPlain');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NonePlainCond()
    // CLAIM: no own relation / A / if (Kind = const(X)) B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(16, 'NonePlainCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Import_OrderPlain()
    // CLAIM: no own relation / A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(17, 'OrderPlain');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Import_OrderCond()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(X)) B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(18, 'OrderCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Expect('Z', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Verify();
    end;

    [Test]
    procedure Import_OrderAfterOwn()
    // CLAIM: own if (Kind = const(Y)) A / if (Kind = const(X)) A / if (Kind = const(X)) B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(19, 'OrderAfterOwn');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Verify();
    end;

    [Test]
    procedure Import_ConstWhere()
    // CLAIM: own if (Kind = const(X)) A where(Blocked = const(false)) / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(20, 'ConstWhere');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA not in MAO Target A, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_LinkWhere()
    // CLAIM: own if (Kind = const(X)) A where(Grp = field(Grp)) / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(21, 'LinkWhere');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA not in MAO Target A, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_PlainWhere()
    // CLAIM: own if (Kind = const(X)) B / A where(Blocked = const(false)): the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(22, 'PlainWhere');
        Observer.Expect('X', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA not in MAO Target A, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA not in MAO Target A, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FilterCond()
    // CLAIM: own if (Kind = filter(X | Y)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(23, 'FilterCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NamedKey()
    // CLAIM: own if (Kind = const(X)) A.Code / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(24, 'NamedKey');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_TextField()
    // CLAIM: own if (Kind = const(X)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(25, 'TextField');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NotValidated()
    // CLAIM: own if (Kind = const(X)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(26, 'NotValidated');
        Observer.Expect('X', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Expect('Y', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Expect('Z', 'ONLYA taken, ONLYB taken, ONLYK taken, OFFA taken, NONE taken');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FlowFilterCond()
    // CLAIM: own if ("Kind Filter" = const(X)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(27, 'FlowFilterCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Import_SecondKey()
    // CLAIM: own if (Kind = const(X)) "MAO Keyed".Code / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(28, 'SecondKey');
        Observer.Expect('X', 'ONLYA not in MAO Keyed, ONLYB not in MAO Keyed, ONLYK taken, OFFA not in MAO Keyed, NONE not in MAO Keyed');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_EnumCond()
    // CLAIM: own if (Shade = const(Dark)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(29, 'EnumCond');
        Observer.Expect('X', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NumberCond()
    // CLAIM: own if (Number = const(0)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(30, 'NumberCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FlowFieldCond()
    // CLAIM: own if ("Keyed Rows" = const(0)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(31, 'FlowFieldCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure Import_TwoConditions()
    // CLAIM: own if (Kind = const(X), Number = const(0)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(32, 'TwoConditions');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_CountCond()
    // CLAIM: own if ("Kind Rows" = const(1)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(34, 'CountCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_ExistCond()
    // CLAIM: own if ("Kind Exists" = const(true)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(35, 'ExistCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_LookupCond()
    // CLAIM: own if ("Kind Code" = const('ONLYK')) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(36, 'LookupCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_SumCond()
    // CLAIM: own if ("Kind Amount" = const(1.5)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(37, 'SumCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_CountFilterCond()
    // CLAIM: own if ("Kind Rows" = filter(<> 0)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(38, 'CountFilterCond');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_CountOneText()
    // CLAIM: own if ("Kind Rows" = const(1)) A else B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(39, 'CountOneText');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_ShortField()
    // CLAIM: own if (Kind = const(X)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(40, 'ShortField');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_ShortText()
    // CLAIM: own if (Kind = const(X)) A / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(41, 'ShortText');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_TextKey()
    // CLAIM: own if (Kind = const(X)) "MAO Text Key" / B: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(42, 'TextKey');
        Observer.Expect('X', 'ONLYA not in MAO Text Key, ONLYB not in MAO Text Key, ONLYK taken, OFFA not in MAO Text Key, NONE not in MAO Text Key');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure Import_ThreeExtensions()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(Y)) B / A: the table an XmlPort with FieldValidate checks.
    begin
        Initialize();
        ObserveImport(33, 'ThreeExtensions');
        Observer.Expect('X', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA taken, ONLYB not in MAO Target A, ONLYK not in MAO Target A, OFFA taken, NONE not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_CondPlain()
    // CLAIM: own if (Kind = const(X)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(10);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_PlainCond()
    // CLAIM: own A / if (Kind = const(X)) B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(11);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target A');
        Observer.Expect('Z', 'not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_ElseCond()
    // CLAIM: own if (Kind = const(X)) A else B / if (Kind = const(Z)) A: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(12);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_PlainElse()
    // CLAIM: own B / if (Kind = const(X)) A else B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(13);
        Observer.Expect('X', 'not in MAO Target B');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_CondPlainPlain()
    // CLAIM: own if (Kind = const(X)) A / B / A: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(14);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_NoneCondPlain()
    // CLAIM: no own relation / if (Kind = const(X)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(15);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_NonePlainCond()
    // CLAIM: no own relation / A / if (Kind = const(X)) B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(16);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target A');
        Observer.Expect('Z', 'not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_OrderPlain()
    // CLAIM: no own relation / A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(17);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target A');
        Observer.Expect('Z', 'not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_OrderCond()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(X)) B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(18);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'taken');
        Observer.Expect('Z', 'taken');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_OrderAfterOwn()
    // CLAIM: own if (Kind = const(Y)) A / if (Kind = const(X)) A / if (Kind = const(X)) B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(19);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target A');
        Observer.Expect('Z', 'taken');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_ConstWhere()
    // CLAIM: own if (Kind = const(X)) A where(Blocked = const(false)) / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(20);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_LinkWhere()
    // CLAIM: own if (Kind = const(X)) A where(Grp = field(Grp)) / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(21);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_PlainWhere()
    // CLAIM: own if (Kind = const(X)) B / A where(Blocked = const(false)): the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(22);
        Observer.Expect('X', 'not in MAO Target B');
        Observer.Expect('Y', 'not in MAO Target A');
        Observer.Expect('Z', 'not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_FilterCond()
    // CLAIM: own if (Kind = filter(X | Y)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(23);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target A');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_NamedKey()
    // CLAIM: own if (Kind = const(X)) A.Code / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(24);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_TextField()
    // CLAIM: own if (Kind = const(X)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(25);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_NotValidated()
    // CLAIM: own if (Kind = const(X)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(26);
        Observer.Expect('X', 'taken');
        Observer.Expect('Y', 'taken');
        Observer.Expect('Z', 'taken');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_FlowFilterCond()
    // CLAIM: own if ("Kind Filter" = const(X)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(27);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target A');
        Observer.Expect('Z', 'not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_SecondKey()
    // CLAIM: own if (Kind = const(X)) "MAO Keyed".Code / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(28);
        Observer.Expect('X', 'not in MAO Keyed');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_EnumCond()
    // CLAIM: own if (Shade = const(Dark)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(29);
        Observer.Expect('X', 'not in MAO Target B');
        Observer.Expect('Y', 'not in MAO Target A');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_NumberCond()
    // CLAIM: own if (Number = const(0)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(30);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_FlowFieldCond()
    // CLAIM: own if ("Keyed Rows" = const(0)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(31);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target A');
        Observer.Expect('Z', 'not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_TwoConditions()
    // CLAIM: own if (Kind = const(X), Number = const(0)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(32);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_CountCond()
    // CLAIM: own if ("Kind Rows" = const(1)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(34);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_ExistCond()
    // CLAIM: own if ("Kind Exists" = const(true)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(35);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_LookupCond()
    // CLAIM: own if ("Kind Code" = const('ONLYK')) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(36);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_SumCond()
    // CLAIM: own if ("Kind Amount" = const(1.5)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(37);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_CountFilterCond()
    // CLAIM: own if ("Kind Rows" = filter(<> 0)) A / B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(38);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_CountOneText()
    // CLAIM: own if ("Kind Rows" = const(1)) A else B: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(39);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_ThreeExtensions()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(Y)) B / A: the table a TestPage control checks.
    begin
        Initialize();
        ObserveSetValue(33);
        Observer.Expect('X', 'not in MAO Target A');
        Observer.Expect('Y', 'not in MAO Target B');
        Observer.Expect('Z', 'not in MAO Target A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_CondPlain()
    // CLAIM: own if (Kind = const(X)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(10);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA')]
    procedure Lookup_PlainCond()
    // CLAIM: own A / if (Kind = const(X)) B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(11);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'A');
        Observer.Expect('Z', 'A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_ElseCond()
    // CLAIM: own if (Kind = const(X)) A else B / if (Kind = const(Z)) A: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(12);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListB')]
    procedure Lookup_PlainElse()
    // CLAIM: own B / if (Kind = const(X)) A else B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(13);
        Observer.Expect('X', 'B');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_CondPlainPlain()
    // CLAIM: own if (Kind = const(X)) A / B / A: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(14);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_NoneCondPlain()
    // CLAIM: no own relation / if (Kind = const(X)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(15);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA')]
    procedure Lookup_NonePlainCond()
    // CLAIM: no own relation / A / if (Kind = const(X)) B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(16);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'A');
        Observer.Expect('Z', 'A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA')]
    procedure Lookup_OrderPlain()
    // CLAIM: no own relation / A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(17);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'A');
        Observer.Expect('Z', 'A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA')]
    procedure Lookup_OrderCond()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(X)) B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(18);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', '');
        Observer.Expect('Z', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA')]
    procedure Lookup_OrderAfterOwn()
    // CLAIM: own if (Kind = const(Y)) A / if (Kind = const(X)) A / if (Kind = const(X)) B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(19);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'A');
        Observer.Expect('Z', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_ConstWhere()
    // CLAIM: own if (Kind = const(X)) A where(Blocked = const(false)) / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(20);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_LinkWhere()
    // CLAIM: own if (Kind = const(X)) A where(Grp = field(Grp)) / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(21);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_PlainWhere()
    // CLAIM: own if (Kind = const(X)) B / A where(Blocked = const(false)): the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(22);
        Observer.Expect('X', 'B');
        Observer.Expect('Y', 'A');
        Observer.Expect('Z', 'A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_FilterCond()
    // CLAIM: own if (Kind = filter(X | Y)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(23);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'A');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_NamedKey()
    // CLAIM: own if (Kind = const(X)) A.Code / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(24);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_TextField()
    // CLAIM: own if (Kind = const(X)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(25);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_NotValidated()
    // CLAIM: own if (Kind = const(X)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(26);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListB')]
    procedure Lookup_FlowFilterCond()
    // CLAIM: own if ("Kind Filter" = const(X)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(27);
        Observer.Expect('X', 'B');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_EnumCond()
    // CLAIM: own if (Shade = const(Dark)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(29);
        Observer.Expect('X', 'B');
        Observer.Expect('Y', 'A');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_NumberCond()
    // CLAIM: own if (Number = const(0)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(30);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA')]
    procedure Lookup_FlowFieldCond()
    // CLAIM: own if ("Keyed Rows" = const(0)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(31);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'A');
        Observer.Expect('Z', 'A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_TwoConditions()
    // CLAIM: own if (Kind = const(X), Number = const(0)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(32);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListB')]
    procedure Lookup_CountCond()
    // CLAIM: own if ("Kind Rows" = const(1)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(34);
        Observer.Expect('X', 'B');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListB')]
    procedure Lookup_ExistCond()
    // CLAIM: own if ("Kind Exists" = const(true)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(35);
        Observer.Expect('X', 'B');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListB')]
    procedure Lookup_LookupCond()
    // CLAIM: own if ("Kind Code" = const('ONLYK')) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(36);
        Observer.Expect('X', 'B');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListB')]
    procedure Lookup_SumCond()
    // CLAIM: own if ("Kind Amount" = const(1.5)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(37);
        Observer.Expect('X', 'B');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_CountFilterCond()
    // CLAIM: own if ("Kind Rows" = filter(<> 0)) A / B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(38);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListB')]
    procedure Lookup_CountOneText()
    // CLAIM: own if ("Kind Rows" = const(1)) A else B: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(39);
        Observer.Expect('X', 'B');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListA,ListB')]
    procedure Lookup_ThreeExtensions()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(Y)) B / A: the list a lookup opens.
    begin
        Initialize();
        ObserveLookup(33);
        Observer.Expect('X', 'A');
        Observer.Expect('Y', 'B');
        Observer.Expect('Z', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_CondPlain()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(10, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_CondPlain()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(10, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_PlainCond()
    // CLAIM: own A / if (Kind = const(X)) B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(11, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_PlainCond()
    // CLAIM: own A / if (Kind = const(X)) B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(11, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_ElseCond()
    // CLAIM: own if (Kind = const(X)) A else B / if (Kind = const(Z)) A: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(12, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_ElseCond()
    // CLAIM: own if (Kind = const(X)) A else B / if (Kind = const(Z)) A: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(12, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_PlainElse()
    // CLAIM: own B / if (Kind = const(X)) A else B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(13, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_PlainElse()
    // CLAIM: own B / if (Kind = const(X)) A else B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(13, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_CondPlainPlain()
    // CLAIM: own if (Kind = const(X)) A / B / A: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(14, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_CondPlainPlain()
    // CLAIM: own if (Kind = const(X)) A / B / A: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(14, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_NoneCondPlain()
    // CLAIM: no own relation / if (Kind = const(X)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(15, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_NoneCondPlain()
    // CLAIM: no own relation / if (Kind = const(X)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(15, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_NonePlainCond()
    // CLAIM: no own relation / A / if (Kind = const(X)) B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(16, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_NonePlainCond()
    // CLAIM: no own relation / A / if (Kind = const(X)) B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(16, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_OrderPlain()
    // CLAIM: no own relation / A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(17, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_OrderPlain()
    // CLAIM: no own relation / A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(17, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_OrderCond()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(X)) B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(18, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_OrderCond()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(X)) B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(18, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_OrderAfterOwn()
    // CLAIM: own if (Kind = const(Y)) A / if (Kind = const(X)) A / if (Kind = const(X)) B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(19, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_OrderAfterOwn()
    // CLAIM: own if (Kind = const(Y)) A / if (Kind = const(X)) A / if (Kind = const(X)) B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(19, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_ConstWhere()
    // CLAIM: own if (Kind = const(X)) A where(Blocked = const(false)) / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(20, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameBlockedA_ConstWhere()
    // CLAIM: own if (Kind = const(X)) A where(Blocked = const(false)) / B: the rows that follow a rename of A OFFA.
    begin
        Initialize();
        ObserveRenameA(20, 'OFFA');
        Observer.Expect('X', 'OFFA');
        Observer.Expect('Y', 'OFFA');
        Observer.Expect('Z', 'OFFA');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_ConstWhere()
    // CLAIM: own if (Kind = const(X)) A where(Blocked = const(false)) / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(20, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_LinkWhere()
    // CLAIM: own if (Kind = const(X)) A where(Grp = field(Grp)) / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(21, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameBlockedA_LinkWhere()
    // CLAIM: own if (Kind = const(X)) A where(Grp = field(Grp)) / B: the rows that follow a rename of A OFFA.
    begin
        Initialize();
        ObserveRenameA(21, 'OFFA');
        Observer.Expect('X', 'OFFA');
        Observer.Expect('Y', 'OFFA');
        Observer.Expect('Z', 'OFFA');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_LinkWhere()
    // CLAIM: own if (Kind = const(X)) A where(Grp = field(Grp)) / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(21, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_PlainWhere()
    // CLAIM: own if (Kind = const(X)) B / A where(Blocked = const(false)): the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(22, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameBlockedA_PlainWhere()
    // CLAIM: own if (Kind = const(X)) B / A where(Blocked = const(false)): the rows that follow a rename of A OFFA.
    begin
        Initialize();
        ObserveRenameA(22, 'OFFA');
        Observer.Expect('X', 'OFFA');
        Observer.Expect('Y', 'OFFA');
        Observer.Expect('Z', 'OFFA');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_PlainWhere()
    // CLAIM: own if (Kind = const(X)) B / A where(Blocked = const(false)): the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(22, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_FilterCond()
    // CLAIM: own if (Kind = filter(X | Y)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(23, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_FilterCond()
    // CLAIM: own if (Kind = filter(X | Y)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(23, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_NamedKey()
    // CLAIM: own if (Kind = const(X)) A.Code / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(24, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_NamedKey()
    // CLAIM: own if (Kind = const(X)) A.Code / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(24, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_TextField()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(25, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_TextField()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(25, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_NotValidated()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(26, 'BOTH');
        Observer.Expect('X', 'BOTH');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_NotValidated()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(26, 'BOTH');
        Observer.Expect('X', 'BOTH');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_FlowFilterCond()
    // CLAIM: own if ("Kind Filter" = const(X)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(27, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_FlowFilterCond()
    // CLAIM: own if ("Kind Filter" = const(X)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(27, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_SecondKey()
    // CLAIM: own if (Kind = const(X)) "MAO Keyed".Code / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(28, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_EnumCond()
    // CLAIM: own if (Shade = const(Dark)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(29, 'BOTH');
        Observer.Expect('X', 'BOTH');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_EnumCond()
    // CLAIM: own if (Shade = const(Dark)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(29, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_NumberCond()
    // CLAIM: own if (Number = const(0)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(30, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_NumberCond()
    // CLAIM: own if (Number = const(0)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(30, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_FlowFieldCond()
    // CLAIM: own if ("Keyed Rows" = const(0)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(31, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_FlowFieldCond()
    // CLAIM: own if ("Keyed Rows" = const(0)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(31, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_TwoConditions()
    // CLAIM: own if (Kind = const(X), Number = const(0)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(32, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_TwoConditions()
    // CLAIM: own if (Kind = const(X), Number = const(0)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(32, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_CountCond()
    // CLAIM: own if ("Kind Rows" = const(1)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(34, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_CountCond()
    // CLAIM: own if ("Kind Rows" = const(1)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(34, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_ExistCond()
    // CLAIM: own if ("Kind Exists" = const(true)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(35, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_ExistCond()
    // CLAIM: own if ("Kind Exists" = const(true)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(35, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_LookupCond()
    // CLAIM: own if ("Kind Code" = const('ONLYK')) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(36, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_LookupCond()
    // CLAIM: own if ("Kind Code" = const('ONLYK')) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(36, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_SumCond()
    // CLAIM: own if ("Kind Amount" = const(1.5)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(37, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_SumCond()
    // CLAIM: own if ("Kind Amount" = const(1.5)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(37, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_CountFilterCond()
    // CLAIM: own if ("Kind Rows" = filter(<> 0)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(38, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_CountFilterCond()
    // CLAIM: own if ("Kind Rows" = filter(<> 0)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(38, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_CountOneText()
    // CLAIM: own if ("Kind Rows" = const(1)) A else B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(39, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_CountOneText()
    // CLAIM: own if ("Kind Rows" = const(1)) A else B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(39, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_ShortField()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(40, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_ShortField()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(40, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_ShortText()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(41, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_ShortText()
    // CLAIM: own if (Kind = const(X)) A / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(41, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_TextKey()
    // CLAIM: own if (Kind = const(X)) "MAO Text Key" / B: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(42, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_ThreeExtensions()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(Y)) B / A: the rows that follow a rename of A BOTH.
    begin
        Initialize();
        ObserveRenameA(33, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameB_ThreeExtensions()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(Y)) B / A: the rows that follow a rename of B BOTH.
    begin
        Initialize();
        ObserveRenameB(33, 'BOTH');
        Observer.Expect('X', 'BOTH');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameKeyedCode_SecondKey()
    // CLAIM: the related field of the second key part changes.
    begin
        Initialize();
        ObserveRenameKeyed(28, 'G1', 'NEW');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'ONLYK');
        Observer.Expect('Z', 'ONLYK');
        Observer.Verify();
    end;

    [Test]
    procedure RenameKeyedGrp_SecondKey()
    // CLAIM: the other key part changes.
    begin
        Initialize();
        ObserveRenameKeyed(28, 'NEW', 'ONLYK');
        Observer.Expect('X', 'ONLYK');
        Observer.Expect('Y', 'ONLYK');
        Observer.Expect('Z', 'ONLYK');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRelation_CountCond()
    // CLAIM: Record.Relation names the table that FieldRef.Relation names.
    var
        Line: Record "MAO Line";
        Id: Integer;
    begin
        Initialize();
        for Id := 1 to 3 do begin
            Line.Kind := Id - 1;
            Observer.Observe(KindName(Id), Format(Line.Relation(CountCond)));
        end;
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRelation_CountOneText()
    // CLAIM: Record.Relation names the table that FieldRef.Relation names.
    var
        Line: Record "MAO Line";
        Id: Integer;
    begin
        Initialize();
        for Id := 1 to 3 do begin
            Line.Kind := Id - 1;
            Observer.Observe(KindName(Id), Format(Line.Relation(CountOneText)));
        end;
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRelation_CondPlain()
    // CLAIM: Record.Relation names the table that FieldRef.Relation names.
    var
        Line: Record "MAO Line";
        Id: Integer;
    begin
        Initialize();
        for Id := 1 to 3 do begin
            Line.Kind := Id - 1;
            Observer.Observe(KindName(Id), Format(Line.Relation(CondPlain)));
        end;
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86943');
        Observer.Expect('Z', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRelation_PlainCond()
    // CLAIM: Record.Relation names the table that FieldRef.Relation names.
    var
        Line: Record "MAO Line";
        Id: Integer;
    begin
        Initialize();
        for Id := 1 to 3 do begin
            Line.Kind := Id - 1;
            Observer.Observe(KindName(Id), Format(Line.Relation(PlainCond)));
        end;
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86942');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRelation_OrderPlain()
    // CLAIM: Record.Relation names the table that FieldRef.Relation names.
    var
        Line: Record "MAO Line";
        Id: Integer;
    begin
        Initialize();
        for Id := 1 to 3 do begin
            Line.Kind := Id - 1;
            Observer.Observe(KindName(Id), Format(Line.Relation(OrderPlain)));
        end;
        Observer.Expect('X', '86942');
        Observer.Expect('Y', '86942');
        Observer.Expect('Z', '86942');
        Observer.Verify();
    end;

    [Test]
    procedure SetPartOfKey_CondPlain()
    // CLAIM: a control completes ONLY to the key in the table that SetValue checks.
    begin
        Initialize();
        ObservePartOfKey(10);
        Observer.Expect('X', 'ONLYA');
        Observer.Expect('Y', 'ONLYB');
        Observer.Expect('Z', 'ONLYB');
        Observer.Verify();
    end;

    [Test]
    procedure SetPartOfKey_PlainCond()
    // CLAIM: a control completes ONLY to the key in the table that SetValue checks.
    begin
        Initialize();
        ObservePartOfKey(11);
        Observer.Expect('X', 'ONLYA');
        Observer.Expect('Y', 'ONLYA');
        Observer.Expect('Z', 'ONLYA');
        Observer.Verify();
    end;

    [Test]
    procedure SetPartOfKey_OrderPlain()
    // CLAIM: a control completes ONLY to the key in the table that SetValue checks.
    begin
        Initialize();
        ObservePartOfKey(17);
        Observer.Expect('X', 'ONLYA');
        Observer.Expect('Y', 'ONLYA');
        Observer.Expect('Z', 'ONLYA');
        Observer.Verify();
    end;

    [Test]
    procedure RelationLeavesValue_Record()
    // CLAIM: Record.Relation leaves the FlowField it calculated on the record, and only that one.
    begin
        Initialize();
        ObserveRecordAfterRelation(false);
        Observer.Expect('held', '0/1, Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RelationLeavesValue_Ref()
    // CLAIM: FieldRef.Relation does the same.
    begin
        Initialize();
        ObserveRecordAfterRelation(true);
        Observer.Expect('held', '0/1, Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RelationFlowFilter_CountCond()
    // CLAIM: the FlowFilter on the record counts for the calculation.
    begin
        Initialize();
        ObserveFlowFilter();
        Observer.Expect('G1', '86942');
        Observer.Expect('G2', '86943');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFlowTarget()
    // CLAIM: the FlowField counts the row of A: the second arm.
    begin
        Initialize();
        ObserveValidate(55);
        Observer.Expect('X', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Y', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Expect('Z', 'ONLYA not in MAO Target B, ONLYB taken, ONLYK not in MAO Target B, OFFA not in MAO Target B, NONE not in MAO Target B');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_FlowTarget()
    // CLAIM: a rename calculates the FlowField once the row has its new key: 0, so the rows follow.
    begin
        Initialize();
        ObserveRenameA(55, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'NEW');
        Observer.Expect('Z', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure RenameA_LinkFlow()
    // CLAIM: where(Grp = field(FlowField)): calculated for each row, X alone has the group.
    begin
        Initialize();
        ObserveRenameA(56, 'BOTH');
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'BOTH');
        Observer.Expect('Z', 'BOTH');
        Observer.Verify();
    end;

    [Test]
    procedure RenameText_TextKey()
    // CLAIM: a related Text key.
    begin
        Initialize();
        ObserveRenameText();
        Observer.Expect('X', 'NEW');
        Observer.Expect('Y', 'ONLYK');
        Observer.Expect('Z', 'ONLYK');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_CondPlain()
    // CLAIM: own if (Kind = const(X)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(10);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_PlainCond()
    // CLAIM: own A / if (Kind = const(X)) B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(11);
        Observer.Expect('rows', '1.1 86942/1 CONST 0; 2.1 86943/1 CONST 2 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_ElseCond()
    // CLAIM: own if (Kind = const(X)) A else B / if (Kind = const(Z)) A: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(12);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0; 3.1 86942/1 CONST 2 2');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_PlainElse()
    // CLAIM: own B / if (Kind = const(X)) A else B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(13);
        Observer.Expect('rows', '1.1 86943/1 CONST 0; 2.1 86942/1 CONST 2 0; 3.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_CondPlainPlain()
    // CLAIM: own if (Kind = const(X)) A / B / A: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(14);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0; 3.1 86942/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_NoneCondPlain()
    // CLAIM: no own relation / if (Kind = const(X)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(15);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_NonePlainCond()
    // CLAIM: no own relation / A / if (Kind = const(X)) B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(16);
        Observer.Expect('rows', '1.1 86942/1 CONST 0; 2.1 86943/1 CONST 2 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_OrderPlain()
    // CLAIM: no own relation / A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(17);
        Observer.Expect('rows', '1.1 86942/1 CONST 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_OrderCond()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(X)) B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(18);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 2 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_OrderAfterOwn()
    // CLAIM: own if (Kind = const(Y)) A / if (Kind = const(X)) A / if (Kind = const(X)) B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(19);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 1; 2.1 86942/1 CONST 2 0; 3.1 86943/1 CONST 2 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_ConstWhere()
    // CLAIM: own if (Kind = const(X)) A where(Blocked = const(false)) / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(20);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_LinkWhere()
    // CLAIM: own if (Kind = const(X)) A where(Grp = field(Grp)) / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(21);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_PlainWhere()
    // CLAIM: own if (Kind = const(X)) B / A where(Blocked = const(false)): the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(22);
        Observer.Expect('rows', '1.1 86943/1 CONST 2 0; 2.1 86942/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_FilterCond()
    // CLAIM: own if (Kind = filter(X | Y)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(23);
        Observer.Expect('rows', '1.1 86942/1 FILTER 2 0|1; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_NamedKey()
    // CLAIM: own if (Kind = const(X)) A.Code / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(24);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_TextField()
    // CLAIM: own if (Kind = const(X)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(25);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_NotValidated()
    // CLAIM: own if (Kind = const(X)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(26);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_FlowFilterCond()
    // CLAIM: own if ("Kind Filter" = const(X)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(27);
        Observer.Expect('rows', '1.1 86942/1 CONST 4 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_SecondKey()
    // CLAIM: own if (Kind = const(X)) "MAO Keyed".Code / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(28);
        Observer.Expect('rows', '1.1 86944/2 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_EnumCond()
    // CLAIM: own if (Shade = const(Dark)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(29);
        Observer.Expect('rows', '1.1 86942/1 CONST 5 1; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_NumberCond()
    // CLAIM: own if (Number = const(0)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(30);
        Observer.Expect('rows', '1.1 86942/1 CONST 6 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_FlowFieldCond()
    // CLAIM: own if ("Keyed Rows" = const(0)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(31);
        Observer.Expect('rows', '1.1 86942/1 CONST 7 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_TwoConditions()
    // CLAIM: own if (Kind = const(X), Number = const(0)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(32);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 1.2 86942/1 CONST 6 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_CountCond()
    // CLAIM: own if ("Kind Rows" = const(1)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(34);
        Observer.Expect('rows', '1.1 86942/1 CONST 8 1; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_ExistCond()
    // CLAIM: own if ("Kind Exists" = const(true)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(35);
        Observer.Expect('rows', '1.1 86942/1 CONST 9 1; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_LookupCond()
    // CLAIM: own if ("Kind Code" = const('ONLYK')) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(36);
        Observer.Expect('rows', '1.1 86942/1 CONST 50 ONLYK; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_SumCond()
    // CLAIM: own if ("Kind Amount" = const(1.5)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(37);
        Observer.Expect('rows', '1.1 86942/1 CONST 51 1.5; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_CountFilterCond()
    // CLAIM: own if ("Kind Rows" = filter(<> 0)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(38);
        Observer.Expect('rows', '1.1 86942/1 FILTER 8 <>0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_ShortField()
    // CLAIM: own if (Kind = const(X)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(40);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_ShortText()
    // CLAIM: own if (Kind = const(X)) A / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(41);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_TextKey()
    // CLAIM: own if (Kind = const(X)) "MAO Text Key" / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(42);
        Observer.Expect('rows', '1.1 86946/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_NumberKey()
    // CLAIM: own if (Kind = const(X)) "MAO Number Key" / B: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(43);
        Observer.Expect('rows', '1.1 86947/1 CONST 2 0; 2.1 86943/1 CONST 0');
        Observer.Verify();
    end;

    [Test]
    procedure Metadata_ThreeExtensions()
    // CLAIM: no own relation / if (Kind = const(X)) A / if (Kind = const(Y)) B / A: the rows of Table Relations Metadata.
    begin
        Initialize();
        ObserveMetadata(33);
        Observer.Expect('rows', '1.1 86942/1 CONST 2 0; 2.1 86943/1 CONST 2 1; 3.1 86942/1 CONST 0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ListA(var List: TestPage "MAO List A")
    begin
        Opened += 'A';
    end;

    [ModalPageHandler]
    procedure ListB(var List: TestPage "MAO List B")
    begin
        Opened += 'B';
    end;

    local procedure Initialize()
    var
        TargetA: Record "MAO Target A";
        TargetB: Record "MAO Target B";
        Keyed: Record "MAO Keyed";
        TextKey: Record "MAO Text Key";
        Line: Record "MAO Line";
    begin
        Observer.Discard();
        Line.DeleteAll();
        TargetA.DeleteAll();
        TargetB.DeleteAll();
        Keyed.DeleteAll();
        TextKey.DeleteAll();
        TextKey.Code := 'ONLYK';
        TextKey.Insert();
        SeedA('ONLYA', false, 'G1');
        SeedA('BOTH', false, 'G1');
        SeedA('OFFA', true, 'G2');
        TargetB.Code := 'ONLYB';
        TargetB.Insert();
        TargetB.Code := 'BOTH';
        TargetB.Insert();
        Keyed.Grp := 'G1';
        Keyed.Code := 'ONLYK';
        Keyed.Amount := 1.5;
        Keyed.Insert();
        Commit();
    end;

    local procedure SeedA(NewCode: Code[20]; NewBlocked: Boolean; NewGrp: Code[20])
    var
        TargetA: Record "MAO Target A";
    begin
        TargetA.Code := NewCode;
        TargetA.Blocked := NewBlocked;
        TargetA.Grp := NewGrp;
        TargetA.Insert();
    end;

    /// 'X', 'Y' or 'Z' of row Id 1, 2 or 3.
    local procedure KindName(Id: Integer): Text
    begin
        exit(SelectStr(Id, 'X,Y,Z'));
    end;

    /// The Enum value of a line: Dark for kind Y.
    local procedure ShadeOf(Kind: Integer): Integer
    begin
        if Kind = 1 then
            exit(1);
    end;

    local procedure InsertLines(FieldNo: Integer; Value: Code[20])
    var
        Line: Record "MAO Line";
        LineRef: RecordRef;
        Id: Integer;
    begin
        Line.DeleteAll();
        for Id := 1 to 3 do begin
            Line.Init();
            Line.Id := Id;
            Line.Kind := Id - 1;
            Line.Shade := Enum::"MAO Shade".FromInteger(ShadeOf(Id - 1));
            Line.Number := Id - 1;
            Line.Grp := 'G1';
            LineRef.GetTable(Line);
            LineRef.Field(FieldNo).Value := Value;
            LineRef.Insert();
        end;
        Commit();
    end;

    /// The related table that the last error names, or the error.
    local procedure Outcome(): Text
    var
        Words: Text;
        Start: Integer;
    begin
        Words := 'cannot be found in the related table (';
        Start := StrPos(GetLastErrorText(), Words);
        if Start = 0 then
            exit(GetLastErrorText());
        Words := CopyStr(GetLastErrorText(), Start + StrLen(Words));
        exit('not in ' + CopyStr(Words, 1, StrPos(Words, ')') - 1));
    end;

    [TryFunction]
    local procedure TryValidate(Kind: Integer; FieldNo: Integer; Value: Code[20])
    var
        Line: Record "MAO Line";
        LineRef: RecordRef;
    begin
        Line.Kind := Kind;
        Line.Shade := Enum::"MAO Shade".FromInteger(ShadeOf(Kind));
        Line.Number := Kind;
        Line.Grp := 'G1';
        LineRef.GetTable(Line);
        LineRef.Field(FieldNo).Validate(Value);
    end;

    local procedure ObserveValidate(FieldNo: Integer)
    var
        Id: Integer;
        Value: Text;
        All: Text;
    begin
        for Id := 1 to 3 do begin
            All := '';
            foreach Value in Values() do
                if TryValidate(Id - 1, FieldNo, CopyStr(Value, 1, 20)) then
                    All += ', ' + Value + ' taken'
                else
                    All += ', ' + Value + ' ' + Outcome();
            Observer.Observe(KindName(Id), CopyStr(All, 3));
        end;
    end;

    local procedure Values(): List of [Text]
    var
        All: Text;
    begin
        All := 'ONLYA,ONLYB,ONLYK,OFFA,NONE';
        exit(All.Split(','));
    end;

    local procedure ObserveRelation(FieldNo: Integer)
    var
        Line: Record "MAO Line";
        LineRef: RecordRef;
        Id: Integer;
    begin
        for Id := 1 to 3 do begin
            Clear(Line);
            Line.Kind := Id - 1;
            Line.Shade := Enum::"MAO Shade".FromInteger(ShadeOf(Id - 1));
            Line.Number := Id - 1;
            LineRef.GetTable(Line);
            Observer.Observe(KindName(Id), Format(LineRef.Field(FieldNo).Relation));
        end;
    end;

    [TryFunction]
    local procedure TryImport(Kind: Text; Element: Text; Value: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Writer: OutStream;
        Reader: InStream;
    begin
        TempBlob.CreateOutStream(Writer);
        Writer.WriteText(StrSubstNo('<Root><Line><Id>1</Id><Kind>%1</Kind><Shade>%4</Shade><Number>%5</Number><Grp>G1</Grp><%2>%3</%2></Line></Root>', Kind, Element, Value,
            SelectStr(ShadeOf(StrPos('XYZ', Kind) - 1) + 1, 'Light,Dark'), StrPos('XYZ', Kind) - 1));
        TempBlob.CreateInStream(Reader);
        Xmlport.Import(Xmlport::"MAO Import", Reader);
    end;

    local procedure ObserveImport(FieldNo: Integer; Element: Text)
    var
        Line: Record "MAO Line";
        Id: Integer;
        Value: Text;
        All: Text;
    begin
        for Id := 1 to 3 do begin
            All := '';
            foreach Value in Values() do begin
                Line.DeleteAll();
                Commit();
                if TryImport(KindName(Id), Element, Value) then
                    All += ', ' + Value + ' taken'
                else
                    All += ', ' + Value + ' ' + Outcome();
            end;
            Observer.Observe(KindName(Id), CopyStr(All, 3));
        end;
    end;

    local procedure ObserveSetValue(FieldNo: Integer)
    var
        Id: Integer;
    begin
        InsertLines(FieldNo, '');
        for Id := 1 to 3 do begin
            asserterror SetNone(Id, FieldNo);
            Observer.Observe(KindName(Id), Outcome());
        end;
    end;

    /// Ends in an error always, `taken` when the control took the value.
    local procedure SetNone(Id: Integer; FieldNo: Integer)
    var
        Card: TestPage "MAO Card";
    begin
        Card.OpenEdit();
        Card.GoToKey(Id);
        SetOn(Card, FieldNo, 'NONE');
        Error('taken');
    end;

    local procedure SetOn(var Card: TestPage "MAO Card"; FieldNo: Integer; Value: Text)
    begin
        case FieldNo of
            10:
                Card.CondPlain.SetValue(Value);
            11:
                Card.PlainCond.SetValue(Value);
            12:
                Card.ElseCond.SetValue(Value);
            13:
                Card.PlainElse.SetValue(Value);
            14:
                Card.CondPlainPlain.SetValue(Value);
            15:
                Card.NoneCondPlain.SetValue(Value);
            16:
                Card.NonePlainCond.SetValue(Value);
            17:
                Card.OrderPlain.SetValue(Value);
            18:
                Card.OrderCond.SetValue(Value);
            19:
                Card.OrderAfterOwn.SetValue(Value);
            20:
                Card.ConstWhere.SetValue(Value);
            21:
                Card.LinkWhere.SetValue(Value);
            22:
                Card.PlainWhere.SetValue(Value);
            23:
                Card.FilterCond.SetValue(Value);
            24:
                Card.NamedKey.SetValue(Value);
            25:
                Card.TextField.SetValue(Value);
            26:
                Card.NotValidated.SetValue(Value);
            27:
                Card.FlowFilterCond.SetValue(Value);
            28:
                Card.SecondKey.SetValue(Value);
            29:
                Card.EnumCond.SetValue(Value);
            30:
                Card.NumberCond.SetValue(Value);
            31:
                Card.FlowFieldCond.SetValue(Value);
            32:
                Card.TwoConditions.SetValue(Value);
            34:
                Card.CountCond.SetValue(Value);
            35:
                Card.ExistCond.SetValue(Value);
            36:
                Card.LookupCond.SetValue(Value);
            37:
                Card.SumCond.SetValue(Value);
            38:
                Card.CountFilterCond.SetValue(Value);
            39:
                Card.CountOneText.SetValue(Value);
            40:
                Card.ShortField.SetValue(Value);
            41:
                Card.ShortText.SetValue(Value);
            42:
                Card.TextKey.SetValue(Value);
            43:
                Card.NumberKey.SetValue(Value);
            33:
                Card.ThreeExtensions.SetValue(Value);
        end;
    end;

    local procedure ObservePartOfKey(FieldNo: Integer)
    var
        Card: TestPage "MAO Card";
        Id: Integer;
    begin
        InsertLines(FieldNo, '');
        Card.OpenEdit();
        for Id := 1 to 3 do begin
            Card.GoToKey(Id);
            SetOn(Card, FieldNo, 'ONLY');
        end;
        Card.Close();
        ObserveLines(FieldNo);
    end;

    local procedure ObserveLookup(FieldNo: Integer)
    var
        Card: TestPage "MAO Card";
        Id: Integer;
    begin
        InsertLines(FieldNo, '');
        Card.OpenEdit();
        for Id := 1 to 3 do begin
            Opened := '';
            Card.GoToKey(Id);
            LookupOn(Card, FieldNo);
            Observer.Observe(KindName(Id), Opened);
        end;
        Card.Close();
    end;

    local procedure LookupOn(var Card: TestPage "MAO Card"; FieldNo: Integer)
    begin
        case FieldNo of
            10:
                Card.CondPlain.Lookup();
            11:
                Card.PlainCond.Lookup();
            12:
                Card.ElseCond.Lookup();
            13:
                Card.PlainElse.Lookup();
            14:
                Card.CondPlainPlain.Lookup();
            15:
                Card.NoneCondPlain.Lookup();
            16:
                Card.NonePlainCond.Lookup();
            17:
                Card.OrderPlain.Lookup();
            18:
                Card.OrderCond.Lookup();
            19:
                Card.OrderAfterOwn.Lookup();
            20:
                Card.ConstWhere.Lookup();
            21:
                Card.LinkWhere.Lookup();
            22:
                Card.PlainWhere.Lookup();
            23:
                Card.FilterCond.Lookup();
            24:
                Card.NamedKey.Lookup();
            25:
                Card.TextField.Lookup();
            26:
                Card.NotValidated.Lookup();
            27:
                Card.FlowFilterCond.Lookup();
            28:
                Card.SecondKey.Lookup();
            29:
                Card.EnumCond.Lookup();
            30:
                Card.NumberCond.Lookup();
            31:
                Card.FlowFieldCond.Lookup();
            32:
                Card.TwoConditions.Lookup();
            34:
                Card.CountCond.Lookup();
            35:
                Card.ExistCond.Lookup();
            36:
                Card.LookupCond.Lookup();
            37:
                Card.SumCond.Lookup();
            38:
                Card.CountFilterCond.Lookup();
            39:
                Card.CountOneText.Lookup();
            40:
                Card.ShortField.Lookup();
            41:
                Card.ShortText.Lookup();
            42:
                Card.TextKey.Lookup();
            43:
                Card.NumberKey.Lookup();
            33:
                Card.ThreeExtensions.Lookup();
        end;
    end;

    local procedure ObserveLines(FieldNo: Integer)
    var
        LineRef: RecordRef;
        Id: Integer;
    begin
        LineRef.Open(Database::"MAO Line");
        for Id := 1 to 3 do begin
            LineRef.Field(1).SetRange(Id);
            LineRef.FindFirst();
            Observer.Observe(KindName(Id), Format(LineRef.Field(FieldNo).Value));
        end;
    end;

    local procedure ObserveRenameA(FieldNo: Integer; OldCode: Code[20])
    var
        TargetA: Record "MAO Target A";
    begin
        InsertLines(FieldNo, OldCode);
        TargetA.Get(OldCode);
        TargetA.Rename('NEW');
        ObserveLines(FieldNo);
    end;

    local procedure ObserveRenameB(FieldNo: Integer; OldCode: Code[20])
    var
        TargetB: Record "MAO Target B";
    begin
        InsertLines(FieldNo, OldCode);
        TargetB.Get(OldCode);
        TargetB.Rename('NEW');
        ObserveLines(FieldNo);
    end;

    local procedure ObserveRenameKeyed(FieldNo: Integer; NewGrp: Code[20]; NewCode: Code[20])
    var
        Keyed: Record "MAO Keyed";
    begin
        InsertLines(FieldNo, 'ONLYK');
        Keyed.Get('G1', 'ONLYK');
        Keyed.Rename(NewGrp, NewCode);
        ObserveLines(FieldNo);
    end;

    local procedure ObserveRenameText()
    var
        TextKey: Record "MAO Text Key";
    begin
        InsertLines(42, 'ONLYK');
        TextKey.Get('ONLYK');
        TextKey.Rename('NEW');
        ObserveLines(42);
    end;

    /// The FlowFields of a line of kind X before and after Relation: "Kind Rows", which the relation names, and whether the others stay blank.
    local procedure ObserveRecordAfterRelation(ByRef: Boolean)
    var
        Line: Record "MAO Line";
        LineRef: RecordRef;
        Before: Integer;
        Related: Integer;
    begin
        InsertLines(34, '');
        Line.Get(1);
        Before := Line."Kind Rows";
        if ByRef then begin
            LineRef.GetTable(Line);
            Related := LineRef.Field(34).Relation;
            LineRef.SetTable(Line);
        end else
            Related := Line.Relation(CountCond);
        Observer.Observe('held', StrSubstNo('%1/%2, %3', Before, Line."Kind Rows", Format((Related <> 0) and (Line."Kind Code" = ''))));
    end;

    local procedure ObserveFlowFilter()
    var
        Line: Record "MAO Line";
        Group: Text;
    begin
        foreach Group in Groups() do begin
            Clear(Line);
            Line.SetRange("Grp Filter", CopyStr(Group, 1, 20));
            Observer.Observe(Group, Format(Line.Relation(CountCond)));
        end;
    end;

    local procedure Groups(): List of [Text]
    var
        All: Text;
    begin
        All := 'G1,G2';
        exit(All.Split(','));
    end;

    /// Per row: Relation No.`.`Condition No., Related Table ID`/`Related Field No., Condition Type, Condition Field No., Condition Value.
    local procedure ObserveMetadata(FieldNo: Integer)
    var
        Relations: Record "Table Relations Metadata";
        All: Text;
    begin
        Relations.SetRange("Table ID", Database::"MAO Line");
        Relations.SetRange("Field No.", FieldNo);
        if Relations.FindSet() then
            repeat
                All += '; ' + DelChr(StrSubstNo('%1.%2 %3/%4 %5 %6 ', Relations."Relation No.", Relations."Condition No.", Relations."Related Table ID",
                    Relations."Related Field No.", Relations."Condition Type", Relations."Condition Field No.") + Relations."Condition Value", '>', ' ');
            until Relations.Next() = 0;
        Observer.Observe('rows', CopyStr(All, 3));
    end;
}

codeunit 86953 "MAO Relation Of Apps Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Validate_Bare_BD()
    // CLAIM: no own relation / B Customer / D G/L Account: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Bare_BD));
        Observer.Expect('A', 'not in Customer');
        Observer.Expect('B', 'not in Customer');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Bare_BD()
    // CLAIM: no own relation / B Customer / D G/L Account: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Bare_BD));
        Observer.Expect('A', '18');
        Observer.Expect('B', '18');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Bare_BDM()
    // CLAIM: the same and this app Bank Account: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Bare_BDM));
        Observer.Expect('A', 'not in Customer');
        Observer.Expect('B', 'not in Customer');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Bare_BDM()
    // CLAIM: the same and this app Bank Account: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Bare_BDM));
        Observer.Expect('A', '18');
        Observer.Expect('B', '18');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Bare_BDCM()
    // CLAIM: the same and C Item: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Bare_BDCM));
        Observer.Expect('A', 'not in Customer');
        Observer.Expect('B', 'not in Customer');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Bare_BDCM()
    // CLAIM: the same and C Item: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Bare_BDCM));
        Observer.Expect('A', '18');
        Observer.Expect('B', '18');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Bare_DC()
    // CLAIM: no own relation / D G/L Account / C Item: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Bare_DC));
        Observer.Expect('A', 'not in G/L Account');
        Observer.Expect('B', 'not in G/L Account');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Bare_DC()
    // CLAIM: no own relation / D G/L Account / C Item: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Bare_DC));
        Observer.Expect('A', '15');
        Observer.Expect('B', '15');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Bare_CM()
    // CLAIM: no own relation / C Item / this app Bank Account: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Bare_CM));
        Observer.Expect('A', 'not in Item');
        Observer.Expect('B', 'not in Item');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Bare_CM()
    // CLAIM: no own relation / C Item / this app Bank Account: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Bare_CM));
        Observer.Expect('A', '27');
        Observer.Expect('B', '27');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Vendor_BDCM()
    // CLAIM: own Vendor / B Customer / D G/L Account / C Item / this app Bank Account: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Vendor_BDCM));
        Observer.Expect('A', 'not in Vendor');
        Observer.Expect('B', 'not in Vendor');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Vendor_BDCM()
    // CLAIM: own Vendor / B Customer / D G/L Account / C Item / this app Bank Account: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Vendor_BDCM));
        Observer.Expect('A', '23');
        Observer.Expect('B', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Pair_IdSecondInFile()
    // CLAIM: two extensions of this app, the lower id Resource: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Pair_IdSecondInFile));
        Observer.Expect('A', 'not in Resource');
        Observer.Expect('B', 'not in Resource');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Pair_IdSecondInFile()
    // CLAIM: two extensions of this app, the lower id Resource: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Pair_IdSecondInFile));
        Observer.Expect('A', '156');
        Observer.Expect('B', '156');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Pair_IdLaterName()
    // CLAIM: two extensions of this app, the lower id Employee: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Pair_IdLaterName));
        Observer.Expect('A', 'not in Employee');
        Observer.Expect('B', 'not in Employee');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Pair_IdLaterName()
    // CLAIM: two extensions of this app, the lower id Employee: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Pair_IdLaterName));
        Observer.Expect('A', '5200');
        Observer.Expect('B', '5200');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Conditional_ConstFirst()
    // CLAIM: no own relation / B if A Customer / C Item: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Conditional_ConstFirst));
        Observer.Expect('A', 'not in Customer');
        Observer.Expect('B', 'not in Item');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Conditional_ConstFirst()
    // CLAIM: no own relation / B if A Customer / C Item: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Conditional_ConstFirst));
        Observer.Expect('A', '18');
        Observer.Expect('B', '27');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Conditional_ConstSecond()
    // CLAIM: no own relation / B Customer / C if A Item: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Conditional_ConstSecond));
        Observer.Expect('A', 'not in Customer');
        Observer.Expect('B', 'not in Customer');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Conditional_ConstSecond()
    // CLAIM: no own relation / B Customer / C if A Item: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Conditional_ConstSecond));
        Observer.Expect('A', '18');
        Observer.Expect('B', '18');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Conditional_ConstBoth()
    // CLAIM: no own relation / B if A Customer / C if A Item: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Conditional_ConstBoth));
        Observer.Expect('A', 'not in Customer');
        Observer.Expect('B', 'taken');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Conditional_ConstBoth()
    // CLAIM: no own relation / B if A Customer / C if A Item: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Conditional_ConstBoth));
        Observer.Expect('A', '18');
        Observer.Expect('B', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Conditional_ConstBase()
    // CLAIM: own if A Vendor / B Customer / C Item: the table a Validate checks.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveValidate(Host.FieldNo(Conditional_ConstBase));
        Observer.Expect('A', 'not in Vendor');
        Observer.Expect('B', 'not in Customer');
        Observer.Verify();
    end;

    [Test]
    procedure Relation_Conditional_ConstBase()
    // CLAIM: own if A Vendor / B Customer / C Item: FieldRef.Relation.
    var
        Host: Record "MD RelTwo XA Host";
    begin
        Initialize();
        ObserveRelation(Host.FieldNo(Conditional_ConstBase));
        Observer.Expect('A', '23');
        Observer.Expect('B', '18');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Observer.Discard();
    end;

    /// The related table that the last error names, or the error.
    local procedure Outcome(): Text
    var
        Words: Text;
        Start: Integer;
    begin
        Words := 'cannot be found in the related table (';
        Start := StrPos(GetLastErrorText(), Words);
        if Start = 0 then
            exit(GetLastErrorText());
        Words := CopyStr(GetLastErrorText(), Start + StrLen(Words));
        exit('not in ' + CopyStr(Words, 1, StrPos(Words, ')') - 1));
    end;

    [TryFunction]
    local procedure TryValidate(Kind: Integer; FieldNo: Integer)
    var
        Host: Record "MD RelTwo XA Host";
        HostRef: RecordRef;
    begin
        Host.Kind := Kind;
        HostRef.GetTable(Host);
        HostRef.Field(FieldNo).Validate('MAO-NO-SUCH-ROW');
    end;

    local procedure ObserveValidate(FieldNo: Integer)
    var
        Kind: Integer;
    begin
        for Kind := 0 to 1 do
            if TryValidate(Kind, FieldNo) then
                Observer.Observe(SelectStr(Kind + 1, 'A,B'), 'taken')
            else
                Observer.Observe(SelectStr(Kind + 1, 'A,B'), Outcome());
    end;

    local procedure ObserveRelation(FieldNo: Integer)
    var
        Host: Record "MD RelTwo XA Host";
        HostRef: RecordRef;
        Kind: Integer;
    begin
        for Kind := 0 to 1 do begin
            Host.Kind := Kind;
            HostRef.GetTable(Host);
            Observer.Observe(SelectStr(Kind + 1, 'A,B'), Format(HostRef.Field(FieldNo).Relation));
        end;
    end;
}
