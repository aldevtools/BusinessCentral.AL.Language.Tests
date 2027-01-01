// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-filters
// Scope: in-scope
// Fixtures used: QtsTrailingSpaceObjects.al; shared Assert (60021)
// Probe: written against a local BC 28.5 service tier; other BC versions are checked by the corpus CI matrix.
// Facts: a wildcard pattern counts the trailing spaces of a Text value in every filter form of a query and of a record.
// A column filter on a grouped column (SetFilter or ColumnFilter) keeps or drops the whole group; a DataItemTableFilter
// removes rows before they are grouped.
codeunit 88658 "QTS Query Trailing Filter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "QTS Row";
        Header: Record "QTS Header";
    begin
        Row.DeleteAll();
        Header.DeleteAll();
    end;

    local procedure Ins(No: Integer; G: Text; Amt: Integer)
    var
        Row: Record "QTS Row";
    begin
        Row.No := No;
        Row.G := CopyStr(G, 1, MaxStrLen(Row.G));
        Row.C := CopyStr(G, 1, MaxStrLen(Row.C));
        Row.Amt := Amt;
        Row.HdrNo := No;
        Row.Insert();
    end;

    local procedure Hdr(No: Integer; Descr: Text)
    var
        Header: Record "QTS Header";
    begin
        Header.No := No;
        Header.Descr := CopyStr(Descr, 1, MaxStrLen(Header.Descr));
        Header.Insert();
    end;

    // Six rows, each with a header that holds the same text.
    local procedure SixRows()
    var
        Values: List of [Text];
        No: Integer;
    begin
        Initialize();
        Values.Add('A');
        Values.Add('A ');
        Values.Add('A  ');
        Values.Add('AB');
        Values.Add('B ');
        Values.Add('BA  ');
        for No := 1 to Values.Count() do begin
            Hdr(No, Values.Get(No));
            Ins(No, Values.Get(No), No);
        end;
    end;

    local procedure SetKeys(No: Integer; HdrNo: Integer; D: Date)
    var
        Row: Record "QTS Row";
    begin
        Row.Get(No);
        Row.HdrNo := HdrNo;
        Row.D := D;
        Row.Modify();
    end;

    local procedure Trimmed(Value: Text): Text
    begin
        exit('<' + ConvertStr(DelChr(Value, '>', ' '), ' ', '_') + '>');
    end;

    local procedure AssertWholeGroupOrNothing(WholeGroup: Text; Actual: Text; Context: Text)
    begin
        if Actual <> '' then
            Assert.AreEqual(WholeGroup, Actual, Context);
    end;

    local procedure RecordRows(Expression: Text) Result: Text
    var
        Row: Record "QTS Row";
    begin
        Row.SetFilter(G, Expression);
        if Row.FindSet() then
            repeat
                Result += Format(Row.No) + ',';
            until Row.Next() = 0;
    end;

    local procedure TemporaryRows(Expression: Text) Result: Text
    var
        Row: Record "QTS Row";
        TempRow: Record "QTS Row" temporary;
    begin
        if Row.FindSet() then
            repeat
                TempRow := Row;
                TempRow.Insert();
            until Row.Next() = 0;
        TempRow.SetFilter(G, Expression);
        if TempRow.FindSet() then
            repeat
                Result += Format(TempRow.No) + ',';
            until TempRow.Next() = 0;
    end;

    local procedure Grouped(Expression: Text) Result: Text
    var
        Q: Query "QTS Group Text";
    begin
        Q.SetFilter(G, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 c%2 s%3]', Trimmed(Q.G), Q.Cnt, Q.SumAmt);
        Q.Close();
    end;

    local procedure GroupedNum(Expression: Text) Result: Text
    var
        Q: Query "QTS Group Num Text";
    begin
        Q.SetFilter(G, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 %2 c%3 s%4]', Q.HdrNo, Trimmed(Q.G), Q.Cnt, Q.SumAmt);
        Q.Close();
    end;

    local procedure GroupedDate(Expression: Text) Result: Text
    var
        Q: Query "QTS Group Date Text";
    begin
        Q.SetFilter(G, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 %2 c%3 s%4]', Date2DMY(Q.D, 1), Trimmed(Q.G), Q.Cnt, Q.SumAmt);
        Q.Close();
    end;

    local procedure GroupedJoined(Expression: Text) Result: Text
    var
        Q: Query "QTS Group Joined";
    begin
        Q.SetFilter(Descr, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 c%2 s%3]', Trimmed(Q.Descr), Q.Cnt, Q.SumAmt);
        Q.Close();
    end;

    local procedure NumRows(Expression: Text) Result: Text
    var
        Q: Query "QTS Num Text";
    begin
        Q.SetFilter(G, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure Rows(Expression: Text) Result: Text
    var
        Q: Query "QTS Sort Text Amt";
    begin
        Q.SetFilter(G, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure InnerParent(Expression: Text) Result: Text
    var
        Q: Query "QTS Join Inner";
    begin
        Q.SetFilter(G, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure InnerChild(Expression: Text) Result: Text
    var
        Q: Query "QTS Join Inner";
    begin
        Q.SetFilter(Descr, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure OuterParent(Expression: Text) Result: Text
    var
        Q: Query "QTS Join Left";
    begin
        Q.SetFilter(G, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure OuterChild(Expression: Text) Result: Text
    var
        Q: Query "QTS Join Left";
    begin
        Q.SetFilter(Descr, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure ElementRows(Expression: Text) Result: Text
    var
        Q: Query "QTS Filter Element";
    begin
        Q.SetFilter(GF, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure ColumnFilterWildcard() Result: Text
    var
        Q: Query "QTS Col Filter Wild";
    begin
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure ColumnFilterPlain() Result: Text
    var
        Q: Query "QTS Col Filter Plain";
    begin
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure ItemFilterWildcard() Result: Text
    var
        Q: Query "QTS Item Filter Wild";
    begin
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure ItemFilterPlain() Result: Text
    var
        Q: Query "QTS Item Filter Plain";
    begin
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure ColumnFilterGrouped() Result: Text
    var
        Q: Query "QTS Col Filter Grouped";
    begin
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 c%2 s%3]', Trimmed(Q.G), Q.Cnt, Q.SumAmt);
        Q.Close();
    end;

    local procedure ItemFilterGrouped() Result: Text
    var
        Q: Query "QTS Item Filter Grouped";
    begin
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 c%2 s%3]', Trimmed(Q.G), Q.Cnt, Q.SumAmt);
        Q.Close();
    end;

    local procedure ElementGrouped(Expression: Text) Result: Text
    var
        Q: Query "QTS Elem Grouped";
    begin
        Q.SetFilter(GF, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 c%2 s%3]', Trimmed(Q.G), Q.Cnt, Q.SumAmt);
        Q.Close();
    end;

    local procedure CodeRows(Expression: Text) Result: Text
    var
        Q: Query "QTS Code Text";
    begin
        Q.SetFilter(C, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    local procedure TextRows(Expression: Text) Result: Text
    var
        Q: Query "QTS Code Text";
    begin
        Q.SetFilter(G, Expression);
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('%1,', Q.No);
        Q.Close();
    end;

    [Test]
    procedure Grouped_EveryValueMatchesOrNone_WholeGroupOrNothing()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A  ', 4);
        Assert.AreEqual('[<A> c3 s7]', Grouped('A*'), 'grouped A*');
        Assert.AreEqual('[<A> c3 s7]', Grouped('*'), 'grouped *');
        Assert.AreEqual('', Grouped('B*'), 'grouped B*');
        Assert.AreEqual('', Grouped('<>A*'), 'grouped <>A*');
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Assert.AreEqual('[<A> c2 s3]', Grouped('B|A*'), 'grouped B|A*');
        Assert.AreEqual('[<A> c2 s3]', Grouped('@a*'), 'grouped @a*');
        Assert.AreEqual('[<A> c2 s3]', Grouped('A'), 'grouped A');
        Assert.AreEqual('', Grouped('B'), 'grouped B');
    end;

    [Test]
    procedure Grouped_UniformGroupsAndOneMixedGroup()
    begin
        Initialize();
        Ins(1, 'BA  ', 1);
        Ins(2, 'BA  ', 2);
        Ins(3, 'C ', 4);
        Ins(4, 'C ', 8);
        Ins(5, 'A', 16);
        Ins(6, 'A', 32);
        Ins(7, 'Z', 64);
        Ins(8, 'Z ', 128);
        Assert.AreEqual('[<A> c2 s48]', Grouped('*A'), 'grouped *A');
        Assert.AreEqual('[<BA> c2 s3][<C> c2 s12][<Z> c2 s192]', Grouped('<>*A'), 'grouped <>*A');
        Assert.AreEqual('[<Z> c2 s192]', Grouped('Z*'), 'grouped Z*');
    end;

    [Test]
    procedure Grouped_JoinedColumn_EveryValueMatchesOrNone()
    begin
        Initialize();
        Hdr(1, 'A');
        Hdr(2, 'A ');
        Ins(1, 'x', 1);
        Ins(2, 'x', 2);
        Assert.AreEqual('[<A> c2 s3]', GroupedJoined('A*'), 'joined column A*');
        Assert.AreEqual('', GroupedJoined('B*'), 'joined column B*');
    end;

    // The values of each group answer the filter differently. A column filter keeps the whole group or drops it: it never
    // counts only the matching rows. Which of the two happens depends on the value the group returns, which the SQL plan may
    // decide, so it is not asserted. BC 28.5 returned the value of the first row by No and the filter answered for that value.
    [Test]
    procedure Grouped_ColumnFilterSeesTheGroupNotItsRows()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A  ', 4);
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('*A'), '*A');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('?'), '?');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('??'), '??');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('A?'), 'A?');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('<>*A'), '<>*A');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('@*a'), '@*a');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('B|*A'), 'B|*A');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('*A&<>B'), '*A&<>B');
        AssertWholeGroupOrNothing('[<A> c3 s7]', ColumnFilterGrouped(), 'ColumnFilter *A');
        Initialize();
        Ins(1, 'A  ', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A', 4);
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('*A'), '*A');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('?'), '?');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('??'), '??');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('A?'), 'A?');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('<>*A'), '<>*A');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('@*a'), '@*a');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('B|*A'), 'B|*A');
        AssertWholeGroupOrNothing('[<A> c3 s7]', Grouped('*A&<>B'), '*A&<>B');
        AssertWholeGroupOrNothing('[<A> c3 s7]', ColumnFilterGrouped(), 'ColumnFilter *A');
        Initialize();
        Ins(1, 'A ', 1);
        Ins(2, 'A', 2);
        AssertWholeGroupOrNothing('[<A> c2 s3]', Grouped('*A'), '*A');
        AssertWholeGroupOrNothing('[<A> c2 s3]', Grouped('?'), '?');
        AssertWholeGroupOrNothing('[<A> c2 s3]', Grouped('??'), '??');
        AssertWholeGroupOrNothing('[<A> c2 s3]', Grouped('A?'), 'A?');
        AssertWholeGroupOrNothing('[<A> c2 s3]', Grouped('<>*A'), '<>*A');
        AssertWholeGroupOrNothing('[<A> c2 s3]', Grouped('@*a'), '@*a');
        AssertWholeGroupOrNothing('[<A> c2 s3]', Grouped('B|*A'), 'B|*A');
        AssertWholeGroupOrNothing('[<A> c2 s3]', Grouped('*A&<>B'), '*A&<>B');
        AssertWholeGroupOrNothing('[<A> c2 s3]', ColumnFilterGrouped(), 'ColumnFilter *A');
    end;

    [Test]
    procedure Grouped_DataItemTableFilterFiltersRowsBeforeGrouping()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A  ', 4);
        Assert.AreEqual('[<A> c1 s1]', ItemFilterGrouped(), 'DataItemTableFilter *A');
        Initialize();
        Ins(1, 'A  ', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A', 4);
        Assert.AreEqual('[<A> c1 s4]', ItemFilterGrouped(), 'DataItemTableFilter *A');
        Initialize();
        Ins(1, 'A ', 1);
        Ins(2, 'A', 2);
        Assert.AreEqual('[<A> c1 s2]', ItemFilterGrouped(), 'DataItemTableFilter *A');
    end;

    [Test]
    procedure Grouped_OtherKeyColumnKeepsGroupsApart()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        SetKeys(1, 1, DMY2Date(1, 1, 2026));
        SetKeys(2, 2, DMY2Date(2, 1, 2026));
        Assert.AreEqual('[1 <A> c1 s1]', GroupedNum('*A'), 'Integer and Text *A');
        Assert.AreEqual('[1 <A> c1 s1]', GroupedNum('?'), 'Integer and Text ?');
        Assert.AreEqual('[2 <A> c1 s2]', GroupedNum('??'), 'Integer and Text ??');
        Assert.AreEqual('[1 <A> c1 s1][2 <A> c1 s2]', GroupedNum('A'), 'Integer and Text A');
        Assert.AreEqual('[1 <A> c1 s1]', GroupedDate('*A'), 'Date and Text *A');
        Assert.AreEqual('[2 <A> c1 s2]', GroupedDate('??'), 'Date and Text ??');
        Assert.AreEqual('[1 <A> c1 s1][2 <A> c1 s2]', GroupedDate('A'), 'Date and Text A');
        Assert.AreEqual('1,', NumRows('*A'), 'without totals *A');
        Assert.AreEqual('2,', NumRows('??'), 'without totals ??');
    end;

    [Test]
    procedure Grouped_SameKeyColumnMergesBeforeTheFilter()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        SetKeys(1, 7, DMY2Date(1, 1, 2026));
        SetKeys(2, 7, DMY2Date(1, 1, 2026));
        AssertWholeGroupOrNothing('[7 <A> c2 s3]', GroupedNum('*A'), 'Integer and Text *A');
        AssertWholeGroupOrNothing('[7 <A> c2 s3]', GroupedNum('??'), 'Integer and Text ??');
        AssertWholeGroupOrNothing('[1 <A> c2 s3]', GroupedDate('*A'), 'Date and Text *A');
        AssertWholeGroupOrNothing('[1 <A> c2 s3]', GroupedDate('??'), 'Date and Text ??');
    end;

    [Test]
    procedure Rows_OperatorsCountTrailingSpacesOfAWildcardOnly()
    begin
        SixRows();
        Assert.AreEqual('1,', Rows('@*a'), 'query @*a');
        Assert.AreEqual('2,4,5,', Rows('@??'), 'query @??');
        Assert.AreEqual('2,3,4,5,6,', Rows('<>@*a'), 'query <>@*a');
        Assert.AreEqual('1,', Rows('@a'), 'query @a');
        Assert.AreEqual('1,5,', Rows('B|*A'), 'query B|*A');
        Assert.AreEqual('1,2,3,5,', Rows('B|A'), 'query B|A');
        Assert.AreEqual('1,', Rows('*A&<>B'), 'query *A&<>B');
        Assert.AreEqual('1,2,3,', Rows('A&<>B'), 'query A&<>B');
        Assert.AreEqual('1,', Rows('A*&*A'), 'query A*&*A');
        Assert.AreEqual('1,2,3,', Rows('A&A'), 'query A&A');
    end;

    // An unquoted filter loses the trailing spaces of its pattern.
    [Test]
    procedure Rows_PatternTrailingSpacesCountOnlyWhenQuoted()
    begin
        SixRows();
        Assert.AreEqual('1,', Rows('*A '), 'query *A ');
        Assert.AreEqual('1,', Rows('*A  '), 'query *A  ');
        Assert.AreEqual('1,', Rows('? '), 'query ? ');
        Assert.AreEqual('1,2,3,', Rows('A '), 'query A ');
        Assert.AreEqual('2,', Rows('''*A '''), 'query ''*A ''');
        Assert.AreEqual('1,2,3,', Rows('''A '''), 'query ''A ''');
    end;

    [Test]
    procedure Rows_JoinedDataItemsCountTrailingSpaces()
    begin
        SixRows();
        Assert.AreEqual('1,', InnerParent('*A'), 'InnerParent *A');
        Assert.AreEqual('2,4,5,', InnerParent('??'), 'InnerParent ??');
        Assert.AreEqual('1,2,3,', InnerParent('A'), 'InnerParent A');
        Assert.AreEqual('1,2,3,', InnerParent('A '), 'InnerParent A ');
        Assert.AreEqual('1,', InnerChild('*A'), 'InnerChild *A');
        Assert.AreEqual('2,4,5,', InnerChild('??'), 'InnerChild ??');
        Assert.AreEqual('1,2,3,', InnerChild('A'), 'InnerChild A');
        Assert.AreEqual('1,2,3,', InnerChild('A '), 'InnerChild A ');
        Assert.AreEqual('1,', OuterParent('*A'), 'OuterParent *A');
        Assert.AreEqual('2,4,5,', OuterParent('??'), 'OuterParent ??');
        Assert.AreEqual('1,2,3,', OuterParent('A'), 'OuterParent A');
        Assert.AreEqual('1,2,3,', OuterParent('A '), 'OuterParent A ');
        Assert.AreEqual('1,', OuterChild('*A'), 'OuterChild *A');
        Assert.AreEqual('2,4,5,', OuterChild('??'), 'OuterChild ??');
        Assert.AreEqual('1,2,3,', OuterChild('A'), 'OuterChild A');
        Assert.AreEqual('1,2,3,', OuterChild('A '), 'OuterChild A ');
    end;

    [Test]
    procedure Rows_StaticFiltersCountTrailingSpaces()
    begin
        SixRows();
        Assert.AreEqual('1,', ColumnFilterWildcard(), 'ColumnFilter *A');
        Assert.AreEqual('1,2,3,', ColumnFilterPlain(), 'ColumnFilter A');
        Assert.AreEqual('1,', ItemFilterWildcard(), 'DataItemTableFilter *A');
        Assert.AreEqual('1,2,3,', ItemFilterPlain(), 'DataItemTableFilter A');
    end;

    [Test]
    procedure Rows_FilterElementCountsTrailingSpaces()
    begin
        SixRows();
        Assert.AreEqual('1,', ElementRows('*A'), 'filter element *A');
        Assert.AreEqual('2,4,5,', ElementRows('??'), 'filter element ??');
        Assert.AreEqual('1,2,3,', ElementRows('A'), 'filter element A');
        Assert.AreEqual('1,', ElementRows('@*a'), 'filter element @*a');
        Assert.AreEqual('1,5,', ElementRows('B|*A'), 'filter element B|*A');
    end;

    [Test]
    procedure Rows_ValuesOfSpacesOnly()
    begin
        Initialize();
        Ins(1, '', 1);
        Ins(2, ' ', 2);
        Ins(3, '   ', 3);
        Ins(4, 'A', 4);
        Assert.AreEqual('2,4,', Rows('?'), 'query ?');
        Assert.AreEqual('1,2,3,4,', Rows('*'), 'query *');
        Assert.AreEqual('1,3,', Rows('<>?'), 'query <>?');
        Assert.AreEqual('', Rows('??'), 'query ??');
        Assert.AreEqual('3,', Rows('???'), 'query ???');
        Assert.AreEqual('1,2,3,', Rows(''''''), 'query ''''');
        Assert.AreEqual('4,', Rows('<>'''''), 'query <>''''');
        Assert.AreEqual('1,2,3,4,', Rows('<>%'), 'query <>%');
        Assert.AreEqual('1,2,3,4,', Rows(' '), 'query  ');
        Assert.AreEqual('1,2,3,4,', Rows('   '), 'query    ');
        Assert.AreEqual('1,2,3,4,', Rows('* '), 'query * ');
        Assert.AreEqual('4,', ColumnFilterWildcard(), 'ColumnFilter *A');
        Assert.AreEqual('2,4,', ElementRows('?'), 'filter element ?');
        Assert.AreEqual('1,2,3,', ElementRows(''''''), 'filter element ''''');
    end;

    // The group of the values of only spaces.
    [Test]
    procedure Grouped_ValuesOfSpacesOnly()
    begin
        Initialize();
        Ins(1, '', 1);
        Ins(2, ' ', 2);
        Ins(3, '   ', 3);
        Ins(4, 'A', 4);
        Assert.AreEqual('[<> c3 s6]', Grouped(''''''), 'grouped ''''');
    end;

    [Test]
    procedure Rows_CodeHoldsNoTrailingSpaces()
    begin
        SixRows();
        Assert.AreEqual('1,2,3,6,', CodeRows('*A'), 'Code *A');
        Assert.AreEqual('4,6,', CodeRows('??'), 'Code ??');
        Assert.AreEqual('1,2,3,5,', CodeRows('?'), 'Code ?');
        Assert.AreEqual('1,2,3,', CodeRows('A'), 'Code A');
        Assert.AreEqual('1,2,3,6,', CodeRows('*A '), 'Code *A ');
        Assert.AreEqual('1,2,3,', CodeRows('A '), 'Code A ');
        Assert.AreEqual('1,2,3,6,', CodeRows('@*a'), 'Code @*a');
        Assert.AreEqual('1,', TextRows('*A'), 'Text *A');
        Assert.AreEqual('2,4,5,', TextRows('??'), 'Text ??');
        Assert.AreEqual('1,', TextRows('?'), 'Text ?');
        Assert.AreEqual('1,2,3,', TextRows('A'), 'Text A');
        Assert.AreEqual('1,', TextRows('*A '), 'Text *A ');
        Assert.AreEqual('1,2,3,', TextRows('A '), 'Text A ');
        Assert.AreEqual('1,', TextRows('@*a'), 'Text @*a');
    end;

    [Test]
    procedure Record_WildcardCountsTrailingSpaces()
    begin
        SixRows();
        Assert.AreEqual('1,', RecordRows('*A'), 'record *A');
        Assert.AreEqual('1,', TemporaryRows('*A'), 'temporary record *A');
        Assert.AreEqual('2,4,5,', RecordRows('??'), 'record ??');
        Assert.AreEqual('2,4,5,', TemporaryRows('??'), 'temporary record ??');
        Assert.AreEqual('1,', RecordRows('?'), 'record ?');
        Assert.AreEqual('1,', TemporaryRows('?'), 'temporary record ?');
        Assert.AreEqual('2,3,4,5,6,', RecordRows('<>*A'), 'record <>*A');
        Assert.AreEqual('2,3,4,5,6,', TemporaryRows('<>*A'), 'temporary record <>*A');
        Assert.AreEqual('2,4,', RecordRows('A?'), 'record A?');
        Assert.AreEqual('2,4,', TemporaryRows('A?'), 'temporary record A?');
        Assert.AreEqual('1,', RecordRows('@*a'), 'record @*a');
        Assert.AreEqual('1,', TemporaryRows('@*a'), 'temporary record @*a');
        Assert.AreEqual('1,5,', RecordRows('B|*A'), 'record B|*A');
        Assert.AreEqual('1,5,', TemporaryRows('B|*A'), 'temporary record B|*A');
        Assert.AreEqual('1,2,3,', RecordRows('A'), 'record A');
        Assert.AreEqual('1,2,3,', TemporaryRows('A'), 'temporary record A');
        Assert.AreEqual('1,2,3,', RecordRows('A '), 'record A ');
        Assert.AreEqual('1,2,3,', TemporaryRows('A '), 'temporary record A ');
        Assert.AreEqual('1,', RecordRows('*A '), 'record *A ');
        Assert.AreEqual('1,', TemporaryRows('*A '), 'temporary record *A ');
        Assert.AreEqual('1,', RecordRows('? '), 'record ? ');
        Assert.AreEqual('1,', TemporaryRows('? '), 'temporary record ? ');
    end;

    [Test]
    procedure Record_ValuesOfSpacesOnly()
    begin
        Initialize();
        Ins(1, '', 1);
        Ins(2, ' ', 2);
        Ins(3, '   ', 3);
        Ins(4, 'A', 4);
        Assert.AreEqual('2,4,', RecordRows('?'), 'record ?');
        Assert.AreEqual('2,4,', TemporaryRows('?'), 'temporary record ?');
        Assert.AreEqual('1,2,3,4,', RecordRows('*'), 'record *');
        Assert.AreEqual('1,2,3,4,', TemporaryRows('*'), 'temporary record *');
        Assert.AreEqual('1,3,', RecordRows('<>?'), 'record <>?');
        Assert.AreEqual('1,3,', TemporaryRows('<>?'), 'temporary record <>?');
        Assert.AreEqual('', RecordRows('??'), 'record ??');
        Assert.AreEqual('', TemporaryRows('??'), 'temporary record ??');
    end;

    [Test]
    procedure Grouped_FilterElementFiltersRowsBeforeGrouping()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A  ', 4);
        Assert.AreEqual('[<A> c1 s1]', ElementGrouped('*A'), 'filter element, grouped *A');
        Assert.AreEqual('[<A> c1 s2]', ElementGrouped('??'), 'filter element, grouped ??');
        Assert.AreEqual('[<A> c3 s7]', ElementGrouped('A'), 'filter element, grouped A');
        Assert.AreEqual('[<A> c2 s6]', ElementGrouped('<>*A'), 'filter element, grouped <>*A');
        Initialize();
        Ins(1, 'A  ', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A', 4);
        Assert.AreEqual('[<A> c1 s4]', ElementGrouped('*A'), 'filter element, grouped *A');
        Assert.AreEqual('[<A> c1 s2]', ElementGrouped('??'), 'filter element, grouped ??');
        Assert.AreEqual('[<A> c3 s7]', ElementGrouped('A'), 'filter element, grouped A');
        Assert.AreEqual('[<A> c2 s3]', ElementGrouped('<>*A'), 'filter element, grouped <>*A');
        Initialize();
        Ins(1, 'A ', 1);
        Ins(2, 'A', 2);
        Assert.AreEqual('[<A> c1 s2]', ElementGrouped('*A'), 'filter element, grouped *A');
        Assert.AreEqual('[<A> c1 s1]', ElementGrouped('??'), 'filter element, grouped ??');
        Assert.AreEqual('[<A> c2 s3]', ElementGrouped('A'), 'filter element, grouped A');
        Assert.AreEqual('[<A> c1 s1]', ElementGrouped('<>*A'), 'filter element, grouped <>*A');
    end;

    [Test]
    procedure Grouped_FilterElement_ValuesOfSpacesOnly()
    begin
        Initialize();
        Ins(1, '', 1);
        Ins(2, ' ', 2);
        Ins(3, '   ', 3);
        Ins(4, 'A', 4);
        Assert.AreEqual('[<> c1 s2][<A> c1 s4]', ElementGrouped('?'), 'filter element, grouped ?');
        Assert.AreEqual('[<> c2 s4]', ElementGrouped('<>?'), 'filter element, grouped <>?');
        Assert.AreEqual('[<> c3 s6]', ElementGrouped(''''''), 'filter element, grouped ''''');
        Assert.AreEqual('[<> c3 s6][<A> c1 s4]', ElementGrouped('*'), 'filter element, grouped *');
    end;

    // An unquoted blank expression is no filter. A quoted one compares the value, without trailing spaces.
    [Test]
    procedure Filter_QuotedAndBlankExpressions()
    begin
        SixRows();
        Assert.AreEqual('2,', RecordRows('''*A '''), 'record ''*A ''');
        Assert.AreEqual('2,', TemporaryRows('''*A '''), 'temporary record ''*A ''');
        Assert.AreEqual('1,2,3,', RecordRows('''A '''), 'record ''A ''');
        Assert.AreEqual('1,2,3,', TemporaryRows('''A '''), 'temporary record ''A ''');
        Assert.AreEqual('1,', RecordRows('*A  '), 'record *A  ');
        Assert.AreEqual('1,', TemporaryRows('*A  '), 'temporary record *A  ');
        Initialize();
        Ins(1, '', 1);
        Ins(2, ' ', 2);
        Ins(3, '   ', 3);
        Ins(4, 'A', 4);
        Assert.AreEqual('1,2,3,4,', RecordRows(' '), 'record  ');
        Assert.AreEqual('1,2,3,4,', TemporaryRows(' '), 'temporary record  ');
        Assert.AreEqual('1,2,3,4,', Rows(' '), 'query  ');
        Assert.AreEqual('1,2,3,', RecordRows(''''''), 'record ''''');
        Assert.AreEqual('1,2,3,', TemporaryRows(''''''), 'temporary record ''''');
        Assert.AreEqual('1,2,3,', Rows(''''''), 'query ''''');
        Assert.AreEqual('4,', RecordRows('<>'''''), 'record <>''''');
        Assert.AreEqual('4,', TemporaryRows('<>'''''), 'temporary record <>''''');
        Assert.AreEqual('4,', Rows('<>'''''), 'query <>''''');
        Assert.AreEqual('1,2,3,', RecordRows(''' '''), 'record '' ''');
        Assert.AreEqual('1,2,3,', TemporaryRows(''' '''), 'temporary record '' ''');
        Assert.AreEqual('1,2,3,', Rows(''' '''), 'query '' ''');
        Assert.AreEqual('2,4,', RecordRows('? '), 'record ? ');
        Assert.AreEqual('2,4,', TemporaryRows('? '), 'temporary record ? ');
        Assert.AreEqual('2,4,', Rows('? '), 'query ? ');
    end;

    local procedure BlankRows()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Ins(3, '', 3);
        Ins(4, ' ', 4);
        Ins(5, '  ', 5);
    end;

    local procedure AssertNotInRelation(Value: Integer)
    begin
        Assert.ExpectedError(StrSubstNo('contains a value (%1) that cannot be found in the related table', Value));
    end;

    [Test]
    procedure TableRelation_WildcardFilter_CountsTrailingSpaces()
    var
        Rel: Record "QTS Relation";
    begin
        BlankRows();
        // The asserterror below rolls back rows that are not committed.
        Commit();
        Rel.Validate(Star, 1);
        asserterror Rel.Validate(Star, 2);
        AssertNotInRelation(2);
        Rel.Validate(TwoChars, 2);
        asserterror Rel.Validate(TwoChars, 1);
        AssertNotInRelation(1);
    end;

    [Test]
    procedure TableRelation_PlainAndConstant_IgnoreTrailingSpaces()
    var
        Rel: Record "QTS Relation";
    begin
        BlankRows();
        Rel.Validate(Plain, 1);
        Rel.Validate(Plain, 2);
        Rel.Validate(Constant, 1);
        Rel.Validate(Constant, 2);
    end;

    [Test]
    procedure FlowField_ConstantFilter_CountsTrailingSpaces()
    var
        Rel: Record "QTS Relation";
    begin
        BlankRows();
        Rel.CalcFields("Ends A");
        Assert.AreEqual(1, Rel."Ends A", 'where(G = filter(*A))');
    end;

    [Test]
    procedure FlowField_FlowFilter_CountsTrailingSpaces()
    var
        Rel: Record "QTS Relation";
    begin
        BlankRows();
        Rel.SetFilter("G Filter", '*A');
        Rel.CalcFields("Flow Filtered");
        Assert.AreEqual(1, Rel."Flow Filtered", 'where(G = field("G Filter"))');
    end;

    [Test]
    procedure BlankExpression_OnAColumn_SetsNoFilter()
    var
        Plain: Query "QTS Code Text";
        Grouped: Query "QTS Group Text";
        Result: Text;
    begin
        BlankRows();
        Plain.SetFilter(G, ' ');
        Assert.AreEqual('', Plain.GetFilter(G), 'GetFilter, plain');
        Assert.AreEqual('', Plain.GetFilters(), 'GetFilters, plain');
        Plain.Open();
        while Plain.Read() do
            Result += StrSubstNo('%1,', Plain.No);
        Plain.Close();
        Assert.AreEqual('1,2,3,4,5,', Result, 'rows, plain');

        Result := '';
        Grouped.SetFilter(G, ' ');
        Assert.AreEqual('', Grouped.GetFilter(G), 'GetFilter, grouped');
        Assert.AreEqual('', Grouped.GetFilters(), 'GetFilters, grouped');
        Grouped.Open();
        while Grouped.Read() do
            Result += StrSubstNo('[%1|%2]', Grouped.G, Grouped.Cnt);
        Grouped.Close();
        Assert.AreEqual('[|3][A|2]', Result, 'rows, grouped');
    end;

    [Test]
    procedure BlankExpression_OnAFilterElement_SetsNoFilter()
    var
        Plain: Query "QTS Filter Element";
        Grouped: Query "QTS Elem Grouped";
        Result: Text;
    begin
        BlankRows();
        Plain.SetFilter(GF, ' ');
        Assert.AreEqual('', Plain.GetFilter(GF), 'GetFilter, plain');
        Assert.AreEqual('', Plain.GetFilters(), 'GetFilters, plain');
        Plain.Open();
        while Plain.Read() do
            Result += StrSubstNo('%1,', Plain.No);
        Plain.Close();
        Assert.AreEqual('1,2,3,4,5,', Result, 'rows, plain');

        Result := '';
        Grouped.SetFilter(GF, '   ');
        Assert.AreEqual('', Grouped.GetFilter(GF), 'GetFilter, grouped');
        Assert.AreEqual('', Grouped.GetFilters(), 'GetFilters, grouped');
        Grouped.Open();
        while Grouped.Read() do
            Result += StrSubstNo('[%1|%2]', Grouped.G, Grouped.Cnt);
        Grouped.Close();
        Assert.AreEqual('[|3][A|2]', Result, 'rows, grouped');
    end;

    // A filter on one column of a group key of two columns: only the group whose own value matches is returned.
    [Test]
    procedure Grouped_TwoKeyColumns_OtherColumnDiffers_OnlyTheMatchingGroup()
    var
        Row: Record "QTS Row";
        Q: Query "QTS Group Two";
        Result: Text;
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Row.Get(1);
        Row.G2 := 'x';
        Row.Modify();
        Row.Get(2);
        Row.G2 := 'y';
        Row.Modify();
        Q.SetFilter(G, '*A');
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 %2 c%3 s%4]', Trimmed(Q.G), Q.G2, Q.Cnt, Q.SumAmt);
        Q.Close();
        Assert.AreEqual('[<A> x c1 s1]', Result, 'other column differs');
    end;

    [Test]
    procedure Grouped_NumberKeyColumnDiffers_OnlyTheMatchingGroup()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Assert.AreEqual('[1 <A> c1 s1]', GroupedNum('*A'), 'number column differs');
    end;

    [Test]
    procedure Grouped_KeyOnAParentDataItem_WholeGroupOrNothing()
    var
        Q: Query "QTS Group Parent";
        Result: Text;
    begin
        Initialize();
        Hdr(1, 'x');
        Hdr(2, 'y');
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Q.SetFilter(G, '*A');
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 c%2]', Trimmed(Q.G), Q.Cnt);
        Q.Close();
        AssertWholeGroupOrNothing('[<A> c2]', Result, 'key on the parent');
    end;

    [Test]
    procedure Grouped_KeyOverTwoDataItems_WholeGroupOrNothing()
    var
        Q: Query "QTS Group Two Items";
        Result: Text;
    begin
        Initialize();
        Hdr(1, 'A');
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        SetKeys(2, 1, 0D);
        Q.SetFilter(G, '*A');
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 %2 c%3]', Trimmed(Q.Descr), Trimmed(Q.G), Q.Cnt);
        Q.Close();
        AssertWholeGroupOrNothing('[<A> <A> c2]', Result, 'key over two data items');
    end;

    [Test]
    procedure Grouped_KeyWithAFlowField_WholeGroupOrNothing()
    var
        Q: Query "QTS Group FlowField";
        Result: Text;
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Q.SetFilter(G, '*A');
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 %2 c%3]', Trimmed(Q.G), Q.Heads, Q.Cnt);
        Q.Close();
        AssertWholeGroupOrNothing('[<A> 0 c2]', Result, 'key with a FlowField');
    end;
}
