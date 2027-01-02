// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (69160)
// Probe: observed on BC 28.5 (W1, Docker on Linux); 27.5 and 29.0 are checked by the corpus CI matrix.
// Area: `field(upperlimit(F))` in a CalcFormula when the FlowFilter F holds a list (`|`) of values, ranges and comparisons, for the types of the
// line table, the CalcFormula methods, and the readers of the FlowField. The line table holds the values 1 to 9
// of each type, so the count is the place of the bound. One value, one range and one open end are measured in "LT UL Upper Limit".
// Facts:
// - BC sorts the parts of the list by their lower end and joins equal, overlapping and touching ones. One range left with an upper end: that end is
//   the bound (4|2|3 reads as 4). More than one range, or no upper end that belongs to the range (`<3`, `3..`): an error.
// - Neighboring values touch for Integer, BigInteger, Duration, Option and Enum (by ordinal, 4 beside 3 also when no member has it), not for the other
//   types. `<4|>3` stays two ranges for Integer, BigInteger, Duration and Option, although no whole number lies between. In the names of the
//   Enum observations a digit is the place of the member, not its ordinal.
// - A reversed range counts with its ends as written: 4..2 is dropped after a part that ends at 2 or above (4|4..2), else it stays a range (4..2|4),
//   unless the next part touches its upper end (4..3|4 of an Integer).
// - The error text shows the joined list, not the filter as set: `<=3` for `..3`, `==` when everything passes, and brackets from four ranges on:
//   1|2|(3|4). One part alone is shown as set (`3..`).
// - Reads of many rows from the database (FindFirst, FindSet, a filter or key on the FlowField, a query) raise another text with the same code.
// - Text is case sensitive in the join (ax|AX is two ranges), Code sorts as text (10 before 9).
// - A wildcard or `@` anywhere in the list raises an error of its own; filters joined by `&` are intersected first.
//   When nothing is left of them (`2&4`), the count is 0 and there is no error.
// - CalcFields of a `-count` FlowField ends the test with an InvalidCastException that no AL code catches (local BC 28.5, with every kind of
//   condition and with none), so `-count` is read through SetAutoCalcFields and a filter.
// BC versions: 27.5+

// local object: the CalcFormula of the FlowFields is what the tests measure, and the error text names the table and the field
enum 91487 "REC UpperLimit List State"
{
    Extensible = false;

    // The names are in reverse alphabetical order; 4, 7 and 10 to 19 are not declared
    value(1; Zulu) { }
    value(2; Yankee) { }
    value(3; Xray) { }
    value(5; Whiskey) { }
    value(6; Victor) { }
    value(8; Uniform) { }
    value(9; Tango) { }
    value(20; Sierra) { }
    value(21; Romeo) { }
}

// local object: the source of the CalcFormulas
table 91487 "REC UpperLimit List Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Doc No."; Code[10]) { }
        field(3; Amount; Decimal) { }
        field(10; "Int Value"; Integer) { }
        field(11; "Big Value"; BigInteger) { }
        field(12; "Dec Value"; Decimal) { }
        field(13; "Dur Value"; Duration) { }
        field(14; "Date Value"; Date) { }
        field(15; "Time Value"; Time) { }
        field(16; "DateTime Value"; DateTime) { }
        field(17; "Code Value"; Code[10]) { }
        field(18; "Text Value"; Text[30]) { }
        field(19; "Option Value"; Option) { OptionMembers = Zero,One,Two,Three,Four,Five,Six,Seven,Eight,Nine; }
        field(20; "Enum Value"; Enum "REC UpperLimit List State") { }
        field(21; "Bool Value"; Boolean) { }
        field(22; "Guid Value"; Guid) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: the CalcFormula of the FlowFields is what the tests measure, and the error text names the table and the field
table 91488 "REC UpperLimit List Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Rank; Integer) { }
        field(10; IntF; Integer) { FieldClass = FlowFilter; }
        field(11; BigF; BigInteger) { FieldClass = FlowFilter; }
        field(12; DecF; Decimal) { FieldClass = FlowFilter; }
        field(13; DurF; Duration) { FieldClass = FlowFilter; }
        field(14; DateF; Date) { FieldClass = FlowFilter; }
        field(15; TimeF; Time) { FieldClass = FlowFilter; }
        field(16; DateTimeF; DateTime) { FieldClass = FlowFilter; }
        field(17; CodeF; Code[10]) { FieldClass = FlowFilter; }
        field(18; TextF; Text[30]) { FieldClass = FlowFilter; }
        field(19; OptionF; Option) { FieldClass = FlowFilter; OptionMembers = Zero,One,Two,Three,Four,Five,Six,Seven,Eight,Nine; }
        field(20; EnumF; Enum "REC UpperLimit List State") { FieldClass = FlowFilter; }
        field(21; BoolF; Boolean) { FieldClass = FlowFilter; }
        field(22; GuidF; Guid) { FieldClass = FlowFilter; }
        field(30; Cnt_IntF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Int Value" = field(upperlimit(IntF)))); }
        field(31; Cnt_BigF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Big Value" = field(upperlimit(BigF)))); }
        field(32; Cnt_DecF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Dec Value" = field(upperlimit(DecF)))); }
        field(33; Cnt_DurF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Dur Value" = field(upperlimit(DurF)))); }
        field(34; Cnt_DateF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Date Value" = field(upperlimit(DateF)))); }
        field(35; Cnt_TimeF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Time Value" = field(upperlimit(TimeF)))); }
        field(36; Cnt_DateTimeF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("DateTime Value" = field(upperlimit(DateTimeF)))); }
        field(37; Cnt_CodeF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Code Value" = field(upperlimit(CodeF)))); }
        field(38; Cnt_TextF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Text Value" = field(upperlimit(TextF)))); }
        field(39; Cnt_OptionF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Option Value" = field(upperlimit(OptionF)))); }
        field(40; Cnt_EnumF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Enum Value" = field(upperlimit(EnumF)))); }
        field(41; Cnt_BoolF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Bool Value" = field(upperlimit(BoolF)))); }
        field(42; Cnt_GuidF; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Guid Value" = field(upperlimit(GuidF)))); }
        field(43; NCnt_IntF; Integer) { FieldClass = FlowField; CalcFormula = -count("REC UpperLimit List Line" where("Int Value" = field(upperlimit(IntF)))); }
        field(50; Sum_IntF; Decimal) { FieldClass = FlowField; CalcFormula = sum("REC UpperLimit List Line".Amount where("Int Value" = field(upperlimit(IntF)))); }
        field(51; NSum_IntF; Decimal) { FieldClass = FlowField; CalcFormula = -sum("REC UpperLimit List Line".Amount where("Int Value" = field(upperlimit(IntF)))); }
        field(52; Avg_IntF; Decimal) { FieldClass = FlowField; CalcFormula = average("REC UpperLimit List Line".Amount where("Int Value" = field(upperlimit(IntF)))); }
        field(53; Min_IntF; Decimal) { FieldClass = FlowField; CalcFormula = min("REC UpperLimit List Line".Amount where("Int Value" = field(upperlimit(IntF)))); }
        field(54; Max_IntF; Decimal) { FieldClass = FlowField; CalcFormula = max("REC UpperLimit List Line".Amount where("Int Value" = field(upperlimit(IntF)))); }
        field(55; Ex_IntF; Boolean) { FieldClass = FlowField; CalcFormula = exist("REC UpperLimit List Line" where("Int Value" = field(upperlimit(IntF)))); }
        field(56; NEx_IntF; Boolean) { FieldClass = FlowField; CalcFormula = -exist("REC UpperLimit List Line" where("Int Value" = field(upperlimit(IntF)))); }
        field(57; Lk_IntF; Decimal) { FieldClass = FlowField; CalcFormula = lookup("REC UpperLimit List Line".Amount where("Int Value" = field(upperlimit(IntF)))); }
        field(60; Cnt_Doc; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Doc No." = field("No."), "Int Value" = field(upperlimit(IntF)))); }
        field(61; Cnt_Both; Integer) { FieldClass = FlowField; CalcFormula = count("REC UpperLimit List Line" where("Date Value" = field(DateF), "Int Value" = field(upperlimit(IntF)))); }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: a query is one of the readers of the FlowField
query 91487 "REC UpperLimit List Query"
{
    elements
    {
        dataitem(Header; "REC UpperLimit List Header")
        {
            filter(IntFilter; IntF) { }
            column(No; "No.") { }
            column(Cnt; Cnt_IntF) { }
        }
    }
}

// local object: a page is one of the readers of the FlowField
page 91487 "REC UpperLimit List Page"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "REC UpperLimit List Header";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Cnt; Rec.Cnt_IntF) { ApplicationArea = All; }
            }
        }
    }
}

// local object: a report is one of the readers of the FlowField
report 91487 "REC UpperLimit List Report"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Header; "REC UpperLimit List Header")
        {
            column(No; "No.") { }
            column(Cnt; Cnt_IntF) { }
        }
    }
}

codeunit 91487 "REC UpperLimit List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Header: Record "REC UpperLimit List Header";
        Observer: Codeunit "Probe Observer";
        CountFilter: Text;

    local procedure Initialize()
    var
        Line: Record "REC UpperLimit List Line";
        Index: Integer;
        Doc: Text;
    begin
        Clear(Observer);
        Line.DeleteAll();
        Header.Reset();
        Header.DeleteAll();
        foreach Doc in 'A,B'.Split(',') do begin
            Header.Init();
            Header."No." := CopyStr(Doc, 1, 10);
            Header.Insert();
        end;
        // Row n holds the n-th value of each type; the amount is 2 to the power of n-1.
        for Index := 1 to 9 do begin
            Line.Init();
            Line."Entry No." := Index;
            Line."Doc No." := CopyStr(SelectStr(1 + Index mod 2, 'A,B'), 1, 10);
            Line.Amount := Power(2, Index - 1);
            Line."Int Value" := Index;
            Line."Big Value" := Index;
            Line."Dec Value" := Index;
            Line."Dur Value" := Index;
            Line."Date Value" := DMY2Date(10 + Index, 1, 2026);
            Line."Time Value" := 080000T + 1000 * Index;
            Line."DateTime Value" := CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 1000 * Index);
            Line."Code Value" := CopyStr('A' + Format(Index), 1, 10);
            Line."Text Value" := CopyStr(CopyStr('abcdefghi', Index, 1) + 'x', 1, 30);
            Line."Option Value" := Index;
            Line."Enum Value" := Enum::"REC UpperLimit List State".FromInteger(Enum::"REC UpperLimit List State".Ordinals().Get(Index));
            Line."Bool Value" := Index > 4;
            Line."Guid Value" := GuidOf(Index);
            Line.Insert();
        end;
        Header.Get('A');
    end;

    // The value, or the list in the error text: 'more than one range: <list>' stands for the whole text, checked here, with the code DB:NotIntervalFilter.
    // 'only a single range allowed' stands for the text a read of many rows raises, with the same code.
    local procedure Failure(Name: Text): Text
    var
        ErrorText: Text;
        Beginning: Text;
        Ending: Text;
    begin
        ErrorText := GetLastErrorText();
        Beginning := 'The filter expression "';
        Ending := StrSubstNo('" applied to the field %1 in the REC UpperLimit List Header table results in more than one range.', Name);
        if GetLastErrorCode() = 'DB:NotIntervalFilter' then begin
            if ErrorText.StartsWith(Beginning) and ErrorText.EndsWith(Ending) then
                exit('more than one range: ' + CopyStr(ErrorText, StrLen(Beginning) + 1, StrLen(ErrorText) - StrLen(Beginning) - StrLen(Ending)));
            if ErrorText = 'Because the "Use Only Max Limit" setting is enabled for query column  in DataItem REC UpperLimit List Line$0, any filters set on this column must only specify a single range.' then
                exit('only a single range allowed');
        end;
        exit('error:' + ErrorText + '|' + GetLastErrorCode());
    end;

    // The n-th of nine Guids that differ in the last digit only
    local procedure GuidOf(Index: Integer) Result: Guid
    begin
        Evaluate(Result, StrSubstNo('{00000000-0000-0000-0000-00000000000%1}', Index));
    end;

    [TryFunction]
    local procedure TryIntF()
    begin
        Header.CalcFields(Cnt_IntF);
    end;

    local procedure CalcIntF(): Text
    begin
        ClearLastError();
        if TryIntF() then
            exit(Format(Header.Cnt_IntF));
        exit(Failure('IntF'));
    end;

    [TryFunction]
    local procedure TryBigF()
    begin
        Header.CalcFields(Cnt_BigF);
    end;

    local procedure CalcBigF(): Text
    begin
        ClearLastError();
        if TryBigF() then
            exit(Format(Header.Cnt_BigF));
        exit(Failure('BigF'));
    end;

    [TryFunction]
    local procedure TryDecF()
    begin
        Header.CalcFields(Cnt_DecF);
    end;

    local procedure CalcDecF(): Text
    begin
        ClearLastError();
        if TryDecF() then
            exit(Format(Header.Cnt_DecF));
        exit(Failure('DecF'));
    end;

    [TryFunction]
    local procedure TryDurF()
    begin
        Header.CalcFields(Cnt_DurF);
    end;

    local procedure CalcDurF(): Text
    begin
        ClearLastError();
        if TryDurF() then
            exit(Format(Header.Cnt_DurF));
        exit(Failure('DurF'));
    end;

    [TryFunction]
    local procedure TryDateF()
    begin
        Header.CalcFields(Cnt_DateF);
    end;

    local procedure CalcDateF(): Text
    begin
        ClearLastError();
        if TryDateF() then
            exit(Format(Header.Cnt_DateF));
        exit(Failure('DateF'));
    end;

    [TryFunction]
    local procedure TryTimeF()
    begin
        Header.CalcFields(Cnt_TimeF);
    end;

    local procedure CalcTimeF(): Text
    begin
        ClearLastError();
        if TryTimeF() then
            exit(Format(Header.Cnt_TimeF));
        exit(Failure('TimeF'));
    end;

    [TryFunction]
    local procedure TryDateTimeF()
    begin
        Header.CalcFields(Cnt_DateTimeF);
    end;

    local procedure CalcDateTimeF(): Text
    begin
        ClearLastError();
        if TryDateTimeF() then
            exit(Format(Header.Cnt_DateTimeF));
        exit(Failure('DateTimeF'));
    end;

    [TryFunction]
    local procedure TryCodeF()
    begin
        Header.CalcFields(Cnt_CodeF);
    end;

    local procedure CalcCodeF(): Text
    begin
        ClearLastError();
        if TryCodeF() then
            exit(Format(Header.Cnt_CodeF));
        exit(Failure('CodeF'));
    end;

    [TryFunction]
    local procedure TryTextF()
    begin
        Header.CalcFields(Cnt_TextF);
    end;

    local procedure CalcTextF(): Text
    begin
        ClearLastError();
        if TryTextF() then
            exit(Format(Header.Cnt_TextF));
        exit(Failure('TextF'));
    end;

    [TryFunction]
    local procedure TryOptionF()
    begin
        Header.CalcFields(Cnt_OptionF);
    end;

    local procedure CalcOptionF(): Text
    begin
        ClearLastError();
        if TryOptionF() then
            exit(Format(Header.Cnt_OptionF));
        exit(Failure('OptionF'));
    end;

    [TryFunction]
    local procedure TryEnumF()
    begin
        Header.CalcFields(Cnt_EnumF);
    end;

    local procedure CalcEnumF(): Text
    begin
        ClearLastError();
        if TryEnumF() then
            exit(Format(Header.Cnt_EnumF));
        exit(Failure('EnumF'));
    end;

    local procedure UpperInt(FilterText: Text): Text
    begin
        Header.SetFilter(IntF, FilterText);
        exit(CalcIntF());
    end;

    local procedure UpperDec(FilterText: Text): Text
    begin
        Header.SetFilter(DecF, FilterText);
        exit(CalcDecF());
    end;

    local procedure UpperText(FilterText: Text): Text
    begin
        Header.SetFilter(TextF, FilterText);
        exit(CalcTextF());
    end;

    local procedure UpperCode(FilterText: Text): Text
    begin
        Header.SetFilter(CodeF, FilterText);
        exit(CalcCodeF());
    end;

    [Test]
    procedure UpperLimit_IntegerValues_SortedAndNeighborsJoined()
    begin
        Initialize();
        Observer.Observe('2|3', UpperInt('2|3'));
        Observer.Observe('3|2', UpperInt('3|2'));
        Observer.Observe('2|4', UpperInt('2|4'));
        Observer.Observe('4|2', UpperInt('4|2'));
        Observer.Observe('3|3', UpperInt('3|3'));
        Observer.Observe('2|3|4', UpperInt('2|3|4'));
        Observer.Observe('4|2|3', UpperInt('4|2|3'));
        Observer.Observe('3|4|3', UpperInt('3|4|3'));
        Observer.Observe('2|4|6', UpperInt('2|4|6'));
        Observer.Observe('6|4|2', UpperInt('6|4|2'));
        Observer.Observe('3|1|3', UpperInt('3|1|3'));
        Observer.Observe('6|2|4|3', UpperInt('6|2|4|3'));
        Observer.Observe('-1|0', UpperInt('-1|0'));
        Observer.Observe('0|-1|1', UpperInt('0|-1|1'));
        Observer.Observe('10|2', UpperInt('10|2'));
        Observer.Observe('03|3', UpperInt('03|3'));
        Observer.Observe('=3|4', UpperInt('=3|4'));
        Observer.Observe('(3|4)', UpperInt('(3|4)'));
        Observer.Observe('(3)|(2)', UpperInt('(3)|(2)'));
        Observer.Expect('2|3', '3');
        Observer.Expect('3|2', '3');
        Observer.Expect('2|4', 'more than one range: 2|4');
        Observer.Expect('4|2', 'more than one range: 2|4');
        Observer.Expect('3|3', '3');
        Observer.Expect('2|3|4', '4');
        Observer.Expect('4|2|3', '4');
        Observer.Expect('3|4|3', '4');
        Observer.Expect('2|4|6', 'more than one range: 2|4|6');
        Observer.Expect('6|4|2', 'more than one range: 2|4|6');
        Observer.Expect('3|1|3', 'more than one range: 1|3');
        Observer.Expect('6|2|4|3', 'more than one range: 2..4|6');
        Observer.Expect('-1|0', '0');
        Observer.Expect('0|-1|1', '1');
        Observer.Expect('10|2', 'more than one range: 2|10');
        Observer.Expect('03|3', '3');
        Observer.Expect('=3|4', '4');
        Observer.Expect('(3|4)', '4');
        Observer.Expect('(3)|(2)', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_IntegerRanges_Joined()
    begin
        Initialize();
        Observer.Observe('2..4|3', UpperInt('2..4|3'));
        Observer.Observe('3|2..4', UpperInt('3|2..4'));
        Observer.Observe('2..3|4', UpperInt('2..3|4'));
        Observer.Observe('2..3|5', UpperInt('2..3|5'));
        Observer.Observe('2..4|3..5', UpperInt('2..4|3..5'));
        Observer.Observe('3..5|2..4', UpperInt('3..5|2..4'));
        Observer.Observe('2..3|3..4', UpperInt('2..3|3..4'));
        Observer.Observe('2..3|4..5', UpperInt('2..3|4..5'));
        Observer.Observe('4..5|2..3', UpperInt('4..5|2..3'));
        Observer.Observe('4..5|2', UpperInt('4..5|2'));
        Observer.Observe('2|4..5', UpperInt('2|4..5'));
        Observer.Observe('1..2|4..5', UpperInt('1..2|4..5'));
        Observer.Observe('1..2|4..5|3', UpperInt('1..2|4..5|3'));
        Observer.Observe('6|2..3|4', UpperInt('6|2..3|4'));
        Observer.Observe('1..5|2|3', UpperInt('1..5|2|3'));
        Observer.Observe('1..5|6|7', UpperInt('1..5|6|7'));
        Observer.Observe('3..3', UpperInt('3..3'));
        Observer.Observe('3..3|4', UpperInt('3..3|4'));
        Observer.Observe('3..3|5', UpperInt('3..3|5'));
        Observer.Observe('3|3..3', UpperInt('3|3..3'));
        Observer.Observe('2..4|2..4', UpperInt('2..4|2..4'));
        Observer.Expect('2..4|3', '4');
        Observer.Expect('3|2..4', '4');
        Observer.Expect('2..3|4', '4');
        Observer.Expect('2..3|5', 'more than one range: 2..3|5');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('3..5|2..4', '5');
        Observer.Expect('2..3|3..4', '4');
        Observer.Expect('2..3|4..5', '5');
        Observer.Expect('4..5|2..3', '5');
        Observer.Expect('4..5|2', 'more than one range: 2|4..5');
        Observer.Expect('2|4..5', 'more than one range: 2|4..5');
        Observer.Expect('1..2|4..5', 'more than one range: 1..2|4..5');
        Observer.Expect('1..2|4..5|3', '5');
        Observer.Expect('6|2..3|4', 'more than one range: 2..4|6');
        Observer.Expect('1..5|2|3', '5');
        Observer.Expect('1..5|6|7', '7');
        Observer.Expect('3..3', '3');
        Observer.Expect('3..3|4', '4');
        Observer.Expect('3..3|5', 'more than one range: 3|5');
        Observer.Expect('3|3..3', '3');
        Observer.Expect('2..4|2..4', '4');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_IntegerOpenEnds_Joined()
    begin
        Initialize();
        Observer.Observe('..3|4', UpperInt('..3|4'));
        Observer.Observe('..3|5', UpperInt('..3|5'));
        Observer.Observe('..4|3', UpperInt('..4|3'));
        Observer.Observe('4|..3', UpperInt('4|..3'));
        Observer.Observe('..2|..3', UpperInt('..2|..3'));
        Observer.Observe('..3|2..5', UpperInt('..3|2..5'));
        Observer.Observe('3..|2', UpperInt('3..|2'));
        Observer.Observe('3|4..', UpperInt('3|4..'));
        Observer.Observe('2|4..', UpperInt('2|4..'));
        Observer.Observe('3..|5..', UpperInt('3..|5..'));
        Observer.Observe('3..|2..4', UpperInt('3..|2..4'));
        Observer.Observe('..3|3..', UpperInt('..3|3..'));
        Observer.Observe('..3|4..', UpperInt('..3|4..'));
        Observer.Observe('..2|4..', UpperInt('..2|4..'));
        Observer.Observe('4..|..2', UpperInt('4..|..2'));
        Observer.Observe('..4|2..', UpperInt('..4|2..'));
        Observer.Expect('..3|4', '4');
        Observer.Expect('..3|5', 'more than one range: <=3|5');
        Observer.Expect('..4|3', '4');
        Observer.Expect('4|..3', '4');
        Observer.Expect('..2|..3', '3');
        Observer.Expect('..3|2..5', '5');
        Observer.Expect('3..|2', 'more than one range: >=2');
        Observer.Expect('3|4..', 'more than one range: >=3');
        Observer.Expect('2|4..', 'more than one range: 2|>=4');
        Observer.Expect('3..|5..', 'more than one range: >=3');
        Observer.Expect('3..|2..4', 'more than one range: >=2');
        Observer.Expect('..3|3..', 'more than one range: ==');
        Observer.Expect('..3|4..', 'more than one range: ==');
        Observer.Expect('..2|4..', 'more than one range: <=2|>=4');
        Observer.Expect('4..|..2', 'more than one range: <=2|>=4');
        Observer.Expect('..4|2..', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_IntegerComparisons_Joined()
    begin
        Initialize();
        Observer.Observe('<3|3', UpperInt('<3|3'));
        Observer.Observe('<3|2', UpperInt('<3|2'));
        Observer.Observe('<4|3', UpperInt('<4|3'));
        Observer.Observe('<3|4', UpperInt('<3|4'));
        Observer.Observe('<3|5', UpperInt('<3|5'));
        Observer.Observe('<=3|4', UpperInt('<=3|4'));
        Observer.Observe('<=3|2', UpperInt('<=3|2'));
        Observer.Observe('<=3|5', UpperInt('<=3|5'));
        Observer.Observe('>3|3', UpperInt('>3|3'));
        Observer.Observe('>=3|2', UpperInt('>=3|2'));
        Observer.Observe('>3|2', UpperInt('>3|2'));
        Observer.Observe('>3|5', UpperInt('>3|5'));
        Observer.Observe('>=4|2', UpperInt('>=4|2'));
        Observer.Observe('<3|>3', UpperInt('<3|>3'));
        Observer.Observe('<3|>=3', UpperInt('<3|>=3'));
        Observer.Observe('<=3|>3', UpperInt('<=3|>3'));
        Observer.Observe('<3|>4', UpperInt('<3|>4'));
        Observer.Observe('<=3|>=4', UpperInt('<=3|>=4'));
        Observer.Observe('<5|>3', UpperInt('<5|>3'));
        Observer.Observe('<4|>3', UpperInt('<4|>3'));
        Observer.Observe('<3|2..4', UpperInt('<3|2..4'));
        Observer.Observe('<4|<3', UpperInt('<4|<3'));
        Observer.Observe('<=3|<3', UpperInt('<=3|<3'));
        Observer.Observe('>3|>=3', UpperInt('>3|>=3'));
        Observer.Expect('<3|3', '3');
        Observer.Expect('<3|2', 'more than one range: <3');
        Observer.Expect('<4|3', 'more than one range: <4');
        Observer.Expect('<3|4', 'more than one range: <3|4');
        Observer.Expect('<3|5', 'more than one range: <3|5');
        Observer.Expect('<=3|4', '4');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('<=3|5', 'more than one range: <=3|5');
        Observer.Expect('>3|3', 'more than one range: >=3');
        Observer.Expect('>=3|2', 'more than one range: >=2');
        Observer.Expect('>3|2', 'more than one range: 2|>3');
        Observer.Expect('>3|5', 'more than one range: >3');
        Observer.Expect('>=4|2', 'more than one range: 2|>=4');
        Observer.Expect('<3|>3', 'more than one range: <>3');
        Observer.Expect('<3|>=3', 'more than one range: ==');
        Observer.Expect('<=3|>3', 'more than one range: ==');
        Observer.Expect('<3|>4', 'more than one range: <3|>4');
        Observer.Expect('<=3|>=4', 'more than one range: ==');
        Observer.Expect('<5|>3', 'more than one range: ==');
        Observer.Expect('<4|>3', 'more than one range: <4|>3');
        Observer.Expect('<3|2..4', '4');
        Observer.Expect('<4|<3', 'more than one range: <4');
        Observer.Expect('<=3|<3', '3');
        Observer.Expect('>3|>=3', 'more than one range: >=3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_IntegerNotEqual_Joined()
    begin
        Initialize();
        Observer.Observe('<>3|3', UpperInt('<>3|3'));
        Observer.Observe('<>3|2', UpperInt('<>3|2'));
        Observer.Observe('2|<>3', UpperInt('2|<>3'));
        Observer.Observe('<>3|..3', UpperInt('<>3|..3'));
        Observer.Observe('<>3|3..', UpperInt('<>3|3..'));
        Observer.Observe('<>3|<3', UpperInt('<>3|<3'));
        Observer.Observe('<>3|>3', UpperInt('<>3|>3'));
        Observer.Observe('<>3|2..4', UpperInt('<>3|2..4'));
        Observer.Observe('<>3|4..5', UpperInt('<>3|4..5'));
        Observer.Observe('<>3|<>3', UpperInt('<>3|<>3'));
        Observer.Observe('<>3|<>4', UpperInt('<>3|<>4'));
        Observer.Observe('<>3|<>5', UpperInt('<>3|<>5'));
        Observer.Observe('<>4|<5', UpperInt('<>4|<5'));
        Observer.Observe('<>3|>2', UpperInt('<>3|>2'));
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('<>3|2', 'more than one range: <>3');
        Observer.Expect('2|<>3', 'more than one range: <>3');
        Observer.Expect('<>3|..3', 'more than one range: ==');
        Observer.Expect('<>3|3..', 'more than one range: ==');
        Observer.Expect('<>3|<3', 'more than one range: <>3');
        Observer.Expect('<>3|>3', 'more than one range: <>3');
        Observer.Expect('<>3|2..4', 'more than one range: ==');
        Observer.Expect('<>3|4..5', 'more than one range: <>3');
        Observer.Expect('<>3|<>3', 'more than one range: <>3');
        Observer.Expect('<>3|<>4', 'more than one range: <4|>3');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Expect('<>4|<5', 'more than one range: <5|>4');
        Observer.Expect('<>3|>2', 'more than one range: <3|>2');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_IntegerReversedRange_KeptOrJoined()
    begin
        Initialize();
        Observer.Observe('4..2', UpperInt('4..2'));
        Observer.Observe('4..2|4', UpperInt('4..2|4'));
        Observer.Observe('4|4..2', UpperInt('4|4..2'));
        Observer.Observe('4..2|3', UpperInt('4..2|3'));
        Observer.Observe('3|4..2', UpperInt('3|4..2'));
        Observer.Observe('4..2|2', UpperInt('4..2|2'));
        Observer.Observe('2|4..2', UpperInt('2|4..2'));
        Observer.Observe('5..2|1', UpperInt('5..2|1'));
        Observer.Observe('5..2|6', UpperInt('5..2|6'));
        Observer.Observe('6|5..2', UpperInt('6|5..2'));
        Observer.Observe('4..2|2..4', UpperInt('4..2|2..4'));
        Observer.Observe('2..4|4..2', UpperInt('2..4|4..2'));
        Observer.Observe('4..2|..3', UpperInt('4..2|..3'));
        Observer.Observe('4..2|3..', UpperInt('4..2|3..'));
        Observer.Observe('4..2|<3', UpperInt('4..2|<3'));
        Observer.Observe('4..2|5..6', UpperInt('4..2|5..6'));
        Observer.Observe('5..2|5..2', UpperInt('5..2|5..2'));
        Observer.Observe('5..2|8..9|7', UpperInt('5..2|8..9|7'));
        Observer.Observe('4..3|4', UpperInt('4..3|4'));
        Observer.Observe('4..3|5', UpperInt('4..3|5'));
        Observer.Observe('3..2|3', UpperInt('3..2|3'));
        Observer.Expect('4..2', '2');
        Observer.Expect('4..2|4', 'more than one range: 4..2|4');
        Observer.Expect('4|4..2', '4');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('3|4..2', '3');
        Observer.Expect('4..2|2', '2');
        Observer.Expect('2|4..2', '2');
        Observer.Expect('5..2|1', 'more than one range: 1|5..2');
        Observer.Expect('5..2|6', 'more than one range: 5..2|6');
        Observer.Expect('6|5..2', 'more than one range: 5..2|6');
        Observer.Expect('4..2|2..4', '4');
        Observer.Expect('2..4|4..2', '4');
        Observer.Expect('4..2|..3', '3');
        Observer.Expect('4..2|3..', 'more than one range: >=3');
        Observer.Expect('4..2|<3', 'more than one range: <3');
        Observer.Expect('4..2|5..6', 'more than one range: 4..2|5..6');
        Observer.Expect('5..2|5..2', '2');
        Observer.Expect('5..2|8..9|7', 'more than one range: 5..2|7..9');
        Observer.Expect('4..3|4', '4');
        Observer.Expect('4..3|5', 'more than one range: 4..3|5');
        Observer.Expect('3..2|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_ManyRanges_ErrorTextHasBrackets()
    begin
        Initialize();
        Observer.Observe('1|2|3', UpperDec('1|2|3'));
        Observer.Observe('1|2|3|4', UpperDec('1|2|3|4'));
        Observer.Observe('4|3|2|1', UpperDec('4|3|2|1'));
        Observer.Observe('1|2|3|4|5', UpperDec('1|2|3|4|5'));
        Observer.Observe('1|2|3|4|5|6', UpperDec('1|2|3|4|5|6'));
        Observer.Observe('1|2|3|4|5|6|7', UpperDec('1|2|3|4|5|6|7'));
        Observer.Observe('1|2|3|4|5|6|7|8', UpperDec('1|2|3|4|5|6|7|8'));
        Observer.Observe('1|2|3|4|5|6|7|8|9', UpperDec('1|2|3|4|5|6|7|8|9'));
        Observer.Observe('1|2|3|4|5|6|7|8|9|10', UpperDec('1|2|3|4|5|6|7|8|9|10'));
        Observer.Observe('1|2|3|4|5|6|7|8|9|10|11|12', UpperDec('1|2|3|4|5|6|7|8|9|10|11|12'));
        Observer.Observe('1|2|3|4|5|6|7|8|9|10|11|12|13|14|15|16|17', UpperDec('1|2|3|4|5|6|7|8|9|10|11|12|13|14|15|16|17'));
        Observer.Observe('1|3|5|7', UpperInt('1|3|5|7'));
        Observer.Observe('..1|3|5..6|8..', UpperInt('..1|3|5..6|8..'));
        Observer.Observe('1|2|4|5|7|9', UpperInt('1|2|4|5|7|9'));
        Observer.Observe('1..2|4..5|7..8|10..11|20', UpperInt('1..2|4..5|7..8|10..11|20'));
        Observer.Expect('1|2|3', 'more than one range: 1|2|3');
        Observer.Expect('1|2|3|4', 'more than one range: 1|2|(3|4)');
        Observer.Expect('4|3|2|1', 'more than one range: 1|2|(3|4)');
        Observer.Expect('1|2|3|4|5', 'more than one range: 1|2|(3|4)|5');
        Observer.Expect('1|2|3|4|5|6', 'more than one range: 1|2|(3|4)|(5|6)');
        Observer.Expect('1|2|3|4|5|6|7', 'more than one range: 1|2|(3|4)|(5|6|7)');
        Observer.Expect('1|2|3|4|5|6|7|8', 'more than one range: 1|2|(3|4)|(5|6|(7|8))');
        Observer.Expect('1|2|3|4|5|6|7|8|9', 'more than one range: 1|2|(3|4)|(5|6|(7|8))|9');
        Observer.Expect('1|2|3|4|5|6|7|8|9|10', 'more than one range: 1|2|(3|4)|(5|6|(7|8))|(9|10)');
        Observer.Expect('1|2|3|4|5|6|7|8|9|10|11|12', 'more than one range: 1|2|(3|4)|(5|6|(7|8))|(9|10|(11|12))');
        Observer.Expect('1|2|3|4|5|6|7|8|9|10|11|12|13|14|15|16|17', 'more than one range: 1|2|(3|4)|(5|6|(7|8))|(9|10|(11|12)|(13|14|(15|16)))|17');
        Observer.Expect('1|3|5|7', 'more than one range: 1|3|(5|7)');
        Observer.Expect('..1|3|5..6|8..', 'more than one range: <=1|3|(5..6|>=8)');
        Observer.Expect('1|2|4|5|7|9', 'more than one range: 1..2|4..5|(7|9)');
        Observer.Expect('1..2|4..5|7..8|10..11|20', 'more than one range: 1..2|4..5|(7..8|10..11)|20');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_DecimalLists_NeighborsStaySeparate()
    begin
        Initialize();
        Observer.Observe('3|4', UpperDec('3|4'));
        Observer.Observe('4|3', UpperDec('4|3'));
        Observer.Observe('3|3', UpperDec('3|3'));
        Observer.Observe('3|3.00001', UpperDec('3|3.00001'));
        Observer.Observe('2.50|2.5', UpperDec('2.50|2.5'));
        Observer.Observe('2..4|3', UpperDec('2..4|3'));
        Observer.Observe('2..3|4', UpperDec('2..3|4'));
        Observer.Observe('2..3|3..4', UpperDec('2..3|3..4'));
        Observer.Observe('2..4|3..5', UpperDec('2..4|3..5'));
        Observer.Observe('..3|4', UpperDec('..3|4'));
        Observer.Observe('..3|2', UpperDec('..3|2'));
        Observer.Observe('..3|3', UpperDec('..3|3'));
        Observer.Observe('3..|2', UpperDec('3..|2'));
        Observer.Observe('3..|3', UpperDec('3..|3'));
        Observer.Observe('<3|3', UpperDec('<3|3'));
        Observer.Observe('<3|2', UpperDec('<3|2'));
        Observer.Observe('<3|4', UpperDec('<3|4'));
        Observer.Observe('<=3|4', UpperDec('<=3|4'));
        Observer.Observe('>3|3', UpperDec('>3|3'));
        Observer.Observe('>3|2', UpperDec('>3|2'));
        Observer.Observe('<4|>3', UpperDec('<4|>3'));
        Observer.Observe('<3|>3', UpperDec('<3|>3'));
        Observer.Observe('<=3|>3', UpperDec('<=3|>3'));
        Observer.Observe('<>3|3', UpperDec('<>3|3'));
        Observer.Observe('<>3|<>4', UpperDec('<>3|<>4'));
        Observer.Expect('3|4', 'more than one range: 3|4');
        Observer.Expect('4|3', 'more than one range: 3|4');
        Observer.Expect('3|3', '3');
        Observer.Expect('3|3.00001', 'more than one range: 3|3.00001');
        Observer.Expect('2.50|2.5', '2');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', 'more than one range: 2..3|4');
        Observer.Expect('2..3|3..4', '4');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('..3|4', 'more than one range: <=3|4');
        Observer.Expect('..3|2', '3');
        Observer.Expect('..3|3', '3');
        Observer.Expect('3..|2', 'more than one range: 2|>=3');
        Observer.Expect('3..|3', 'more than one range: >=3');
        Observer.Expect('<3|3', '3');
        Observer.Expect('<3|2', 'more than one range: <3');
        Observer.Expect('<3|4', 'more than one range: <3|4');
        Observer.Expect('<=3|4', 'more than one range: <=3|4');
        Observer.Expect('>3|3', 'more than one range: >=3');
        Observer.Expect('>3|2', 'more than one range: 2|>3');
        Observer.Expect('<4|>3', 'more than one range: ==');
        Observer.Expect('<3|>3', 'more than one range: <>3');
        Observer.Expect('<=3|>3', 'more than one range: ==');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('<>3|<>4', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_DecimalReversedRange_KeptOrJoined()
    begin
        Initialize();
        Observer.Observe('4..2|4', UpperDec('4..2|4'));
        Observer.Observe('4|4..2', UpperDec('4|4..2'));
        Observer.Observe('4..2|3', UpperDec('4..2|3'));
        Observer.Observe('4..2|2', UpperDec('4..2|2'));
        Observer.Observe('5..2|1', UpperDec('5..2|1'));
        Observer.Observe('5..2|6', UpperDec('5..2|6'));
        Observer.Observe('4..3|4', UpperDec('4..3|4'));
        Observer.Observe('4..3|5', UpperDec('4..3|5'));
        Observer.Expect('4..2|4', 'more than one range: 4..2|4');
        Observer.Expect('4|4..2', '4');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|2', '2');
        Observer.Expect('5..2|1', 'more than one range: 1|5..2');
        Observer.Expect('5..2|6', 'more than one range: 5..2|6');
        Observer.Expect('4..3|4', 'more than one range: 4..3|4');
        Observer.Expect('4..3|5', 'more than one range: 4..3|5');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_BigIntegerLists_Joined()
    begin
        Initialize();
        Header.SetFilter(BigF, '%1|%2', 2, 3);
        Observer.Observe('2|3', CalcBigF());
        Header.SetFilter(BigF, '%1|%2', 3, 2);
        Observer.Observe('3|2', CalcBigF());
        Header.SetFilter(BigF, '%1|%2', 4, 2);
        Observer.Observe('4|2', CalcBigF());
        Header.SetFilter(BigF, '%1|%2', 3, 3);
        Observer.Observe('3|3', CalcBigF());
        Header.SetFilter(BigF, '%1|%2|%3', 4, 2, 3);
        Observer.Observe('4|2|3', CalcBigF());
        Header.SetFilter(BigF, '%1..%2|%3', 2, 4, 3);
        Observer.Observe('2..4|3', CalcBigF());
        Header.SetFilter(BigF, '%1..%2|%3', 2, 3, 4);
        Observer.Observe('2..3|4', CalcBigF());
        Header.SetFilter(BigF, '%1..%2|%3..%4', 2, 4, 3, 5);
        Observer.Observe('2..4|3..5', CalcBigF());
        Header.SetFilter(BigF, '%1..%2|%3', 2, 3, 6);
        Observer.Observe('2..3|6', CalcBigF());
        Header.SetFilter(BigF, '..%1|%2', 3, 4);
        Observer.Observe('..3|4', CalcBigF());
        Header.SetFilter(BigF, '..%1|%2', 4, 3);
        Observer.Observe('..4|3', CalcBigF());
        Header.SetFilter(BigF, '%1..|%2', 3, 2);
        Observer.Observe('3..|2', CalcBigF());
        Header.SetFilter(BigF, '<%1|%2', 3, 3);
        Observer.Observe('<3|3', CalcBigF());
        Observer.Expect('2|3', '3');
        Observer.Expect('3|2', '3');
        Observer.Expect('4|2', 'more than one range: 2|4');
        Observer.Expect('3|3', '3');
        Observer.Expect('4|2|3', '4');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', '4');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('2..3|6', 'more than one range: 2..3|6');
        Observer.Expect('..3|4', '4');
        Observer.Expect('..4|3', '4');
        Observer.Expect('3..|2', 'more than one range: >=2');
        Observer.Expect('<3|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_BigIntegerComparisonLists_Joined()
    begin
        Initialize();
        Header.SetFilter(BigF, '<%1|%2', 3, 2);
        Observer.Observe('<3|2', CalcBigF());
        Header.SetFilter(BigF, '>%1|%2', 3, 3);
        Observer.Observe('>3|3', CalcBigF());
        Header.SetFilter(BigF, '<%1|>%1', 3);
        Observer.Observe('<3|>3', CalcBigF());
        Header.SetFilter(BigF, '<%1|>%2', 4, 3);
        Observer.Observe('<4|>3', CalcBigF());
        Header.SetFilter(BigF, '<>%1|%1', 3);
        Observer.Observe('<>3|3', CalcBigF());
        Header.SetFilter(BigF, '%1..%2|%3', 4, 2, 3);
        Observer.Observe('4..2|3', CalcBigF());
        Header.SetFilter(BigF, '%1..%2|%3', 4, 2, 5);
        Observer.Observe('4..2|5', CalcBigF());
        Header.SetFilter(BigF, '>=%1|%2', 3, 2);
        Observer.Observe('>=3|2', CalcBigF());
        Header.SetFilter(BigF, '<=%1|%2', 3, 2);
        Observer.Observe('<=3|2', CalcBigF());
        Header.SetFilter(BigF, '>%1|%2', 3, 4);
        Observer.Observe('>3|4', CalcBigF());
        Header.SetFilter(BigF, '<>%1|%2', 3, 2);
        Observer.Observe('<>3|2', CalcBigF());
        Header.SetFilter(BigF, '<>%1|<>%2', 3, 4);
        Observer.Observe('<>3|<>4', CalcBigF());
        Header.SetFilter(BigF, '<>%1|<>%2', 3, 5);
        Observer.Observe('<>3|<>5', CalcBigF());
        Observer.Expect('<3|2', 'more than one range: <3');
        Observer.Expect('>3|3', 'more than one range: >=3');
        Observer.Expect('<3|>3', 'more than one range: <>3');
        Observer.Expect('<4|>3', 'more than one range: <4|>3');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|5', 'more than one range: 4..2|5');
        Observer.Expect('>=3|2', 'more than one range: >=2');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('>3|4', 'more than one range: >3');
        Observer.Expect('<>3|2', 'more than one range: <>3');
        Observer.Expect('<>3|<>4', 'more than one range: <4|>3');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_DurationLists_Joined()
    begin
        Initialize();
        Header.SetFilter(DurF, '%1|%2', 2, 3);
        Observer.Observe('2|3', CalcDurF());
        Header.SetFilter(DurF, '%1|%2', 3, 2);
        Observer.Observe('3|2', CalcDurF());
        Header.SetFilter(DurF, '%1|%2', 4, 2);
        Observer.Observe('4|2', CalcDurF());
        Header.SetFilter(DurF, '%1|%2', 3, 3);
        Observer.Observe('3|3', CalcDurF());
        Header.SetFilter(DurF, '%1|%2|%3', 4, 2, 3);
        Observer.Observe('4|2|3', CalcDurF());
        Header.SetFilter(DurF, '%1..%2|%3', 2, 4, 3);
        Observer.Observe('2..4|3', CalcDurF());
        Header.SetFilter(DurF, '%1..%2|%3', 2, 3, 4);
        Observer.Observe('2..3|4', CalcDurF());
        Header.SetFilter(DurF, '%1..%2|%3..%4', 2, 4, 3, 5);
        Observer.Observe('2..4|3..5', CalcDurF());
        Header.SetFilter(DurF, '%1..%2|%3', 2, 3, 6);
        Observer.Observe('2..3|6', CalcDurF());
        Header.SetFilter(DurF, '..%1|%2', 3, 4);
        Observer.Observe('..3|4', CalcDurF());
        Header.SetFilter(DurF, '..%1|%2', 4, 3);
        Observer.Observe('..4|3', CalcDurF());
        Header.SetFilter(DurF, '%1..|%2', 3, 2);
        Observer.Observe('3..|2', CalcDurF());
        Header.SetFilter(DurF, '<%1|%2', 3, 3);
        Observer.Observe('<3|3', CalcDurF());
        Observer.Expect('2|3', '3');
        Observer.Expect('3|2', '3');
        Observer.Expect('4|2', 'more than one range: 2 milliseconds|4 milliseconds');
        Observer.Expect('3|3', '3');
        Observer.Expect('4|2|3', '4');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', '4');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('2..3|6', 'more than one range: 2 milliseconds..3 milliseconds|6 milliseconds');
        Observer.Expect('..3|4', '4');
        Observer.Expect('..4|3', '4');
        Observer.Expect('3..|2', 'more than one range: >=2 milliseconds');
        Observer.Expect('<3|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_DurationComparisonLists_Joined()
    begin
        Initialize();
        Header.SetFilter(DurF, '<%1|%2', 3, 2);
        Observer.Observe('<3|2', CalcDurF());
        Header.SetFilter(DurF, '>%1|%2', 3, 3);
        Observer.Observe('>3|3', CalcDurF());
        Header.SetFilter(DurF, '<%1|>%1', 3);
        Observer.Observe('<3|>3', CalcDurF());
        Header.SetFilter(DurF, '<%1|>%2', 4, 3);
        Observer.Observe('<4|>3', CalcDurF());
        Header.SetFilter(DurF, '<>%1|%1', 3);
        Observer.Observe('<>3|3', CalcDurF());
        Header.SetFilter(DurF, '%1..%2|%3', 4, 2, 3);
        Observer.Observe('4..2|3', CalcDurF());
        Header.SetFilter(DurF, '%1..%2|%3', 4, 2, 5);
        Observer.Observe('4..2|5', CalcDurF());
        Header.SetFilter(DurF, '>=%1|%2', 3, 2);
        Observer.Observe('>=3|2', CalcDurF());
        Header.SetFilter(DurF, '<=%1|%2', 3, 2);
        Observer.Observe('<=3|2', CalcDurF());
        Header.SetFilter(DurF, '>%1|%2', 3, 4);
        Observer.Observe('>3|4', CalcDurF());
        Header.SetFilter(DurF, '<>%1|%2', 3, 2);
        Observer.Observe('<>3|2', CalcDurF());
        Header.SetFilter(DurF, '<>%1|<>%2', 3, 4);
        Observer.Observe('<>3|<>4', CalcDurF());
        Header.SetFilter(DurF, '<>%1|<>%2', 3, 5);
        Observer.Observe('<>3|<>5', CalcDurF());
        Observer.Expect('<3|2', 'more than one range: <3 milliseconds');
        Observer.Expect('>3|3', 'more than one range: >=3 milliseconds');
        Observer.Expect('<3|>3', 'more than one range: <>3 milliseconds');
        Observer.Expect('<4|>3', 'more than one range: <4 milliseconds|>3 milliseconds');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|5', 'more than one range: 4 milliseconds..2 milliseconds|5 milliseconds');
        Observer.Expect('>=3|2', 'more than one range: >=2 milliseconds');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('>3|4', 'more than one range: >3 milliseconds');
        Observer.Expect('<>3|2', 'more than one range: <>3 milliseconds');
        Observer.Expect('<>3|<>4', 'more than one range: <4 milliseconds|>3 milliseconds');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_DateLists_Joined()
    begin
        Initialize();
        Header.SetFilter(DateF, '%1|%2', DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('2|3', CalcDateF());
        Header.SetFilter(DateF, '%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('3|2', CalcDateF());
        Header.SetFilter(DateF, '%1|%2', DMY2Date(14, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('4|2', CalcDateF());
        Header.SetFilter(DateF, '%1|%2', DMY2Date(13, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('3|3', CalcDateF());
        Header.SetFilter(DateF, '%1|%2|%3', DMY2Date(14, 1, 2026), DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('4|2|3', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3', DMY2Date(12, 1, 2026), DMY2Date(14, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('2..4|3', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3', DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026), DMY2Date(14, 1, 2026));
        Observer.Observe('2..3|4', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3..%4', DMY2Date(12, 1, 2026), DMY2Date(14, 1, 2026), DMY2Date(13, 1, 2026), DMY2Date(15, 1, 2026));
        Observer.Observe('2..4|3..5', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3', DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026), DMY2Date(16, 1, 2026));
        Observer.Observe('2..3|6', CalcDateF());
        Header.SetFilter(DateF, '..%1|%2', DMY2Date(13, 1, 2026), DMY2Date(14, 1, 2026));
        Observer.Observe('..3|4', CalcDateF());
        Header.SetFilter(DateF, '..%1|%2', DMY2Date(14, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('..4|3', CalcDateF());
        Header.SetFilter(DateF, '%1..|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('3..|2', CalcDateF());
        Header.SetFilter(DateF, '<%1|%2', DMY2Date(13, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('<3|3', CalcDateF());
        Observer.Expect('2|3', 'more than one range: 01/12/26|01/13/26');
        Observer.Expect('3|2', 'more than one range: 01/12/26|01/13/26');
        Observer.Expect('4|2', 'more than one range: 01/12/26|01/14/26');
        Observer.Expect('3|3', '3');
        Observer.Expect('4|2|3', 'more than one range: 01/12/26|01/13/26|01/14/26');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', 'more than one range: 01/12/26..01/13/26|01/14/26');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('2..3|6', 'more than one range: 01/12/26..01/13/26|01/16/26');
        Observer.Expect('..3|4', 'more than one range: <=01/13/26|01/14/26');
        Observer.Expect('..4|3', '4');
        Observer.Expect('3..|2', 'more than one range: 01/12/26|>=01/13/26');
        Observer.Expect('<3|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_DateComparisonLists_Joined()
    begin
        Initialize();
        Header.SetFilter(DateF, '<%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('<3|2', CalcDateF());
        Header.SetFilter(DateF, '>%1|%2', DMY2Date(13, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('>3|3', CalcDateF());
        Header.SetFilter(DateF, '<%1|>%1', DMY2Date(13, 1, 2026));
        Observer.Observe('<3|>3', CalcDateF());
        Header.SetFilter(DateF, '<%1|>%2', DMY2Date(14, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('<4|>3', CalcDateF());
        Header.SetFilter(DateF, '<>%1|%1', DMY2Date(13, 1, 2026));
        Observer.Observe('<>3|3', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3', DMY2Date(14, 1, 2026), DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('4..2|3', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3', DMY2Date(14, 1, 2026), DMY2Date(12, 1, 2026), DMY2Date(15, 1, 2026));
        Observer.Observe('4..2|5', CalcDateF());
        Header.SetFilter(DateF, '>=%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('>=3|2', CalcDateF());
        Header.SetFilter(DateF, '<=%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('<=3|2', CalcDateF());
        Header.SetFilter(DateF, '>%1|%2', DMY2Date(13, 1, 2026), DMY2Date(14, 1, 2026));
        Observer.Observe('>3|4', CalcDateF());
        Header.SetFilter(DateF, '<>%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('<>3|2', CalcDateF());
        Header.SetFilter(DateF, '<>%1|<>%2', DMY2Date(13, 1, 2026), DMY2Date(14, 1, 2026));
        Observer.Observe('<>3|<>4', CalcDateF());
        Header.SetFilter(DateF, '<>%1|<>%2', DMY2Date(13, 1, 2026), DMY2Date(15, 1, 2026));
        Observer.Observe('<>3|<>5', CalcDateF());
        Observer.Expect('<3|2', 'more than one range: <01/13/26');
        Observer.Expect('>3|3', 'more than one range: >=01/13/26');
        Observer.Expect('<3|>3', 'more than one range: <>01/13/26');
        Observer.Expect('<4|>3', 'more than one range: ==');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|5', 'more than one range: 01/14/26..01/12/26|01/15/26');
        Observer.Expect('>=3|2', 'more than one range: 01/12/26|>=01/13/26');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('>3|4', 'more than one range: >01/13/26');
        Observer.Expect('<>3|2', 'more than one range: <>01/13/26');
        Observer.Expect('<>3|<>4', 'more than one range: ==');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_TimeLists_Joined()
    begin
        Initialize();
        Header.SetFilter(TimeF, '%1|%2', 080000T + 2000, 080000T + 3000);
        Observer.Observe('2|3', CalcTimeF());
        Header.SetFilter(TimeF, '%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('3|2', CalcTimeF());
        Header.SetFilter(TimeF, '%1|%2', 080000T + 4000, 080000T + 2000);
        Observer.Observe('4|2', CalcTimeF());
        Header.SetFilter(TimeF, '%1|%2', 080000T + 3000, 080000T + 3000);
        Observer.Observe('3|3', CalcTimeF());
        Header.SetFilter(TimeF, '%1|%2|%3', 080000T + 4000, 080000T + 2000, 080000T + 3000);
        Observer.Observe('4|2|3', CalcTimeF());
        Header.SetFilter(TimeF, '%1..%2|%3', 080000T + 2000, 080000T + 4000, 080000T + 3000);
        Observer.Observe('2..4|3', CalcTimeF());
        Header.SetFilter(TimeF, '%1..%2|%3', 080000T + 2000, 080000T + 3000, 080000T + 4000);
        Observer.Observe('2..3|4', CalcTimeF());
        Header.SetFilter(TimeF, '%1..%2|%3..%4', 080000T + 2000, 080000T + 4000, 080000T + 3000, 080000T + 5000);
        Observer.Observe('2..4|3..5', CalcTimeF());
        Header.SetFilter(TimeF, '%1..%2|%3', 080000T + 2000, 080000T + 3000, 080000T + 6000);
        Observer.Observe('2..3|6', CalcTimeF());
        Header.SetFilter(TimeF, '..%1|%2', 080000T + 3000, 080000T + 4000);
        Observer.Observe('..3|4', CalcTimeF());
        Header.SetFilter(TimeF, '..%1|%2', 080000T + 4000, 080000T + 3000);
        Observer.Observe('..4|3', CalcTimeF());
        Header.SetFilter(TimeF, '%1..|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('3..|2', CalcTimeF());
        Header.SetFilter(TimeF, '<%1|%2', 080000T + 3000, 080000T + 3000);
        Observer.Observe('<3|3', CalcTimeF());
        Observer.Expect('2|3', 'more than one range:  8:00:02 AM| 8:00:03 AM');
        Observer.Expect('3|2', 'more than one range:  8:00:02 AM| 8:00:03 AM');
        Observer.Expect('4|2', 'more than one range:  8:00:02 AM| 8:00:04 AM');
        Observer.Expect('3|3', '3');
        Observer.Expect('4|2|3', 'more than one range:  8:00:02 AM| 8:00:03 AM| 8:00:04 AM');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', 'more than one range:  8:00:02 AM.. 8:00:03 AM| 8:00:04 AM');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('2..3|6', 'more than one range:  8:00:02 AM.. 8:00:03 AM| 8:00:06 AM');
        Observer.Expect('..3|4', 'more than one range: <= 8:00:03 AM| 8:00:04 AM');
        Observer.Expect('..4|3', '4');
        Observer.Expect('3..|2', 'more than one range:  8:00:02 AM|>= 8:00:03 AM');
        Observer.Expect('<3|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_TimeComparisonLists_Joined()
    begin
        Initialize();
        Header.SetFilter(TimeF, '<%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('<3|2', CalcTimeF());
        Header.SetFilter(TimeF, '>%1|%2', 080000T + 3000, 080000T + 3000);
        Observer.Observe('>3|3', CalcTimeF());
        Header.SetFilter(TimeF, '<%1|>%1', 080000T + 3000);
        Observer.Observe('<3|>3', CalcTimeF());
        Header.SetFilter(TimeF, '<%1|>%2', 080000T + 4000, 080000T + 3000);
        Observer.Observe('<4|>3', CalcTimeF());
        Header.SetFilter(TimeF, '<>%1|%1', 080000T + 3000);
        Observer.Observe('<>3|3', CalcTimeF());
        Header.SetFilter(TimeF, '%1..%2|%3', 080000T + 4000, 080000T + 2000, 080000T + 3000);
        Observer.Observe('4..2|3', CalcTimeF());
        Header.SetFilter(TimeF, '%1..%2|%3', 080000T + 4000, 080000T + 2000, 080000T + 5000);
        Observer.Observe('4..2|5', CalcTimeF());
        Header.SetFilter(TimeF, '>=%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('>=3|2', CalcTimeF());
        Header.SetFilter(TimeF, '<=%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('<=3|2', CalcTimeF());
        Header.SetFilter(TimeF, '>%1|%2', 080000T + 3000, 080000T + 4000);
        Observer.Observe('>3|4', CalcTimeF());
        Header.SetFilter(TimeF, '<>%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('<>3|2', CalcTimeF());
        Header.SetFilter(TimeF, '<>%1|<>%2', 080000T + 3000, 080000T + 4000);
        Observer.Observe('<>3|<>4', CalcTimeF());
        Header.SetFilter(TimeF, '<>%1|<>%2', 080000T + 3000, 080000T + 5000);
        Observer.Observe('<>3|<>5', CalcTimeF());
        Observer.Expect('<3|2', 'more than one range: < 8:00:03 AM');
        Observer.Expect('>3|3', 'more than one range: >= 8:00:03 AM');
        Observer.Expect('<3|>3', 'more than one range: <> 8:00:03 AM');
        Observer.Expect('<4|>3', 'more than one range: ==');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|5', 'more than one range:  8:00:04 AM.. 8:00:02 AM| 8:00:05 AM');
        Observer.Expect('>=3|2', 'more than one range:  8:00:02 AM|>= 8:00:03 AM');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('>3|4', 'more than one range: > 8:00:03 AM');
        Observer.Expect('<>3|2', 'more than one range: <> 8:00:03 AM');
        Observer.Expect('<>3|<>4', 'more than one range: ==');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_DateTimeLists_Joined()
    begin
        Initialize();
        Header.SetFilter(DateTimeF, '%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('2|3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('3|2', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('4|2', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('3|3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1|%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('4|2|3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('2..4|3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000));
        Observer.Observe('2..3|4', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1..%2|%3..%4', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 5000));
        Observer.Observe('2..4|3..5', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 6000));
        Observer.Observe('2..3|6', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '..%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000));
        Observer.Observe('..3|4', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '..%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('..4|3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1..|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('3..|2', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '<%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('<3|3', CalcDateTimeF());
        Observer.Expect('2|3', 'more than one range: 01/10/26 08:00:02 AM|01/10/26 08:00:03 AM');
        Observer.Expect('3|2', 'more than one range: 01/10/26 08:00:02 AM|01/10/26 08:00:03 AM');
        Observer.Expect('4|2', 'more than one range: 01/10/26 08:00:02 AM|01/10/26 08:00:04 AM');
        Observer.Expect('3|3', '3');
        Observer.Expect('4|2|3', 'more than one range: 01/10/26 08:00:02 AM|01/10/26 08:00:03 AM|01/10/26 08:00:04 AM');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', 'more than one range: 01/10/26 08:00:02 AM..01/10/26 08:00:03 AM|01/10/26 08:00:04 AM');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('2..3|6', 'more than one range: 01/10/26 08:00:02 AM..01/10/26 08:00:03 AM|01/10/26 08:00:06 AM');
        Observer.Expect('..3|4', 'more than one range: <=01/10/26 08:00:03 AM|01/10/26 08:00:04 AM');
        Observer.Expect('..4|3', '4');
        Observer.Expect('3..|2', 'more than one range: 01/10/26 08:00:02 AM|>=01/10/26 08:00:03 AM');
        Observer.Expect('<3|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_DateTimeComparisonLists_Joined()
    begin
        Initialize();
        Header.SetFilter(DateTimeF, '<%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('<3|2', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '>%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('>3|3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '<%1|>%1', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('<3|>3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '<%1|>%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('<4|>3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '<>%1|%1', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('<>3|3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('4..2|3', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 5000));
        Observer.Observe('4..2|5', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '>=%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('>=3|2', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '<=%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('<=3|2', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '>%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000));
        Observer.Observe('>3|4', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '<>%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('<>3|2', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '<>%1|<>%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000));
        Observer.Observe('<>3|<>4', CalcDateTimeF());
        Header.SetFilter(DateTimeF, '<>%1|<>%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 5000));
        Observer.Observe('<>3|<>5', CalcDateTimeF());
        Observer.Expect('<3|2', 'more than one range: <01/10/26 08:00:03 AM');
        Observer.Expect('>3|3', 'more than one range: >=01/10/26 08:00:03 AM');
        Observer.Expect('<3|>3', 'more than one range: <>01/10/26 08:00:03 AM');
        Observer.Expect('<4|>3', 'more than one range: ==');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|5', 'more than one range: 01/10/26 08:00:04 AM..01/10/26 08:00:02 AM|01/10/26 08:00:05 AM');
        Observer.Expect('>=3|2', 'more than one range: 01/10/26 08:00:02 AM|>=01/10/26 08:00:03 AM');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('>3|4', 'more than one range: >01/10/26 08:00:03 AM');
        Observer.Expect('<>3|2', 'more than one range: <>01/10/26 08:00:03 AM');
        Observer.Expect('<>3|<>4', 'more than one range: ==');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_CodeLists_Joined()
    begin
        Initialize();
        Header.SetFilter(CodeF, '%1|%2', 'A2', 'A3');
        Observer.Observe('2|3', CalcCodeF());
        Header.SetFilter(CodeF, '%1|%2', 'A3', 'A2');
        Observer.Observe('3|2', CalcCodeF());
        Header.SetFilter(CodeF, '%1|%2', 'A4', 'A2');
        Observer.Observe('4|2', CalcCodeF());
        Header.SetFilter(CodeF, '%1|%2', 'A3', 'A3');
        Observer.Observe('3|3', CalcCodeF());
        Header.SetFilter(CodeF, '%1|%2|%3', 'A4', 'A2', 'A3');
        Observer.Observe('4|2|3', CalcCodeF());
        Header.SetFilter(CodeF, '%1..%2|%3', 'A2', 'A4', 'A3');
        Observer.Observe('2..4|3', CalcCodeF());
        Header.SetFilter(CodeF, '%1..%2|%3', 'A2', 'A3', 'A4');
        Observer.Observe('2..3|4', CalcCodeF());
        Header.SetFilter(CodeF, '%1..%2|%3..%4', 'A2', 'A4', 'A3', 'A5');
        Observer.Observe('2..4|3..5', CalcCodeF());
        Header.SetFilter(CodeF, '%1..%2|%3', 'A2', 'A3', 'A6');
        Observer.Observe('2..3|6', CalcCodeF());
        Header.SetFilter(CodeF, '..%1|%2', 'A3', 'A4');
        Observer.Observe('..3|4', CalcCodeF());
        Header.SetFilter(CodeF, '..%1|%2', 'A4', 'A3');
        Observer.Observe('..4|3', CalcCodeF());
        Header.SetFilter(CodeF, '%1..|%2', 'A3', 'A2');
        Observer.Observe('3..|2', CalcCodeF());
        Header.SetFilter(CodeF, '<%1|%2', 'A3', 'A3');
        Observer.Observe('<3|3', CalcCodeF());
        Observer.Expect('2|3', 'more than one range: A2|A3');
        Observer.Expect('3|2', 'more than one range: A2|A3');
        Observer.Expect('4|2', 'more than one range: A2|A4');
        Observer.Expect('3|3', '3');
        Observer.Expect('4|2|3', 'more than one range: A2|A3|A4');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', 'more than one range: A2..A3|A4');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('2..3|6', 'more than one range: A2..A3|A6');
        Observer.Expect('..3|4', 'more than one range: <=A3|A4');
        Observer.Expect('..4|3', '4');
        Observer.Expect('3..|2', 'more than one range: A2|>=A3');
        Observer.Expect('<3|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_CodeComparisonLists_Joined()
    begin
        Initialize();
        Header.SetFilter(CodeF, '<%1|%2', 'A3', 'A2');
        Observer.Observe('<3|2', CalcCodeF());
        Header.SetFilter(CodeF, '>%1|%2', 'A3', 'A3');
        Observer.Observe('>3|3', CalcCodeF());
        Header.SetFilter(CodeF, '<%1|>%1', 'A3');
        Observer.Observe('<3|>3', CalcCodeF());
        Header.SetFilter(CodeF, '<%1|>%2', 'A4', 'A3');
        Observer.Observe('<4|>3', CalcCodeF());
        Header.SetFilter(CodeF, '<>%1|%1', 'A3');
        Observer.Observe('<>3|3', CalcCodeF());
        Header.SetFilter(CodeF, '%1..%2|%3', 'A4', 'A2', 'A3');
        Observer.Observe('4..2|3', CalcCodeF());
        Header.SetFilter(CodeF, '%1..%2|%3', 'A4', 'A2', 'A5');
        Observer.Observe('4..2|5', CalcCodeF());
        Header.SetFilter(CodeF, '>=%1|%2', 'A3', 'A2');
        Observer.Observe('>=3|2', CalcCodeF());
        Header.SetFilter(CodeF, '<=%1|%2', 'A3', 'A2');
        Observer.Observe('<=3|2', CalcCodeF());
        Header.SetFilter(CodeF, '>%1|%2', 'A3', 'A4');
        Observer.Observe('>3|4', CalcCodeF());
        Header.SetFilter(CodeF, '<>%1|%2', 'A3', 'A2');
        Observer.Observe('<>3|2', CalcCodeF());
        Header.SetFilter(CodeF, '<>%1|<>%2', 'A3', 'A4');
        Observer.Observe('<>3|<>4', CalcCodeF());
        Header.SetFilter(CodeF, '<>%1|<>%2', 'A3', 'A5');
        Observer.Observe('<>3|<>5', CalcCodeF());
        Observer.Expect('<3|2', 'more than one range: <A3');
        Observer.Expect('>3|3', 'more than one range: >=A3');
        Observer.Expect('<3|>3', 'more than one range: <>A3');
        Observer.Expect('<4|>3', 'more than one range: ==');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|5', 'more than one range: A4..A2|A5');
        Observer.Expect('>=3|2', 'more than one range: A2|>=A3');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('>3|4', 'more than one range: >A3');
        Observer.Expect('<>3|2', 'more than one range: <>A3');
        Observer.Expect('<>3|<>4', 'more than one range: ==');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_TextLists_Joined()
    begin
        Initialize();
        Header.SetFilter(TextF, '%1|%2', 'bx', 'cx');
        Observer.Observe('2|3', CalcTextF());
        Header.SetFilter(TextF, '%1|%2', 'cx', 'bx');
        Observer.Observe('3|2', CalcTextF());
        Header.SetFilter(TextF, '%1|%2', 'dx', 'bx');
        Observer.Observe('4|2', CalcTextF());
        Header.SetFilter(TextF, '%1|%2', 'cx', 'cx');
        Observer.Observe('3|3', CalcTextF());
        Header.SetFilter(TextF, '%1|%2|%3', 'dx', 'bx', 'cx');
        Observer.Observe('4|2|3', CalcTextF());
        Header.SetFilter(TextF, '%1..%2|%3', 'bx', 'dx', 'cx');
        Observer.Observe('2..4|3', CalcTextF());
        Header.SetFilter(TextF, '%1..%2|%3', 'bx', 'cx', 'dx');
        Observer.Observe('2..3|4', CalcTextF());
        Header.SetFilter(TextF, '%1..%2|%3..%4', 'bx', 'dx', 'cx', 'ex');
        Observer.Observe('2..4|3..5', CalcTextF());
        Header.SetFilter(TextF, '%1..%2|%3', 'bx', 'cx', 'fx');
        Observer.Observe('2..3|6', CalcTextF());
        Header.SetFilter(TextF, '..%1|%2', 'cx', 'dx');
        Observer.Observe('..3|4', CalcTextF());
        Header.SetFilter(TextF, '..%1|%2', 'dx', 'cx');
        Observer.Observe('..4|3', CalcTextF());
        Header.SetFilter(TextF, '%1..|%2', 'cx', 'bx');
        Observer.Observe('3..|2', CalcTextF());
        Header.SetFilter(TextF, '<%1|%2', 'cx', 'cx');
        Observer.Observe('<3|3', CalcTextF());
        Observer.Expect('2|3', 'more than one range: bx|cx');
        Observer.Expect('3|2', 'more than one range: bx|cx');
        Observer.Expect('4|2', 'more than one range: bx|dx');
        Observer.Expect('3|3', '3');
        Observer.Expect('4|2|3', 'more than one range: bx|cx|dx');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', 'more than one range: bx..cx|dx');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('2..3|6', 'more than one range: bx..cx|fx');
        Observer.Expect('..3|4', 'more than one range: <=cx|dx');
        Observer.Expect('..4|3', '4');
        Observer.Expect('3..|2', 'more than one range: bx|>=cx');
        Observer.Expect('<3|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_TextComparisonLists_Joined()
    begin
        Initialize();
        Header.SetFilter(TextF, '<%1|%2', 'cx', 'bx');
        Observer.Observe('<3|2', CalcTextF());
        Header.SetFilter(TextF, '>%1|%2', 'cx', 'cx');
        Observer.Observe('>3|3', CalcTextF());
        Header.SetFilter(TextF, '<%1|>%1', 'cx');
        Observer.Observe('<3|>3', CalcTextF());
        Header.SetFilter(TextF, '<%1|>%2', 'dx', 'cx');
        Observer.Observe('<4|>3', CalcTextF());
        Header.SetFilter(TextF, '<>%1|%1', 'cx');
        Observer.Observe('<>3|3', CalcTextF());
        Header.SetFilter(TextF, '%1..%2|%3', 'dx', 'bx', 'cx');
        Observer.Observe('4..2|3', CalcTextF());
        Header.SetFilter(TextF, '%1..%2|%3', 'dx', 'bx', 'ex');
        Observer.Observe('4..2|5', CalcTextF());
        Header.SetFilter(TextF, '>=%1|%2', 'cx', 'bx');
        Observer.Observe('>=3|2', CalcTextF());
        Header.SetFilter(TextF, '<=%1|%2', 'cx', 'bx');
        Observer.Observe('<=3|2', CalcTextF());
        Header.SetFilter(TextF, '>%1|%2', 'cx', 'dx');
        Observer.Observe('>3|4', CalcTextF());
        Header.SetFilter(TextF, '<>%1|%2', 'cx', 'bx');
        Observer.Observe('<>3|2', CalcTextF());
        Header.SetFilter(TextF, '<>%1|<>%2', 'cx', 'dx');
        Observer.Observe('<>3|<>4', CalcTextF());
        Header.SetFilter(TextF, '<>%1|<>%2', 'cx', 'ex');
        Observer.Observe('<>3|<>5', CalcTextF());
        Observer.Expect('<3|2', 'more than one range: <cx');
        Observer.Expect('>3|3', 'more than one range: >=cx');
        Observer.Expect('<3|>3', 'more than one range: <>cx');
        Observer.Expect('<4|>3', 'more than one range: ==');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|5', 'more than one range: dx..bx|ex');
        Observer.Expect('>=3|2', 'more than one range: bx|>=cx');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('>3|4', 'more than one range: >cx');
        Observer.Expect('<>3|2', 'more than one range: <>cx');
        Observer.Expect('<>3|<>4', 'more than one range: ==');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_OptionLists_Joined()
    begin
        Initialize();
        Header.SetFilter(OptionF, '%1|%2', Header.OptionF::Two, Header.OptionF::Three);
        Observer.Observe('2|3', CalcOptionF());
        Header.SetFilter(OptionF, '%1|%2', Header.OptionF::Three, Header.OptionF::Two);
        Observer.Observe('3|2', CalcOptionF());
        Header.SetFilter(OptionF, '%1|%2', Header.OptionF::Four, Header.OptionF::Two);
        Observer.Observe('4|2', CalcOptionF());
        Header.SetFilter(OptionF, '%1|%2', Header.OptionF::Three, Header.OptionF::Three);
        Observer.Observe('3|3', CalcOptionF());
        Header.SetFilter(OptionF, '%1|%2|%3', Header.OptionF::Four, Header.OptionF::Two, Header.OptionF::Three);
        Observer.Observe('4|2|3', CalcOptionF());
        Header.SetFilter(OptionF, '%1..%2|%3', Header.OptionF::Two, Header.OptionF::Four, Header.OptionF::Three);
        Observer.Observe('2..4|3', CalcOptionF());
        Header.SetFilter(OptionF, '%1..%2|%3', Header.OptionF::Two, Header.OptionF::Three, Header.OptionF::Four);
        Observer.Observe('2..3|4', CalcOptionF());
        Header.SetFilter(OptionF, '%1..%2|%3..%4', Header.OptionF::Two, Header.OptionF::Four, Header.OptionF::Three, Header.OptionF::Five);
        Observer.Observe('2..4|3..5', CalcOptionF());
        Header.SetFilter(OptionF, '%1..%2|%3', Header.OptionF::Two, Header.OptionF::Three, Header.OptionF::Six);
        Observer.Observe('2..3|6', CalcOptionF());
        Header.SetFilter(OptionF, '..%1|%2', Header.OptionF::Three, Header.OptionF::Four);
        Observer.Observe('..3|4', CalcOptionF());
        Header.SetFilter(OptionF, '..%1|%2', Header.OptionF::Four, Header.OptionF::Three);
        Observer.Observe('..4|3', CalcOptionF());
        Header.SetFilter(OptionF, '%1..|%2', Header.OptionF::Three, Header.OptionF::Two);
        Observer.Observe('3..|2', CalcOptionF());
        Header.SetFilter(OptionF, '<%1|%2', Header.OptionF::Three, Header.OptionF::Three);
        Observer.Observe('<3|3', CalcOptionF());
        Observer.Expect('2|3', '3');
        Observer.Expect('3|2', '3');
        Observer.Expect('4|2', 'more than one range: Two|Four');
        Observer.Expect('3|3', '3');
        Observer.Expect('4|2|3', '4');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', '4');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('2..3|6', 'more than one range: Two..Three|Six');
        Observer.Expect('..3|4', '4');
        Observer.Expect('..4|3', '4');
        Observer.Expect('3..|2', 'more than one range: >=Two');
        Observer.Expect('<3|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_OptionComparisonLists_Joined()
    begin
        Initialize();
        Header.SetFilter(OptionF, '<%1|%2', Header.OptionF::Three, Header.OptionF::Two);
        Observer.Observe('<3|2', CalcOptionF());
        Header.SetFilter(OptionF, '>%1|%2', Header.OptionF::Three, Header.OptionF::Three);
        Observer.Observe('>3|3', CalcOptionF());
        Header.SetFilter(OptionF, '<%1|>%1', Header.OptionF::Three);
        Observer.Observe('<3|>3', CalcOptionF());
        Header.SetFilter(OptionF, '<%1|>%2', Header.OptionF::Four, Header.OptionF::Three);
        Observer.Observe('<4|>3', CalcOptionF());
        Header.SetFilter(OptionF, '<>%1|%1', Header.OptionF::Three);
        Observer.Observe('<>3|3', CalcOptionF());
        Header.SetFilter(OptionF, '%1..%2|%3', Header.OptionF::Four, Header.OptionF::Two, Header.OptionF::Three);
        Observer.Observe('4..2|3', CalcOptionF());
        Header.SetFilter(OptionF, '%1..%2|%3', Header.OptionF::Four, Header.OptionF::Two, Header.OptionF::Five);
        Observer.Observe('4..2|5', CalcOptionF());
        Header.SetFilter(OptionF, '>=%1|%2', Header.OptionF::Three, Header.OptionF::Two);
        Observer.Observe('>=3|2', CalcOptionF());
        Header.SetFilter(OptionF, '<=%1|%2', Header.OptionF::Three, Header.OptionF::Two);
        Observer.Observe('<=3|2', CalcOptionF());
        Header.SetFilter(OptionF, '>%1|%2', Header.OptionF::Three, Header.OptionF::Four);
        Observer.Observe('>3|4', CalcOptionF());
        Header.SetFilter(OptionF, '<>%1|%2', Header.OptionF::Three, Header.OptionF::Two);
        Observer.Observe('<>3|2', CalcOptionF());
        Header.SetFilter(OptionF, '<>%1|<>%2', Header.OptionF::Three, Header.OptionF::Four);
        Observer.Observe('<>3|<>4', CalcOptionF());
        Header.SetFilter(OptionF, '<>%1|<>%2', Header.OptionF::Three, Header.OptionF::Five);
        Observer.Observe('<>3|<>5', CalcOptionF());
        Observer.Expect('<3|2', 'more than one range: <Three');
        Observer.Expect('>3|3', 'more than one range: >=Three');
        Observer.Expect('<3|>3', 'more than one range: <>Three');
        Observer.Expect('<4|>3', 'more than one range: <Four|>Three');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|5', 'more than one range: Four..Two|Five');
        Observer.Expect('>=3|2', 'more than one range: >=Two');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('>3|4', 'more than one range: >Three');
        Observer.Expect('<>3|2', 'more than one range: <>Three');
        Observer.Expect('<>3|<>4', 'more than one range: <Four|>Three');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EnumLists_Joined()
    begin
        Initialize();
        Header.SetFilter(EnumF, '%1|%2', Header.EnumF::Yankee, Header.EnumF::Xray);
        Observer.Observe('2|3', CalcEnumF());
        Header.SetFilter(EnumF, '%1|%2', Header.EnumF::Xray, Header.EnumF::Yankee);
        Observer.Observe('3|2', CalcEnumF());
        Header.SetFilter(EnumF, '%1|%2', Header.EnumF::Whiskey, Header.EnumF::Yankee);
        Observer.Observe('4|2', CalcEnumF());
        Header.SetFilter(EnumF, '%1|%2', Header.EnumF::Xray, Header.EnumF::Xray);
        Observer.Observe('3|3', CalcEnumF());
        Header.SetFilter(EnumF, '%1|%2|%3', Header.EnumF::Whiskey, Header.EnumF::Yankee, Header.EnumF::Xray);
        Observer.Observe('4|2|3', CalcEnumF());
        Header.SetFilter(EnumF, '%1..%2|%3', Header.EnumF::Yankee, Header.EnumF::Whiskey, Header.EnumF::Xray);
        Observer.Observe('2..4|3', CalcEnumF());
        Header.SetFilter(EnumF, '%1..%2|%3', Header.EnumF::Yankee, Header.EnumF::Xray, Header.EnumF::Whiskey);
        Observer.Observe('2..3|4', CalcEnumF());
        Header.SetFilter(EnumF, '%1..%2|%3..%4', Header.EnumF::Yankee, Header.EnumF::Whiskey, Header.EnumF::Xray, Header.EnumF::Victor);
        Observer.Observe('2..4|3..5', CalcEnumF());
        Header.SetFilter(EnumF, '%1..%2|%3', Header.EnumF::Yankee, Header.EnumF::Xray, Header.EnumF::Uniform);
        Observer.Observe('2..3|6', CalcEnumF());
        Header.SetFilter(EnumF, '..%1|%2', Header.EnumF::Xray, Header.EnumF::Whiskey);
        Observer.Observe('..3|4', CalcEnumF());
        Header.SetFilter(EnumF, '..%1|%2', Header.EnumF::Whiskey, Header.EnumF::Xray);
        Observer.Observe('..4|3', CalcEnumF());
        Header.SetFilter(EnumF, '%1..|%2', Header.EnumF::Xray, Header.EnumF::Yankee);
        Observer.Observe('3..|2', CalcEnumF());
        Header.SetFilter(EnumF, '<%1|%2', Header.EnumF::Xray, Header.EnumF::Xray);
        Observer.Observe('<3|3', CalcEnumF());
        Observer.Expect('2|3', '3');
        Observer.Expect('3|2', '3');
        Observer.Expect('4|2', 'more than one range: Yankee|Whiskey');
        Observer.Expect('3|3', '3');
        Observer.Expect('4|2|3', 'more than one range: Yankee..Xray|Whiskey');
        Observer.Expect('2..4|3', '4');
        Observer.Expect('2..3|4', 'more than one range: Yankee..Xray|Whiskey');
        Observer.Expect('2..4|3..5', '5');
        Observer.Expect('2..3|6', 'more than one range: Yankee..Xray|Uniform');
        Observer.Expect('..3|4', 'more than one range: <=Xray|Whiskey');
        Observer.Expect('..4|3', '4');
        Observer.Expect('3..|2', 'more than one range: >=Yankee');
        Observer.Expect('<3|3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EnumComparisonLists_Joined()
    begin
        Initialize();
        Header.SetFilter(EnumF, '<%1|%2', Header.EnumF::Xray, Header.EnumF::Yankee);
        Observer.Observe('<3|2', CalcEnumF());
        Header.SetFilter(EnumF, '>%1|%2', Header.EnumF::Xray, Header.EnumF::Xray);
        Observer.Observe('>3|3', CalcEnumF());
        Header.SetFilter(EnumF, '<%1|>%1', Header.EnumF::Xray);
        Observer.Observe('<3|>3', CalcEnumF());
        Header.SetFilter(EnumF, '<%1|>%2', Header.EnumF::Whiskey, Header.EnumF::Xray);
        Observer.Observe('<4|>3', CalcEnumF());
        Header.SetFilter(EnumF, '<>%1|%1', Header.EnumF::Xray);
        Observer.Observe('<>3|3', CalcEnumF());
        Header.SetFilter(EnumF, '%1..%2|%3', Header.EnumF::Whiskey, Header.EnumF::Yankee, Header.EnumF::Xray);
        Observer.Observe('4..2|3', CalcEnumF());
        Header.SetFilter(EnumF, '%1..%2|%3', Header.EnumF::Whiskey, Header.EnumF::Yankee, Header.EnumF::Victor);
        Observer.Observe('4..2|5', CalcEnumF());
        Header.SetFilter(EnumF, '>=%1|%2', Header.EnumF::Xray, Header.EnumF::Yankee);
        Observer.Observe('>=3|2', CalcEnumF());
        Header.SetFilter(EnumF, '<=%1|%2', Header.EnumF::Xray, Header.EnumF::Yankee);
        Observer.Observe('<=3|2', CalcEnumF());
        Header.SetFilter(EnumF, '>%1|%2', Header.EnumF::Xray, Header.EnumF::Whiskey);
        Observer.Observe('>3|4', CalcEnumF());
        Header.SetFilter(EnumF, '<>%1|%2', Header.EnumF::Xray, Header.EnumF::Yankee);
        Observer.Observe('<>3|2', CalcEnumF());
        Header.SetFilter(EnumF, '<>%1|<>%2', Header.EnumF::Xray, Header.EnumF::Whiskey);
        Observer.Observe('<>3|<>4', CalcEnumF());
        Header.SetFilter(EnumF, '<>%1|<>%2', Header.EnumF::Xray, Header.EnumF::Victor);
        Observer.Observe('<>3|<>5', CalcEnumF());
        Observer.Expect('<3|2', 'more than one range: <Xray');
        Observer.Expect('>3|3', 'more than one range: >=Xray');
        Observer.Expect('<3|>3', 'more than one range: <>Xray');
        Observer.Expect('<4|>3', 'more than one range: ==');
        Observer.Expect('<>3|3', 'more than one range: ==');
        Observer.Expect('4..2|3', '3');
        Observer.Expect('4..2|5', 'more than one range: Whiskey..Yankee|Victor');
        Observer.Expect('>=3|2', 'more than one range: >=Yankee');
        Observer.Expect('<=3|2', '3');
        Observer.Expect('>3|4', 'more than one range: >Xray');
        Observer.Expect('<>3|2', 'more than one range: <>Xray');
        Observer.Expect('<>3|<>4', 'more than one range: ==');
        Observer.Expect('<>3|<>5', 'more than one range: ==');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EnumNeighbors_ByOrdinalNotByMember()
    begin
        Initialize();
        Header.SetFilter(EnumF, '%1|%2', Header.EnumF::Xray, Header.EnumF::Whiskey);
        Observer.Observe('3|5, both declared', CalcEnumF());
        Header.SetFilter(EnumF, '%1|%2', Header.EnumF::Whiskey, Header.EnumF::Victor);
        Observer.Observe('5|6', CalcEnumF());
        Header.SetFilter(EnumF, 'Romeo|Sierra');
        Observer.Observe('20|21 by name', CalcEnumF());
        Header.SetFilter(EnumF, '3|4');
        Observer.Observe('3|4, 4 not declared', CalcEnumF());
        Header.SetFilter(EnumF, '3|4|5');
        Observer.Observe('3|4|5', CalcEnumF());
        Header.SetFilter(EnumF, '1..3|5..6');
        Observer.Observe('1..3|5..6', CalcEnumF());
        Header.SetFilter(EnumF, '9|20');
        Observer.Observe('9|20', CalcEnumF());
        Observer.Expect('3|5, both declared', 'more than one range: Xray|Whiskey');
        Observer.Expect('5|6', '5');
        Observer.Expect('20|21 by name', '9');
        Observer.Expect('3|4, 4 not declared', '3');
        Observer.Expect('3|4|5', '4');
        Observer.Expect('1..3|5..6', 'more than one range: Zulu..Xray|Whiskey..Victor');
        Observer.Expect('9|20', 'more than one range: Tango|Sierra');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_OptionNeighbors_ByOrdinal()
    begin
        Initialize();
        Header.SetFilter(OptionF, 'Four|Three');
        Observer.Observe('names', CalcOptionF());
        Header.SetFilter(OptionF, '4|3');
        Observer.Observe('numbers', CalcOptionF());
        Header.SetFilter(OptionF, 'Zero|One');
        Observer.Observe('0|1', CalcOptionF());
        Header.SetFilter(OptionF, 'Zero..Four|Five..Nine');
        Observer.Observe('all members in two ranges', CalcOptionF());
        Header.SetFilter(OptionF, '%1|%2', 9, 10);
        Observer.Observe('9|10, 10 no member', CalcOptionF());
        Header.SetFilter(OptionF, '%1|%2', -1, 0);
        Observer.Observe('-1|0', CalcOptionF());
        Header.SetFilter(OptionF, 'Nine|Two');
        Observer.Observe('9|2', CalcOptionF());
        Observer.Expect('names', '4');
        Observer.Expect('numbers', '4');
        Observer.Expect('0|1', '1');
        Observer.Expect('all members in two ranges', '9');
        Observer.Expect('9|10, 10 no member', '9');
        Observer.Expect('-1|0', '0');
        Observer.Expect('9|2', 'more than one range: Two|Nine');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_DateBlankAndClosingDates_StaySeparate()
    begin
        Initialize();
        Header.SetFilter(DateF, '%1|%2', 0D, DMY2Date(12, 1, 2026));
        Observer.Observe('blank|2', CalcDateF());
        Header.SetFilter(DateF, '%1|%2', DMY2Date(12, 1, 2026), 0D);
        Observer.Observe('2|blank', CalcDateF());
        Header.SetFilter(DateF, '%1..%2', 0D, DMY2Date(13, 1, 2026));
        Observer.Observe('blank..3', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3', 0D, DMY2Date(13, 1, 2026), DMY2Date(14, 1, 2026));
        Observer.Observe('blank..3|4', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3', 0D, DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('blank..3|2', CalcDateF());
        Header.SetFilter(DateF, '%1|%2', DMY2Date(13, 1, 2026), ClosingDate(DMY2Date(13, 1, 2026)));
        Observer.Observe('3|C3', CalcDateF());
        Header.SetFilter(DateF, '%1|%2', ClosingDate(DMY2Date(13, 1, 2026)), DMY2Date(13, 1, 2026));
        Observer.Observe('C3|3', CalcDateF());
        Header.SetFilter(DateF, '%1|%2', ClosingDate(DMY2Date(13, 1, 2026)), DMY2Date(14, 1, 2026));
        Observer.Observe('C3|4', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3', DMY2Date(11, 1, 2026), ClosingDate(DMY2Date(13, 1, 2026)), DMY2Date(13, 1, 2026));
        Observer.Observe('1..C3|3', CalcDateF());
        Header.SetFilter(DateF, '%1..%2|%3', DMY2Date(11, 1, 2026), DMY2Date(13, 1, 2026), ClosingDate(DMY2Date(13, 1, 2026)));
        Observer.Observe('1..3|C3', CalcDateF());
        Header.SetFilter(DateF, '%1|%2', DMY2Date(31, 1, 2026), DMY2Date(1, 2, 2026));
        Observer.Observe('31 Jan|1 Feb', CalcDateF());
        Observer.Expect('blank|2', 'more than one range: ''''|01/12/26');
        Observer.Expect('2|blank', 'more than one range: ''''|01/12/26');
        Observer.Expect('blank..3', '3');
        Observer.Expect('blank..3|4', 'more than one range: ''''..01/13/26|01/14/26');
        Observer.Expect('blank..3|2', '3');
        Observer.Expect('3|C3', 'more than one range: 01/13/26|C01/13/26');
        Observer.Expect('C3|3', 'more than one range: 01/13/26|C01/13/26');
        Observer.Expect('C3|4', 'more than one range: C01/13/26|01/14/26');
        Observer.Expect('1..C3|3', '3');
        Observer.Expect('1..3|C3', 'more than one range: 01/11/26..01/13/26|C01/13/26');
        Observer.Expect('31 Jan|1 Feb', 'more than one range: 01/31/26|02/01/26');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_TextLists_CaseAndOrder()
    begin
        Initialize();
        Observer.Observe('ax|AX', UpperText('ax|AX'));
        Observer.Observe('AX|ax', UpperText('AX|ax'));
        Observer.Observe('cx|cx', UpperText('cx|cx'));
        Observer.Observe('bx|AX', UpperText('bx|AX'));
        Observer.Observe('ax..cx|BX', UpperText('ax..cx|BX'));
        Observer.Observe('ax..cx|CX', UpperText('ax..cx|CX'));
        Observer.Observe('cx|ax..CX', UpperText('cx|ax..CX'));
        Observer.Observe('cx..ex|ax..CX', UpperText('cx..ex|ax..CX'));
        Observer.Observe('10|9', UpperText('10|9'));
        Observer.Observe('2|10', UpperText('2|10'));
        Observer.Observe('''''|cx', UpperText('''''|cx'));
        Observer.Observe('cx|''''', UpperText('cx|'''''));
        Observer.Observe('a-x|ax', UpperText('a-x|ax'));
        Observer.Observe('ax|a-x', UpperText('ax|a-x'));
        Observer.Observe('a x|ax', UpperText('a x|ax'));
        Observer.Observe('ä|b', UpperText('ä|b'));
        Observer.Observe('b|ä', UpperText('b|ä'));
        Observer.Expect('ax|AX', 'more than one range: ax|AX');
        Observer.Expect('AX|ax', 'more than one range: ax|AX');
        Observer.Expect('cx|cx', '3');
        Observer.Expect('bx|AX', 'more than one range: AX|bx');
        Observer.Expect('ax..cx|BX', '3');
        Observer.Expect('ax..cx|CX', 'more than one range: ax..cx|CX');
        Observer.Expect('cx|ax..CX', '3');
        Observer.Expect('cx..ex|ax..CX', '5');
        Observer.Expect('10|9', 'more than one range: 10|9');
        Observer.Expect('2|10', 'more than one range: 10|2');
        Observer.Expect('''''|cx', 'more than one range: ''''|cx');
        Observer.Expect('cx|''''', 'more than one range: ''''|cx');
        Observer.Expect('a-x|ax', 'more than one range: ax|a-x');
        Observer.Expect('ax|a-x', 'more than one range: ax|a-x');
        Observer.Expect('a x|ax', 'more than one range: a x|ax');
        Observer.Expect('ä|b', 'more than one range: ä|b');
        Observer.Expect('b|ä', 'more than one range: ä|b');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_CodeLists_CaseAndOrder()
    begin
        Initialize();
        Observer.Observe('a3|A3', UpperCode('a3|A3'));
        Observer.Observe('A4|a2', UpperCode('A4|a2'));
        Observer.Observe('10|9', UpperCode('10|9'));
        Observer.Observe('9|10', UpperCode('9|10'));
        Observer.Observe('1..9|10', UpperCode('1..9|10'));
        Observer.Observe('1..10|9', UpperCode('1..10|9'));
        Observer.Observe('2|10|1', UpperCode('2|10|1'));
        Observer.Observe('''''|A3', UpperCode('''''|A3'));
        Observer.Observe('A3|''''', UpperCode('A3|'''''));
        Observer.Observe('A-1|A1', UpperCode('A-1|A1'));
        Observer.Observe('A1|A-1', UpperCode('A1|A-1'));
        Observer.Observe('AA|A', UpperCode('AA|A'));
        Observer.Observe('A|AA', UpperCode('A|AA'));
        Observer.Observe('A B|AB', UpperCode('A B|AB'));
        Observer.Observe('Ä|B', UpperCode('Ä|B'));
        Observer.Observe('B|Ä', UpperCode('B|Ä'));
        Observer.Observe('A3..A4|a4..a6', UpperCode('A3..A4|a4..a6'));
        Observer.Expect('a3|A3', '3');
        Observer.Expect('A4|a2', 'more than one range: A2|A4');
        Observer.Expect('10|9', 'more than one range: 10|9');
        Observer.Expect('9|10', 'more than one range: 10|9');
        Observer.Expect('1..9|10', '0');
        Observer.Expect('1..10|9', 'more than one range: 1..10|9');
        Observer.Expect('2|10|1', 'more than one range: 1|10|2');
        Observer.Expect('''''|A3', 'more than one range: ''''|A3');
        Observer.Expect('A3|''''', 'more than one range: ''''|A3');
        Observer.Expect('A-1|A1', 'more than one range: A1|A-1');
        Observer.Expect('A1|A-1', 'more than one range: A1|A-1');
        Observer.Expect('AA|A', 'more than one range: A|AA');
        Observer.Expect('A|AA', 'more than one range: A|AA');
        Observer.Expect('A B|AB', 'more than one range: A B|AB');
        Observer.Expect('Ä|B', 'more than one range: Ä|B');
        Observer.Expect('B|Ä', 'more than one range: Ä|B');
        Observer.Expect('A3..A4|a4..a6', '6');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_WildcardInAList_ErrorOfItsOwn()
    begin
        Initialize();
        Observer.Observe('A*', UpperCode('A*'));
        Observer.Observe('A*|A3', UpperCode('A*|A3'));
        Observer.Observe('A3|A?', UpperCode('A3|A?'));
        Observer.Observe('<>A*', UpperCode('<>A*'));
        Observer.Observe('<>A*|A3', UpperCode('<>A*|A3'));
        Observer.Observe('@a3', UpperCode('@a3'));
        Observer.Observe('@a3|A3', UpperCode('@a3|A3'));
        Observer.Observe('A3|@a3', UpperCode('A3|@a3'));
        Observer.Observe('*', UpperCode('*'));
        Observer.Observe('*|A3', UpperCode('*|A3'));
        Observer.Expect('A*', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Expect('A*|A3', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Expect('A3|A?', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Expect('<>A*', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Expect('<>A*|A3', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Expect('@a3', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Expect('@a3|A3', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Expect('A3|@a3', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Expect('*', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Expect('*|A3', 'error:WildcardFilterExpression|CannotConvertFilterExpressionIntoRangeList');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_FiltersJoinedByAnd_OneRangeOrError()
    begin
        Initialize();
        Observer.Observe('2&2', UpperInt('2&2'));
        Observer.Observe('2&4', UpperInt('2&4'));
        Observer.Observe('1..5&3..7', UpperInt('1..5&3..7'));
        Observer.Observe('3..7&1..5', UpperInt('3..7&1..5'));
        Observer.Observe('>=2&<=4', UpperInt('>=2&<=4'));
        Observer.Observe('<=4&>=2', UpperInt('<=4&>=2'));
        Observer.Observe('>2&<=4', UpperInt('>2&<=4'));
        Observer.Observe('>=2&<4', UpperInt('>=2&<4'));
        Observer.Observe('>2&<4', UpperInt('>2&<4'));
        Observer.Observe('>=4&<=2', UpperInt('>=4&<=2'));
        Observer.Observe('<>3&<=5', UpperInt('<>3&<=5'));
        Observer.Observe('<>3&1..5', UpperInt('<>3&1..5'));
        Observer.Observe('<>5&1..5', UpperInt('<>5&1..5'));
        Observer.Observe('<>1&1..5', UpperInt('<>1&1..5'));
        Observer.Observe('1..3&5..6', UpperInt('1..3&5..6'));
        Observer.Observe('(2|3)&(3|4)', UpperInt('(2|3)&(3|4)'));
        Observer.Observe('(1|3)&3', UpperInt('(1|3)&3'));
        Observer.Observe('(>=2&<=4)|5', UpperInt('(>=2&<=4)|5'));
        Observer.Observe('(>=2&<=4)|3', UpperInt('(>=2&<=4)|3'));
        Observer.Observe('6|(>=2&<=4)', UpperInt('6|(>=2&<=4)'));
        Observer.Expect('2&2', '2');
        Observer.Expect('2&4', '0');
        Observer.Expect('1..5&3..7', '5');
        Observer.Expect('3..7&1..5', '5');
        Observer.Expect('>=2&<=4', '4');
        Observer.Expect('<=4&>=2', '4');
        Observer.Expect('>2&<=4', '4');
        Observer.Expect('>=2&<4', 'more than one range: >=2&<4');
        Observer.Expect('>2&<4', 'more than one range: >2&<4');
        Observer.Expect('>=4&<=2', '0');
        Observer.Expect('<>3&<=5', 'more than one range: <=5&<>3');
        Observer.Expect('<>3&1..5', 'more than one range: 1..5&<>3');
        Observer.Expect('<>5&1..5', 'more than one range: >=1&<5');
        Observer.Expect('<>1&1..5', '5');
        Observer.Expect('1..3&5..6', '0');
        Observer.Expect('(2|3)&(3|4)', '3');
        Observer.Expect('(1|3)&3', '3');
        Observer.Expect('(>=2&<=4)|5', '5');
        Observer.Expect('(>=2&<=4)|3', '4');
        Observer.Expect('6|(>=2&<=4)', 'more than one range: 2..4|6');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryCalcField(FieldNumber: Integer; var Result: Text)
    var
        HeaderRef: RecordRef;
        Field: FieldRef;
    begin
        HeaderRef.GetTable(Header);
        Field := HeaderRef.Field(FieldNumber);
        Field.CalcField();
        Result := Format(Field.Value());
    end;

    local procedure CalcField(FieldNumber: Integer): Text
    var
        Result: Text;
    begin
        ClearLastError();
        if TryCalcField(FieldNumber, Result) then
            exit(Result);
        exit(Failure('IntF'));
    end;

    [Test]
    procedure UpperLimit_EveryMethod_ListOfNeighbors()
    begin
        Initialize();
        Header.SetFilter(IntF, '4|3|5');
        Header.SetRange(DateF, DMY2Date(12, 1, 2026), DMY2Date(20, 1, 2026));
        Observer.Observe('Sum_IntF', CalcField(Header.FieldNo(Sum_IntF)));
        Observer.Observe('NSum_IntF', CalcField(Header.FieldNo(NSum_IntF)));
        Observer.Observe('Avg_IntF', CalcField(Header.FieldNo(Avg_IntF)));
        Observer.Observe('Min_IntF', CalcField(Header.FieldNo(Min_IntF)));
        Observer.Observe('Max_IntF', CalcField(Header.FieldNo(Max_IntF)));
        Observer.Observe('Ex_IntF', CalcField(Header.FieldNo(Ex_IntF)));
        Observer.Observe('NEx_IntF', CalcField(Header.FieldNo(NEx_IntF)));
        Observer.Observe('Lk_IntF', CalcField(Header.FieldNo(Lk_IntF)));
        Observer.Observe('Cnt_Doc', CalcField(Header.FieldNo(Cnt_Doc)));
        Observer.Observe('Cnt_Both', CalcField(Header.FieldNo(Cnt_Both)));
        Observer.Expect('Sum_IntF', '31');
        Observer.Expect('NSum_IntF', '-31');
        Observer.Expect('Avg_IntF', '6.2');
        Observer.Expect('Min_IntF', '1');
        Observer.Expect('Max_IntF', '16');
        Observer.Expect('Ex_IntF', 'Yes');
        Observer.Expect('NEx_IntF', 'No');
        Observer.Expect('Lk_IntF', '1');
        Observer.Expect('Cnt_Doc', '2');
        Observer.Expect('Cnt_Both', '4');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EveryMethod_ListWithAGap()
    begin
        Initialize();
        Header.SetFilter(IntF, '5|3');
        Header.SetRange(DateF, DMY2Date(12, 1, 2026), DMY2Date(20, 1, 2026));
        Observer.Observe('Sum_IntF', CalcField(Header.FieldNo(Sum_IntF)));
        Observer.Observe('NSum_IntF', CalcField(Header.FieldNo(NSum_IntF)));
        Observer.Observe('Avg_IntF', CalcField(Header.FieldNo(Avg_IntF)));
        Observer.Observe('Min_IntF', CalcField(Header.FieldNo(Min_IntF)));
        Observer.Observe('Max_IntF', CalcField(Header.FieldNo(Max_IntF)));
        Observer.Observe('Ex_IntF', CalcField(Header.FieldNo(Ex_IntF)));
        Observer.Observe('NEx_IntF', CalcField(Header.FieldNo(NEx_IntF)));
        Observer.Observe('Lk_IntF', CalcField(Header.FieldNo(Lk_IntF)));
        Observer.Observe('Cnt_Doc', CalcField(Header.FieldNo(Cnt_Doc)));
        Observer.Observe('Cnt_Both', CalcField(Header.FieldNo(Cnt_Both)));
        Observer.Expect('Sum_IntF', 'more than one range: 3|5');
        Observer.Expect('NSum_IntF', 'more than one range: 3|5');
        Observer.Expect('Avg_IntF', 'more than one range: 3|5');
        Observer.Expect('Min_IntF', 'more than one range: 3|5');
        Observer.Expect('Max_IntF', 'more than one range: 3|5');
        Observer.Expect('Ex_IntF', 'more than one range: 3|5');
        Observer.Expect('NEx_IntF', 'more than one range: 3|5');
        Observer.Expect('Lk_IntF', 'more than one range: 3|5');
        Observer.Expect('Cnt_Doc', 'more than one range: 3|5');
        Observer.Expect('Cnt_Both', 'more than one range: 3|5');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(Reader: Text; var Result: Text)
    var
        TempHeader: Record "REC UpperLimit List Header" temporary;
        HeaderRef: RecordRef;
        Field: FieldRef;
        HeaderQuery: Query "REC UpperLimit List Query";
    begin
        case Reader of
            'CalcFields':
                begin
                    Header.CalcFields(Cnt_IntF);
                    Result := Format(Header.Cnt_IntF);
                end;
            'CalcFields of three':
                begin
                    Header.CalcFields(Sum_IntF, Cnt_IntF, Max_IntF);
                    Result := Format(Header.Cnt_IntF);
                end;
            'auto Get':
                begin
                    Header.SetAutoCalcFields(Cnt_IntF);
                    Header.Get('A');
                    Result := Format(Header.Cnt_IntF);
                end;
            'auto Find':
                begin
                    Header.SetAutoCalcFields(Cnt_IntF);
                    Header.Find();
                    Result := Format(Header.Cnt_IntF);
                end;
            'auto FindFirst':
                begin
                    Header.SetAutoCalcFields(Cnt_IntF);
                    Header.FindFirst();
                    Result := Format(Header.Cnt_IntF);
                end;
            'auto FindLast':
                begin
                    Header.SetAutoCalcFields(Cnt_IntF);
                    Header.FindLast();
                    Result := Format(Header.Cnt_IntF);
                end;
            'auto FindSet and Next':
                begin
                    Header.SetAutoCalcFields(Cnt_IntF);
                    Header.FindSet();
                    Header.Next();
                    Result := Format(Header.Cnt_IntF);
                end;
            'FieldRef':
                begin
                    HeaderRef.GetTable(Header);
                    Field := HeaderRef.Field(Header.FieldNo(Cnt_IntF));
                    Field.CalcField();
                    Result := Format(Field.Value());
                end;
            'temporary':
                begin
                    TempHeader."No." := 'A';
                    TempHeader.Insert();
                    TempHeader.CopyFilters(Header);
                    TempHeader.CalcFields(Cnt_IntF);
                    Result := Format(TempHeader.Cnt_IntF);
                end;
            'temporary auto FindFirst':
                begin
                    TempHeader."No." := 'A';
                    TempHeader.Insert();
                    TempHeader.CopyFilters(Header);
                    TempHeader.SetAutoCalcFields(Cnt_IntF);
                    TempHeader.FindFirst();
                    Result := Format(TempHeader.Cnt_IntF);
                end;
            'temporary filter Count':
                begin
                    TempHeader."No." := 'A';
                    TempHeader.Insert();
                    TempHeader.CopyFilters(Header);
                    TempHeader.SetFilter(Cnt_IntF, CountFilter);
                    Result := Format(TempHeader.Count());
                end;
            'filter Count':
                begin
                    Header.SetFilter(Cnt_IntF, CountFilter);
                    Result := Format(Header.Count());
                end;
            'filter IsEmpty':
                begin
                    Header.SetFilter(Cnt_IntF, CountFilter);
                    Result := Format(Header.IsEmpty());
                end;
            'filter FindFirst':
                begin
                    Header.SetFilter(Cnt_IntF, CountFilter);
                    Header.FindFirst();
                    Result := Header."No.";
                end;
            'filter FindSet':
                begin
                    Header.SetFilter(Cnt_IntF, CountFilter);
                    Header.FindSet();
                    Result := Header."No.";
                end;
            'key FindFirst':
                begin
                    Header.SetCurrentKey(Cnt_IntF);
                    Header.FindFirst();
                    Result := Header."No.";
                end;
            'key FindSet':
                begin
                    Header.SetCurrentKey(Cnt_IntF);
                    Header.FindSet();
                    Result := Header."No.";
                end;
            'query':
                begin
                    HeaderQuery.SetFilter(IntFilter, Header.GetFilter(IntF));
                    HeaderQuery.Open();
                    while HeaderQuery.Read() do
                        Result += HeaderQuery.No + '=' + Format(HeaderQuery.Cnt) + ' ';
                    HeaderQuery.Close();
                end;
        end;
    end;

    // CountFilter: the filter on the FlowField itself. With the expected count in it, the filter reads find a row only for that bound.
    // The two key reads show that BC sorts by the FlowField without an error, not which bound it used.
    local procedure Read(Reader: Text; FilterText: Text): Text
    begin
        exit(Read(Reader, FilterText, '>1'));
    end;

    local procedure Read(Reader: Text; FilterText: Text; NewCountFilter: Text) Result: Text
    begin
        Header.Reset();
        Header.SetAutoCalcFields();
        Header.Get('A');
        Header.SetFilter(IntF, FilterText);
        ClearLastError();
        CountFilter := NewCountFilter;
        if not TryRead(Reader, Result) then
            Result := Failure('IntF');
    end;

    [Test]
    procedure UpperLimit_EveryReader_NeighborValues()
    begin
        Initialize();
        Observer.Observe('CalcFields', Read('CalcFields', '4|3'));
        Observer.Observe('CalcFields of three', Read('CalcFields of three', '4|3'));
        Observer.Observe('auto Get', Read('auto Get', '4|3'));
        Observer.Observe('auto Find', Read('auto Find', '4|3'));
        Observer.Observe('auto FindFirst', Read('auto FindFirst', '4|3'));
        Observer.Observe('auto FindLast', Read('auto FindLast', '4|3'));
        Observer.Observe('auto FindSet and Next', Read('auto FindSet and Next', '4|3'));
        Observer.Observe('FieldRef', Read('FieldRef', '4|3'));
        Observer.Observe('temporary', Read('temporary', '4|3'));
        Observer.Observe('temporary auto FindFirst', Read('temporary auto FindFirst', '4|3'));
        Observer.Observe('temporary filter Count', Read('temporary filter Count', '4|3', '=4'));
        Observer.Observe('filter Count', Read('filter Count', '4|3', '=4'));
        Observer.Observe('filter IsEmpty', Read('filter IsEmpty', '4|3', '=4'));
        Observer.Observe('filter FindFirst', Read('filter FindFirst', '4|3', '=4'));
        Observer.Observe('filter FindSet', Read('filter FindSet', '4|3', '=4'));
        Observer.Observe('key FindFirst', Read('key FindFirst', '4|3'));
        Observer.Observe('key FindSet', Read('key FindSet', '4|3'));
        Observer.Observe('query', Read('query', '4|3'));
        Observer.Expect('CalcFields', '4');
        Observer.Expect('CalcFields of three', '4');
        Observer.Expect('auto Get', '4');
        Observer.Expect('auto Find', '4');
        Observer.Expect('auto FindFirst', '4');
        Observer.Expect('auto FindLast', '4');
        Observer.Expect('auto FindSet and Next', '4');
        Observer.Expect('FieldRef', '4');
        Observer.Expect('temporary', '4');
        Observer.Expect('temporary auto FindFirst', '4');
        Observer.Expect('temporary filter Count', '1');
        Observer.Expect('filter Count', '2');
        Observer.Expect('filter IsEmpty', 'No');
        Observer.Expect('filter FindFirst', 'A');
        Observer.Expect('filter FindSet', 'A');
        Observer.Expect('key FindFirst', 'A');
        Observer.Expect('key FindSet', 'A');
        Observer.Expect('query', 'A=4 B=4 ');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EveryReader_ValueInsideRange()
    begin
        Initialize();
        Observer.Observe('CalcFields', Read('CalcFields', '2..5|3'));
        Observer.Observe('CalcFields of three', Read('CalcFields of three', '2..5|3'));
        Observer.Observe('auto Get', Read('auto Get', '2..5|3'));
        Observer.Observe('auto Find', Read('auto Find', '2..5|3'));
        Observer.Observe('auto FindFirst', Read('auto FindFirst', '2..5|3'));
        Observer.Observe('auto FindLast', Read('auto FindLast', '2..5|3'));
        Observer.Observe('auto FindSet and Next', Read('auto FindSet and Next', '2..5|3'));
        Observer.Observe('FieldRef', Read('FieldRef', '2..5|3'));
        Observer.Observe('temporary', Read('temporary', '2..5|3'));
        Observer.Observe('temporary auto FindFirst', Read('temporary auto FindFirst', '2..5|3'));
        Observer.Observe('temporary filter Count', Read('temporary filter Count', '2..5|3', '=5'));
        Observer.Observe('filter Count', Read('filter Count', '2..5|3', '=5'));
        Observer.Observe('filter IsEmpty', Read('filter IsEmpty', '2..5|3', '=5'));
        Observer.Observe('filter FindFirst', Read('filter FindFirst', '2..5|3', '=5'));
        Observer.Observe('filter FindSet', Read('filter FindSet', '2..5|3', '=5'));
        Observer.Observe('key FindFirst', Read('key FindFirst', '2..5|3'));
        Observer.Observe('key FindSet', Read('key FindSet', '2..5|3'));
        Observer.Observe('query', Read('query', '2..5|3'));
        Observer.Expect('CalcFields', '5');
        Observer.Expect('CalcFields of three', '5');
        Observer.Expect('auto Get', '5');
        Observer.Expect('auto Find', '5');
        Observer.Expect('auto FindFirst', '5');
        Observer.Expect('auto FindLast', '5');
        Observer.Expect('auto FindSet and Next', '5');
        Observer.Expect('FieldRef', '5');
        Observer.Expect('temporary', '5');
        Observer.Expect('temporary auto FindFirst', '5');
        Observer.Expect('temporary filter Count', '1');
        Observer.Expect('filter Count', '2');
        Observer.Expect('filter IsEmpty', 'No');
        Observer.Expect('filter FindFirst', 'A');
        Observer.Expect('filter FindSet', 'A');
        Observer.Expect('key FindFirst', 'A');
        Observer.Expect('key FindSet', 'A');
        Observer.Expect('query', 'A=5 B=5 ');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EveryReader_ValuesWithAGap()
    begin
        Initialize();
        Observer.Observe('CalcFields', Read('CalcFields', '5|3'));
        Observer.Observe('CalcFields of three', Read('CalcFields of three', '5|3'));
        Observer.Observe('auto Get', Read('auto Get', '5|3'));
        Observer.Observe('auto Find', Read('auto Find', '5|3'));
        Observer.Observe('auto FindFirst', Read('auto FindFirst', '5|3'));
        Observer.Observe('auto FindLast', Read('auto FindLast', '5|3'));
        Observer.Observe('auto FindSet and Next', Read('auto FindSet and Next', '5|3'));
        Observer.Observe('FieldRef', Read('FieldRef', '5|3'));
        Observer.Observe('temporary', Read('temporary', '5|3'));
        Observer.Observe('temporary auto FindFirst', Read('temporary auto FindFirst', '5|3'));
        Observer.Observe('temporary filter Count', Read('temporary filter Count', '5|3'));
        Observer.Observe('filter Count', Read('filter Count', '5|3'));
        Observer.Observe('filter IsEmpty', Read('filter IsEmpty', '5|3'));
        Observer.Observe('filter FindFirst', Read('filter FindFirst', '5|3'));
        Observer.Observe('filter FindSet', Read('filter FindSet', '5|3'));
        Observer.Observe('key FindFirst', Read('key FindFirst', '5|3'));
        Observer.Observe('key FindSet', Read('key FindSet', '5|3'));
        Observer.Observe('query', Read('query', '5|3'));
        Observer.Expect('CalcFields', 'more than one range: 3|5');
        Observer.Expect('CalcFields of three', 'more than one range: 3|5');
        Observer.Expect('auto Get', 'more than one range: 3|5');
        Observer.Expect('auto Find', 'more than one range: 3|5');
        Observer.Expect('auto FindFirst', 'only a single range allowed');
        Observer.Expect('auto FindLast', 'only a single range allowed');
        Observer.Expect('auto FindSet and Next', 'only a single range allowed');
        Observer.Expect('FieldRef', 'more than one range: 3|5');
        Observer.Expect('temporary', 'more than one range: 3|5');
        Observer.Expect('temporary auto FindFirst', 'more than one range: 3|5');
        Observer.Expect('temporary filter Count', 'more than one range: 3|5');
        Observer.Expect('filter Count', 'only a single range allowed');
        Observer.Expect('filter IsEmpty', 'only a single range allowed');
        Observer.Expect('filter FindFirst', 'only a single range allowed');
        Observer.Expect('filter FindSet', 'only a single range allowed');
        Observer.Expect('key FindFirst', 'only a single range allowed');
        Observer.Expect('key FindSet', 'only a single range allowed');
        Observer.Expect('query', 'only a single range allowed');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EveryReader_OpenEnd()
    begin
        Initialize();
        Observer.Observe('CalcFields', Read('CalcFields', '3..'));
        Observer.Observe('CalcFields of three', Read('CalcFields of three', '3..'));
        Observer.Observe('auto Get', Read('auto Get', '3..'));
        Observer.Observe('auto Find', Read('auto Find', '3..'));
        Observer.Observe('auto FindFirst', Read('auto FindFirst', '3..'));
        Observer.Observe('auto FindLast', Read('auto FindLast', '3..'));
        Observer.Observe('auto FindSet and Next', Read('auto FindSet and Next', '3..'));
        Observer.Observe('FieldRef', Read('FieldRef', '3..'));
        Observer.Observe('temporary', Read('temporary', '3..'));
        Observer.Observe('temporary auto FindFirst', Read('temporary auto FindFirst', '3..'));
        Observer.Observe('temporary filter Count', Read('temporary filter Count', '3..'));
        Observer.Observe('filter Count', Read('filter Count', '3..'));
        Observer.Observe('filter IsEmpty', Read('filter IsEmpty', '3..'));
        Observer.Observe('filter FindFirst', Read('filter FindFirst', '3..'));
        Observer.Observe('filter FindSet', Read('filter FindSet', '3..'));
        Observer.Observe('key FindFirst', Read('key FindFirst', '3..'));
        Observer.Observe('key FindSet', Read('key FindSet', '3..'));
        Observer.Observe('query', Read('query', '3..'));
        Observer.Expect('CalcFields', 'more than one range: 3..');
        Observer.Expect('CalcFields of three', 'more than one range: 3..');
        Observer.Expect('auto Get', 'more than one range: 3..');
        Observer.Expect('auto Find', 'more than one range: 3..');
        Observer.Expect('auto FindFirst', 'only a single range allowed');
        Observer.Expect('auto FindLast', 'only a single range allowed');
        Observer.Expect('auto FindSet and Next', 'only a single range allowed');
        Observer.Expect('FieldRef', 'more than one range: 3..');
        Observer.Expect('temporary', 'more than one range: 3..');
        Observer.Expect('temporary auto FindFirst', 'more than one range: 3..');
        Observer.Expect('temporary filter Count', 'more than one range: 3..');
        Observer.Expect('filter Count', 'only a single range allowed');
        Observer.Expect('filter IsEmpty', 'only a single range allowed');
        Observer.Expect('filter FindFirst', 'only a single range allowed');
        Observer.Expect('filter FindSet', 'only a single range allowed');
        Observer.Expect('key FindFirst', 'only a single range allowed');
        Observer.Expect('key FindSet', 'only a single range allowed');
        Observer.Expect('query', 'only a single range allowed');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EveryReader_Below()
    begin
        Initialize();
        Observer.Observe('CalcFields', Read('CalcFields', '<3'));
        Observer.Observe('CalcFields of three', Read('CalcFields of three', '<3'));
        Observer.Observe('auto Get', Read('auto Get', '<3'));
        Observer.Observe('auto Find', Read('auto Find', '<3'));
        Observer.Observe('auto FindFirst', Read('auto FindFirst', '<3'));
        Observer.Observe('auto FindLast', Read('auto FindLast', '<3'));
        Observer.Observe('auto FindSet and Next', Read('auto FindSet and Next', '<3'));
        Observer.Observe('FieldRef', Read('FieldRef', '<3'));
        Observer.Observe('temporary', Read('temporary', '<3'));
        Observer.Observe('temporary auto FindFirst', Read('temporary auto FindFirst', '<3'));
        Observer.Observe('temporary filter Count', Read('temporary filter Count', '<3'));
        Observer.Observe('filter Count', Read('filter Count', '<3'));
        Observer.Observe('filter IsEmpty', Read('filter IsEmpty', '<3'));
        Observer.Observe('filter FindFirst', Read('filter FindFirst', '<3'));
        Observer.Observe('filter FindSet', Read('filter FindSet', '<3'));
        Observer.Observe('key FindFirst', Read('key FindFirst', '<3'));
        Observer.Observe('key FindSet', Read('key FindSet', '<3'));
        Observer.Observe('query', Read('query', '<3'));
        Observer.Expect('CalcFields', 'more than one range: <3');
        Observer.Expect('CalcFields of three', 'more than one range: <3');
        Observer.Expect('auto Get', 'more than one range: <3');
        Observer.Expect('auto Find', 'more than one range: <3');
        Observer.Expect('auto FindFirst', 'only a single range allowed');
        Observer.Expect('auto FindLast', 'only a single range allowed');
        Observer.Expect('auto FindSet and Next', 'only a single range allowed');
        Observer.Expect('FieldRef', 'more than one range: <3');
        Observer.Expect('temporary', 'more than one range: <3');
        Observer.Expect('temporary auto FindFirst', 'more than one range: <3');
        Observer.Expect('temporary filter Count', 'more than one range: <3');
        Observer.Expect('filter Count', 'only a single range allowed');
        Observer.Expect('filter IsEmpty', 'only a single range allowed');
        Observer.Expect('filter FindFirst', 'only a single range allowed');
        Observer.Expect('filter FindSet', 'only a single range allowed');
        Observer.Expect('key FindFirst', 'only a single range allowed');
        Observer.Expect('key FindSet', 'only a single range allowed');
        Observer.Expect('query', 'only a single range allowed');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EveryReader_AboveOrEqual()
    begin
        Initialize();
        Observer.Observe('CalcFields', Read('CalcFields', '>=3'));
        Observer.Observe('CalcFields of three', Read('CalcFields of three', '>=3'));
        Observer.Observe('auto Get', Read('auto Get', '>=3'));
        Observer.Observe('auto Find', Read('auto Find', '>=3'));
        Observer.Observe('auto FindFirst', Read('auto FindFirst', '>=3'));
        Observer.Observe('auto FindLast', Read('auto FindLast', '>=3'));
        Observer.Observe('auto FindSet and Next', Read('auto FindSet and Next', '>=3'));
        Observer.Observe('FieldRef', Read('FieldRef', '>=3'));
        Observer.Observe('temporary', Read('temporary', '>=3'));
        Observer.Observe('temporary auto FindFirst', Read('temporary auto FindFirst', '>=3'));
        Observer.Observe('temporary filter Count', Read('temporary filter Count', '>=3'));
        Observer.Observe('filter Count', Read('filter Count', '>=3'));
        Observer.Observe('filter IsEmpty', Read('filter IsEmpty', '>=3'));
        Observer.Observe('filter FindFirst', Read('filter FindFirst', '>=3'));
        Observer.Observe('filter FindSet', Read('filter FindSet', '>=3'));
        Observer.Observe('key FindFirst', Read('key FindFirst', '>=3'));
        Observer.Observe('key FindSet', Read('key FindSet', '>=3'));
        Observer.Observe('query', Read('query', '>=3'));
        Observer.Expect('CalcFields', 'more than one range: >=3');
        Observer.Expect('CalcFields of three', 'more than one range: >=3');
        Observer.Expect('auto Get', 'more than one range: >=3');
        Observer.Expect('auto Find', 'more than one range: >=3');
        Observer.Expect('auto FindFirst', 'only a single range allowed');
        Observer.Expect('auto FindLast', 'only a single range allowed');
        Observer.Expect('auto FindSet and Next', 'only a single range allowed');
        Observer.Expect('FieldRef', 'more than one range: >=3');
        Observer.Expect('temporary', 'more than one range: >=3');
        Observer.Expect('temporary auto FindFirst', 'more than one range: >=3');
        Observer.Expect('temporary filter Count', 'more than one range: >=3');
        Observer.Expect('filter Count', 'only a single range allowed');
        Observer.Expect('filter IsEmpty', 'only a single range allowed');
        Observer.Expect('filter FindFirst', 'only a single range allowed');
        Observer.Expect('filter FindSet', 'only a single range allowed');
        Observer.Expect('key FindFirst', 'only a single range allowed');
        Observer.Expect('key FindSet', 'only a single range allowed');
        Observer.Expect('query', 'only a single range allowed');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EveryReader_NotEqual()
    begin
        Initialize();
        Observer.Observe('CalcFields', Read('CalcFields', '<>3'));
        Observer.Observe('CalcFields of three', Read('CalcFields of three', '<>3'));
        Observer.Observe('auto Get', Read('auto Get', '<>3'));
        Observer.Observe('auto Find', Read('auto Find', '<>3'));
        Observer.Observe('auto FindFirst', Read('auto FindFirst', '<>3'));
        Observer.Observe('auto FindLast', Read('auto FindLast', '<>3'));
        Observer.Observe('auto FindSet and Next', Read('auto FindSet and Next', '<>3'));
        Observer.Observe('FieldRef', Read('FieldRef', '<>3'));
        Observer.Observe('temporary', Read('temporary', '<>3'));
        Observer.Observe('temporary auto FindFirst', Read('temporary auto FindFirst', '<>3'));
        Observer.Observe('temporary filter Count', Read('temporary filter Count', '<>3'));
        Observer.Observe('filter Count', Read('filter Count', '<>3'));
        Observer.Observe('filter IsEmpty', Read('filter IsEmpty', '<>3'));
        Observer.Observe('filter FindFirst', Read('filter FindFirst', '<>3'));
        Observer.Observe('filter FindSet', Read('filter FindSet', '<>3'));
        Observer.Observe('key FindFirst', Read('key FindFirst', '<>3'));
        Observer.Observe('key FindSet', Read('key FindSet', '<>3'));
        Observer.Observe('query', Read('query', '<>3'));
        Observer.Expect('CalcFields', 'more than one range: <>3');
        Observer.Expect('CalcFields of three', 'more than one range: <>3');
        Observer.Expect('auto Get', 'more than one range: <>3');
        Observer.Expect('auto Find', 'more than one range: <>3');
        Observer.Expect('auto FindFirst', 'only a single range allowed');
        Observer.Expect('auto FindLast', 'only a single range allowed');
        Observer.Expect('auto FindSet and Next', 'only a single range allowed');
        Observer.Expect('FieldRef', 'more than one range: <>3');
        Observer.Expect('temporary', 'more than one range: <>3');
        Observer.Expect('temporary auto FindFirst', 'more than one range: <>3');
        Observer.Expect('temporary filter Count', 'more than one range: <>3');
        Observer.Expect('filter Count', 'only a single range allowed');
        Observer.Expect('filter IsEmpty', 'only a single range allowed');
        Observer.Expect('filter FindFirst', 'only a single range allowed');
        Observer.Expect('filter FindSet', 'only a single range allowed');
        Observer.Expect('key FindFirst', 'only a single range allowed');
        Observer.Expect('key FindSet', 'only a single range allowed');
        Observer.Expect('query', 'only a single range allowed');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EveryReader_NotEqualAndTheValue()
    begin
        Initialize();
        Observer.Observe('CalcFields', Read('CalcFields', '<>3|3'));
        Observer.Observe('CalcFields of three', Read('CalcFields of three', '<>3|3'));
        Observer.Observe('auto Get', Read('auto Get', '<>3|3'));
        Observer.Observe('auto Find', Read('auto Find', '<>3|3'));
        Observer.Observe('auto FindFirst', Read('auto FindFirst', '<>3|3'));
        Observer.Observe('auto FindLast', Read('auto FindLast', '<>3|3'));
        Observer.Observe('auto FindSet and Next', Read('auto FindSet and Next', '<>3|3'));
        Observer.Observe('FieldRef', Read('FieldRef', '<>3|3'));
        Observer.Observe('temporary', Read('temporary', '<>3|3'));
        Observer.Observe('temporary auto FindFirst', Read('temporary auto FindFirst', '<>3|3'));
        Observer.Observe('temporary filter Count', Read('temporary filter Count', '<>3|3'));
        Observer.Observe('filter Count', Read('filter Count', '<>3|3'));
        Observer.Observe('filter IsEmpty', Read('filter IsEmpty', '<>3|3'));
        Observer.Observe('filter FindFirst', Read('filter FindFirst', '<>3|3'));
        Observer.Observe('filter FindSet', Read('filter FindSet', '<>3|3'));
        Observer.Observe('key FindFirst', Read('key FindFirst', '<>3|3'));
        Observer.Observe('key FindSet', Read('key FindSet', '<>3|3'));
        Observer.Observe('query', Read('query', '<>3|3'));
        Observer.Expect('CalcFields', 'more than one range: ==');
        Observer.Expect('CalcFields of three', 'more than one range: ==');
        Observer.Expect('auto Get', 'more than one range: ==');
        Observer.Expect('auto Find', 'more than one range: ==');
        Observer.Expect('auto FindFirst', 'only a single range allowed');
        Observer.Expect('auto FindLast', 'only a single range allowed');
        Observer.Expect('auto FindSet and Next', 'only a single range allowed');
        Observer.Expect('FieldRef', 'more than one range: ==');
        Observer.Expect('temporary', 'more than one range: ==');
        Observer.Expect('temporary auto FindFirst', 'more than one range: ==');
        Observer.Expect('temporary filter Count', 'more than one range: ==');
        Observer.Expect('filter Count', 'only a single range allowed');
        Observer.Expect('filter IsEmpty', 'only a single range allowed');
        Observer.Expect('filter FindFirst', 'only a single range allowed');
        Observer.Expect('filter FindSet', 'only a single range allowed');
        Observer.Expect('key FindFirst', 'only a single range allowed');
        Observer.Expect('key FindSet', 'only a single range allowed');
        Observer.Expect('query', 'only a single range allowed');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EveryReader_EmptyIntersection()
    begin
        Initialize();
        Observer.Observe('CalcFields', Read('CalcFields', '2&4'));
        Observer.Observe('CalcFields of three', Read('CalcFields of three', '2&4'));
        Observer.Observe('auto Get', Read('auto Get', '2&4'));
        Observer.Observe('auto Find', Read('auto Find', '2&4'));
        Observer.Observe('auto FindFirst', Read('auto FindFirst', '2&4'));
        Observer.Observe('auto FindLast', Read('auto FindLast', '2&4'));
        Observer.Observe('auto FindSet and Next', Read('auto FindSet and Next', '2&4'));
        Observer.Observe('FieldRef', Read('FieldRef', '2&4'));
        Observer.Observe('temporary', Read('temporary', '2&4'));
        Observer.Observe('temporary auto FindFirst', Read('temporary auto FindFirst', '2&4'));
        Observer.Observe('temporary filter Count', Read('temporary filter Count', '2&4'));
        Observer.Observe('filter Count', Read('filter Count', '2&4'));
        Observer.Observe('filter IsEmpty', Read('filter IsEmpty', '2&4'));
        Observer.Observe('filter FindFirst', Read('filter FindFirst', '2&4'));
        Observer.Observe('filter FindSet', Read('filter FindSet', '2&4'));
        Observer.Observe('key FindFirst', Read('key FindFirst', '2&4'));
        Observer.Observe('key FindSet', Read('key FindSet', '2&4'));
        Observer.Observe('query', Read('query', '2&4'));
        Observer.Expect('CalcFields', '0');
        Observer.Expect('CalcFields of three', '0');
        Observer.Expect('auto Get', '0');
        Observer.Expect('auto Find', '0');
        Observer.Expect('auto FindFirst', 'only a single range allowed');
        Observer.Expect('auto FindLast', 'only a single range allowed');
        Observer.Expect('auto FindSet and Next', 'only a single range allowed');
        Observer.Expect('FieldRef', '0');
        Observer.Expect('temporary', '0');
        Observer.Expect('temporary auto FindFirst', '0');
        Observer.Expect('temporary filter Count', '0');
        Observer.Expect('filter Count', 'only a single range allowed');
        Observer.Expect('filter IsEmpty', 'only a single range allowed');
        Observer.Expect('filter FindFirst', 'only a single range allowed');
        Observer.Expect('filter FindSet', 'only a single range allowed');
        Observer.Expect('key FindFirst', 'only a single range allowed');
        Observer.Expect('key FindSet', 'only a single range allowed');
        Observer.Expect('query', 'only a single range allowed');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_Page_ListOfNeighborsAndRange()
    var
        HeaderPage: TestPage "REC UpperLimit List Page";
    begin
        Initialize();
        HeaderPage.OpenView();
        HeaderPage.Filter.SetFilter(IntF, '4|3');
        HeaderPage.First();
        Observer.Observe('4|3', HeaderPage.Cnt.Value());
        HeaderPage.Filter.SetFilter(IntF, '2..5|3');
        HeaderPage.First();
        Observer.Observe('2..5|3', HeaderPage.Cnt.Value());
        HeaderPage.Close();
        Observer.Expect('4|3', '4');
        Observer.Expect('2..5|3', '5');
        Observer.Verify();
    end;

    local procedure UpperBool(FilterText: Text): Text
    var
        Result: Text;
    begin
        Header.SetFilter(BoolF, FilterText);
        if TryCalcField(Header.FieldNo(Cnt_BoolF), Result) then
            exit(Result);
        exit(Failure('BoolF'));
    end;

    // A digit of the filter stands for the Guid of that place; the error text is shown the same way.
    local procedure UpperGuid(FilterText: Text) Result: Text
    var
        Index: Integer;
    begin
        for Index := 1 to 9 do
            FilterText := FilterText.Replace(Format(Index), '#' + Format(Index));
        for Index := 1 to 9 do
            FilterText := FilterText.Replace('#' + Format(Index), Format(GuidOf(Index)));
        Header.SetFilter(GuidF, FilterText);
        if TryCalcField(Header.FieldNo(Cnt_GuidF), Result) then
            exit(Result);
        Result := Failure('GuidF');
        for Index := 1 to 9 do
            Result := Result.Replace(Format(GuidOf(Index)), Format(Index));
    end;

    [Test]
    procedure UpperLimit_BooleanLists_Joined()
    // CLAIM: No and Yes do not touch in a Boolean FlowFilter: a list of both is more than one range, a range from No to Yes has the
    //   bound Yes. The count is 4 for the bound No and 9 for Yes.
    begin
        Initialize();
        Observer.Observe('No|Yes', UpperBool('No|Yes'));
        Observer.Observe('Yes|No', UpperBool('Yes|No'));
        Observer.Observe('No', UpperBool('No'));
        Observer.Observe('Yes', UpperBool('Yes'));
        Observer.Observe('No|No', UpperBool('No|No'));
        Observer.Observe('Yes|Yes', UpperBool('Yes|Yes'));
        Observer.Observe('No..Yes', UpperBool('No..Yes'));
        Observer.Observe('..No', UpperBool('..No'));
        Observer.Observe('..Yes', UpperBool('..Yes'));
        Observer.Observe('Yes..', UpperBool('Yes..'));
        Observer.Observe('<Yes', UpperBool('<Yes'));
        Observer.Observe('<=Yes', UpperBool('<=Yes'));
        Observer.Observe('<No', UpperBool('<No'));
        Observer.Observe('>No', UpperBool('>No'));
        Observer.Observe('<>Yes', UpperBool('<>Yes'));
        Observer.Observe('<>No', UpperBool('<>No'));
        Observer.Observe('No|>No', UpperBool('No|>No'));
        Observer.Observe('<Yes|Yes', UpperBool('<Yes|Yes'));
        Observer.Expect('No|Yes', 'more than one range: No|Yes');
        Observer.Expect('Yes|No', 'more than one range: No|Yes');
        Observer.Expect('No', '4');
        Observer.Expect('Yes', '9');
        Observer.Expect('No|No', '4');
        Observer.Expect('Yes|Yes', '9');
        Observer.Expect('No..Yes', '9');
        Observer.Expect('..No', '4');
        Observer.Expect('..Yes', '9');
        Observer.Expect('Yes..', 'more than one range: Yes..');
        Observer.Expect('<Yes', 'more than one range: <Yes');
        Observer.Expect('<=Yes', '9');
        Observer.Expect('<No', 'more than one range: <No');
        Observer.Expect('>No', 'more than one range: >No');
        Observer.Expect('<>Yes', 'more than one range: <>Yes');
        Observer.Expect('<>No', 'more than one range: <>No');
        Observer.Expect('No|>No', 'more than one range: >=No');
        Observer.Expect('<Yes|Yes', '9');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_GuidLists_NeighborsStaySeparate()
    // CLAIM: two Guids that differ by one in the last digit do not touch: a list of them is more than one range. Ranges that share a Guid
    //   are joined, and the bound is the upper end.
    begin
        Initialize();
        Observer.Observe('2', UpperGuid('2'));
        Observer.Observe('2|3', UpperGuid('2|3'));
        Observer.Observe('3|2', UpperGuid('3|2'));
        Observer.Observe('2|2', UpperGuid('2|2'));
        Observer.Observe('4|2..3', UpperGuid('4|2..3'));
        Observer.Observe('2..3|3..5', UpperGuid('2..3|3..5'));
        Observer.Observe('2..5|3', UpperGuid('2..5|3'));
        Observer.Observe('..3', UpperGuid('..3'));
        Observer.Observe('..3|2', UpperGuid('..3|2'));
        Observer.Observe('3..', UpperGuid('3..'));
        Observer.Observe('<4', UpperGuid('<4'));
        Observer.Observe('<=4', UpperGuid('<=4'));
        Observer.Observe('<4|4', UpperGuid('<4|4'));
        Observer.Observe('<4|>4', UpperGuid('<4|>4'));
        Observer.Observe('<>3', UpperGuid('<>3'));
        Observer.Expect('2', '2');
        Observer.Expect('2|3', 'more than one range: 2|3');
        Observer.Expect('3|2', 'more than one range: 2|3');
        Observer.Expect('2|2', '2');
        Observer.Expect('4|2..3', 'more than one range: 2..3|4');
        Observer.Expect('2..3|3..5', '5');
        Observer.Expect('2..5|3', '5');
        Observer.Expect('..3', '3');
        Observer.Expect('..3|2', '3');
        Observer.Expect('3..', 'more than one range: 3..');
        Observer.Expect('<4', 'more than one range: <4');
        Observer.Expect('<=4', '4');
        Observer.Expect('<4|4', '4');
        Observer.Expect('<4|>4', 'more than one range: <>4');
        Observer.Expect('<>3', 'more than one range: <>3');
        Observer.Verify();
    end;

    [Test]
    procedure UpperLimit_EnumComparisons_AroundAnOrdinal()
    // CLAIM: `<n|>m` of an Enum by ordinal stays two ranges when no ordinal lies between, and is one range when they overlap.
    begin
        Initialize();
        Header.SetFilter(EnumF, '<4|>3');
        Observer.Observe('<4|>3', CalcEnumF());
        Header.SetFilter(EnumF, '<4|>=4');
        Observer.Observe('<4|>=4', CalcEnumF());
        Header.SetFilter(EnumF, '<=3|<6');
        Observer.Observe('<=3|<6', CalcEnumF());
        Header.SetFilter(EnumF, '<=3|4');
        Observer.Observe('<=3|4', CalcEnumF());
        Header.SetFilter(EnumF, '<4|4');
        Observer.Observe('<4|4', CalcEnumF());
        Observer.Expect('<4|>3', 'more than one range: <4|>Xray');
        Observer.Expect('<4|>=4', 'more than one range: ==');
        Observer.Expect('<=3|<6', 'more than one range: <Victor');
        Observer.Expect('<=3|4', '3');
        Observer.Expect('<4|4', '3');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryNegatedCount()
    begin
        Header.SetAutoCalcFields(NCnt_IntF);
        Header.FindFirst();
    end;

    [Test]
    procedure UpperLimit_CountWithMinusSign_SameBound()
    // CLAIM: `-count` uses the same bound as `count`, with the sign changed, when FindFirst calculates it (SetAutoCalcFields) and when a filter
    //   on the FlowField reads it; more than one range raises the error of reads of many rows.
    var
        FilterText: Text;
        Result: Text;
    begin
        Initialize();
        foreach FilterText in '4,2|3,4..2,2|4,..3,3..'.Split(',') do begin
            Header.SetFilter(IntF, FilterText);
            ClearLastError();
            if TryNegatedCount() then
                Result := Format(Header.NCnt_IntF)
            else
                Result := Failure('IntF');
            Observer.Observe(FilterText, Result);
        end;
        Header.SetAutoCalcFields();
        Header.SetFilter(IntF, '2|3');
        Header.SetRange(NCnt_IntF, -3);
        Observer.Observe('rows with -3', Format(Header.Count()));
        Header.SetRange(NCnt_IntF, 3);
        Observer.Observe('rows with 3', Format(Header.Count()));
        Observer.Expect('4', '-4');
        Observer.Expect('2|3', '-3');
        Observer.Expect('4..2', '-2');
        Observer.Expect('2|4', 'only a single range allowed');
        Observer.Expect('..3', '-3');
        Observer.Expect('3..', 'only a single range allowed');
        Observer.Expect('rows with -3', '2');
        Observer.Expect('rows with 3', '0');
        Observer.Verify();
    end;

    // The column of the FlowField in the rows that the report writes as Xml, or the error.
    local procedure ReportReads(FilterText: Text) Result: Text
    var
        TempBlob: Record "ALT Blob" temporary;
        HeaderRef: RecordRef;
        Doc: XmlDocument;
        Nodes: XmlNodeList;
        Node: XmlNode;
        InS: InStream;
        OutS: OutStream;
    begin
        Header.SetFilter(IntF, FilterText);
        HeaderRef.GetTable(Header);
        TempBlob."Data".CreateOutStream(OutS);
        ClearLastError();
        if not Report.SaveAs(Report::"REC UpperLimit List Report", '', ReportFormat::Xml, OutS, HeaderRef) then
            exit(Failure('IntF'));
        TempBlob."Data".CreateInStream(InS);
        XmlDocument.ReadFrom(InS, Doc);
        Doc.SelectNodes('//Column[@name="Cnt"]', Nodes);
        foreach Node in Nodes do
            Result += Node.AsXmlElement().InnerText() + ';';
    end;

    [Test]
    procedure UpperLimit_Report_ListsAndRanges()
    // CLAIM: a report whose data item has the FlowField as a column uses the bound of the joined list for every row; more than one range
    //   ends the report with an error.
    begin
        Initialize();
        Commit();
        Observer.Observe('4', ReportReads('4'));
        Observer.Observe('4|3', ReportReads('4|3'));
        Observer.Observe('2..5|3', ReportReads('2..5|3'));
        Observer.Observe('2|4', ReportReads('2|4'));
        Observer.Observe('3..', ReportReads('3..'));
        Observer.Expect('4', '4;4;');
        Observer.Expect('4|3', '4;4;');
        Observer.Expect('2..5|3', '5;5;');
        Observer.Expect('2|4', 'only a single range allowed');
        Observer.Expect('3..', 'only a single range allowed');
        Observer.Verify();
    end;
}
