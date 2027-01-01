// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Facts (al-runner 12901): how a where() clause reads const(...) and filter(...) in a TableRelation Validate, in a Lookup over the
//   same relation, and in a CalcFormula. Class row "Mnn" holds member nn of CFA Kind (1..16) in Opt, Enm, Cd and Tx; row M00 is blank.
//   Members: (A) A|B A&B A..B <A >A =A <>A A* A? @a A'B ' A' 'A ' A B.
// Measured: Validate and Lookup through a RecordRef or a page, for const over Option, Enum, Code and Text, and filter() over Option and Code.
// Not measured: a relation over Integer, Decimal or Date const, rename propagation and DrillDown with such a const, table filters on a page.

enum 88750 "CFA Kind"
{
    value(0; Blank) { }
    value(1; "(A)") { }
    value(2; "A|B") { }
    value(3; "A&B") { }
    value(4; "A..B") { }
    value(5; "<A") { }
    value(6; ">A") { }
    value(7; "=A") { }
    value(8; "<>A") { }
    value(9; "A*") { }
    value(10; "A?") { }
    value(11; "@a") { }
    value(12; "A'B") { }
    value(13; " A") { }
    value(14; "A ") { }
    value(15; A) { }
    value(16; B) { }
}

table 88750 "CFA Class"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CFA Lookup";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Opt; Option) { OptionMembers = Blank,"(A)","A|B","A&B","A..B","<A",">A","=A","<>A","A*","A?","@a","A'B"," A","A ",A,B; }
        field(3; Enm; Enum "CFA Kind") { }
        field(4; Cd; Code[10]) { }
        field(5; Tx; Text[10]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 88751 "CFA User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(11; O1; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("(A)")); }
        field(12; O2; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("A|B")); }
        field(13; O3; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("A&B")); }
        field(14; O4; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("A..B")); }
        field(15; O5; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("<A")); }
        field(16; O6; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const(">A")); }
        field(17; O7; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("=A")); }
        field(18; O8; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("<>A")); }
        field(19; O9; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("A*")); }
        field(20; O10; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("A?")); }
        field(21; O11; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("@a")); }
        field(22; O12; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("A'B")); }
        field(23; O13; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const(" A")); }
        field(24; O14; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const("A ")); }
        field(25; O15; Code[10]) { TableRelation = "CFA Class".Code where(Opt = const(A)); }
        field(31; E1; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("(A)")); }
        field(32; E2; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("A|B")); }
        field(33; E3; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("A&B")); }
        field(34; E4; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("A..B")); }
        field(35; E5; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("<A")); }
        field(36; E6; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const(">A")); }
        field(37; E7; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("=A")); }
        field(38; E8; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("<>A")); }
        field(39; E9; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("A*")); }
        field(40; E10; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("A?")); }
        field(41; E11; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("@a")); }
        field(42; E12; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("A'B")); }
        field(43; E13; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const(" A")); }
        field(44; E14; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const("A ")); }
        field(45; E15; Code[10]) { TableRelation = "CFA Class".Code where(Enm = const(A)); }
        field(51; C1; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('(A)')); }
        field(52; C2; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('A|B')); }
        field(53; C3; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('A&B')); }
        field(54; C4; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('A..B')); }
        field(55; C5; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('<A')); }
        field(56; C6; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('>A')); }
        field(57; C7; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('=A')); }
        field(58; C8; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('<>A')); }
        field(59; C9; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('A*')); }
        field(60; C10; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('A?')); }
        field(61; C11; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('@a')); }
        field(62; C12; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('A''B')); }
        field(63; C13; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const(' A')); }
        field(64; C14; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('A ')); }
        field(65; C15; Code[10]) { TableRelation = "CFA Class".Code where(Cd = const('A')); }
        field(71; T1; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('(A)')); }
        field(72; T2; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('A|B')); }
        field(73; T3; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('A&B')); }
        field(74; T4; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('A..B')); }
        field(75; T5; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('<A')); }
        field(76; T6; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('>A')); }
        field(77; T7; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('=A')); }
        field(78; T8; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('<>A')); }
        field(79; T9; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('A*')); }
        field(80; T10; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('A?')); }
        field(81; T11; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('@a')); }
        field(82; T12; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('A''B')); }
        field(83; T13; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const(' A')); }
        field(84; T14; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('A ')); }
        field(85; T15; Code[10]) { TableRelation = "CFA Class".Code where(Tx = const('A')); }
        field(91; F1; Code[10]) { TableRelation = "CFA Class".Code where(Opt = filter("A|B")); }
        field(92; F2; Code[10]) { TableRelation = "CFA Class".Code where(Opt = filter("(A)")); }
        field(93; F3; Code[10]) { TableRelation = "CFA Class".Code where(Opt = filter('(A)')); }
        field(94; F4; Code[10]) { TableRelation = "CFA Class".Code where(Opt = filter('A|B')); }
        field(95; F5; Code[10]) { TableRelation = "CFA Class".Code where(Cd = filter('A|B')); }
        field(101; N1; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("(A)"))); }
        field(102; N2; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("A|B"))); }
        field(103; N3; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("A&B"))); }
        field(104; N4; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("A..B"))); }
        field(105; N5; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("<A"))); }
        field(106; N6; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const(">A"))); }
        field(107; N7; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("=A"))); }
        field(108; N8; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("<>A"))); }
        field(109; N9; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("A*"))); }
        field(110; N10; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("A?"))); }
        field(111; N11; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("@a"))); }
        field(112; N12; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("A'B"))); }
        field(113; N13; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const(" A"))); }
        field(114; N14; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const("A "))); }
        field(115; N15; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = const(A))); }
        field(121; M1; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("(A)"))); }
        field(122; M2; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("A|B"))); }
        field(123; M3; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("A&B"))); }
        field(124; M4; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("A..B"))); }
        field(125; M5; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("<A"))); }
        field(126; M6; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const(">A"))); }
        field(127; M7; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("=A"))); }
        field(128; M8; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("<>A"))); }
        field(129; M9; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("A*"))); }
        field(130; M10; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("A?"))); }
        field(131; M11; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("@a"))); }
        field(132; M12; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("A'B"))); }
        field(133; M13; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const(" A"))); }
        field(134; M14; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const("A "))); }
        field(135; M15; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Enm = const(A))); }
        field(141; K1; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('(A)'))); }
        field(142; K2; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('A|B'))); }
        field(143; K3; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('A&B'))); }
        field(144; K4; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('A..B'))); }
        field(145; K5; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('<A'))); }
        field(146; K6; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('>A'))); }
        field(147; K7; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('=A'))); }
        field(148; K8; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('<>A'))); }
        field(149; K9; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('A*'))); }
        field(150; K10; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('A?'))); }
        field(151; K11; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('@a'))); }
        field(152; K12; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('A''B'))); }
        field(153; K13; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const(' A'))); }
        field(154; K14; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('A '))); }
        field(155; K15; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = const('A'))); }
        field(161; G1; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = filter("A|B"))); }
        field(162; G2; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = filter("(A)"))); }
        field(163; G3; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = filter('(A)'))); }
        field(164; G4; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Opt = filter('A|B'))); }
        field(165; G5; Integer) { FieldClass = FlowField; CalcFormula = count("CFA Class" where(Cd = filter('A|B'))); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

page 88750 "CFA Lookup"
{
    PageType = List;
    SourceTable = "CFA Class";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 88770 "CFA Card"
{
    PageType = Card;
    SourceTable = "CFA User";

    layout
    {
        area(Content)
        {
            field(O1; Rec.O1) { ApplicationArea = All; }
            field(O2; Rec.O2) { ApplicationArea = All; }
            field(O3; Rec.O3) { ApplicationArea = All; }
            field(O4; Rec.O4) { ApplicationArea = All; }
            field(O5; Rec.O5) { ApplicationArea = All; }
            field(O6; Rec.O6) { ApplicationArea = All; }
            field(O7; Rec.O7) { ApplicationArea = All; }
            field(O8; Rec.O8) { ApplicationArea = All; }
            field(O9; Rec.O9) { ApplicationArea = All; }
            field(O10; Rec.O10) { ApplicationArea = All; }
            field(O11; Rec.O11) { ApplicationArea = All; }
            field(O12; Rec.O12) { ApplicationArea = All; }
            field(O13; Rec.O13) { ApplicationArea = All; }
            field(O14; Rec.O14) { ApplicationArea = All; }
            field(C1; Rec.C1) { ApplicationArea = All; }
            field(C2; Rec.C2) { ApplicationArea = All; }
            field(C3; Rec.C3) { ApplicationArea = All; }
            field(C4; Rec.C4) { ApplicationArea = All; }
            field(C5; Rec.C5) { ApplicationArea = All; }
            field(C6; Rec.C6) { ApplicationArea = All; }
            field(C7; Rec.C7) { ApplicationArea = All; }
            field(C8; Rec.C8) { ApplicationArea = All; }
            field(C9; Rec.C9) { ApplicationArea = All; }
            field(C10; Rec.C10) { ApplicationArea = All; }
            field(C11; Rec.C11) { ApplicationArea = All; }
            field(C12; Rec.C12) { ApplicationArea = All; }
            field(C13; Rec.C13) { ApplicationArea = All; }
            field(C14; Rec.C14) { ApplicationArea = All; }
            field(E1; Rec.E1) { ApplicationArea = All; }
            field(E2; Rec.E2) { ApplicationArea = All; }
            field(E8; Rec.E8) { ApplicationArea = All; }
            field(T2; Rec.T2) { ApplicationArea = All; }
            field(T8; Rec.T8) { ApplicationArea = All; }
            field(T14; Rec.T14) { ApplicationArea = All; }
            field(F1; Rec.F1) { ApplicationArea = All; }
            field(F5; Rec.F5) { ApplicationArea = All; }
        }
    }
}

codeunit 88750 "CFA Const Relation Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Seen: Text;

    [Test]
    procedure Validate_ConstOnOption_AcceptsOnlyItsOwnMember()
    begin
        Seed();
        Assert.AreEqual('11:1 ;12:2 ;13:3 ;14:4 ;15:5 ;16:6 ;17:7 ;18:8 ;19:9 ;20:10 ;21:11 ;22:12 ;23:13 ;24:14 ;25:15 ;', Rel(11, 25), 'rows accepted per field');
    end;

    [Test]
    procedure Validate_ConstOnEnum_AcceptsOnlyItsOwnMember()
    begin
        Seed();
        Assert.AreEqual('31:1 ;32:2 ;33:3 ;34:4 ;35:5 ;36:6 ;37:7 ;38:8 ;39:9 ;40:10 ;41:11 ;42:12 ;43:13 ;44:14 ;45:15 ;', Rel(31, 45), 'rows accepted per field');
    end;

    [Test]
    procedure Validate_ConstOnCode_IsALiteralValue()
    begin
        Seed();
        Assert.AreEqual('51:1 ;52:2 ;53:3 ;54:4 ;55:5 ;56:6 ;57:7 ;58:8 ;59:9 ;60:10 ;61:11 ;62:12 ;63:13 14 15 ;64:13 14 15 ;65:13 14 15 ;', Rel(51, 65), 'rows accepted per field');
    end;

    [Test]
    procedure Validate_ConstOnText_IsALiteralValue()
    begin
        Seed();
        Assert.AreEqual('71:1 ;72:2 ;73:3 ;74:4 ;75:5 ;76:6 ;77:7 ;78:8 ;79:9 ;80:10 ;81:11 ;82:12 ;83:13 ;84:14 15 ;85:14 15 ;', Rel(71, 85), 'rows accepted per field');
    end;

    [Test]
    procedure Validate_FilterForms_QuotedIdentifierIsOneMember_StringIsAFilter()
    begin
        Seed();
        Assert.AreEqual('91:2 ;92:1 ;93:13 ;94:13 16 ;95:13 14 15 16 ;', Rel(91, 95), 'rows accepted per field');
    end;

    [Test]
    procedure CalcFormula_ConstAndFilterCounts()
    var
        Expected: Text;
        No: Integer;
    begin
        Seed();
        for No := 101 to 115 do
            Expected += Format(No) + ':1;';
        for No := 121 to 135 do
            Expected += Format(No) + ':1;';
        for No := 141 to 152 do
            Expected += Format(No) + ':1;';
        Expected += '153:3;154:3;155:3;161:1;162:1;163:1;164:2;165:4;';
        Assert.AreEqual(Expected, Cnt(101, 115) + Cnt(121, 135) + Cnt(141, 155) + Cnt(161, 165), 'count per FlowField');
    end;

    [Test]
    [HandlerFunctions('LookupHandler')]
    procedure Lookup_ConstOnOption_ReadsTheTextAsAFilter()
    var
        Card: TestPage "CFA Card";
    begin
        Seed();
        Card.OpenEdit();
        Look('1');
        Card.O1.Lookup();
        Look('2');
        Card.O2.Lookup();
        Look('3');
        Card.O3.Lookup();
        Look('4');
        Card.O4.Lookup();
        Look('5');
        Card.O5.Lookup();
        Look('6');
        Card.O6.Lookup();
        Look('7');
        Card.O7.Lookup();
        Look('8');
        Card.O8.Lookup();
        Look('9');
        Card.O9.Lookup();
        Look('10');
        Card.O10.Lookup();
        Look('11');
        Card.O11.Lookup();
        Look('12');
        Card.O12.Lookup();
        Look('13');
        Card.O13.Lookup();
        Look('14');
        Card.O14.Lookup();
        Card.Close();
        Assert.AreEqual(';1:01 ;2:15 16 ;3:03 ;4:15 16 ;5:00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 ;6:16 ;7:07 ;8:00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 16 ;9:09 ;10:10 ;11:11 ;12:12 ;13:13 ;14:14 ', Seen, 'rows per lookup');
    end;

    [Test]
    [HandlerFunctions('LookupHandler')]
    procedure Lookup_ConstOnCode_ReadsTheTextAsAFilter()
    var
        Card: TestPage "CFA Card";
    begin
        Seed();
        Card.OpenEdit();
        Look('1');
        Card.C1.Lookup();
        Look('2');
        Card.C2.Lookup();
        Look('3');
        Card.C3.Lookup();
        Look('4');
        Card.C4.Lookup();
        Look('5');
        Card.C5.Lookup();
        Look('6');
        Card.C6.Lookup();
        Look('7');
        Card.C7.Lookup();
        Look('8');
        Card.C8.Lookup();
        Look('9');
        Card.C9.Lookup();
        Look('10');
        Card.C10.Lookup();
        Look('11');
        Card.C11.Lookup();
        Look('12');
        Card.C12.Lookup();
        Look('13');
        Card.C13.Lookup();
        Look('14');
        Card.C14.Lookup();
        Card.Close();
        Assert.AreEqual(';1:13 14 15 ;2:13 14 15 16 ;3:;4:02 03 04 09 10 12 13 14 15 16 ;5:00 01 05 06 07 08 11 ;6:02 03 04 09 10 12 16 ;7:13 14 15 ;8:00 01 02 03 04 05 06 07 08 09 10 11 12 16 ;9:02 03 04 09 10 12 13 14 15 ;10:09 10 ;11:13 14 15 ;12:12 ;13:13 14 15 ;14:13 14 15 ', Seen, 'rows per lookup');
    end;

    [Test]
    [HandlerFunctions('LookupHandler')]
    procedure Lookup_ConstOnEnumAndText_AndFilterForms()
    var
        Card: TestPage "CFA Card";
    begin
        Seed();
        Card.OpenEdit();
        Look('e1');
        Card.E1.Lookup();
        Look('e2');
        Card.E2.Lookup();
        Look('e8');
        Card.E8.Lookup();
        Look('t2');
        Card.T2.Lookup();
        Look('t8');
        Card.T8.Lookup();
        Look('t14');
        Card.T14.Lookup();
        Look('f1');
        Card.F1.Lookup();
        Look('f5');
        Card.F5.Lookup();
        Card.Close();
        Assert.AreEqual(';e1:01 ;e2:15 16 ;e8:00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 16 ;t2:14 15 16 ;t8:00 01 02 03 04 05 06 07 08 09 10 11 12 13 16 ;t14:14 15 ;f1:15 16 ;f5:13 14 15 16 ', Seen, 'rows per lookup');
    end;

    [ModalPageHandler]
    procedure LookupHandler(var Lookup: TestPage "CFA Lookup")
    var
        N: Integer;
    begin
        if Lookup.First() then
            repeat
                Seen += CopyStr(Lookup.Code.Value(), 2) + ' ';
                N += 1;
            until (not Lookup.Next()) or (N > 20);
        Lookup.Cancel().Invoke();
    end;

    local procedure Look(Label_: Text)
    begin
        Seen += ';' + Label_ + ':';
    end;

    local procedure Member(I: Integer): Text
    var
        L: List of [Text];
    begin
        L := '(A),A|B,A&B,A..B,<A,>A,=A,<>A,A*,A?,@a,A''B, A,A ,A,B'.Split(',');
        exit(L.Get(I));
    end;

    local procedure PadInt(I: Integer): Text
    begin
        if I < 10 then
            exit('0' + Format(I));
        exit(Format(I));
    end;

    local procedure Seed()
    var
        Class: Record "CFA Class";
        User: Record "CFA User";
        I: Integer;
    begin
        Seen := '';
        Class.DeleteAll();
        User.DeleteAll();
        Class.Init();
        Class.Code := 'M00';
        Class.Insert();
        for I := 1 to 16 do begin
            Class.Init();
            Class.Code := 'M' + PadInt(I);
            Class.Opt := I;
            Class.Enm := Enum::"CFA Kind".FromInteger(I);
            Class.Cd := CopyStr(Member(I), 1, 10);
            Class.Tx := CopyStr(Member(I), 1, 10);
            Class.Insert();
        end;
        User.PK := 1;
        User.Insert();
        Commit();
    end;

    // which class rows the relation of field No accepts; a rejection other than "nothing inside the filter" is appended
    local procedure Accepted(No: Integer) R: Text
    var
        User: Record "CFA User";
        Ref: RecordRef;
        F: FieldRef;
        I: Integer;
        Done: Boolean;
        FirstErr: Text;
    begin
        for I := 0 to 16 do begin
            User.Init();
            Ref.GetTable(User);
            F := Ref.Field(No);
            Done := false;
            ClearLastError();
            asserterror
            begin
                F.Validate('M' + PadInt(I));
                Done := true;
                Error('#');
            end;
            if Done then
                R += Format(I) + ' '
            else
                if (GetLastErrorCode() <> 'DB:NothingInsideFilter') and (FirstErr = '') then
                    FirstErr := 'ERR' + Format(I) + ' ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        end;
        R += FirstErr;
    end;

    local procedure Rel(From: Integer; To_: Integer) R: Text
    var
        No: Integer;
    begin
        for No := From to To_ do
            R += Format(No) + ':' + Accepted(No) + ';';
    end;

    local procedure Cnt(From: Integer; To_: Integer) R: Text
    var
        User: Record "CFA User";
        Ref: RecordRef;
        F: FieldRef;
        No: Integer;
    begin
        for No := From to To_ do begin
            User.Init();
            Ref.GetTable(User);
            F := Ref.Field(No);
            F.CalcField();
            R += Format(No) + ':' + Format(F.Value) + ';';
        end;
    end;
}
