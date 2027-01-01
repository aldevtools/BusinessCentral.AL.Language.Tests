// Fixtures of the G1CellsXxx test codeunits. Own tables: a filter in group 1 stays on the table for the session.
enum 84000 "G1CKind"
{
    Extensible = false;
    value(0; " ") { }
    value(1; A) { }
    value(2; B) { }
    value(3; C) { }
}

table 84005 "G1CRow"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Dec; Decimal) { }
        field(4; Txt; Text[30]) { }
        field(5; Dur; Duration) { }
        field(6; Dt; Date) { }
        field(7; Flag; Boolean) { }
        field(8; Cd; Code[10]) { }
        field(9; Link; Integer) { }
        field(10; PCode; Code[10]) { }
        field(20; FSum; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("G1CChild".Amt where(P = field(PCode)));
        }
        field(21; FCount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("G1CChild" where(P = field(PCode)));
        }
        field(22; FExist; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("G1CMark" where(P = field(PCode)));
        }
        field(23; LkCode; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1CPar".Cd where(Code = field(PCode)));
        }
        field(24; LkText; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1CPar".Txt where(Code = field(PCode)));
        }
        field(25; LkDec; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1CPar".Dec where(Code = field(PCode)));
        }
        field(26; LkDate; Date)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1CPar".Dt where(Code = field(PCode)));
        }
        field(27; LkEnum; Enum "G1CKind")
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1CPar".Kind where(Code = field(PCode)));
        }
        field(28; LkBool; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1CPar".Flag where(Code = field(PCode)));
        }
        field(29; LkOpt; Option)
        {
            OptionMembers = " ",A,B,C;
            FieldClass = FlowField;
            CalcFormula = lookup("G1CPar".Opt where(Code = field(PCode)));
        }
        field(30; SLk; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1CRow".Cd where(Id = field(Link)));
        }
        field(31; SEx; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("G1CRow" where(Id = field(Link)));
        }
    }
    keys { key(PK; Id) { } }
}

table 84006 "G1CPar"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Cd; Code[10]) { }
        field(3; Txt; Text[30]) { }
        field(4; Dec; Decimal) { }
        field(5; Dt; Date) { }
        field(6; Kind; Enum "G1CKind") { }
        field(7; Flag; Boolean) { }
        field(8; Opt; Option) { OptionMembers = " ",A,B,C; }
    }
    keys { key(PK; Code) { } }
}

table 84007 "G1CChild"
{
    fields
    {
        field(1; P; Code[10]) { }
        field(2; N; Integer) { }
        field(3; Amt; Integer) { }
    }
    keys { key(PK; P, N) { } }
}

table 84008 "G1CMark"
{
    fields
    {
        field(1; P; Code[10]) { }
    }
    keys { key(PK; P) { } }
}

table 84009 "G1CCK"
{
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Tag; Integer) { }
    }
    keys { key(PK; K) { } }
}

table 84010 "G1CTK"
{
    fields
    {
        field(1; K; Text[30]) { }
        field(2; Tag; Integer) { }
    }
    keys { key(PK; K) { } }
}

table 84011 "G1CGK"
{
    fields
    {
        field(1; K; Guid) { }
        field(2; Tag; Integer) { }
    }
    keys { key(PK; K) { } }
}

table 84012 "G1CMK"
{
    fields
    {
        field(1; K; Code[10]) { }
        field(2; L; Integer) { }
        field(3; Tag; Integer) { }
    }
    keys { key(PK; K, L) { } }
}

table 84013 "G1C Dur"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; Span; Duration) { }
    }
    keys { key(PK; No) { } }
}

table 84014 "G1C Dec"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; Amt; Decimal) { }
    }
    keys { key(PK; No) { } }
}

table 84015 "G1C Txt"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys { key(PK; No) { } }
}

codeunit 84001 "G1CRd"
{
    // what a fresh variable without any group call sees, and the group 1 filters a third variable reads
    procedure Seen(): Text
    var
        B: Record "G1CRow";
    begin
        exit(StrSubstNo('n %1:%2 g1 [%3]', B.Count(), Ids(), G1()));
    end;

    procedure Ids() T: Text
    var
        B: Record "G1CRow";
    begin
        if B.FindSet() then
            repeat
                T += Format(B.Id) + ',';
            until B.Next() = 0;
    end;

    procedure G1(): Text
    var
        X: Record "G1CRow";
    begin
        X.FilterGroup(1);
        exit(X.GetFilters());
    end;
}
