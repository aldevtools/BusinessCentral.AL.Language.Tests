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
    }

    keys
    {
        key(PK; "No.") { }
    }
}
