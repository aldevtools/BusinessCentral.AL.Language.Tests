// Source rows and FlowFields for the shapes of a quoted CalcFormula filter: blank text and outer blanks, a lone
// operator, an empty side of '|' and '&', Validate, and the language 1031. Every FlowField is read by one test only,
// because Business Central keeps the first reading of a Boolean formula for the field.
enum 97856 "QCF Blank Member"
{
    Extensible = true;
    value(0; " ") { }
    value(1; A) { }
    value(2; B) { }
}

enum 97857 "QCF Full Member"
{
    Extensible = true;
    value(0; Alpha) { }
    value(1; Beta) { }
    value(2; Gamma) { }
}

table 97856 "QCF Cell"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; C; Code[10]) { }
        field(3; T; Text[10]) { }
        field(4; W; Integer) { }
        field(5; D; Decimal) { }
        field(6; OB; Option) { OptionMembers = " ",A,B; }
        field(7; ONB; Option) { OptionMembers = Alpha,Beta,Gamma; }
        field(8; OE; Option) { OptionMembers = ,A,B; }
        field(9; EB; Enum "QCF Blank Member") { }
        field(10; EN; Enum "QCF Full Member") { }
        field(11; DT; Date) { }
        field(12; B; Boolean) { }
        field(13; G; Guid) { }
        field(20; Amount; Decimal) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

table 97857 "QCF Blank Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        // blank contents and outer blanks
        field(101; BC1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter(' '))); }
        field(102; BC2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('  '))); }
        field(103; BC3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('A '))); }
        field(104; BC4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter(' A'))); }
        field(105; BC5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter(''))); }
        field(106; BC6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter(' A|B '))); }
        field(107; BC7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter(' >A'))); }
        field(111; BT1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(' '))); }
        field(112; BT2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('  '))); }
        field(113; BT3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A '))); }
        field(114; BT4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(' A'))); }
        field(115; BT5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(''))); }
        field(116; BT6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(' A|B '))); }
        field(117; BT7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(' >A'))); }
        field(118; BT8; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A'))); }
        field(121; BW1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter(' '))); }
        field(122; BW2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('1 '))); }
        field(123; BW3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter(' 1'))); }
        field(124; BW4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter(''))); }
        field(125; BD1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter(' '))); }
        field(126; BD2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter(' 1 '))); }
        field(127; BD3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter(''))); }
        field(131; BO1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter(' '))); }
        field(132; BO2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('A '))); }
        field(133; BO3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter(' A'))); }
        field(134; BO4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter(''))); }
        field(135; BO5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter(' |A'))); }
        field(136; BO6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('<> '))); }
        field(137; BO7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('  '))); }
        field(141; BP1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(ONB = filter(' '))); }
        field(142; BP2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(ONB = filter('Beta '))); }
        field(143; BP3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(ONB = filter(' Beta'))); }
        field(144; BP4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(ONB = filter(''))); }
        field(145; BQ1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OE = filter(' '))); }
        field(146; BQ2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OE = filter(''))); }
        field(151; BE1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EB = filter(' '))); }
        field(152; BE2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EB = filter('A '))); }
        field(153; BE3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EB = filter(' A'))); }
        field(154; BE4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EB = filter(''))); }
        field(155; BE5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EB = filter(' |A'))); }
        field(161; BF1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter(' '))); }
        field(162; BF2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('Beta '))); }
        field(163; BF3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter(' Beta'))); }
        field(164; BF4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter(''))); }
        field(171; BX1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter(' '))); }
        field(172; BX2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter(''))); }
        field(173; BB1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter(' '))); }
        field(174; BB2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter(' Yes '))); }
        field(175; BG1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter(' '))); }
        field(176; BG2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter(' {00000000-0000-0000-0000-000000000001} '))); }
        // a lone operator
        field(201; XC1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('<'))); }
        field(202; XC2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('<='))); }
        field(203; XC3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('='))); }
        field(204; XC4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('>'))); }
        field(205; XC5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('@'))); }
        field(206; XC6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('>='))); }
        field(207; XC7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('<>'))); }
        field(211; XT1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('<'))); }
        field(212; XT2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('<='))); }
        field(213; XT3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('='))); }
        field(214; XT4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>'))); }
        field(221; XW1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('@'))); }
        field(222; XW2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('<'))); }
        field(223; XW3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('='))); }
        field(224; XW4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('<>'))); }
        field(231; XD1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('@'))); }
        field(232; XD2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('@1.5'))); }
        field(233; XD3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('>'))); }
        field(241; XO1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('='))); }
        field(242; XO2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('<>'))); }
        // other contents, read under 1033
        field(301; LD1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('1.5'))); }
        field(302; LD2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('1,5'))); }
        field(303; LD3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('>1.5'))); }
        field(304; LD4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('<=1,5'))); }
        field(305; LD5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('1,000.5'))); }
        field(306; LW1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('>1'))); }
        field(307; LW2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('(1|2)'))); }
        field(308; LW3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('abc'))); }
        field(309; LW4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('@1'))); }
        field(310; LC1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('>A'))); }
        field(311; LC2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('<=B'))); }
        field(312; LC3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('(A|B)'))); }
        field(313; LC4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('@a'))); }
        field(314; LC5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('12345678901'))); }
        field(315; LC6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('>12345678901'))); }
        field(316; LT1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>A'))); }
        field(317; LT2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('@a'))); }
        field(318; LT3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('12345678901'))); }
        field(319; LT4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('=12345678901'))); }
        field(320; LB1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('Ja'))); }
        field(321; LB2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('=Yes'))); }
        field(322; LX1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('>2026-01-15'))); }
        field(323; LX2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('02.01.26'))); }
        field(324; LO1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('=A'))); }
        field(325; LO2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('zz'))); }
        field(326; LE1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('(Alpha|Beta)'))); }
        field(327; LG1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter('={00000000-0000-0000-0000-000000000001}'))); }
        field(328; LS1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('(A'))); }
        field(329; LS2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('..'))); }
        field(330; LS3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('1|'))); }
    }
    keys
    {
        key(PK; "No.") { }
    }
}
