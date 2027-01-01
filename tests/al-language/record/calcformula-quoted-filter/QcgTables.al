// CalcFormula filter('...'): source table and FlowFields for Validate on Text and Date sources and for the empty
// content on each field type. BC documentation: CalcFormula property. Scope: Cloud. Used by QcgTests.al.
enum 97800 "QCG Member"
{
    value(0; Alpha) { }
    value(1; Beta) { }
    value(2; Gamma) { }
}

table 97805 "QCG Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; C; Code[10]) { }
        field(3; T; Text[10]) { }
        field(4; W; Integer) { }
        field(5; D; Decimal) { }
        field(6; B; Boolean) { }
        field(7; G; Guid) { }
        field(8; DT; Date) { }
        field(9; OB; Option) { OptionMembers = " ",A,B; }
        field(10; ONB; Option) { OptionMembers = Alpha,Beta,Gamma; }
        field(11; EN; Enum "QCG Member") { }
        field(20; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { }
    }
}

table 97806 "QCG Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        // Validate on a Text source.
        field(101; VA1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('A|AB'))); }
        field(102; VA2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('<>AB'))); }
        field(103; VA3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('<>'))); }
        field(104; VA4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('!AB'))); }
        field(105; VA5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('!A*'))); }
        field(106; VA6; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('<>A*'))); }
        field(107; VA7; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('<>A&<>B'))); }
        field(108; VA8; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('A..C&<>B'))); }
        field(109; VA9; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('A..C&<>A'))); }
        field(110; VA10; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('<>A&A..C'))); }
        field(111; VA11; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('C|B|AB'))); }
        field(112; VA12; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('C..D|A|B'))); }
        field(113; VA13; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('D..E|..B'))); }
        field(114; VA14; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('B|<>X'))); }
        field(115; VA15; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('<>X|B'))); }
        field(116; VA16; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('C|A|B'))); }
        // What CalcFields reads from '!'.
        field(121; CA4; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('!AB'))); }
        field(122; CA5; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('!A*'))); }
        // Validate on a Date source.
        field(131; DX1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(DT = filter('2026-02-01'))); }
        field(132; DX2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(DT = filter('2026-02-01..2026-03-01'))); }
        field(133; DX3; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(DT = filter('(2026-02-01..2026-03-01)'))); }
        // filter('') and Validate.
        field(201; EW; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(W = filter(''))); }
        field(202; ED; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(D = filter(''))); }
        field(203; EB; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(B = filter(''))); }
        field(204; EG; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(G = filter(''))); }
        field(205; EDT; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(DT = filter(''))); }
        field(206; EOB; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(OB = filter(''))); }
        field(207; EONB; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(ONB = filter(''))); }
        field(208; EEN; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(EN = filter(''))); }
        field(209; EC; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter(''))); }
        // filter('') and SetAutoCalcFields.
        field(211; AW; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(W = filter(''))); }
        field(212; AD; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(D = filter(''))); }
        field(213; AB; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(B = filter(''))); }
        field(214; AG; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(G = filter(''))); }
        field(215; ADT; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(DT = filter(''))); }
        field(216; AOB; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(OB = filter(''))); }
        field(217; AONB; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(ONB = filter(''))); }
        field(218; AEN; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(EN = filter(''))); }
        field(219; AC; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter(''))); }
        field(220; AT; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter(''))); }
        // filter('') and CalcFields on Boolean and Guid.
        field(221; CB; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(B = filter(''))); }
        field(222; CG; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(G = filter(''))); }
        // A union or a range whose order differs between code points and the order of the filter bounds.
        field(301; KT01; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('C|b'))); }
        field(302; KT02; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('b|C'))); }
        field(303; KT03; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('a|B'))); }
        field(304; KT04; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('D..E|..b'))); }
        field(305; KT05; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('b..D'))); }
        field(306; KT06; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('a..C&<>a'))); }
        field(307; KT07; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('a..C&<>B'))); }
        field(308; KT08; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('>=b&<=C'))); }
        field(309; KT09; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('<=C&>=b'))); }
        field(310; KT10; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('a..C&B..D'))); }
        field(311; KT11; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('a|>B'))); }
        field(312; KT12; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('>B|a'))); }
        field(313; KT13; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('<a|B'))); }
        field(314; KT14; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('c|B|a'))); }
        field(315; KT15; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('C..D|a|B'))); }
        field(316; KT16; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('B|1'))); }
        field(317; KT17; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('9|10'))); }
        field(318; KT18; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('A-B|AA'))); }
        field(319; KT19; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('A-B|AC'))); }
        field(320; KT20; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('z|ä'))); }
        field(321; KT21; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('ä|B'))); }
        field(322; KT22; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('a|A'))); }
        field(323; KT23; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('>a&<C'))); }
        field(324; KT24; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('>=C&<=b'))); }
        field(325; KT25; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('b&C'))); }
        field(326; KT26; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('a&A'))); }
        field(327; KT27; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('b*|C'))); }
        field(331; KC01; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('C|b'))); }
        field(332; KC02; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('a|B'))); }
        field(333; KC03; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('A-B|AA'))); }
        field(334; KC04; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('A-B|AC'))); }
        field(335; KC05; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('z|ä'))); }
        field(336; KC06; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('ä|B'))); }
        field(337; KC07; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('9|10'))); }
        // A value left out below the range.
        field(341; KB01; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(T = filter('A..C&<>a'))); }
        field(342; KB02; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('b..C&<>A'))); }
        field(350; KFilter; Code[10]) { FieldClass = FlowFilter; }
        field(351; KFlow; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = field(KFilter))); }
        // A Code source with an open side or a left-out value around a hyphen: quoted and unquoted.
        field(361; OQ1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('..A-B|AB'))); }
        field(362; OQ2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('AB|..A-B'))); }
        field(363; OU1; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter(..'A-B' | 'AB'))); }
        field(364; OU2; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('AB' | ..'A-B'))); }
        field(365; HQ; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('..AB|A-B'))); }
        field(366; HU; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter(..'AB' | 'A-B'))); }
        field(367; AQ; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('A..AB&<>A-B'))); }
        field(368; AU; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('A'..'AB' & <> 'A-B'))); }
        field(369; LQ; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('A-B..AC&<>AB'))); }
        field(370; LU; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCG Row".Amount where(C = filter('A-B'..'AC' & <> 'AB'))); }
    }

    keys
    {
        key(PK; "No.") { }
    }
}
