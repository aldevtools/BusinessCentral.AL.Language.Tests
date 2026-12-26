// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-totals-grouping
// Scope: in-scope
// Fixtures used: QtsTrailingSpaceObjects.al; shared Assert (60021)
// Probe: written against a local BC 28.5 service tier; other BC versions are checked by the corpus CI matrix.
// Facts: a query groups and sorts Text without regard to trailing spaces (U+0020 only); tab and non-breaking
// space count. A filter for a plain value ignores trailing spaces too, a wildcard pattern counts them. Which of
// the stored values a group returns, and the order of rows that tie, are not asserted: the tests trim trailing
// spaces off a grouped value.
codeunit 88657 "QTS Query Trailing Space"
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
    begin
        Ins2(No, G, '', Amt);
    end;

    local procedure Ins2(No: Integer; G: Text; G2: Text; Amt: Integer)
    var
        Row: Record "QTS Row";
    begin
        Row.No := No;
        Row.G := CopyStr(G, 1, MaxStrLen(Row.G));
        Row.C := CopyStr(G, 1, MaxStrLen(Row.C));
        Row.G2 := CopyStr(G2, 1, MaxStrLen(Row.G2));
        Row.Amt := Amt;
        Row.Insert();
    end;

    local procedure WithChar(Code: Integer): Text
    var
        Value: Text;
    begin
        Value := 'Ax';
        Value[2] := Code;
        exit(Value);
    end;

    // Shows space as _, tab as ^ and non-breaking space as ~.
    local procedure Show(Value: Text): Text
    var
        Chars: Text;
    begin
        Chars := ' xx';
        Chars[2] := 9;
        Chars[3] := 160;
        exit('<' + ConvertStr(Value, Chars, '_^~') + '>');
    end;

    local procedure Trimmed(Value: Text): Text
    begin
        exit(Show(DelChr(Value, '>', ' ')));
    end;

    local procedure ReadText(var Q: Query "QTS Group Text") Result: Text
    begin
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 c%2 s%3 n%4 x%5 a%6]', Trimmed(Q.G), Q.Cnt, Q.SumAmt, Q.MinAmt, Q.MaxAmt, Format(Q.AvgAmt, 0, 9));
        Q.Close();
    end;

    local procedure GroupText(): Text
    var
        Q: Query "QTS Group Text";
    begin
        exit(ReadText(Q));
    end;

    local procedure GroupCode() Result: Text
    var
        Q: Query "QTS Group Code";
    begin
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 len%2 c%3 s%4]', Show(Q.C), StrLen(Q.C), Q.Cnt, Q.SumAmt);
        Q.Close();
    end;

    [Test]
    procedure Text_And_Code_Stored_TrailingSpaces()
    var
        Row: Record "QTS Row";
    begin
        Initialize();
        Ins(1, ' a  ', 1);
        Ins(2, '   ', 1);

        Row.Get(1);
        Assert.AreEqual(4, StrLen(Row.G), 'Text keeps leading and trailing spaces');
        Assert.AreEqual(1, StrLen(Row.C), 'Code trims leading and trailing spaces');
        Row.Get(2);
        Assert.AreEqual(3, StrLen(Row.G), 'Text of only spaces keeps them');
        Assert.AreEqual(0, StrLen(Row.C), 'Code of only spaces is empty');
    end;

    [Test]
    procedure GroupBy_OneTrailingSpace_OneGroup()
    begin
        Initialize();
        Ins(1, 'A', 10);
        Ins(2, 'A ', 20);

        Assert.AreEqual('[<A> c2 s30 n10 x20 a15]', GroupText(), 'Text groups');
        Assert.AreEqual('[<A> len1 c2 s30]', GroupCode(), 'Code groups');
    end;

    [Test]
    procedure GroupBy_SeveralTrailingSpaces_OneGroup()
    begin
        Initialize();
        Ins(1, 'A', 10);
        Ins(2, 'A    ', 20);
        Ins(3, 'A ', 33);

        Assert.AreEqual('[<A> c3 s63 n10 x33 a21]', GroupText(), 'Text groups');
    end;

    [Test]
    procedure GroupBy_TrailingSpaceInMiddleRow_OneGroup()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A', 4);
        Ins(4, 'B', 8);
        Ins(5, 'A B', 16);

        Assert.AreEqual('[<A> c3 s7 n1 x4 a2][<A_B> c1 s16 n16 x16 a16][<B> c1 s8 n8 x8 a8]', GroupText(), 'Text groups');
    end;

    [Test]
    procedure GroupBy_EmptyAndOnlySpaces_OneGroup()
    begin
        Initialize();
        Ins(1, '', 1);
        Ins(2, '   ', 2);
        Ins(3, ' ', 4);
        Ins(4, 'A', 8);

        Assert.AreEqual('[<> c3 s7 n1 x4 a2][<A> c1 s8 n8 x8 a8]', GroupText(), 'Text groups');
    end;

    [Test]
    procedure GroupBy_LeadingSpaces_Count()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, ' A', 2);
        Ins(3, ' A ', 4);
        Ins(4, '  A', 8);

        Assert.AreEqual('[<__A> c1 s8 n8 x8 a8][<_A> c2 s6 n2 x4 a3][<A> c1 s1 n1 x1 a1]', GroupText(), 'Text groups');
        Assert.AreEqual('[<A> len1 c4 s15]', GroupCode(), 'Code groups');
    end;

    [Test]
    procedure GroupBy_CaseCountsTrailingSpaceDoesNot()
    begin
        Initialize();
        Ins(1, 'a', 1);
        Ins(2, 'A', 2);
        Ins(3, 'A ', 4);
        Ins(4, 'a  ', 8);

        Assert.AreEqual('[<a> c2 s9 n1 x8 a4][<A> c2 s6 n2 x4 a3]', GroupText(), 'Text groups');
    end;

    [Test]
    procedure GroupBy_TabAndNbsp_Count()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, WithChar(9), 2);
        Ins(3, WithChar(160), 4);
        Ins(4, 'A ', 8);
        Ins(5, WithChar(9) + ' ', 16);
        Ins(6, WithChar(160) + ' ', 32);

        Assert.AreEqual('[<A> c2 s9 n1 x8 a4][<A~> c2 s36 n4 x32 a18][<A^> c2 s18 n2 x16 a9]', GroupText(), 'Text groups');
        Assert.AreEqual('[<A> len1 c6 s63]', GroupCode(), 'Code trims tab and non-breaking space');
    end;

    [Test]
    procedure GroupBy_InnerSpaces_Count()
    begin
        Initialize();
        Ins(1, 'A B', 1);
        Ins(2, 'A  B', 2);
        Ins(3, 'A B ', 4);
        Ins(4, 'AB', 8);

        Assert.AreEqual('[<A__B> c1 s2 n2 x2 a2][<A_B> c2 s5 n1 x4 a2][<AB> c1 s8 n8 x8 a8]', GroupText(), 'Text groups');
    end;

    [Test]
    procedure GroupBy_TwoTextColumns()
    var
        Q: Query "QTS Group Two";
        Result: Text;
    begin
        Initialize();
        Ins2(1, 'A', 'X', 1);
        Ins2(2, 'A ', 'X ', 2);
        Ins2(3, 'A', 'Y ', 4);
        Ins2(4, 'A ', 'Y', 8);
        Ins2(5, 'A', 'X', 16);

        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 %2 c%3 s%4]', Trimmed(Q.G), Trimmed(Q.G2), Q.Cnt, Q.SumAmt);
        Q.Close();

        Assert.AreEqual('[<A> <X> c3 s19][<A> <Y> c2 s12]', Result, 'groups of two Text columns');
    end;

    [Test]
    procedure GroupBy_JoinedTextColumn()
    var
        Header: Record "QTS Header";
        Row: Record "QTS Row";
        Q: Query "QTS Group Joined";
        Result: Text;
        No: Integer;
    begin
        Initialize();
        for No := 1 to 3 do begin
            Header.No := No;
            case No of
                1:
                    Header.Descr := 'A';
                2:
                    Header.Descr := 'A ';
                3:
                    Header.Descr := 'B';
            end;
            Header.Insert();
            Ins(No, 'x', No * 10);
            Row.Get(No);
            Row.HdrNo := No;
            Row.Modify();
        end;

        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 c%2 s%3]', Trimmed(Q.Descr), Q.Cnt, Q.SumAmt);
        Q.Close();

        Assert.AreEqual('[<A> c2 s30][<B> c1 s30]', Result, 'groups of a column from a joined data item');
    end;

    local procedure FilterData()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A  ', 4);
        Ins(4, 'AB', 8);
        Ins(5, 'B ', 16);
    end;

    [Test]
    procedure SetRange_ValueWithoutSpace_MatchesTrailingSpaces()
    var
        Q: Query "QTS Group Text";
    begin
        FilterData();
        Q.SetRange(G, 'A');
        Assert.AreEqual('[<A> c3 s7 n1 x4 a2]', ReadText(Q), 'SetRange A');
    end;

    [Test]
    procedure SetRange_ValueWithSpace_MatchesWithout()
    var
        Q: Query "QTS Group Text";
    begin
        FilterData();
        Q.SetRange(G, 'A ');
        Assert.AreEqual('[<A> c3 s7 n1 x4 a2]', ReadText(Q), 'SetRange A with a trailing space');
    end;

    [Test]
    procedure SetRange_FromTo_WithTrailingSpaces()
    var
        Q: Query "QTS Group Text";
    begin
        FilterData();
        Q.SetRange(G, 'A', 'AB');
        Assert.AreEqual('[<A> c3 s7 n1 x4 a2][<AB> c1 s8 n8 x8 a8]', ReadText(Q), 'SetRange A to AB');
    end;

    [Test]
    procedure SetFilter_NotEqual_ExcludesTrailingSpaces()
    var
        Q: Query "QTS Group Text";
    begin
        FilterData();
        Q.SetFilter(G, '<>%1', 'A');
        Assert.AreEqual('[<AB> c1 s8 n8 x8 a8][<B> c1 s16 n16 x16 a16]', ReadText(Q), 'SetFilter not equal A');
    end;

    local procedure WildcardData()
    begin
        Initialize();
        Ins(1, 'A', 1);
        Ins(2, 'A ', 2);
        Ins(3, 'A  ', 3);
        Ins(4, 'AB', 4);
        Ins(5, 'B ', 5);
        Ins(6, 'BA  ', 6);
    end;

    local procedure Matching(Expression: Text) Result: Text
    var
        Q: Query "QTS Sort Text Amt";
    begin
        Q.SetFilter(G, Expression);
        Q.Open();
        while Q.Read() do
            Result += Format(Q.No) + ',';
        Q.Close();
    end;

    [Test]
    procedure SetFilter_NoTotals_WildcardCountsTrailingSpaces()
    begin
        WildcardData();

        Assert.AreEqual('1,', Matching('*A'), 'ends with A');
        Assert.AreEqual('1,', Matching('?'), 'one character');
        Assert.AreEqual('2,4,5,', Matching('??'), 'two characters');
        Assert.AreEqual('2,4,', Matching('A?'), 'A and one character');
        Assert.AreEqual('2,3,4,5,6,', Matching('<>*A'), 'does not end with A');
        Assert.AreEqual('1,2,3,', Matching('A'), 'plain value');
    end;

    // Every row of a group holds the same value here. QtsTrailingSpaceFilter.Codeunit.al measures groups of different values.
    local procedure UniformData()
    begin
        Initialize();
        Ins(1, 'BA  ', 1);
        Ins(2, 'BA  ', 2);
        Ins(3, 'C ', 3);
        Ins(4, 'C ', 4);
        Ins(5, 'A', 5);
        Ins(6, 'A', 6);
    end;

    local procedure FilteredGroups(Expression: Text): Text
    var
        Q: Query "QTS Group Text";
    begin
        Q.SetFilter(G, Expression);
        exit(ReadText(Q));
    end;

    [Test]
    procedure SetFilter_Grouped_WildcardCountsTrailingSpaces()
    begin
        UniformData();

        Assert.AreEqual('[<A> c2 s11 n5 x6 a5]', FilteredGroups('*A'), 'ends with A');
        Assert.AreEqual('[<A> c2 s11 n5 x6 a5]', FilteredGroups('?'), 'one character');
        Assert.AreEqual('[<C> c2 s7 n3 x4 a3]', FilteredGroups('??'), 'two characters');
        Assert.AreEqual('[<BA> c2 s3 n1 x2 a1][<C> c2 s7 n3 x4 a3]', FilteredGroups('<>*A'), 'does not end with A');
    end;

    [Test]
    procedure ColumnFilter_Count_SeesMergedGroup()
    var
        Q: Query "QTS Group Text";
    begin
        FilterData();
        Q.SetFilter(Cnt, '>1');
        Assert.AreEqual('[<A> c3 s7 n1 x4 a2]', ReadText(Q), 'filter on the count');
    end;

    [Test]
    procedure ColumnFilter_Sum_SeesMergedGroup()
    var
        Q: Query "QTS Group Text";
    begin
        FilterData();
        Q.SetRange(SumAmt, 7);
        Assert.AreEqual('[<A> c3 s7 n1 x4 a2]', ReadText(Q), 'filter on the sum');
    end;

    local procedure SortData()
    begin
        Initialize();
        Ins(3, 'A ', 10);
        Ins(1, 'A  ', 30);
        Ins(4, 'B', 5);
        Ins(2, 'A', 20);
    end;

    local procedure ReadSorted(var Q: Query "QTS Sort Text Amt") Result: Text
    begin
        Q.Open();
        while Q.Read() do
            Result += StrSubstNo('[%1 no%2 a%3]', Show(Q.G), Q.No, Q.Amt);
        Q.Close();
    end;

    [Test]
    procedure OrderBy_TextTiesOnTrailingSpaces_NextColumnDecides()
    var
        Q: Query "QTS Sort Text Amt";
    begin
        SortData();
        Assert.AreEqual('[<A_> no3 a10][<A> no2 a20][<A__> no1 a30][<B> no4 a5]', ReadSorted(Q), 'order by Text, then Amt');
    end;

    [Test]
    procedure TopNumberOfRows_TextTiesOnTrailingSpaces()
    var
        Q: Query "QTS Sort Text Amt";
    begin
        SortData();
        Q.TopNumberOfRows(2);
        Assert.AreEqual('[<A_> no3 a10][<A> no2 a20]', ReadSorted(Q), 'top two by Text, then Amt');
    end;

    [Test]
    procedure TopNumberOfRows_Grouped_TakesMergedGroup()
    var
        Q: Query "QTS Group Text";
    begin
        SortData();
        Q.TopNumberOfRows(1);
        Assert.AreEqual('[<A> c3 s60 n10 x30 a20]', ReadText(Q), 'top one group');
    end;

    [Test]
    procedure OrderBy_Text_TrailingSpacesAgainstOtherCharacters()
    var
        Q: Query "QTS Sort Text Amt";
        Result: Text;
    begin
        Initialize();
        Ins(1, 'AB', 0);
        Ins(2, 'A0', 0);
        Ins(3, 'A!', 0);
        Ins(4, 'A ', 2);
        Ins(5, 'A', 3);
        Ins(6, WithChar(9), 0);
        Ins(7, 'A B', 0);
        Ins(8, 'A-B', 0);
        Ins(9, 'A   ', 1);

        Q.Open();
        while Q.Read() do
            Result += Show(Q.G);
        Q.Close();

        Assert.AreEqual('<A___><A_><A><A_B><A^><A!><A0><AB><A-B>', Result, 'order by Text');
    end;
}
