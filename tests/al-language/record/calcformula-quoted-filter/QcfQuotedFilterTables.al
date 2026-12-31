table 97800 "QCF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; C; Code[20]) { }
        field(3; T; Text[30]) { }
        field(4; D; Decimal) { }
        field(5; W; Integer) { }
        field(6; DT; Date) { }
        field(8; O; Option) { OptionMembers = Alpha,Beta,Gamma; OptionCaption = 'First,Second,Third'; }
        field(10; G; Guid) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 97801 "QCF Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; CRange; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('A.1..AB'))); }
        field(3; CStar; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('A.*'))); }
        field(4; CPar; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('(A|B)'))); }
        field(5; CAnd; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('A*&<>AB'))); }
        field(6; CQuote; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('A''B'))); }
        field(7; CLower; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('a.1..ab'))); }
        field(8; TLower; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(T = filter('a.1..ab'))); }
        field(9; TAt; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(T = filter('@a.1'))); }
        field(10; CEmpty; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter(''))); }
        field(11; IRange; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(W = filter(' 4 .. 16 '))); }
        field(12; DGreater; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(D = filter('>2'))); }
        field(13; DateEmpty; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(DT = filter(''))); }
        field(14; GGreater; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(G = filter('>{11111111-1111-1111-1111-111111111111}'))); }
        field(15; OName; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(O = filter('Beta'))); }
        field(16; OCaption; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(O = filter('Second'))); }
        field(17; OOrdinal; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(O = filter('1'))); }
        field(18; OUnlisted; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(O = filter('7'))); }
        field(19; BadInteger; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(W = filter('abc'))); }
        field(20; BadWildcard; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(D = filter('2*'))); }
        field(21; BadEmpty; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(W = filter(''))); }
        field(22; BadOption; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(O = filter('Zzz'))); }
        field(23; TooLong; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('ABCDEFGHIJ0123456789X'))); }
        field(24; OpenBar; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('A|'))); }
        field(25; AtOption; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(O = filter('@beta'))); }
        field(26; AtDate; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(DT = filter('@2026-02-01'))); }
        field(27; OpenParCode; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('(A'))); }
        field(28; OpenParInteger; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(W = filter('(4'))); }
        field(29; MonthThirteen; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(DT = filter('2026-13-01'))); }
        field(30; Total; Integer) { FieldClass = FlowField; CalcFormula = sum("QCF Row".W where(C = filter('A.1..AB'))); }
        field(31; Rows; Integer) { FieldClass = FlowField; CalcFormula = count("QCF Row" where(C = filter('A.1..AB'))); }
        // No row holds the text 'AB..AC' or 'C..D'. The range 'AB..AC' has rows, the range 'C..D' has none.
        field(32; Any; Boolean) { FieldClass = FlowField; CalcFormula = exist("QCF Row" where(C = filter('AB..AC'))); }
        field(36; AnyNone; Boolean) { FieldClass = FlowField; CalcFormula = exist("QCF Row" where(C = filter('C..D'))); }
        field(37; Mean; Integer) { FieldClass = FlowField; CalcFormula = average("QCF Row".W where(C = filter('A.1..AB'))); }
        field(33; Lowest; Integer) { FieldClass = FlowField; CalcFormula = min("QCF Row".W where(C = filter('A.1..AB'))); }
        field(34; Highest; Integer) { FieldClass = FlowField; CalcFormula = max("QCF Row".W where(C = filter('A.1..AB'))); }
        field(35; First; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("QCF Row".C where(C = filter('A.1..AB'))); }
        field(40; VRange; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Src".Amount where(C = filter('A.1..AB'))); }
        field(41; VOr; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Src".Amount where(C = filter('AB|A.1'))); }
        field(42; VStar; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Src".Amount where(C = filter('A.*'))); }
        field(43; VOrReverse; Decimal) { FieldClass = FlowField; CalcFormula = sum("QCF Src".Amount where(C = filter('A.1|AB'))); }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 97802 "QCF Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; C; Code[20]) { }
        field(5; Amount; Decimal) { }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }
}
