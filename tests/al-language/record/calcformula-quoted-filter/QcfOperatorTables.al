// FlowFields for a lone operator and an empty side, and for the first reading of a formula under 1031.
table 97858 "QCF Oper Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(101; T5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>='))); }
        field(102; T6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('<>'))); }
        field(111; W2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('<='))); }
        field(112; W4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('>'))); }
        field(113; W5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('>='))); }
        field(121; D1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('<'))); }
        field(122; D2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('<='))); }
        field(123; D3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('='))); }
        field(124; D5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('>='))); }
        field(125; D6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('<>'))); }
        field(131; O1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('<'))); }
        field(132; O2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('<='))); }
        field(133; O4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('>'))); }
        field(134; O5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('>='))); }
        field(141; E1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('<'))); }
        field(142; E2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('<='))); }
        field(143; E3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('='))); }
        field(144; E4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('>'))); }
        field(145; E5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('>='))); }
        field(146; E6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('<>'))); }
        field(151; X1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('<'))); }
        field(152; X2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('<='))); }
        field(153; X3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('='))); }
        field(154; X4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('>'))); }
        field(155; X5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('>='))); }
        field(156; X6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('<>'))); }
        field(161; B1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('<'))); }
        field(162; B2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('<='))); }
        field(163; B3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('='))); }
        field(164; B4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('>'))); }
        field(165; B5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('>='))); }
        field(166; B6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('<>'))); }
        field(171; G1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter('<'))); }
        field(172; G2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter('<='))); }
        field(173; G3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter('='))); }
        field(174; G4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter('>'))); }
        field(175; G5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter('>='))); }
        field(176; G6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter('<>'))); }
        field(181; P1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('< '))); }
        field(182; P2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter(' > '))); }
        field(201; S1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('|A'))); }
        field(202; S2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('&A'))); }
        field(203; S3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('A| '))); }
        field(204; S4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('A||B'))); }
        field(205; S5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('|'))); }
        field(206; S6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter(' &A'))); }
        field(207; S7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('|1'))); }
        field(208; S8; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(' |A'))); }
        field(209; S9; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('&1'))); }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

// Nothing reads these fields under 1033 before the test reads them.
table 97859 "QCF Lang Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(11; D1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('1.5'))); }
        field(12; D2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('1,5'))); }
        field(13; D3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('>1.5'))); }
        field(14; D4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('<=1,5'))); }
        field(21; X1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('02.01.26'))); }
        field(22; X2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('>=2026-01-15'))); }
        field(31; B1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('Yes'))); }
        field(32; B2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('Ja'))); }
        field(33; B3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('=Yes'))); }
        field(41; E1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('=1.5'))); }
        field(42; E2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('=1,5'))); }
        field(100; S1G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('|A'))); }
        field(101; L1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('<'))); }
        field(102; L2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('abc'))); }
        field(103; L3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('2026-13-01'))); }
        field(104; L4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter('x'))); }
        field(105; L5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('zz'))); }
        field(106; L6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('zz'))); }
        field(107; L7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('Yes'))); }
        field(108; L8; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('No'))); }
        field(109; L9; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('=No'))); }
        field(110; L10; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter('Ja|No'))); }
        field(111; L11; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(' '))); }
        field(112; L12; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(' A'))); }
        field(113; L13; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter(''))); }
        field(114; L14; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter(' '))); }
        field(115; L15; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(B = filter(' '))); }
        field(116; L16; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('abc'))); }
        field(205; LD5G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(D = filter('1,000.5'))); }
        field(206; LW1G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('>1'))); }
        field(207; LW2G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('(1|2)'))); }
        field(208; LW3G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('abc'))); }
        field(209; LW4G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('@1'))); }
        field(210; LC1G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('>A'))); }
        field(211; LC2G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('<=B'))); }
        field(212; LC3G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('(A|B)'))); }
        field(213; LC4G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('@a'))); }
        field(214; LC5G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('12345678901'))); }
        field(215; LC6G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('>12345678901'))); }
        field(216; LT1G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>A'))); }
        field(217; LT2G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('@a'))); }
        field(218; LT3G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('12345678901'))); }
        field(219; LT4G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('=12345678901'))); }
        field(222; LX1G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('>2026-01-15'))); }
        field(224; LO1G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('=A'))); }
        field(225; LO2G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(OB = filter('zz'))); }
        field(226; LE1G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(EN = filter('(Alpha|Beta)'))); }
        field(227; LG1G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(G = filter('={00000000-0000-0000-0000-000000000001}'))); }
        field(228; LS1G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('(A'))); }
        field(229; LS2G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('..'))); }
        field(230; LS3G; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('1|'))); }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 97804 "QCF Check"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(101; VT1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('AB'))); }
        field(102; VT2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A..C'))); }
        field(103; VT3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('..B'))); }
        field(104; VT4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('B..'))); }
        field(105; VT5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>=B'))); }
        field(106; VT6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('<=B'))); }
        field(107; VT7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('B|A'))); }
        field(108; VT8; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('<>B'))); }
        field(109; VT9; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>B'))); }
        field(110; VT10; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('<B'))); }
        field(111; VT11; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A&B'))); }
        field(112; VT12; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A*'))); }
        field(113; VT13; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A?'))); }
        field(114; VT14; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('@ab'))); }
        field(115; VT15; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('=B'))); }
        field(116; VT16; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('(B|A)'))); }
        field(117; VT17; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(''))); }
        field(118; VT18; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(' '))); }
        field(119; VT19; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A '))); }
        field(120; VT20; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter(' A'))); }
        field(121; VT21; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('<>'''''))); }
        field(122; VT22; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A.1|AB'))); }
        field(123; VT23; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>=A&<=C'))); }
        field(124; VT24; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A|>B'))); }
        field(125; VT25; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('12345678901'))); }
        field(201; VC1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('>B'))); }
        field(202; VC2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('<=B'))); }
        field(203; VC3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('=B'))); }
        field(204; VC4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('(B|A)'))); }
        field(205; VC5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('@ab'))); }
        field(206; VC6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter(' '))); }
        field(207; VC7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('A '))); }
        field(208; VC8; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('A.1..AB'))); }
        field(209; VC9; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('<B'))); }
        field(301; VW1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('>1'))); }
        field(302; VW2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('<=1'))); }
        field(303; VW3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('(2|1)'))); }
        field(304; VW4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter(' '))); }
        field(305; VW5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('=2'))); }
        field(306; VX1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('=2026-02-01'))); }
        field(307; VX2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(DT = filter('(2026-02-01)'))); }
        field(401; V1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>B|A'))); }
        field(402; V2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('<B|C'))); }
        field(403; V3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>A&<C'))); }
        field(404; V4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A..C&B..D'))); }
        field(405; V5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('<=C&>=A'))); }
        field(406; V6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A*|B'))); }
        field(407; V7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A&A'))); }
        field(408; V8; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('>=C&<=A'))); }
        field(411; V11; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('A&B'))); }
        field(412; V12; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('>=A&<=C'))); }
        field(413; V13; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(C = filter('A|>B'))); }
        field(414; V14; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('1&2'))); }
        field(415; V15; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('>=1&<=3'))); }
        field(416; V16; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(W = filter('1|>2'))); }
        field(417; V17; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A*'))); }
        field(418; V18; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Cell".Amount where(T = filter('A..C'))); }
    }
    keys
    {
        key(PK; "No.") { }
    }
}
