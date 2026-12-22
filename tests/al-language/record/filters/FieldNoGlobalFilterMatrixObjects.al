// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects tables, pages and extensions of the six FieldNoGlobalFilterMatrix* test codeunits
// Probe (al-runner issue 9809, review of runner PR 10635): FieldNoGlobalFilter.al and FieldNoGlobalFilterForms.al measured
//   FieldNo of a variable while another variable of the table holds a filter in filter group 1 for one reader, one setter
//   and a few filter forms. This file measures the shapes next to them as a matrix: the objects of the matrix: one table per cell (REC FNM Row 01 to 112), a child table, an enum, two table extensions, the pages and two page extensions.
//   Every cell reads, on the setter, the reader and a fresh variable, FieldNo of nine fields (Id, Qty, Qty2, Qty3, Name, a
//   FlowField, a FlowFilter, a Code field, an Enum field), TableName, TableCaption, FieldName and FieldCaption, in the current
//   group and with the group set to 1, and GetFilters of group 1 and 0 (the filter exists and where it is).
// Facts: in every cell FieldNo is 1,2,3,4,5,11,12,6,13 in every group and for every state of the variable; the held filter
//   shows in GetFilters of group 1 on every variable of the table.
// local object: a filter in group 1 stays on the table for the session (FieldNoGlobalFilter.al, FilterGroupOtherVariable.al), so
//   each cell has its own table (and its own page).
// BC versions: 27, 28, 29 (the standalone cells passed on local 27.5, 28.5 and 29.0 containers; the corpus CI measures them again)

table 73987 "REC FNM Child"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Parent; Integer) { }
        field(3; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

enum 73991 "REC FNM Enum"
{
    Extensible = true;
    value(0; One) { }
    value(1; Two) { }
}

table 73992 "REC FNM Row 01"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 73993 "REC FNM Row 02"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 73994 "REC FNM Row 03"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 73995 "REC FNM Row 04"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 73996 "REC FNM Row 05"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74015 "REC FNM Row 06"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74020 "REC FNM Row 07"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74021 "REC FNM Row 08"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74022 "REC FNM Row 09"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74023 "REC FNM Row 10"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74029 "REC FNM Row 11"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74030 "REC FNM Row 12"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74037 "REC FNM Row 13"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74089 "REC FNM Row 14"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74105 "REC FNM Row 15"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74106 "REC FNM Row 16"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74107 "REC FNM Row 17"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74108 "REC FNM Row 18"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74109 "REC FNM Row 19"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74110 "REC FNM Row 20"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74111 "REC FNM Row 21"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74117 "REC FNM Row 22"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74118 "REC FNM Row 23"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74119 "REC FNM Row 24"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74120 "REC FNM Row 25"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74124 "REC FNM Row 26"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74125 "REC FNM Row 27"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74172 "REC FNM Row 28"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74173 "REC FNM Row 29"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74174 "REC FNM Row 30"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74175 "REC FNM Row 31"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74176 "REC FNM Row 32"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74177 "REC FNM Row 33"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74178 "REC FNM Row 34"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74179 "REC FNM Row 35"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74184 "REC FNM Row 36"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74186 "REC FNM Row 37"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74187 "REC FNM Row 38"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74188 "REC FNM Row 39"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74189 "REC FNM Row 40"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74190 "REC FNM Row 41"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74193 "REC FNM Row 42"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74194 "REC FNM Row 43"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74195 "REC FNM Row 44"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74196 "REC FNM Row 45"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74197 "REC FNM Row 46"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74198 "REC FNM Row 47"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74199 "REC FNM Row 48"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74203 "REC FNM Row 49"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74213 "REC FNM Row 50"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74234 "REC FNM Row 51"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74235 "REC FNM Row 52"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74236 "REC FNM Row 53"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74237 "REC FNM Row 54"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74238 "REC FNM Row 55"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74245 "REC FNM Row 56"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74246 "REC FNM Row 57"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74247 "REC FNM Row 58"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74248 "REC FNM Row 59"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74249 "REC FNM Row 60"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74254 "REC FNM Row 61"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74266 "REC FNM Row 62"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74267 "REC FNM Row 63"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74287 "REC FNM Row 64"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74298 "REC FNM Row 65"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74299 "REC FNM Row 66"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74325 "REC FNM Row 67"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74326 "REC FNM Row 68"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74327 "REC FNM Row 69"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74328 "REC FNM Row 70"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74329 "REC FNM Row 71"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74330 "REC FNM Row 72"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74341 "REC FNM Row 73"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74342 "REC FNM Row 74"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74343 "REC FNM Row 75"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74344 "REC FNM Row 76"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74345 "REC FNM Row 77"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74346 "REC FNM Row 78"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74365 "REC FNM Row 79"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74366 "REC FNM Row 80"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74367 "REC FNM Row 81"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74368 "REC FNM Row 82"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74369 "REC FNM Row 83"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74376 "REC FNM Row 84"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74377 "REC FNM Row 85"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74378 "REC FNM Row 86"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74379 "REC FNM Row 87"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74394 "REC FNM Row 88"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74400 "REC FNM Row 89"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74418 "REC FNM Row 90"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74419 "REC FNM Row 91"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74420 "REC FNM Row 92"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74421 "REC FNM Row 93"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74422 "REC FNM Row 94"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74423 "REC FNM Row 95"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74424 "REC FNM Row 96"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74425 "REC FNM Row 97"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74426 "REC FNM Row 98"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74429 "REC FNM Row 99"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74430 "REC FNM Row 100"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74435 "REC FNM Row 101"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74437 "REC FNM Row 102"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74440 "REC FNM Row 103"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74441 "REC FNM Row 104"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74443 "REC FNM Row 105"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74444 "REC FNM Row 106"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74448 "REC FNM Row 107"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74498 "REC FNM Row 108"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74499 "REC FNM Row 109"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74500 "REC FNM Row 110"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74521 "REC FNM Row 111"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

table 74522 "REC FNM Row 112"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Qty2; Integer) { }
        field(4; Qty3; Integer) { }
        field(5; Name; Text[20]) { }
        field(6; Cd; Code[20]) { }
        field(7; Dec; Decimal) { }
        field(8; Dt; Date) { }
        field(9; Flag; Boolean) { }
        field(10; Opt; Option) { OptionMembers = A,B,C; }
        field(11; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("REC FNM Child" where(Parent = field(Id), Qty = field(FlowF))); }
        field(12; FlowF; Integer) { FieldClass = FlowFilter; }
        field(13; En; Enum "REC FNM Enum") { }
        field(14; LongTxt; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Qty) { }
    }
}

tableextension 74523 "REC FNM TExt Ext 1" extends "REC FNM Row 90"
{
    fields
    {
        field(70000; ExtQty; Integer) { }
    }
}

tableextension 74535 "REC FNM TExt Ext 2" extends "REC FNM Row 91"
{
    fields
    {
        field(70000; ExtQty; Integer) { }
    }
}

page 74536 "REC FNM Pg 01"
{
    PageType = List;
    SourceTable = "REC FNM Row 92";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74537 "REC FNM Pg 02"
{
    PageType = List;
    SourceTable = "REC FNM Row 93";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74538 "REC FNM Pg 03"
{
    PageType = Card;
    SourceTable = "REC FNM Row 94";
    UsageCategory = None;
    
    layout { area(Content) { group(G) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74539 "REC FNM Pg 04"
{
    PageType = Card;
    SourceTable = "REC FNM Row 95";
    UsageCategory = None;
    
    layout { area(Content) { group(G) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74540 "REC FNM Pg 05"
{
    PageType = Worksheet;
    SourceTable = "REC FNM Row 96";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74543 "REC FNM Pg 06"
{
    PageType = Worksheet;
    SourceTable = "REC FNM Row 97";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74544 "REC FNM Pg 07"
{
    PageType = List;
    SourceTable = "REC FNM Row 98";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetFilter(Qty, '>=3'); Rec.FilterGroup(0);
    end;
}

page 74546 "REC FNM Pg 08"
{
    PageType = List;
    SourceTable = "REC FNM Row 99";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetFilter(Qty, '1|3'); Rec.FilterGroup(0);
    end;
}

page 74547 "REC FNM Pg 09"
{
    PageType = List;
    SourceTable = "REC FNM Row 100";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.SetRange(Qty2, 1, 2); Rec.FilterGroup(0);
    end;
}

page 74548 "REC FNM Pg 10"
{
    PageType = List;
    SourceTable = "REC FNM Row 101";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74549 "REC FNM Pg 11"
{
    PageType = List;
    SourceTable = "REC FNM Row 102";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.SetRange(Qty, 3, 5);
    end;
}

page 74550 "REC FNM Pg 12"
{
    PageType = List;
    SourceTable = "REC FNM Row 103";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
}

page 74559 "REC FNM Pg 13"
{
    PageType = List;
    SourceTable = "REC FNM Row 104";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
}

page 74561 "REC FNM Pg 14"
{
    PageType = List;
    SourceTable = "REC FNM Row 105";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74563 "REC FNM Pg 15"
{
    PageType = List;
    SourceTable = "REC FNM Row 106";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74564 "REC FNM Pg 16"
{
    PageType = List;
    SourceTable = "REC FNM Row 107";
    UsageCategory = None;
    SourceTableView = where(Qty = filter(3..5));
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
}

page 74565 "REC FNM Pg 17"
{
    PageType = List;
    SourceTable = "REC FNM Row 108";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
}

pageextension 74569 "REC FNM PgX 17" extends "REC FNM Pg 17"
{
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74596 "REC FNM Pg 18"
{
    PageType = List;
    SourceTable = "REC FNM Row 109";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
}

pageextension 74597 "REC FNM PgX 18" extends "REC FNM Pg 18"
{
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74598 "REC FNM Pg 19"
{
    PageType = Card;
    SourceTable = "REC FNM Row 110";
    UsageCategory = None;
    
    layout { area(Content) { group(G) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
}

pageextension 74599 "REC FNM PgX 19" extends "REC FNM Pg 19"
{
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74604 "REC FNM Pg 20"
{
    PageType = List;
    SourceTable = "REC FNM Row 111";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty2, 1, 2); Rec.FilterGroup(0);
    end;
}

pageextension 74605 "REC FNM PgX 20" extends "REC FNM Pg 20"
{
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}

page 74606 "REC FNM Pg 21"
{
    PageType = List;
    SourceTable = "REC FNM Row 112";
    UsageCategory = None;
    
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } field(Qty; Rec.Qty) { } field(Qty2; Rec.Qty2) { } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1); Rec.SetRange(Qty, 3, 5); Rec.FilterGroup(0);
    end;
}
