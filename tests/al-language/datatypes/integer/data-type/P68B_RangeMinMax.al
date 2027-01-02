// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getrangemin-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALT Universal; table 70701
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced, up to the comment that names BC 28.5. Other BC versions are checked by the corpus CI matrix.
// Facts: GetRangeMin / GetRangeMax with no filter and with filters that are not a single range
// BC versions: 29 (27 and 28 by CI)

codeunit 70721 "LT P68 Range MinMax"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryMinInt(var R: Record "LT P68 Flt"; var Res: Text)
    begin
        Res := Format(R.GetRangeMin(Int));
    end;

    [TryFunction]
    local procedure TryMaxInt(var R: Record "LT P68 Flt"; var Res: Text)
    begin
        Res := Format(R.GetRangeMax(Int));
    end;

    [TryFunction]
    local procedure TryMinTxt(var R: Record "LT P68 Flt"; var Res: Text)
    begin
        Res := Format(R.GetRangeMin(Txt));
    end;

    [TryFunction]
    local procedure TryMaxTxt(var R: Record "LT P68 Flt"; var Res: Text)
    begin
        Res := Format(R.GetRangeMax(Txt));
    end;

    [TryFunction]
    local procedure TryMinDt(var R: Record "LT P68 Flt"; var Res: Text)
    begin
        Res := Format(R.GetRangeMin(Dt), 0, 9);
    end;

    [TryFunction]
    local procedure TryMaxDt(var R: Record "LT P68 Flt"; var Res: Text)
    begin
        Res := Format(R.GetRangeMax(Dt), 0, 9);
    end;

    local procedure MinInt(var R: Record "LT P68 Flt"): Text
    var
        Res: Text;
    begin
        ClearLastError();
        if TryMinInt(R, Res) then
            exit(Res);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure MaxInt(var R: Record "LT P68 Flt"): Text
    var
        Res: Text;
    begin
        ClearLastError();
        if TryMaxInt(R, Res) then
            exit(Res);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure MinTxt(var R: Record "LT P68 Flt"): Text
    var
        Res: Text;
    begin
        ClearLastError();
        if TryMinTxt(R, Res) then
            exit(Res);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure MaxTxt(var R: Record "LT P68 Flt"): Text
    var
        Res: Text;
    begin
        ClearLastError();
        if TryMaxTxt(R, Res) then
            exit(Res);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure MinDt(var R: Record "LT P68 Flt"): Text
    var
        Res: Text;
    begin
        ClearLastError();
        if TryMinDt(R, Res) then
            exit(Res);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure MaxDt(var R: Record "LT P68 Flt"): Text
    var
        Res: Text;
    begin
        ClearLastError();
        if TryMaxDt(R, Res) then
            exit(Res);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Seed(var R: Record "LT P68 Flt")
    var
        i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to 5 do begin
            R.Init();
            R."No." := i;
            R.Txt := CopyStr('T' + Format(i), 1, 30);
            R.Int := i;
            R.Dt := DMY2Date(i, 1, 2024);
            R.Insert();
        end;
        R.Reset();
    end;

    [Test]
    procedure NoFilter_Integer_Text_Date()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT P68 Flt";
    begin
        Seed(R);
        Observer.Observe('int-min', MinInt(R));
        Observer.Observe('int-max', MaxInt(R));
        Observer.Observe('txt-min', MinTxt(R));
        Observer.Observe('txt-max', MaxTxt(R));
        Observer.Observe('dt-min', MinDt(R));
        Observer.Observe('dt-max', MaxDt(R));
        R.DeleteAll();
        Observer.Observe('empty-int-min', MinInt(R));
        Observer.Observe('empty-int-max', MaxInt(R));
        Observer.Expect('int-min', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('int-max', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('txt-min', 'error:Specify a filter for the Txt field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('txt-max', 'error:Specify a filter for the Txt field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('dt-min', 'error:Specify a filter for the Dt field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('dt-max', 'error:Specify a filter for the Dt field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('empty-int-min', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('empty-int-max', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Verify();
    end;

    [Test]
    procedure RangeFilters_Integer()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT P68 Flt";
    begin
        Seed(R);
        R.SetRange(Int, 2);
        Observer.Observe('single-min', MinInt(R));
        Observer.Observe('single-max', MaxInt(R));
        R.SetRange(Int, 2, 4);
        Observer.Observe('range-min', MinInt(R));
        Observer.Observe('range-max', MaxInt(R));
        R.SetRange(Int, 4, 2);
        Observer.Observe('reversed-min', MinInt(R));
        Observer.Observe('reversed-max', MaxInt(R));
        R.SetFilter(Int, '2..4');
        Observer.Observe('filter-range-min', MinInt(R));
        Observer.Observe('filter-range-max', MaxInt(R));
        R.SetFilter(Int, '3');
        Observer.Observe('filter-single-min', MinInt(R));
        Observer.Observe('filter-single-max', MaxInt(R));
        Observer.Expect('single-min', '2');
        Observer.Expect('single-max', '2');
        Observer.Expect('range-min', '2');
        Observer.Expect('range-max', '4');
        Observer.Expect('reversed-min', '4');
        Observer.Expect('reversed-max', '2');
        Observer.Expect('filter-range-min', '2');
        Observer.Expect('filter-range-max', '4');
        Observer.Expect('filter-single-min', '3');
        Observer.Expect('filter-single-max', '3');
        Observer.Verify();
    end;

    [Test]
    procedure NonRangeFilters_Integer()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT P68 Flt";
        Filters: List of [Text];
        F: Text;
    begin
        Seed(R);
        Filters.Add('<>5');
        Filters.Add('1|3');
        Filters.Add('>2');
        Filters.Add('<3');
        Filters.Add('>=2');
        Filters.Add('<=4');
        Filters.Add('1..2|4..5');
        Filters.Add('<2|>4');
        foreach F in Filters do begin
            R.SetFilter(Int, F);
            Observer.Observe('min:' + F, MinInt(R));
            Observer.Observe('max:' + F, MaxInt(R));
        end;
        Observer.Expect('min:<>5', 'error:The filter expression "<>5" applied to the field Int in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('max:<>5', 'error:The filter expression "<>5" applied to the field Int in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('min:1|3', 'error:The filter expression "1|3" applied to the field Int in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('max:1|3', 'error:The filter expression "1|3" applied to the field Int in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('min:>2', '2');
        Observer.Expect('max:>2', 'error:The filter ">2" on the Int field in the LT P68 Flt table has no upper bound.|DB:Ok');
        Observer.Expect('min:<3', 'error:The filter "<3" on the Int field in the LT P68 Flt table has no lower bound.|DB:Ok');
        Observer.Expect('max:<3', '3');
        Observer.Expect('min:>=2', '2');
        Observer.Expect('max:>=2', 'error:The filter ">=2" on the Int field in the LT P68 Flt table has no upper bound.|DB:Ok');
        Observer.Expect('min:<=4', 'error:The filter "<=4" on the Int field in the LT P68 Flt table has no lower bound.|DB:Ok');
        Observer.Expect('max:<=4', '4');
        Observer.Expect('min:1..2|4..5', 'error:The filter expression "1..2|4..5" applied to the field Int in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('max:1..2|4..5', 'error:The filter expression "1..2|4..5" applied to the field Int in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('min:<2|>4', 'error:The filter expression "<2|>4" applied to the field Int in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('max:<2|>4', 'error:The filter expression "<2|>4" applied to the field Int in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Verify();
    end;

    [Test]
    procedure NonRangeFilters_Text_Date()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT P68 Flt";
    begin
        Seed(R);
        R.SetFilter(Txt, '<>T5');
        Observer.Observe('txt-ne-min', MinTxt(R));
        Observer.Observe('txt-ne-max', MaxTxt(R));
        R.SetFilter(Txt, 'T1|T3');
        Observer.Observe('txt-or-min', MinTxt(R));
        Observer.Observe('txt-or-max', MaxTxt(R));
        R.SetFilter(Txt, 'T*');
        Observer.Observe('txt-wild-min', MinTxt(R));
        Observer.Observe('txt-wild-max', MaxTxt(R));
        R.SetFilter(Dt, '>%1', DMY2Date(2, 1, 2024));
        Observer.Observe('dt-gt-min', MinDt(R));
        Observer.Observe('dt-gt-max', MaxDt(R));
        R.SetFilter(Dt, '%1|%2', DMY2Date(1, 1, 2024), DMY2Date(3, 1, 2024));
        Observer.Observe('dt-or-min', MinDt(R));
        Observer.Observe('dt-or-max', MaxDt(R));
        Observer.Expect('txt-ne-min', 'error:The filter expression "<>T5" applied to the field Txt in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('txt-ne-max', 'error:The filter expression "<>T5" applied to the field Txt in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('txt-or-min', 'error:The filter expression "T1|T3" applied to the field Txt in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('txt-or-max', 'error:The filter expression "T1|T3" applied to the field Txt in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('txt-wild-min', 'error:The filter "T*" on the Txt field in the LT P68 Flt table has no lower bound.|DB:Ok');
        Observer.Expect('txt-wild-max', 'error:The filter "T*" on the Txt field in the LT P68 Flt table has no upper bound.|DB:Ok');
        Observer.Expect('dt-gt-min', '2024-01-02');
        Observer.Expect('dt-gt-max', 'error:The filter ">01/02/24" on the Dt field in the LT P68 Flt table has no upper bound.|DB:Ok');
        Observer.Expect('dt-or-min', 'error:The filter expression "01/01/24|01/03/24" applied to the field Dt in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Expect('dt-or-max', 'error:The filter expression "01/01/24|01/03/24" applied to the field Dt in the LT P68 Flt table results in more than one range.|DB:NotIntervalFilter');
        Observer.Verify();
    end;

    [Test]
    procedure FilterOnOtherField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT P68 Flt";
    begin
        Seed(R);
        R.SetRange(Txt, 'T2');
        Observer.Observe('other-int-min', MinInt(R));
        Observer.Observe('other-int-max', MaxInt(R));
        R.Reset();
        R.SetFilter(Int, '');
        Observer.Observe('blank-filter-min', MinInt(R));
        Observer.Observe('blank-filter-max', MaxInt(R));
        R.SetRange(Int, 2, 4);
        R.SetRange(Int);
        Observer.Observe('cleared-min', MinInt(R));
        Observer.Observe('cleared-max', MaxInt(R));
        Observer.Expect('other-int-min', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('other-int-max', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('blank-filter-min', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('blank-filter-max', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('cleared-min', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Expect('cleared-max', 'error:Specify a filter for the Int field in the LT P68 Flt table.|DB:NoFilter');
        Observer.Verify();
    end;

    // The tests from here on were observed on BC 28.5 (W1, Docker on Linux); 27.5 and 29.0 are checked by the corpus CI matrix.
    // They read a list (`|`) of values, ranges and comparisons: BC sorts and joins the parts first, and one range left gives its bounds. More than one
    // raises the error with the joined list. The rule is the one of `upperlimit()`, described in "REC UpperLimit List Tests".
    // ALT Universal has a field of every type. 'more than one range: <list>' stands for the whole error text, checked in ListFailure, with its code.

    // Format 9 of a DateTime is UTC. This text is the time of the session, the one the test wrote.
    local procedure SessionTime(Value: DateTime): Text
    begin
        exit(Format(DT2Date(Value), 0, 9) + ' ' + Format(DT2Time(Value), 0, 9));
    end;

    [TryFunction]
    local procedure TryListBound(var Universal: Record "ALT Universal"; FieldNumber: Integer; Upper: Boolean; var Res: Text)
    begin
        case FieldNumber of
            Universal.FieldNo("Integer Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("Integer Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("Integer Field"), 0, 9);
            Universal.FieldNo("BigInteger Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("BigInteger Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("BigInteger Field"), 0, 9);
            Universal.FieldNo("Decimal Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("Decimal Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("Decimal Field"), 0, 9);
            Universal.FieldNo("Duration Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("Duration Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("Duration Field"), 0, 9);
            Universal.FieldNo("Date Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("Date Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("Date Field"), 0, 9);
            Universal.FieldNo("Time Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("Time Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("Time Field"), 0, 9);
            Universal.FieldNo("DateTime Field"):
                if Upper then
                    Res := SessionTime(Universal.GetRangeMax("DateTime Field"))
                else
                    Res := SessionTime(Universal.GetRangeMin("DateTime Field"));
            Universal.FieldNo("Code Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("Code Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("Code Field"), 0, 9);
            Universal.FieldNo("Text Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("Text Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("Text Field"), 0, 9);
            Universal.FieldNo("Option Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("Option Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("Option Field"), 0, 9);
            Universal.FieldNo("Status Field"):
                if Upper then
                    Res := Format(Universal.GetRangeMax("Status Field"), 0, 9)
                else
                    Res := Format(Universal.GetRangeMin("Status Field"), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryListBoundOfFieldRef(var Universal: Record "ALT Universal"; FieldNumber: Integer; Upper: Boolean; var Res: Text)
    var
        UniversalRef: RecordRef;
        Field: FieldRef;
        Bound: Variant;
    begin
        UniversalRef.GetTable(Universal);
        Field := UniversalRef.Field(FieldNumber);
        if Upper then
            Bound := Field.GetRangeMax()
        else
            Bound := Field.GetRangeMin();
        Res := Format(Bound, 0, 9);
    end;

    local procedure ListFailure(var Universal: Record "ALT Universal"; FieldNumber: Integer): Text
    var
        UniversalRef: RecordRef;
        ErrorText: Text;
        Beginning: Text;
        Ending: Text;
    begin
        ErrorText := GetLastErrorText();
        UniversalRef.GetTable(Universal);
        Beginning := 'The filter expression "';
        Ending := StrSubstNo('" applied to the field %1 in the ALT Universal table results in more than one range.', UniversalRef.Field(FieldNumber).Name());
        if (GetLastErrorCode() = 'DB:NotIntervalFilter') and ErrorText.StartsWith(Beginning) and ErrorText.EndsWith(Ending) then
            exit('more than one range: ' + CopyStr(ErrorText, StrLen(Beginning) + 1, StrLen(ErrorText) - StrLen(Beginning) - StrLen(Ending)));
        exit('error:' + ErrorText + '|' + GetLastErrorCode());
    end;

    local procedure ListBounds(var Universal: Record "ALT Universal"; FieldNumber: Integer): Text
    var
        Low: Text;
        High: Text;
    begin
        ClearLastError();
        if not TryListBound(Universal, FieldNumber, false, Low) then
            Low := ListFailure(Universal, FieldNumber);
        ClearLastError();
        if not TryListBound(Universal, FieldNumber, true, High) then
            High := ListFailure(Universal, FieldNumber);
        if Low = High then
            exit('both ' + Low);
        exit(Low + ' / ' + High);
    end;

    local procedure ListBoundsOfFieldRef(var Universal: Record "ALT Universal"; FieldNumber: Integer): Text
    var
        Low: Text;
        High: Text;
    begin
        ClearLastError();
        if not TryListBoundOfFieldRef(Universal, FieldNumber, false, Low) then
            Low := ListFailure(Universal, FieldNumber);
        ClearLastError();
        if not TryListBoundOfFieldRef(Universal, FieldNumber, true, High) then
            High := ListFailure(Universal, FieldNumber);
        if Low = High then
            exit('both ' + Low);
        exit(Low + ' / ' + High);
    end;

    local procedure IntegerList(FilterText: Text): Text
    var
        Universal: Record "ALT Universal";
    begin
        Universal.SetFilter("Integer Field", FilterText);
        exit(ListBounds(Universal, Universal.FieldNo("Integer Field")));
    end;

    local procedure IntegerListOfFieldRef(FilterText: Text): Text
    var
        Universal: Record "ALT Universal";
    begin
        Universal.SetFilter("Integer Field", FilterText);
        exit(ListBoundsOfFieldRef(Universal, Universal.FieldNo("Integer Field")));
    end;

    local procedure DecimalList(FilterText: Text): Text
    var
        Universal: Record "ALT Universal";
    begin
        Universal.SetFilter("Decimal Field", FilterText);
        exit(ListBounds(Universal, Universal.FieldNo("Decimal Field")));
    end;

    local procedure TextList(FilterText: Text): Text
    var
        Universal: Record "ALT Universal";
    begin
        Universal.SetFilter("Text Field", FilterText);
        exit(ListBounds(Universal, Universal.FieldNo("Text Field")));
    end;

    local procedure CodeList(FilterText: Text): Text
    var
        Universal: Record "ALT Universal";
    begin
        Universal.SetFilter("Code Field", FilterText);
        exit(ListBounds(Universal, Universal.FieldNo("Code Field")));
    end;

    local procedure Initialize()
    var
        Universal: Record "ALT Universal";
    begin
        Universal.DeleteAll();
    end;

    [Test]
    procedure GetRange_IntegerValues_SortedAndNeighborsJoined()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('2|3', IntegerList('2|3'));
        Observer.Observe('3|2', IntegerList('3|2'));
        Observer.Observe('2|4', IntegerList('2|4'));
        Observer.Observe('4|2', IntegerList('4|2'));
        Observer.Observe('3|3', IntegerList('3|3'));
        Observer.Observe('2|3|4', IntegerList('2|3|4'));
        Observer.Observe('4|2|3', IntegerList('4|2|3'));
        Observer.Observe('3|4|3', IntegerList('3|4|3'));
        Observer.Observe('2|4|6', IntegerList('2|4|6'));
        Observer.Observe('6|4|2', IntegerList('6|4|2'));
        Observer.Observe('6|2|4|3', IntegerList('6|2|4|3'));
        Observer.Observe('-1|0', IntegerList('-1|0'));
        Observer.Observe('0|-1|1', IntegerList('0|-1|1'));
        Observer.Observe('10|2', IntegerList('10|2'));
        Observer.Observe('03|3', IntegerList('03|3'));
        Observer.Observe('=3|4', IntegerList('=3|4'));
        Observer.Observe('(3|4)', IntegerList('(3|4)'));
        Observer.Expect('2|3', '2 / 3');
        Observer.Expect('3|2', '2 / 3');
        Observer.Expect('2|4', 'both more than one range: 2|4');
        Observer.Expect('4|2', 'both more than one range: 2|4');
        Observer.Expect('3|3', 'both 3');
        Observer.Expect('2|3|4', '2 / 4');
        Observer.Expect('4|2|3', '2 / 4');
        Observer.Expect('3|4|3', '3 / 4');
        Observer.Expect('2|4|6', 'both more than one range: 2|4|6');
        Observer.Expect('6|4|2', 'both more than one range: 2|4|6');
        Observer.Expect('6|2|4|3', 'both more than one range: 2..4|6');
        Observer.Expect('-1|0', '-1 / 0');
        Observer.Expect('0|-1|1', '-1 / 1');
        Observer.Expect('10|2', 'both more than one range: 2|10');
        Observer.Expect('03|3', 'both 3');
        Observer.Expect('=3|4', '3 / 4');
        Observer.Expect('(3|4)', '3 / 4');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerRanges_Joined()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('2..4|3', IntegerList('2..4|3'));
        Observer.Observe('3|2..4', IntegerList('3|2..4'));
        Observer.Observe('2..3|4', IntegerList('2..3|4'));
        Observer.Observe('2..3|5', IntegerList('2..3|5'));
        Observer.Observe('2..4|3..5', IntegerList('2..4|3..5'));
        Observer.Observe('3..5|2..4', IntegerList('3..5|2..4'));
        Observer.Observe('2..3|3..4', IntegerList('2..3|3..4'));
        Observer.Observe('2..3|4..5', IntegerList('2..3|4..5'));
        Observer.Observe('4..5|2', IntegerList('4..5|2'));
        Observer.Observe('2|4..5', IntegerList('2|4..5'));
        Observer.Observe('1..2|4..5|3', IntegerList('1..2|4..5|3'));
        Observer.Observe('6|2..3|4', IntegerList('6|2..3|4'));
        Observer.Observe('1..5|2|3', IntegerList('1..5|2|3'));
        Observer.Observe('3..3', IntegerList('3..3'));
        Observer.Observe('3..3|4', IntegerList('3..3|4'));
        Observer.Observe('3..3|5', IntegerList('3..3|5'));
        Observer.Observe('3|3..3', IntegerList('3|3..3'));
        Observer.Expect('2..4|3', '2 / 4');
        Observer.Expect('3|2..4', '2 / 4');
        Observer.Expect('2..3|4', '2 / 4');
        Observer.Expect('2..3|5', 'both more than one range: 2..3|5');
        Observer.Expect('2..4|3..5', '2 / 5');
        Observer.Expect('3..5|2..4', '2 / 5');
        Observer.Expect('2..3|3..4', '2 / 4');
        Observer.Expect('2..3|4..5', '2 / 5');
        Observer.Expect('4..5|2', 'both more than one range: 2|4..5');
        Observer.Expect('2|4..5', 'both more than one range: 2|4..5');
        Observer.Expect('1..2|4..5|3', '1 / 5');
        Observer.Expect('6|2..3|4', 'both more than one range: 2..4|6');
        Observer.Expect('1..5|2|3', '1 / 5');
        Observer.Expect('3..3', 'both 3');
        Observer.Expect('3..3|4', '3 / 4');
        Observer.Expect('3..3|5', 'both more than one range: 3|5');
        Observer.Expect('3|3..3', 'both 3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerOpenEnds_Joined()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('..3|4', IntegerList('..3|4'));
        Observer.Observe('..4|3', IntegerList('..4|3'));
        Observer.Observe('4|..3', IntegerList('4|..3'));
        Observer.Observe('..2|..3', IntegerList('..2|..3'));
        Observer.Observe('..3|5', IntegerList('..3|5'));
        Observer.Observe('3..|2', IntegerList('3..|2'));
        Observer.Observe('3|4..', IntegerList('3|4..'));
        Observer.Observe('2|4..', IntegerList('2|4..'));
        Observer.Observe('3..|5..', IntegerList('3..|5..'));
        Observer.Expect('..3|4', 'error:The filter "<=4" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('..4|3', 'error:The filter "<=4" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('4|..3', 'error:The filter "<=4" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('..2|..3', 'error:The filter "<=3" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('..3|5', 'both more than one range: <=3|5');
        Observer.Expect('3..|2', '2 / error:The filter ">=2" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('3|4..', '3 / error:The filter ">=3" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('2|4..', 'both more than one range: 2|>=4');
        Observer.Expect('3..|5..', '3 / error:The filter ">=3" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerWholeAxis_Joined()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('..3|3..', IntegerList('..3|3..'));
        Observer.Observe('..3|4..', IntegerList('..3|4..'));
        Observer.Observe('..2|4..', IntegerList('..2|4..'));
        Observer.Observe('<3|>=3', IntegerList('<3|>=3'));
        Observer.Observe('<=3|>3', IntegerList('<=3|>3'));
        Observer.Observe('<>3|3', IntegerList('<>3|3'));
        Observer.Observe('<>3|..3', IntegerList('<>3|..3'));
        Observer.Expect('..3|3..', 'error:The filter "==" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('..3|4..', 'error:The filter "==" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('..2|4..', 'both more than one range: <=2|>=4');
        Observer.Expect('<3|>=3', 'error:The filter "==" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<=3|>3', 'error:The filter "==" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|3', 'error:The filter "==" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|..3', 'error:The filter "==" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerComparisons_Joined()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('<3|3', IntegerList('<3|3'));
        Observer.Observe('<3|2', IntegerList('<3|2'));
        Observer.Observe('<3|4', IntegerList('<3|4'));
        Observer.Observe('<=3|4', IntegerList('<=3|4'));
        Observer.Observe('<=3|5', IntegerList('<=3|5'));
        Observer.Observe('>3|3', IntegerList('>3|3'));
        Observer.Observe('>=3|2', IntegerList('>=3|2'));
        Observer.Observe('>3|2', IntegerList('>3|2'));
        Observer.Observe('>3|5', IntegerList('>3|5'));
        Observer.Observe('<3|>3', IntegerList('<3|>3'));
        Observer.Observe('<3|>4', IntegerList('<3|>4'));
        Observer.Expect('<3|3', 'error:The filter "<=3" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('<3|2', 'error:The filter "<3" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('<3|4', 'both more than one range: <3|4');
        Observer.Expect('<=3|4', 'error:The filter "<=4" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('<=3|5', 'both more than one range: <=3|5');
        Observer.Expect('>3|3', '3 / error:The filter ">=3" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('>=3|2', '2 / error:The filter ">=2" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('>3|2', 'both more than one range: 2|>3');
        Observer.Expect('>3|5', '3 / error:The filter ">3" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <>3');
        Observer.Expect('<3|>4', 'both more than one range: <3|>4');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerNotEqual_Joined()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('<4|>3', IntegerList('<4|>3'));
        Observer.Observe('<>3|2', IntegerList('<>3|2'));
        Observer.Observe('<>3|<3', IntegerList('<>3|<3'));
        Observer.Observe('<>3|<>3', IntegerList('<>3|<>3'));
        Observer.Observe('<>3|<>4', IntegerList('<>3|<>4'));
        Observer.Observe('<>3|<>5', IntegerList('<>3|<>5'));
        Observer.Observe('<>3|4..5', IntegerList('<>3|4..5'));
        Observer.Expect('<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('<>3|2', 'both more than one range: <>3');
        Observer.Expect('<>3|<3', 'both more than one range: <>3');
        Observer.Expect('<>3|<>3', 'both more than one range: <>3');
        Observer.Expect('<>3|<>4', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|4..5', 'both more than one range: <>3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerReversedRange_KeptOrJoined()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('4..2', IntegerList('4..2'));
        Observer.Observe('4..2|4', IntegerList('4..2|4'));
        Observer.Observe('4|4..2', IntegerList('4|4..2'));
        Observer.Observe('4..2|3', IntegerList('4..2|3'));
        Observer.Observe('4..2|2', IntegerList('4..2|2'));
        Observer.Observe('2|4..2', IntegerList('2|4..2'));
        Observer.Observe('5..2|1', IntegerList('5..2|1'));
        Observer.Observe('5..2|6', IntegerList('5..2|6'));
        Observer.Observe('4..2|2..4', IntegerList('4..2|2..4'));
        Observer.Observe('4..2|5..6', IntegerList('4..2|5..6'));
        Observer.Observe('5..2|5..2', IntegerList('5..2|5..2'));
        Observer.Observe('4..3|4', IntegerList('4..3|4'));
        Observer.Observe('4..3|5', IntegerList('4..3|5'));
        Observer.Expect('4..2', '4 / 2');
        Observer.Expect('4..2|4', 'both more than one range: 4..2|4');
        Observer.Expect('4|4..2', 'both 4');
        Observer.Expect('4..2|3', 'both 3');
        Observer.Expect('4..2|2', 'both 2');
        Observer.Expect('2|4..2', 'both 2');
        Observer.Expect('5..2|1', 'both more than one range: 1|5..2');
        Observer.Expect('5..2|6', 'both more than one range: 5..2|6');
        Observer.Expect('4..2|2..4', '2 / 4');
        Observer.Expect('4..2|5..6', 'both more than one range: 4..2|5..6');
        Observer.Expect('5..2|5..2', '5 / 2');
        Observer.Expect('4..3|4', 'both 4');
        Observer.Expect('4..3|5', 'both more than one range: 4..3|5');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerReversedRangeAndOpenEnd_Joined()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('4..2|..3', IntegerList('4..2|..3'));
        Observer.Observe('4..2|3..', IntegerList('4..2|3..'));
        Observer.Observe('4..2|<3', IntegerList('4..2|<3'));
        Observer.Expect('4..2|..3', 'error:The filter "<=3" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('4..2|3..', '3 / error:The filter ">=3" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('4..2|<3', 'error:The filter "<3" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_ManyRanges_ErrorTextHasBrackets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('1|2|3', DecimalList('1|2|3'));
        Observer.Observe('1|2|3|4', DecimalList('1|2|3|4'));
        Observer.Observe('4|3|2|1', DecimalList('4|3|2|1'));
        Observer.Observe('1|2|3|4|5', DecimalList('1|2|3|4|5'));
        Observer.Observe('1|2|3|4|5|6', DecimalList('1|2|3|4|5|6'));
        Observer.Observe('1|2|3|4|5|6|7', DecimalList('1|2|3|4|5|6|7'));
        Observer.Observe('1|2|3|4|5|6|7|8', DecimalList('1|2|3|4|5|6|7|8'));
        Observer.Observe('1|2|3|4|5|6|7|8|9', DecimalList('1|2|3|4|5|6|7|8|9'));
        Observer.Observe('1|3|5|7', IntegerList('1|3|5|7'));
        Observer.Observe('..1|3|5..6|8..', IntegerList('..1|3|5..6|8..'));
        Observer.Expect('1|2|3', 'both more than one range: 1|2|3');
        Observer.Expect('1|2|3|4', 'both more than one range: 1|2|(3|4)');
        Observer.Expect('4|3|2|1', 'both more than one range: 1|2|(3|4)');
        Observer.Expect('1|2|3|4|5', 'both more than one range: 1|2|(3|4)|5');
        Observer.Expect('1|2|3|4|5|6', 'both more than one range: 1|2|(3|4)|(5|6)');
        Observer.Expect('1|2|3|4|5|6|7', 'both more than one range: 1|2|(3|4)|(5|6|7)');
        Observer.Expect('1|2|3|4|5|6|7|8', 'both more than one range: 1|2|(3|4)|(5|6|(7|8))');
        Observer.Expect('1|2|3|4|5|6|7|8|9', 'both more than one range: 1|2|(3|4)|(5|6|(7|8))|9');
        Observer.Expect('1|3|5|7', 'both more than one range: 1|3|(5|7)');
        Observer.Expect('..1|3|5..6|8..', 'both more than one range: <=1|3|(5..6|>=8)');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DecimalLists_NeighborsStaySeparate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('3|4', DecimalList('3|4'));
        Observer.Observe('4|3', DecimalList('4|3'));
        Observer.Observe('3|3', DecimalList('3|3'));
        Observer.Observe('3|3.00001', DecimalList('3|3.00001'));
        Observer.Observe('2.50|2.5', DecimalList('2.50|2.5'));
        Observer.Observe('2..4|3', DecimalList('2..4|3'));
        Observer.Observe('2..3|4', DecimalList('2..3|4'));
        Observer.Observe('2..3|3..4', DecimalList('2..3|3..4'));
        Observer.Observe('..3|4', DecimalList('..3|4'));
        Observer.Observe('..3|2', DecimalList('..3|2'));
        Observer.Observe('3..|2', DecimalList('3..|2'));
        Observer.Observe('3..|3', DecimalList('3..|3'));
        Observer.Observe('<3|3', DecimalList('<3|3'));
        Observer.Observe('<3|2', DecimalList('<3|2'));
        Observer.Observe('>3|3', DecimalList('>3|3'));
        Observer.Observe('<4|>3', DecimalList('<4|>3'));
        Observer.Observe('<>3|3', DecimalList('<>3|3'));
        Observer.Expect('3|4', 'both more than one range: 3|4');
        Observer.Expect('4|3', 'both more than one range: 3|4');
        Observer.Expect('3|3', 'both 3');
        Observer.Expect('3|3.00001', 'both more than one range: 3|3.00001');
        Observer.Expect('2.50|2.5', 'both 2.5');
        Observer.Expect('2..4|3', '2 / 4');
        Observer.Expect('2..3|4', 'both more than one range: 2..3|4');
        Observer.Expect('2..3|3..4', '2 / 4');
        Observer.Expect('..3|4', 'both more than one range: <=3|4');
        Observer.Expect('..3|2', 'error:The filter "<=3" on the Decimal Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('3..|2', 'both more than one range: 2|>=3');
        Observer.Expect('3..|3', '3 / error:The filter ">=3" on the Decimal Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|3', 'error:The filter "<=3" on the Decimal Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('<3|2', 'error:The filter "<3" on the Decimal Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('>3|3', '3 / error:The filter ">=3" on the Decimal Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<4|>3', 'error:The filter "==" on the Decimal Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Decimal Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|3', 'error:The filter "==" on the Decimal Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Decimal Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_BigIntegerLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("BigInteger Field", '%1|%2', 2, 3);
        Observer.Observe('2|3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1|%2', 3, 2);
        Observer.Observe('3|2', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1|%2', 4, 2);
        Observer.Observe('4|2', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1|%2', 3, 3);
        Observer.Observe('3|3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1|%2|%3', 4, 2, 3);
        Observer.Observe('4|2|3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1..%2|%3', 2, 4, 3);
        Observer.Observe('2..4|3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1..%2|%3', 2, 3, 4);
        Observer.Observe('2..3|4', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1..%2|%3..%4', 2, 4, 3, 5);
        Observer.Observe('2..4|3..5', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1..%2|%3', 2, 3, 6);
        Observer.Observe('2..3|6', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Observer.Expect('2|3', '2 / 3');
        Observer.Expect('3|2', '2 / 3');
        Observer.Expect('4|2', 'both more than one range: 2|4');
        Observer.Expect('3|3', 'both 3');
        Observer.Expect('4|2|3', '2 / 4');
        Observer.Expect('2..4|3', '2 / 4');
        Observer.Expect('2..3|4', '2 / 4');
        Observer.Expect('2..4|3..5', '2 / 5');
        Observer.Expect('2..3|6', 'both more than one range: 2..3|6');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_BigIntegerOpenLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("BigInteger Field", '..%1|%2', 3, 4);
        Observer.Observe('..3|4', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '..%1|%2', 4, 3);
        Observer.Observe('..4|3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1..|%2', 3, 2);
        Observer.Observe('3..|2', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '<%1|%2', 3, 3);
        Observer.Observe('<3|3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '<%1|%2', 3, 2);
        Observer.Observe('<3|2', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '>%1|%2', 3, 3);
        Observer.Observe('>3|3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '<%1|>%1', 3);
        Observer.Observe('<3|>3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '<%1|>%2', 4, 3);
        Observer.Observe('<4|>3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '<>%1|%1', 3);
        Observer.Observe('<>3|3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Observer.Expect('..3|4', 'error:The filter "<=4" on the BigInteger Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('..4|3', 'error:The filter "<=4" on the BigInteger Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('3..|2', '2 / error:The filter ">=2" on the BigInteger Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|3', 'error:The filter "<=3" on the BigInteger Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('<3|2', 'error:The filter "<3" on the BigInteger Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('>3|3', '3 / error:The filter ">=3" on the BigInteger Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <>3');
        Observer.Expect('<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('<>3|3', 'error:The filter "==" on the BigInteger Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the BigInteger Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_BigIntegerNotEqualAndReversedLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("BigInteger Field", '%1..%2|%3', 4, 2, 3);
        Observer.Observe('4..2|3', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '%1..%2|%3', 4, 2, 5);
        Observer.Observe('4..2|5', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '>=%1|%2', 3, 2);
        Observer.Observe('>=3|2', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '<=%1|%2', 3, 2);
        Observer.Observe('<=3|2', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '>%1|%2', 3, 4);
        Observer.Observe('>3|4', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '<>%1|%2', 3, 2);
        Observer.Observe('<>3|2', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '<>%1|<>%2', 3, 4);
        Observer.Observe('<>3|<>4', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Universal.SetFilter("BigInteger Field", '<>%1|<>%2', 3, 5);
        Observer.Observe('<>3|<>5', ListBounds(Universal, Universal.FieldNo("BigInteger Field")));
        Observer.Expect('4..2|3', 'both 3');
        Observer.Expect('4..2|5', 'both more than one range: 4..2|5');
        Observer.Expect('>=3|2', '2 / error:The filter ">=2" on the BigInteger Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<=3|2', 'error:The filter "<=3" on the BigInteger Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('>3|4', '3 / error:The filter ">3" on the BigInteger Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <>3');
        Observer.Expect('<>3|<>4', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the BigInteger Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the BigInteger Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DurationLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Duration Field", '%1|%2', 2, 3);
        Observer.Observe('2|3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1|%2', 3, 2);
        Observer.Observe('3|2', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1|%2', 4, 2);
        Observer.Observe('4|2', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1|%2', 3, 3);
        Observer.Observe('3|3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1|%2|%3', 4, 2, 3);
        Observer.Observe('4|2|3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1..%2|%3', 2, 4, 3);
        Observer.Observe('2..4|3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1..%2|%3', 2, 3, 4);
        Observer.Observe('2..3|4', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1..%2|%3..%4', 2, 4, 3, 5);
        Observer.Observe('2..4|3..5', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1..%2|%3', 2, 3, 6);
        Observer.Observe('2..3|6', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Observer.Expect('2|3', 'P0DT0H0M0.002S / P0DT0H0M0.003S');
        Observer.Expect('3|2', 'P0DT0H0M0.002S / P0DT0H0M0.003S');
        Observer.Expect('4|2', 'both more than one range: 2 milliseconds|4 milliseconds');
        Observer.Expect('3|3', 'both P0DT0H0M0.003S');
        Observer.Expect('4|2|3', 'P0DT0H0M0.002S / P0DT0H0M0.004S');
        Observer.Expect('2..4|3', 'P0DT0H0M0.002S / P0DT0H0M0.004S');
        Observer.Expect('2..3|4', 'P0DT0H0M0.002S / P0DT0H0M0.004S');
        Observer.Expect('2..4|3..5', 'P0DT0H0M0.002S / P0DT0H0M0.005S');
        Observer.Expect('2..3|6', 'both more than one range: 2 milliseconds..3 milliseconds|6 milliseconds');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DurationOpenLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Duration Field", '..%1|%2', 3, 4);
        Observer.Observe('..3|4', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '..%1|%2', 4, 3);
        Observer.Observe('..4|3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1..|%2', 3, 2);
        Observer.Observe('3..|2', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '<%1|%2', 3, 3);
        Observer.Observe('<3|3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '<%1|%2', 3, 2);
        Observer.Observe('<3|2', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '>%1|%2', 3, 3);
        Observer.Observe('>3|3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '<%1|>%1', 3);
        Observer.Observe('<3|>3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '<%1|>%2', 4, 3);
        Observer.Observe('<4|>3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '<>%1|%1', 3);
        Observer.Observe('<>3|3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Observer.Expect('..3|4', 'error:The filter "<=4 milliseconds" on the Duration Field field in the ALT Universal table has no lower bound.|DB:Ok / P0DT0H0M0.004S');
        Observer.Expect('..4|3', 'error:The filter "<=4 milliseconds" on the Duration Field field in the ALT Universal table has no lower bound.|DB:Ok / P0DT0H0M0.004S');
        Observer.Expect('3..|2', 'P0DT0H0M0.002S / error:The filter ">=2 milliseconds" on the Duration Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|3', 'error:The filter "<=3 milliseconds" on the Duration Field field in the ALT Universal table has no lower bound.|DB:Ok / P0DT0H0M0.003S');
        Observer.Expect('<3|2', 'error:The filter "<3 milliseconds" on the Duration Field field in the ALT Universal table has no lower bound.|DB:Ok / P0DT0H0M0.003S');
        Observer.Expect('>3|3', 'P0DT0H0M0.003S / error:The filter ">=3 milliseconds" on the Duration Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <>3 milliseconds');
        Observer.Expect('<4|>3', 'both more than one range: <4 milliseconds|>3 milliseconds');
        Observer.Expect('<>3|3', 'error:The filter "==" on the Duration Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Duration Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DurationNotEqualAndReversedLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Duration Field", '%1..%2|%3', 4, 2, 3);
        Observer.Observe('4..2|3', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '%1..%2|%3', 4, 2, 5);
        Observer.Observe('4..2|5', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '>=%1|%2', 3, 2);
        Observer.Observe('>=3|2', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '<=%1|%2', 3, 2);
        Observer.Observe('<=3|2', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '>%1|%2', 3, 4);
        Observer.Observe('>3|4', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '<>%1|%2', 3, 2);
        Observer.Observe('<>3|2', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '<>%1|<>%2', 3, 4);
        Observer.Observe('<>3|<>4', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Universal.SetFilter("Duration Field", '<>%1|<>%2', 3, 5);
        Observer.Observe('<>3|<>5', ListBounds(Universal, Universal.FieldNo("Duration Field")));
        Observer.Expect('4..2|3', 'both P0DT0H0M0.003S');
        Observer.Expect('4..2|5', 'both more than one range: 4 milliseconds..2 milliseconds|5 milliseconds');
        Observer.Expect('>=3|2', 'P0DT0H0M0.002S / error:The filter ">=2 milliseconds" on the Duration Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<=3|2', 'error:The filter "<=3 milliseconds" on the Duration Field field in the ALT Universal table has no lower bound.|DB:Ok / P0DT0H0M0.003S');
        Observer.Expect('>3|4', 'P0DT0H0M0.003S / error:The filter ">3 milliseconds" on the Duration Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <>3 milliseconds');
        Observer.Expect('<>3|<>4', 'both more than one range: <4 milliseconds|>3 milliseconds');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the Duration Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Duration Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DateLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Date Field", '%1|%2', DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('2|3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('3|2', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1|%2', DMY2Date(14, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('4|2', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1|%2', DMY2Date(13, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('3|3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1|%2|%3', DMY2Date(14, 1, 2026), DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('4|2|3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1..%2|%3', DMY2Date(12, 1, 2026), DMY2Date(14, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('2..4|3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1..%2|%3', DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026), DMY2Date(14, 1, 2026));
        Observer.Observe('2..3|4', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1..%2|%3..%4', DMY2Date(12, 1, 2026), DMY2Date(14, 1, 2026), DMY2Date(13, 1, 2026), DMY2Date(15, 1, 2026));
        Observer.Observe('2..4|3..5', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1..%2|%3', DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026), DMY2Date(16, 1, 2026));
        Observer.Observe('2..3|6', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Observer.Expect('2|3', 'both more than one range: 01/12/26|01/13/26');
        Observer.Expect('3|2', 'both more than one range: 01/12/26|01/13/26');
        Observer.Expect('4|2', 'both more than one range: 01/12/26|01/14/26');
        Observer.Expect('3|3', 'both 2026-01-13');
        Observer.Expect('4|2|3', 'both more than one range: 01/12/26|01/13/26|01/14/26');
        Observer.Expect('2..4|3', '2026-01-12 / 2026-01-14');
        Observer.Expect('2..3|4', 'both more than one range: 01/12/26..01/13/26|01/14/26');
        Observer.Expect('2..4|3..5', '2026-01-12 / 2026-01-15');
        Observer.Expect('2..3|6', 'both more than one range: 01/12/26..01/13/26|01/16/26');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DateOpenLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Date Field", '..%1|%2', DMY2Date(13, 1, 2026), DMY2Date(14, 1, 2026));
        Observer.Observe('..3|4', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '..%1|%2', DMY2Date(14, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('..4|3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1..|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('3..|2', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '<%1|%2', DMY2Date(13, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('<3|3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '<%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('<3|2', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '>%1|%2', DMY2Date(13, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('>3|3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '<%1|>%1', DMY2Date(13, 1, 2026));
        Observer.Observe('<3|>3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '<%1|>%2', DMY2Date(14, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('<4|>3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '<>%1|%1', DMY2Date(13, 1, 2026));
        Observer.Observe('<>3|3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Observer.Expect('..3|4', 'both more than one range: <=01/13/26|01/14/26');
        Observer.Expect('..4|3', 'error:The filter "<=01/14/26" on the Date Field field in the ALT Universal table has no lower bound.|DB:Ok / 2026-01-14');
        Observer.Expect('3..|2', 'both more than one range: 01/12/26|>=01/13/26');
        Observer.Expect('<3|3', 'error:The filter "<=01/13/26" on the Date Field field in the ALT Universal table has no lower bound.|DB:Ok / 2026-01-13');
        Observer.Expect('<3|2', 'error:The filter "<01/13/26" on the Date Field field in the ALT Universal table has no lower bound.|DB:Ok / 2026-01-13');
        Observer.Expect('>3|3', '2026-01-13 / error:The filter ">=01/13/26" on the Date Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <>01/13/26');
        Observer.Expect('<4|>3', 'error:The filter "==" on the Date Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Date Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|3', 'error:The filter "==" on the Date Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Date Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DateNotEqualAndReversedLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Date Field", '%1..%2|%3', DMY2Date(14, 1, 2026), DMY2Date(12, 1, 2026), DMY2Date(13, 1, 2026));
        Observer.Observe('4..2|3', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '%1..%2|%3', DMY2Date(14, 1, 2026), DMY2Date(12, 1, 2026), DMY2Date(15, 1, 2026));
        Observer.Observe('4..2|5', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '>=%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('>=3|2', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '<=%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('<=3|2', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '>%1|%2', DMY2Date(13, 1, 2026), DMY2Date(14, 1, 2026));
        Observer.Observe('>3|4', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '<>%1|%2', DMY2Date(13, 1, 2026), DMY2Date(12, 1, 2026));
        Observer.Observe('<>3|2', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '<>%1|<>%2', DMY2Date(13, 1, 2026), DMY2Date(14, 1, 2026));
        Observer.Observe('<>3|<>4', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Universal.SetFilter("Date Field", '<>%1|<>%2', DMY2Date(13, 1, 2026), DMY2Date(15, 1, 2026));
        Observer.Observe('<>3|<>5', ListBounds(Universal, Universal.FieldNo("Date Field")));
        Observer.Expect('4..2|3', 'both 2026-01-13');
        Observer.Expect('4..2|5', 'both more than one range: 01/14/26..01/12/26|01/15/26');
        Observer.Expect('>=3|2', 'both more than one range: 01/12/26|>=01/13/26');
        Observer.Expect('<=3|2', 'error:The filter "<=01/13/26" on the Date Field field in the ALT Universal table has no lower bound.|DB:Ok / 2026-01-13');
        Observer.Expect('>3|4', '2026-01-13 / error:The filter ">01/13/26" on the Date Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <>01/13/26');
        Observer.Expect('<>3|<>4', 'error:The filter "==" on the Date Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Date Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the Date Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Date Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TimeLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Time Field", '%1|%2', 080000T + 2000, 080000T + 3000);
        Observer.Observe('2|3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('3|2', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1|%2', 080000T + 4000, 080000T + 2000);
        Observer.Observe('4|2', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1|%2', 080000T + 3000, 080000T + 3000);
        Observer.Observe('3|3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1|%2|%3', 080000T + 4000, 080000T + 2000, 080000T + 3000);
        Observer.Observe('4|2|3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1..%2|%3', 080000T + 2000, 080000T + 4000, 080000T + 3000);
        Observer.Observe('2..4|3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1..%2|%3', 080000T + 2000, 080000T + 3000, 080000T + 4000);
        Observer.Observe('2..3|4', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1..%2|%3..%4', 080000T + 2000, 080000T + 4000, 080000T + 3000, 080000T + 5000);
        Observer.Observe('2..4|3..5', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1..%2|%3', 080000T + 2000, 080000T + 3000, 080000T + 6000);
        Observer.Observe('2..3|6', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Observer.Expect('2|3', 'both more than one range:  8:00:02 AM| 8:00:03 AM');
        Observer.Expect('3|2', 'both more than one range:  8:00:02 AM| 8:00:03 AM');
        Observer.Expect('4|2', 'both more than one range:  8:00:02 AM| 8:00:04 AM');
        Observer.Expect('3|3', 'both 08:00:03');
        Observer.Expect('4|2|3', 'both more than one range:  8:00:02 AM| 8:00:03 AM| 8:00:04 AM');
        Observer.Expect('2..4|3', '08:00:02 / 08:00:04');
        Observer.Expect('2..3|4', 'both more than one range:  8:00:02 AM.. 8:00:03 AM| 8:00:04 AM');
        Observer.Expect('2..4|3..5', '08:00:02 / 08:00:05');
        Observer.Expect('2..3|6', 'both more than one range:  8:00:02 AM.. 8:00:03 AM| 8:00:06 AM');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TimeOpenLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Time Field", '..%1|%2', 080000T + 3000, 080000T + 4000);
        Observer.Observe('..3|4', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '..%1|%2', 080000T + 4000, 080000T + 3000);
        Observer.Observe('..4|3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1..|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('3..|2', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '<%1|%2', 080000T + 3000, 080000T + 3000);
        Observer.Observe('<3|3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '<%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('<3|2', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '>%1|%2', 080000T + 3000, 080000T + 3000);
        Observer.Observe('>3|3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '<%1|>%1', 080000T + 3000);
        Observer.Observe('<3|>3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '<%1|>%2', 080000T + 4000, 080000T + 3000);
        Observer.Observe('<4|>3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '<>%1|%1', 080000T + 3000);
        Observer.Observe('<>3|3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Observer.Expect('..3|4', 'both more than one range: <= 8:00:03 AM| 8:00:04 AM');
        Observer.Expect('..4|3', 'error:The filter "<= 8:00:04 AM" on the Time Field field in the ALT Universal table has no lower bound.|DB:Ok / 08:00:04');
        Observer.Expect('3..|2', 'both more than one range:  8:00:02 AM|>= 8:00:03 AM');
        Observer.Expect('<3|3', 'error:The filter "<= 8:00:03 AM" on the Time Field field in the ALT Universal table has no lower bound.|DB:Ok / 08:00:03');
        Observer.Expect('<3|2', 'error:The filter "< 8:00:03 AM" on the Time Field field in the ALT Universal table has no lower bound.|DB:Ok / 08:00:03');
        Observer.Expect('>3|3', '08:00:03 / error:The filter ">= 8:00:03 AM" on the Time Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <> 8:00:03 AM');
        Observer.Expect('<4|>3', 'error:The filter "==" on the Time Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Time Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|3', 'error:The filter "==" on the Time Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Time Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TimeNotEqualAndReversedLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Time Field", '%1..%2|%3', 080000T + 4000, 080000T + 2000, 080000T + 3000);
        Observer.Observe('4..2|3', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '%1..%2|%3', 080000T + 4000, 080000T + 2000, 080000T + 5000);
        Observer.Observe('4..2|5', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '>=%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('>=3|2', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '<=%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('<=3|2', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '>%1|%2', 080000T + 3000, 080000T + 4000);
        Observer.Observe('>3|4', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '<>%1|%2', 080000T + 3000, 080000T + 2000);
        Observer.Observe('<>3|2', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '<>%1|<>%2', 080000T + 3000, 080000T + 4000);
        Observer.Observe('<>3|<>4', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Universal.SetFilter("Time Field", '<>%1|<>%2', 080000T + 3000, 080000T + 5000);
        Observer.Observe('<>3|<>5', ListBounds(Universal, Universal.FieldNo("Time Field")));
        Observer.Expect('4..2|3', 'both 08:00:03');
        Observer.Expect('4..2|5', 'both more than one range:  8:00:04 AM.. 8:00:02 AM| 8:00:05 AM');
        Observer.Expect('>=3|2', 'both more than one range:  8:00:02 AM|>= 8:00:03 AM');
        Observer.Expect('<=3|2', 'error:The filter "<= 8:00:03 AM" on the Time Field field in the ALT Universal table has no lower bound.|DB:Ok / 08:00:03');
        Observer.Expect('>3|4', '08:00:03 / error:The filter "> 8:00:03 AM" on the Time Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <> 8:00:03 AM');
        Observer.Expect('<>3|<>4', 'error:The filter "==" on the Time Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Time Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the Time Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Time Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DateTimeLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("DateTime Field", '%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('2|3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('3|2', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('4|2', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('3|3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1|%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('4|2|3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('2..4|3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000));
        Observer.Observe('2..3|4', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1..%2|%3..%4', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 5000));
        Observer.Observe('2..4|3..5', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 6000));
        Observer.Observe('2..3|6', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Observer.Expect('2|3', 'both more than one range: 01/10/26 08:00:02 AM|01/10/26 08:00:03 AM');
        Observer.Expect('3|2', 'both more than one range: 01/10/26 08:00:02 AM|01/10/26 08:00:03 AM');
        Observer.Expect('4|2', 'both more than one range: 01/10/26 08:00:02 AM|01/10/26 08:00:04 AM');
        Observer.Expect('3|3', 'both 2026-01-10 08:00:03');
        Observer.Expect('4|2|3', 'both more than one range: 01/10/26 08:00:02 AM|01/10/26 08:00:03 AM|01/10/26 08:00:04 AM');
        Observer.Expect('2..4|3', '2026-01-10 08:00:02 / 2026-01-10 08:00:04');
        Observer.Expect('2..3|4', 'both more than one range: 01/10/26 08:00:02 AM..01/10/26 08:00:03 AM|01/10/26 08:00:04 AM');
        Observer.Expect('2..4|3..5', '2026-01-10 08:00:02 / 2026-01-10 08:00:05');
        Observer.Expect('2..3|6', 'both more than one range: 01/10/26 08:00:02 AM..01/10/26 08:00:03 AM|01/10/26 08:00:06 AM');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DateTimeOpenLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("DateTime Field", '..%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000));
        Observer.Observe('..3|4', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '..%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('..4|3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1..|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('3..|2', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '<%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('<3|3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '<%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('<3|2', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '>%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('>3|3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '<%1|>%1', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('<3|>3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '<%1|>%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('<4|>3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '<>%1|%1', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('<>3|3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Observer.Expect('..3|4', 'both more than one range: <=01/10/26 08:00:03 AM|01/10/26 08:00:04 AM');
        Observer.Expect('..4|3', 'error:The filter "<=01/10/26 08:00:04 AM" on the DateTime Field field in the ALT Universal table has no lower bound.|DB:Ok / 2026-01-10 08:00:04');
        Observer.Expect('3..|2', 'both more than one range: 01/10/26 08:00:02 AM|>=01/10/26 08:00:03 AM');
        Observer.Expect('<3|3', 'error:The filter "<=01/10/26 08:00:03 AM" on the DateTime Field field in the ALT Universal table has no lower bound.|DB:Ok / 2026-01-10 08:00:03');
        Observer.Expect('<3|2', 'error:The filter "<01/10/26 08:00:03 AM" on the DateTime Field field in the ALT Universal table has no lower bound.|DB:Ok / 2026-01-10 08:00:03');
        Observer.Expect('>3|3', '2026-01-10 08:00:03 / error:The filter ">=01/10/26 08:00:03 AM" on the DateTime Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <>01/10/26 08:00:03 AM');
        Observer.Expect('<4|>3', 'error:The filter "==" on the DateTime Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the DateTime Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|3', 'error:The filter "==" on the DateTime Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the DateTime Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DateTimeNotEqualAndReversedLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("DateTime Field", '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000));
        Observer.Observe('4..2|3', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '%1..%2|%3', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 5000));
        Observer.Observe('4..2|5', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '>=%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('>=3|2', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '<=%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('<=3|2', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '>%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000));
        Observer.Observe('>3|4', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '<>%1|%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 2000));
        Observer.Observe('<>3|2', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '<>%1|<>%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 4000));
        Observer.Observe('<>3|<>4', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Universal.SetFilter("DateTime Field", '<>%1|<>%2', CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 3000), CreateDateTime(DMY2Date(10, 1, 2026), 080000T + 5000));
        Observer.Observe('<>3|<>5', ListBounds(Universal, Universal.FieldNo("DateTime Field")));
        Observer.Expect('4..2|3', 'both 2026-01-10 08:00:03');
        Observer.Expect('4..2|5', 'both more than one range: 01/10/26 08:00:04 AM..01/10/26 08:00:02 AM|01/10/26 08:00:05 AM');
        Observer.Expect('>=3|2', 'both more than one range: 01/10/26 08:00:02 AM|>=01/10/26 08:00:03 AM');
        Observer.Expect('<=3|2', 'error:The filter "<=01/10/26 08:00:03 AM" on the DateTime Field field in the ALT Universal table has no lower bound.|DB:Ok / 2026-01-10 08:00:03');
        Observer.Expect('>3|4', '2026-01-10 08:00:03 / error:The filter ">01/10/26 08:00:03 AM" on the DateTime Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <>01/10/26 08:00:03 AM');
        Observer.Expect('<>3|<>4', 'error:The filter "==" on the DateTime Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the DateTime Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the DateTime Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the DateTime Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodeLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Code Field", '%1|%2', 'A2', 'A3');
        Observer.Observe('2|3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1|%2', 'A3', 'A2');
        Observer.Observe('3|2', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1|%2', 'A4', 'A2');
        Observer.Observe('4|2', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1|%2', 'A3', 'A3');
        Observer.Observe('3|3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1|%2|%3', 'A4', 'A2', 'A3');
        Observer.Observe('4|2|3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1..%2|%3', 'A2', 'A4', 'A3');
        Observer.Observe('2..4|3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1..%2|%3', 'A2', 'A3', 'A4');
        Observer.Observe('2..3|4', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1..%2|%3..%4', 'A2', 'A4', 'A3', 'A5');
        Observer.Observe('2..4|3..5', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1..%2|%3', 'A2', 'A3', 'A6');
        Observer.Observe('2..3|6', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Observer.Expect('2|3', 'both more than one range: A2|A3');
        Observer.Expect('3|2', 'both more than one range: A2|A3');
        Observer.Expect('4|2', 'both more than one range: A2|A4');
        Observer.Expect('3|3', 'both A3');
        Observer.Expect('4|2|3', 'both more than one range: A2|A3|A4');
        Observer.Expect('2..4|3', 'A2 / A4');
        Observer.Expect('2..3|4', 'both more than one range: A2..A3|A4');
        Observer.Expect('2..4|3..5', 'A2 / A5');
        Observer.Expect('2..3|6', 'both more than one range: A2..A3|A6');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodeOpenLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Code Field", '..%1|%2', 'A3', 'A4');
        Observer.Observe('..3|4', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '..%1|%2', 'A4', 'A3');
        Observer.Observe('..4|3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1..|%2', 'A3', 'A2');
        Observer.Observe('3..|2', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '<%1|%2', 'A3', 'A3');
        Observer.Observe('<3|3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '<%1|%2', 'A3', 'A2');
        Observer.Observe('<3|2', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '>%1|%2', 'A3', 'A3');
        Observer.Observe('>3|3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '<%1|>%1', 'A3');
        Observer.Observe('<3|>3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '<%1|>%2', 'A4', 'A3');
        Observer.Observe('<4|>3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '<>%1|%1', 'A3');
        Observer.Observe('<>3|3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Observer.Expect('..3|4', 'both more than one range: <=A3|A4');
        Observer.Expect('..4|3', 'error:The filter "<=A4" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / A4');
        Observer.Expect('3..|2', 'both more than one range: A2|>=A3');
        Observer.Expect('<3|3', 'error:The filter "<=A3" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / A3');
        Observer.Expect('<3|2', 'error:The filter "<A3" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / A3');
        Observer.Expect('>3|3', 'A3 / error:The filter ">=A3" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <>A3');
        Observer.Expect('<4|>3', 'error:The filter "==" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|3', 'error:The filter "==" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodeNotEqualAndReversedLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Code Field", '%1..%2|%3', 'A4', 'A2', 'A3');
        Observer.Observe('4..2|3', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '%1..%2|%3', 'A4', 'A2', 'A5');
        Observer.Observe('4..2|5', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '>=%1|%2', 'A3', 'A2');
        Observer.Observe('>=3|2', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '<=%1|%2', 'A3', 'A2');
        Observer.Observe('<=3|2', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '>%1|%2', 'A3', 'A4');
        Observer.Observe('>3|4', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '<>%1|%2', 'A3', 'A2');
        Observer.Observe('<>3|2', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '<>%1|<>%2', 'A3', 'A4');
        Observer.Observe('<>3|<>4', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Universal.SetFilter("Code Field", '<>%1|<>%2', 'A3', 'A5');
        Observer.Observe('<>3|<>5', ListBounds(Universal, Universal.FieldNo("Code Field")));
        Observer.Expect('4..2|3', 'both A3');
        Observer.Expect('4..2|5', 'both more than one range: A4..A2|A5');
        Observer.Expect('>=3|2', 'both more than one range: A2|>=A3');
        Observer.Expect('<=3|2', 'error:The filter "<=A3" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / A3');
        Observer.Expect('>3|4', 'A3 / error:The filter ">A3" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <>A3');
        Observer.Expect('<>3|<>4', 'error:The filter "==" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Text Field", '%1|%2', 'bx', 'cx');
        Observer.Observe('2|3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1|%2', 'cx', 'bx');
        Observer.Observe('3|2', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1|%2', 'dx', 'bx');
        Observer.Observe('4|2', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1|%2', 'cx', 'cx');
        Observer.Observe('3|3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1|%2|%3', 'dx', 'bx', 'cx');
        Observer.Observe('4|2|3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1..%2|%3', 'bx', 'dx', 'cx');
        Observer.Observe('2..4|3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1..%2|%3', 'bx', 'cx', 'dx');
        Observer.Observe('2..3|4', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1..%2|%3..%4', 'bx', 'dx', 'cx', 'ex');
        Observer.Observe('2..4|3..5', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1..%2|%3', 'bx', 'cx', 'fx');
        Observer.Observe('2..3|6', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Observer.Expect('2|3', 'both more than one range: bx|cx');
        Observer.Expect('3|2', 'both more than one range: bx|cx');
        Observer.Expect('4|2', 'both more than one range: bx|dx');
        Observer.Expect('3|3', 'both cx');
        Observer.Expect('4|2|3', 'both more than one range: bx|cx|dx');
        Observer.Expect('2..4|3', 'bx / dx');
        Observer.Expect('2..3|4', 'both more than one range: bx..cx|dx');
        Observer.Expect('2..4|3..5', 'bx / ex');
        Observer.Expect('2..3|6', 'both more than one range: bx..cx|fx');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextOpenLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Text Field", '..%1|%2', 'cx', 'dx');
        Observer.Observe('..3|4', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '..%1|%2', 'dx', 'cx');
        Observer.Observe('..4|3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1..|%2', 'cx', 'bx');
        Observer.Observe('3..|2', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '<%1|%2', 'cx', 'cx');
        Observer.Observe('<3|3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '<%1|%2', 'cx', 'bx');
        Observer.Observe('<3|2', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '>%1|%2', 'cx', 'cx');
        Observer.Observe('>3|3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '<%1|>%1', 'cx');
        Observer.Observe('<3|>3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '<%1|>%2', 'dx', 'cx');
        Observer.Observe('<4|>3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '<>%1|%1', 'cx');
        Observer.Observe('<>3|3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Observer.Expect('..3|4', 'both more than one range: <=cx|dx');
        Observer.Expect('..4|3', 'error:The filter "<=dx" on the Text Field field in the ALT Universal table has no lower bound.|DB:Ok / dx');
        Observer.Expect('3..|2', 'both more than one range: bx|>=cx');
        Observer.Expect('<3|3', 'error:The filter "<=cx" on the Text Field field in the ALT Universal table has no lower bound.|DB:Ok / cx');
        Observer.Expect('<3|2', 'error:The filter "<cx" on the Text Field field in the ALT Universal table has no lower bound.|DB:Ok / cx');
        Observer.Expect('>3|3', 'cx / error:The filter ">=cx" on the Text Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <>cx');
        Observer.Expect('<4|>3', 'error:The filter "==" on the Text Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Text Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|3', 'error:The filter "==" on the Text Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Text Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextNotEqualAndReversedLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Text Field", '%1..%2|%3', 'dx', 'bx', 'cx');
        Observer.Observe('4..2|3', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '%1..%2|%3', 'dx', 'bx', 'ex');
        Observer.Observe('4..2|5', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '>=%1|%2', 'cx', 'bx');
        Observer.Observe('>=3|2', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '<=%1|%2', 'cx', 'bx');
        Observer.Observe('<=3|2', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '>%1|%2', 'cx', 'dx');
        Observer.Observe('>3|4', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '<>%1|%2', 'cx', 'bx');
        Observer.Observe('<>3|2', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '<>%1|<>%2', 'cx', 'dx');
        Observer.Observe('<>3|<>4', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Universal.SetFilter("Text Field", '<>%1|<>%2', 'cx', 'ex');
        Observer.Observe('<>3|<>5', ListBounds(Universal, Universal.FieldNo("Text Field")));
        Observer.Expect('4..2|3', 'both cx');
        Observer.Expect('4..2|5', 'both more than one range: dx..bx|ex');
        Observer.Expect('>=3|2', 'both more than one range: bx|>=cx');
        Observer.Expect('<=3|2', 'error:The filter "<=cx" on the Text Field field in the ALT Universal table has no lower bound.|DB:Ok / cx');
        Observer.Expect('>3|4', 'cx / error:The filter ">cx" on the Text Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <>cx');
        Observer.Expect('<>3|<>4', 'error:The filter "==" on the Text Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Text Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the Text Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Text Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_OptionLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Option Field", '%1|%2', 2, 3);
        Observer.Observe('2|3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1|%2', 3, 2);
        Observer.Observe('3|2', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1|%2', 4, 2);
        Observer.Observe('4|2', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1|%2', 3, 3);
        Observer.Observe('3|3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1|%2|%3', 4, 2, 3);
        Observer.Observe('4|2|3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1..%2|%3', 2, 4, 3);
        Observer.Observe('2..4|3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1..%2|%3', 2, 3, 4);
        Observer.Observe('2..3|4', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1..%2|%3..%4', 2, 4, 3, 5);
        Observer.Observe('2..4|3..5', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1..%2|%3', 2, 3, 6);
        Observer.Observe('2..3|6', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Observer.Expect('2|3', '2 / 3');
        Observer.Expect('3|2', '2 / 3');
        Observer.Expect('4|2', 'both more than one range: Active|4');
        Observer.Expect('3|3', 'both 3');
        Observer.Expect('4|2|3', '2 / 4');
        Observer.Expect('2..4|3', '2 / 4');
        Observer.Expect('2..3|4', '2 / 4');
        Observer.Expect('2..4|3..5', '2 / 5');
        Observer.Expect('2..3|6', 'both more than one range: Active..Closed|6');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_OptionOpenLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Option Field", '..%1|%2', 3, 4);
        Observer.Observe('..3|4', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '..%1|%2', 4, 3);
        Observer.Observe('..4|3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1..|%2', 3, 2);
        Observer.Observe('3..|2', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '<%1|%2', 3, 3);
        Observer.Observe('<3|3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '<%1|%2', 3, 2);
        Observer.Observe('<3|2', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '>%1|%2', 3, 3);
        Observer.Observe('>3|3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '<%1|>%1', 3);
        Observer.Observe('<3|>3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '<%1|>%2', 4, 3);
        Observer.Observe('<4|>3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '<>%1|%1', 3);
        Observer.Observe('<>3|3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Observer.Expect('..3|4', 'error:The filter "<=4" on the Option Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('..4|3', 'error:The filter "<=4" on the Option Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('3..|2', '2 / error:The filter ">=Active" on the Option Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|3', 'error:The filter "<=Closed" on the Option Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('<3|2', 'error:The filter "<Closed" on the Option Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('>3|3', '3 / error:The filter ">=Closed" on the Option Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <>Closed');
        Observer.Expect('<4|>3', 'both more than one range: <4|>Closed');
        Observer.Expect('<>3|3', 'error:The filter "==" on the Option Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Option Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_OptionNotEqualAndReversedLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Option Field", '%1..%2|%3', 4, 2, 3);
        Observer.Observe('4..2|3', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '%1..%2|%3', 4, 2, 5);
        Observer.Observe('4..2|5', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '>=%1|%2', 3, 2);
        Observer.Observe('>=3|2', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '<=%1|%2', 3, 2);
        Observer.Observe('<=3|2', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '>%1|%2', 3, 4);
        Observer.Observe('>3|4', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '<>%1|%2', 3, 2);
        Observer.Observe('<>3|2', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '<>%1|<>%2', 3, 4);
        Observer.Observe('<>3|<>4', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Universal.SetFilter("Option Field", '<>%1|<>%2', 3, 5);
        Observer.Observe('<>3|<>5', ListBounds(Universal, Universal.FieldNo("Option Field")));
        Observer.Expect('4..2|3', 'both 3');
        Observer.Expect('4..2|5', 'both more than one range: 4..Active|5');
        Observer.Expect('>=3|2', '2 / error:The filter ">=Active" on the Option Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<=3|2', 'error:The filter "<=Closed" on the Option Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('>3|4', '3 / error:The filter ">Closed" on the Option Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <>Closed');
        Observer.Expect('<>3|<>4', 'both more than one range: <4|>Closed');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the Option Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Option Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_StatusLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Status Field", '%1|%2', 2, 3);
        Observer.Observe('2|3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1|%2', 3, 2);
        Observer.Observe('3|2', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1|%2', 4, 2);
        Observer.Observe('4|2', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1|%2', 3, 3);
        Observer.Observe('3|3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1|%2|%3', 4, 2, 3);
        Observer.Observe('4|2|3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1..%2|%3', 2, 4, 3);
        Observer.Observe('2..4|3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1..%2|%3', 2, 3, 4);
        Observer.Observe('2..3|4', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1..%2|%3..%4', 2, 4, 3, 5);
        Observer.Observe('2..4|3..5', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1..%2|%3', 2, 3, 6);
        Observer.Observe('2..3|6', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Observer.Expect('2|3', '2 / 3');
        Observer.Expect('3|2', '2 / 3');
        Observer.Expect('4|2', 'both more than one range: Active|Archived');
        Observer.Expect('3|3', 'both 3');
        Observer.Expect('4|2|3', '2 / 4');
        Observer.Expect('2..4|3', '2 / 4');
        Observer.Expect('2..3|4', '2 / 4');
        Observer.Expect('2..4|3..5', '2 / 5');
        Observer.Expect('2..3|6', 'both more than one range: Active..Closed|6');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_StatusOpenLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Status Field", '..%1|%2', 3, 4);
        Observer.Observe('..3|4', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '..%1|%2', 4, 3);
        Observer.Observe('..4|3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1..|%2', 3, 2);
        Observer.Observe('3..|2', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '<%1|%2', 3, 3);
        Observer.Observe('<3|3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '<%1|%2', 3, 2);
        Observer.Observe('<3|2', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '>%1|%2', 3, 3);
        Observer.Observe('>3|3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '<%1|>%1', 3);
        Observer.Observe('<3|>3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '<%1|>%2', 4, 3);
        Observer.Observe('<4|>3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '<>%1|%1', 3);
        Observer.Observe('<>3|3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Observer.Expect('..3|4', 'error:The filter "<=Archived" on the Status Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('..4|3', 'error:The filter "<=Archived" on the Status Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('3..|2', '2 / error:The filter ">=Active" on the Status Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|3', 'error:The filter "<=Closed" on the Status Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('<3|2', 'error:The filter "<Closed" on the Status Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('>3|3', '3 / error:The filter ">=Closed" on the Status Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<3|>3', 'both more than one range: <>Closed');
        Observer.Expect('<4|>3', 'both more than one range: <Archived|>Closed');
        Observer.Expect('<>3|3', 'error:The filter "==" on the Status Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Status Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_StatusNotEqualAndReversedLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Status Field", '%1..%2|%3', 4, 2, 3);
        Observer.Observe('4..2|3', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '%1..%2|%3', 4, 2, 5);
        Observer.Observe('4..2|5', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '>=%1|%2', 3, 2);
        Observer.Observe('>=3|2', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '<=%1|%2', 3, 2);
        Observer.Observe('<=3|2', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '>%1|%2', 3, 4);
        Observer.Observe('>3|4', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '<>%1|%2', 3, 2);
        Observer.Observe('<>3|2', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '<>%1|<>%2', 3, 4);
        Observer.Observe('<>3|<>4', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Universal.SetFilter("Status Field", '<>%1|<>%2', 3, 5);
        Observer.Observe('<>3|<>5', ListBounds(Universal, Universal.FieldNo("Status Field")));
        Observer.Expect('4..2|3', 'both 3');
        Observer.Expect('4..2|5', 'both more than one range: Archived..Active|5');
        Observer.Expect('>=3|2', '2 / error:The filter ">=Active" on the Status Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<=3|2', 'error:The filter "<=Closed" on the Status Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('>3|4', '3 / error:The filter ">Closed" on the Status Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <>Closed');
        Observer.Expect('<>3|<>4', 'both more than one range: <Archived|>Closed');
        Observer.Expect('<>3|<>5', 'error:The filter "==" on the Status Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "==" on the Status Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextLists_CaseAndOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('ax|AX', TextList('ax|AX'));
        Observer.Observe('AX|ax', TextList('AX|ax'));
        Observer.Observe('cx|cx', TextList('cx|cx'));
        Observer.Observe('bx|AX', TextList('bx|AX'));
        Observer.Observe('ax..cx|BX', TextList('ax..cx|BX'));
        Observer.Observe('ax..cx|CX', TextList('ax..cx|CX'));
        Observer.Observe('cx|ax..CX', TextList('cx|ax..CX'));
        Observer.Observe('10|9', TextList('10|9'));
        Observer.Observe('''''|cx', TextList('''''|cx'));
        Observer.Observe('cx|''''', TextList('cx|'''''));
        Observer.Observe('a-x|ax', TextList('a-x|ax'));
        Observer.Observe('ax|a-x', TextList('ax|a-x'));
        Observer.Observe('ä|b', TextList('ä|b'));
        Observer.Expect('ax|AX', 'both more than one range: ax|AX');
        Observer.Expect('AX|ax', 'both more than one range: ax|AX');
        Observer.Expect('cx|cx', 'both cx');
        Observer.Expect('bx|AX', 'both more than one range: AX|bx');
        Observer.Expect('ax..cx|BX', 'ax / cx');
        Observer.Expect('ax..cx|CX', 'both more than one range: ax..cx|CX');
        Observer.Expect('cx|ax..CX', 'ax / CX');
        Observer.Expect('10|9', 'both more than one range: 10|9');
        Observer.Expect('''''|cx', 'both more than one range: ''''|cx');
        Observer.Expect('cx|''''', 'both more than one range: ''''|cx');
        Observer.Expect('a-x|ax', 'both more than one range: ax|a-x');
        Observer.Expect('ax|a-x', 'both more than one range: ax|a-x');
        Observer.Expect('ä|b', 'both more than one range: ä|b');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodeLists_CaseAndOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('a3|A3', CodeList('a3|A3'));
        Observer.Observe('A4|a2', CodeList('A4|a2'));
        Observer.Observe('10|9', CodeList('10|9'));
        Observer.Observe('9|10', CodeList('9|10'));
        Observer.Observe('1..9|10', CodeList('1..9|10'));
        Observer.Observe('1..10|9', CodeList('1..10|9'));
        Observer.Observe('''''|A3', CodeList('''''|A3'));
        Observer.Observe('A3|''''', CodeList('A3|'''''));
        Observer.Observe('A-1|A1', CodeList('A-1|A1'));
        Observer.Observe('AA|A', CodeList('AA|A'));
        Observer.Observe('A B|AB', CodeList('A B|AB'));
        Observer.Observe('Ä|B', CodeList('Ä|B'));
        Observer.Expect('a3|A3', 'both A3');
        Observer.Expect('A4|a2', 'both more than one range: A2|A4');
        Observer.Expect('10|9', 'both more than one range: 10|9');
        Observer.Expect('9|10', 'both more than one range: 10|9');
        Observer.Expect('1..9|10', '1 / 9');
        Observer.Expect('1..10|9', 'both more than one range: 1..10|9');
        Observer.Expect('''''|A3', 'both more than one range: ''''|A3');
        Observer.Expect('A3|''''', 'both more than one range: ''''|A3');
        Observer.Expect('A-1|A1', 'both more than one range: A1|A-1');
        Observer.Expect('AA|A', 'both more than one range: A|AA');
        Observer.Expect('A B|AB', 'both more than one range: A B|AB');
        Observer.Expect('Ä|B', 'both more than one range: Ä|B');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_WildcardInAList_NoBound()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('A*|A3', CodeList('A*|A3'));
        Observer.Observe('A3|A?', CodeList('A3|A?'));
        Observer.Observe('<>A*|A3', CodeList('<>A*|A3'));
        Observer.Observe('@a3|A3', CodeList('@a3|A3'));
        Observer.Observe('*|A3', CodeList('*|A3'));
        Observer.Expect('A*|A3', 'error:The filter "A*|A3" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "A*|A3" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('A3|A?', 'error:The filter "A3|A?" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "A3|A?" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>A*|A3', 'error:The filter "<>A*|A3" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "<>A*|A3" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('@a3|A3', 'error:The filter "@A3|A3" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "@A3|A3" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('*|A3', 'error:The filter "*|A3" on the Code Field field in the ALT Universal table has no lower bound.|DB:Ok / error:The filter "*|A3" on the Code Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_FiltersJoinedByAnd_OneRangeOrError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('2&2', IntegerList('2&2'));
        Observer.Observe('1..5&3..7', IntegerList('1..5&3..7'));
        Observer.Observe('>=2&<=4', IntegerList('>=2&<=4'));
        Observer.Observe('<=4&>=2', IntegerList('<=4&>=2'));
        Observer.Observe('>2&<=4', IntegerList('>2&<=4'));
        Observer.Observe('>=2&<4', IntegerList('>=2&<4'));
        Observer.Observe('<>3&1..5', IntegerList('<>3&1..5'));
        Observer.Observe('<>5&1..5', IntegerList('<>5&1..5'));
        Observer.Observe('<>1&1..5', IntegerList('<>1&1..5'));
        Observer.Observe('(2|3)&(3|4)', IntegerList('(2|3)&(3|4)'));
        Observer.Observe('(>=2&<=4)|5', IntegerList('(>=2&<=4)|5'));
        Observer.Observe('6|(>=2&<=4)', IntegerList('6|(>=2&<=4)'));
        Observer.Expect('2&2', 'both 2');
        Observer.Expect('1..5&3..7', '3 / 5');
        Observer.Expect('>=2&<=4', '2 / 4');
        Observer.Expect('<=4&>=2', '2 / 4');
        Observer.Expect('>2&<=4', '2 / 4');
        Observer.Expect('>=2&<4', '2 / 4');
        Observer.Expect('<>3&1..5', 'both more than one range: 1..5&<>3');
        Observer.Expect('<>5&1..5', '1 / 5');
        Observer.Expect('<>1&1..5', '1 / 5');
        Observer.Expect('(2|3)&(3|4)', 'both 3');
        Observer.Expect('(>=2&<=4)|5', '2 / 5');
        Observer.Expect('6|(>=2&<=4)', 'both more than one range: 2..4|6');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_EmptyIntersection_Error()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('2&4', IntegerList('2&4'));
        Observer.Observe('1..3&5..6', IntegerList('1..3&5..6'));
        Observer.Observe('>=4&<=2', IntegerList('>=4&<=2'));
        Observer.Expect('2&4', 'both error:The filter expression "<><>" applied to the field Integer Field in the ALT Universal table results in empty set.|DB:NotIntervalFilter');
        Observer.Expect('1..3&5..6', 'both error:The filter expression "<><>" applied to the field Integer Field in the ALT Universal table results in empty set.|DB:NotIntervalFilter');
        Observer.Expect('>=4&<=2', 'both error:The filter expression "<><>" applied to the field Integer Field in the ALT Universal table results in empty set.|DB:NotIntervalFilter');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_FieldRef_IntegerLists_Joined()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('2|3', IntegerListOfFieldRef('2|3'));
        Observer.Observe('4|2', IntegerListOfFieldRef('4|2'));
        Observer.Observe('2..3|4', IntegerListOfFieldRef('2..3|4'));
        Observer.Observe('4..5|2', IntegerListOfFieldRef('4..5|2'));
        Observer.Observe('<3|3', IntegerListOfFieldRef('<3|3'));
        Observer.Observe('..3|4', IntegerListOfFieldRef('..3|4'));
        Observer.Observe('3|4..', IntegerListOfFieldRef('3|4..'));
        Observer.Observe('<>3|2', IntegerListOfFieldRef('<>3|2'));
        Observer.Observe('4..2|3', IntegerListOfFieldRef('4..2|3'));
        Observer.Expect('2|3', '2 / 3');
        Observer.Expect('4|2', 'both more than one range: 2|4');
        Observer.Expect('2..3|4', '2 / 4');
        Observer.Expect('4..5|2', 'both more than one range: 2|4..5');
        Observer.Expect('<3|3', 'error:The filter "<=3" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 3');
        Observer.Expect('..3|4', 'error:The filter "<=4" on the Integer Field field in the ALT Universal table has no lower bound.|DB:Ok / 4');
        Observer.Expect('3|4..', '3 / error:The filter ">=3" on the Integer Field field in the ALT Universal table has no upper bound.|DB:Ok');
        Observer.Expect('<>3|2', 'both more than one range: <>3');
        Observer.Expect('4..2|3', 'both 3');
        Observer.Verify();
    end;

    // The order of a list, patterns in it and reversed ranges (BC 28.5, W1, Docker on Linux). Facts:
    // - BC adds the parts one after the other. `<4` and `>3` stay two ranges, and a later part that starts at 4 closes the gap (<4|>3|4 passes every
    //   value), while one that is already inside `>3` does not (>3|4|<4). Integer, BigInteger, Duration, Option and Enum.
    // - For those types `<4` and `<=3` are one end: the first one stays (<=3|<4 has the bound 3, <4|<=3 the bound 4).
    // - A part is dropped when it ends at or below the end of the range before it, also a reversed range that starts above it (3..1|2).
    // - A wildcard or `@` pattern anywhere in the list, negated or not, leaves it without a bound. The text shows the list as set: not sorted, no brackets.
    // Not measured here: a nested list, `&` beside a list, a list on a Boolean, Guid or SQLDataType field.

    // '"<list>" no lower' and '"<list>" no upper' stand for the whole text of the error, with its code.
    local procedure Short(Bounds: Text) Result: Text
    var
        Name: Text;
        Side: Text;
    begin
        Result := Bounds;
        foreach Name in 'Integer,BigInteger,Duration,Decimal,Code,Text,Option,Status'.Split(',') do
            foreach Side in 'lower,upper'.Split(',') do
                Result := Result.Replace(StrSubstNo('" on the %1 Field field in the ALT Universal table has no %2 bound.|DB:Ok', Name, Side), '" no ' + Side);
        Result := Result.Replace('error:The filter "', '"');
    end;

    [Test]
    procedure GetRange_IntegerGapThenThirdPart_OrderCounts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('<4|>3|1', Short(IntegerList('<4|>3|1')));
        Observer.Observe('<4|>3|3', Short(IntegerList('<4|>3|3')));
        Observer.Observe('<4|>3|4', Short(IntegerList('<4|>3|4')));
        Observer.Observe('<4|>3|7', Short(IntegerList('<4|>3|7')));
        Observer.Observe('<4|>3|20', Short(IntegerList('<4|>3|20')));
        Observer.Observe('<4|>3|1..3', Short(IntegerList('<4|>3|1..3')));
        Observer.Observe('<4|>3|4..6', Short(IntegerList('<4|>3|4..6')));
        Observer.Observe('<4|>3|2..5', Short(IntegerList('<4|>3|2..5')));
        Observer.Observe('<4|>3|4..3', Short(IntegerList('<4|>3|4..3')));
        Observer.Observe('<4|>3|3..1', Short(IntegerList('<4|>3|3..1')));
        Observer.Observe('<4|>3|<=3', Short(IntegerList('<4|>3|<=3')));
        Observer.Observe('<4|>3|>=4', Short(IntegerList('<4|>3|>=4')));
        Observer.Observe('<4|>3|<3', Short(IntegerList('<4|>3|<3')));
        Observer.Observe('<4|>3|>4', Short(IntegerList('<4|>3|>4')));
        Observer.Observe('<>3|<>4|1', Short(IntegerList('<>3|<>4|1')));
        Observer.Observe('<>3|<>4|3', Short(IntegerList('<>3|<>4|3')));
        Observer.Observe('<>3|<>4|4', Short(IntegerList('<>3|<>4|4')));
        Observer.Observe('<>3|<>4|7', Short(IntegerList('<>3|<>4|7')));
        Observer.Observe('<>3|<>4|20', Short(IntegerList('<>3|<>4|20')));
        Observer.Observe('<>3|<>4|1..3', Short(IntegerList('<>3|<>4|1..3')));
        Observer.Observe('<>3|<>4|4..6', Short(IntegerList('<>3|<>4|4..6')));
        Observer.Observe('<>3|<>4|2..5', Short(IntegerList('<>3|<>4|2..5')));
        Observer.Observe('<>3|<>4|4..3', Short(IntegerList('<>3|<>4|4..3')));
        Observer.Observe('<>3|<>4|3..1', Short(IntegerList('<>3|<>4|3..1')));
        Observer.Observe('<>3|<>4|<=3', Short(IntegerList('<>3|<>4|<=3')));
        Observer.Observe('<>3|<>4|>=4', Short(IntegerList('<>3|<>4|>=4')));
        Observer.Observe('<>3|<>4|<3', Short(IntegerList('<>3|<>4|<3')));
        Observer.Observe('<>3|<>4|>4', Short(IntegerList('<>3|<>4|>4')));
        Observer.Expect('<4|>3|1', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|3', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|7', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|20', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|1..3', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|4..6', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|2..5', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|4..3', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|3..1', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|<=3', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|>=4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|<3', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|>4', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|1', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|3', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|4', '"==" no lower / "==" no upper');
        Observer.Expect('<>3|<>4|7', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|20', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|1..3', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|4..6', '"==" no lower / "==" no upper');
        Observer.Expect('<>3|<>4|2..5', '"==" no lower / "==" no upper');
        Observer.Expect('<>3|<>4|4..3', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|3..1', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|<=3', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|>=4', '"==" no lower / "==" no upper');
        Observer.Expect('<>3|<>4|<3', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|>4', 'both more than one range: <4|>3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerGapReversedThenThirdPart_OrderCounts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('>3|<4|1', Short(IntegerList('>3|<4|1')));
        Observer.Observe('>3|<4|3', Short(IntegerList('>3|<4|3')));
        Observer.Observe('>3|<4|4', Short(IntegerList('>3|<4|4')));
        Observer.Observe('>3|<4|7', Short(IntegerList('>3|<4|7')));
        Observer.Observe('>3|<4|20', Short(IntegerList('>3|<4|20')));
        Observer.Observe('>3|<4|1..3', Short(IntegerList('>3|<4|1..3')));
        Observer.Observe('>3|<4|4..6', Short(IntegerList('>3|<4|4..6')));
        Observer.Observe('>3|<4|2..5', Short(IntegerList('>3|<4|2..5')));
        Observer.Observe('>3|<4|4..3', Short(IntegerList('>3|<4|4..3')));
        Observer.Observe('>3|<4|3..1', Short(IntegerList('>3|<4|3..1')));
        Observer.Observe('>3|<4|<=3', Short(IntegerList('>3|<4|<=3')));
        Observer.Observe('>3|<4|>=4', Short(IntegerList('>3|<4|>=4')));
        Observer.Observe('>3|<4|<3', Short(IntegerList('>3|<4|<3')));
        Observer.Observe('>3|<4|>4', Short(IntegerList('>3|<4|>4')));
        Observer.Observe('<>4|<>3|1', Short(IntegerList('<>4|<>3|1')));
        Observer.Observe('<>4|<>3|3', Short(IntegerList('<>4|<>3|3')));
        Observer.Observe('<>4|<>3|4', Short(IntegerList('<>4|<>3|4')));
        Observer.Observe('<>4|<>3|7', Short(IntegerList('<>4|<>3|7')));
        Observer.Observe('<>4|<>3|20', Short(IntegerList('<>4|<>3|20')));
        Observer.Observe('<>4|<>3|1..3', Short(IntegerList('<>4|<>3|1..3')));
        Observer.Observe('<>4|<>3|4..6', Short(IntegerList('<>4|<>3|4..6')));
        Observer.Observe('<>4|<>3|2..5', Short(IntegerList('<>4|<>3|2..5')));
        Observer.Observe('<>4|<>3|4..3', Short(IntegerList('<>4|<>3|4..3')));
        Observer.Observe('<>4|<>3|3..1', Short(IntegerList('<>4|<>3|3..1')));
        Observer.Observe('<>4|<>3|<=3', Short(IntegerList('<>4|<>3|<=3')));
        Observer.Observe('<>4|<>3|>=4', Short(IntegerList('<>4|<>3|>=4')));
        Observer.Observe('<>4|<>3|<3', Short(IntegerList('<>4|<>3|<3')));
        Observer.Observe('<>4|<>3|>4', Short(IntegerList('<>4|<>3|>4')));
        Observer.Expect('>3|<4|1', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|3', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|<4|7', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|20', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|1..3', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|4..6', '"==" no lower / "==" no upper');
        Observer.Expect('>3|<4|2..5', '"==" no lower / "==" no upper');
        Observer.Expect('>3|<4|4..3', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|3..1', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|<=3', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|>=4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|<4|<3', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|>4', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|1', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|3', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<>4|<>3|7', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|20', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|1..3', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|4..6', '"==" no lower / "==" no upper');
        Observer.Expect('<>4|<>3|2..5', '"==" no lower / "==" no upper');
        Observer.Expect('<>4|<>3|4..3', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|3..1', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|<=3', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|>=4', '"==" no lower / "==" no upper');
        Observer.Expect('<>4|<>3|<3', 'both more than one range: <4|>3');
        Observer.Expect('<>4|<>3|>4', 'both more than one range: <4|>3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerThirdPartInTheMiddle_OrderCounts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('<4|1|>3', Short(IntegerList('<4|1|>3')));
        Observer.Observe('<4|3|>3', Short(IntegerList('<4|3|>3')));
        Observer.Observe('<4|4|>3', Short(IntegerList('<4|4|>3')));
        Observer.Observe('<4|7|>3', Short(IntegerList('<4|7|>3')));
        Observer.Observe('<4|20|>3', Short(IntegerList('<4|20|>3')));
        Observer.Observe('<4|1..3|>3', Short(IntegerList('<4|1..3|>3')));
        Observer.Observe('<4|4..6|>3', Short(IntegerList('<4|4..6|>3')));
        Observer.Observe('<4|2..5|>3', Short(IntegerList('<4|2..5|>3')));
        Observer.Observe('<4|4..3|>3', Short(IntegerList('<4|4..3|>3')));
        Observer.Observe('<4|3..1|>3', Short(IntegerList('<4|3..1|>3')));
        Observer.Observe('<4|<=3|>3', Short(IntegerList('<4|<=3|>3')));
        Observer.Observe('<4|>=4|>3', Short(IntegerList('<4|>=4|>3')));
        Observer.Observe('<4|<3|>3', Short(IntegerList('<4|<3|>3')));
        Observer.Observe('<4|>4|>3', Short(IntegerList('<4|>4|>3')));
        Observer.Observe('>3|1|<4', Short(IntegerList('>3|1|<4')));
        Observer.Observe('>3|3|<4', Short(IntegerList('>3|3|<4')));
        Observer.Observe('>3|4|<4', Short(IntegerList('>3|4|<4')));
        Observer.Observe('>3|7|<4', Short(IntegerList('>3|7|<4')));
        Observer.Observe('>3|20|<4', Short(IntegerList('>3|20|<4')));
        Observer.Observe('>3|1..3|<4', Short(IntegerList('>3|1..3|<4')));
        Observer.Observe('>3|4..6|<4', Short(IntegerList('>3|4..6|<4')));
        Observer.Observe('>3|2..5|<4', Short(IntegerList('>3|2..5|<4')));
        Observer.Observe('>3|4..3|<4', Short(IntegerList('>3|4..3|<4')));
        Observer.Observe('>3|3..1|<4', Short(IntegerList('>3|3..1|<4')));
        Observer.Observe('>3|<=3|<4', Short(IntegerList('>3|<=3|<4')));
        Observer.Observe('>3|>=4|<4', Short(IntegerList('>3|>=4|<4')));
        Observer.Observe('>3|<3|<4', Short(IntegerList('>3|<3|<4')));
        Observer.Observe('>3|>4|<4', Short(IntegerList('>3|>4|<4')));
        Observer.Expect('<4|1|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|3|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|4|>3', '"==" no lower / "==" no upper');
        Observer.Expect('<4|7|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|20|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|1..3|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|4..6|>3', '"==" no lower / "==" no upper');
        Observer.Expect('<4|2..5|>3', '"==" no lower / "==" no upper');
        Observer.Expect('<4|4..3|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|3..1|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|<=3|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|>=4|>3', '"==" no lower / "==" no upper');
        Observer.Expect('<4|<3|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|>4|>3', 'both more than one range: <4|>3');
        Observer.Expect('>3|1|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|4|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|7|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|20|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|1..3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|4..6|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|2..5|<4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|4..3|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|3..1|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|<=3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|>=4|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|<3|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|>4|<4', 'both more than one range: <4|>3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerThirdPartFirst_OrderCounts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('1|<4|>3', Short(IntegerList('1|<4|>3')));
        Observer.Observe('3|<4|>3', Short(IntegerList('3|<4|>3')));
        Observer.Observe('4|<4|>3', Short(IntegerList('4|<4|>3')));
        Observer.Observe('7|<4|>3', Short(IntegerList('7|<4|>3')));
        Observer.Observe('20|<4|>3', Short(IntegerList('20|<4|>3')));
        Observer.Observe('1..3|<4|>3', Short(IntegerList('1..3|<4|>3')));
        Observer.Observe('4..6|<4|>3', Short(IntegerList('4..6|<4|>3')));
        Observer.Observe('2..5|<4|>3', Short(IntegerList('2..5|<4|>3')));
        Observer.Observe('4..3|<4|>3', Short(IntegerList('4..3|<4|>3')));
        Observer.Observe('3..1|<4|>3', Short(IntegerList('3..1|<4|>3')));
        Observer.Observe('<=3|<4|>3', Short(IntegerList('<=3|<4|>3')));
        Observer.Observe('>=4|<4|>3', Short(IntegerList('>=4|<4|>3')));
        Observer.Observe('<3|<4|>3', Short(IntegerList('<3|<4|>3')));
        Observer.Observe('>4|<4|>3', Short(IntegerList('>4|<4|>3')));
        Observer.Observe('1|>3|<4', Short(IntegerList('1|>3|<4')));
        Observer.Observe('3|>3|<4', Short(IntegerList('3|>3|<4')));
        Observer.Observe('4|>3|<4', Short(IntegerList('4|>3|<4')));
        Observer.Observe('7|>3|<4', Short(IntegerList('7|>3|<4')));
        Observer.Observe('20|>3|<4', Short(IntegerList('20|>3|<4')));
        Observer.Observe('1..3|>3|<4', Short(IntegerList('1..3|>3|<4')));
        Observer.Observe('4..6|>3|<4', Short(IntegerList('4..6|>3|<4')));
        Observer.Observe('2..5|>3|<4', Short(IntegerList('2..5|>3|<4')));
        Observer.Observe('4..3|>3|<4', Short(IntegerList('4..3|>3|<4')));
        Observer.Observe('3..1|>3|<4', Short(IntegerList('3..1|>3|<4')));
        Observer.Observe('<=3|>3|<4', Short(IntegerList('<=3|>3|<4')));
        Observer.Observe('>=4|>3|<4', Short(IntegerList('>=4|>3|<4')));
        Observer.Observe('<3|>3|<4', Short(IntegerList('<3|>3|<4')));
        Observer.Observe('>4|>3|<4', Short(IntegerList('>4|>3|<4')));
        Observer.Expect('1|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('3|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('4|<4|>3', '"==" no lower / "==" no upper');
        Observer.Expect('7|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('20|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('1..3|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('4..6|<4|>3', '"==" no lower / "==" no upper');
        Observer.Expect('2..5|<4|>3', '"==" no lower / "==" no upper');
        Observer.Expect('4..3|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('3..1|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('<=3|<4|>3', '"==" no lower / "==" no upper');
        Observer.Expect('>=4|<4|>3', '"==" no lower / "==" no upper');
        Observer.Expect('<3|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('>4|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('1|>3|<4', 'both more than one range: <4|>3');
        Observer.Expect('3|>3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('4|>3|<4', 'both more than one range: <4|>3');
        Observer.Expect('7|>3|<4', 'both more than one range: <4|>3');
        Observer.Expect('20|>3|<4', 'both more than one range: <4|>3');
        Observer.Expect('1..3|>3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('4..6|>3|<4', 'both more than one range: <4|>3');
        Observer.Expect('2..5|>3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('4..3|>3|<4', 'both more than one range: <4|>3');
        Observer.Expect('3..1|>3|<4', 'both more than one range: <4|>3');
        Observer.Expect('<=3|>3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('>=4|>3|<4', 'both more than one range: <4|>3');
        Observer.Expect('<3|>3|<4', 'both more than one range: <4|>3');
        Observer.Expect('>4|>3|<4', 'both more than one range: <4|>3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerGapAndManyParts_OrderCounts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('<4|>3|20|30', Short(IntegerList('<4|>3|20|30')));
        Observer.Observe('20|30|<4|>3', Short(IntegerList('20|30|<4|>3')));
        Observer.Observe('<4|>3|20|4', Short(IntegerList('<4|>3|20|4')));
        Observer.Observe('<4|>3|4|20', Short(IntegerList('<4|>3|4|20')));
        Observer.Observe('>3|4|20|<4', Short(IntegerList('>3|4|20|<4')));
        Observer.Observe('>3|20|<4|4', Short(IntegerList('>3|20|<4|4')));
        Observer.Observe('1|<4|>3|20|30', Short(IntegerList('1|<4|>3|20|30')));
        Observer.Observe('<4|>3|1|2|3|5|6|7', Short(IntegerList('<4|>3|1|2|3|5|6|7')));
        Observer.Observe('<4|>3|1|2|3|4|5|6', Short(IntegerList('<4|>3|1|2|3|4|5|6')));
        Observer.Observe('7|6|5|4|<4|>3', Short(IntegerList('7|6|5|4|<4|>3')));
        Observer.Observe('7|6|5|>3|4|<4', Short(IntegerList('7|6|5|>3|4|<4')));
        Observer.Observe('<>3|<>4|9|8|7|6|5|4', Short(IntegerList('<>3|<>4|9|8|7|6|5|4')));
        Observer.Observe('<>3|<>4|1|2|7|8|9|20|30', Short(IntegerList('<>3|<>4|1|2|7|8|9|20|30')));
        Observer.Observe('6|8|<>4|<>3|1|20|4..6|2', Short(IntegerList('6|8|<>4|<>3|1|20|4..6|2')));
        Observer.Expect('<4|>3|20|30', 'both more than one range: <4|>3');
        Observer.Expect('20|30|<4|>3', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|20|4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|4|20', '"==" no lower / "==" no upper');
        Observer.Expect('>3|4|20|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|20|<4|4', '"==" no lower / "==" no upper');
        Observer.Expect('1|<4|>3|20|30', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|1|2|3|5|6|7', 'both more than one range: <4|>3');
        Observer.Expect('<4|>3|1|2|3|4|5|6', '"==" no lower / "==" no upper');
        Observer.Expect('7|6|5|4|<4|>3', '"==" no lower / "==" no upper');
        Observer.Expect('7|6|5|>3|4|<4', 'both more than one range: <4|>3');
        Observer.Expect('<>3|<>4|9|8|7|6|5|4', '"==" no lower / "==" no upper');
        Observer.Expect('<>3|<>4|1|2|7|8|9|20|30', 'both more than one range: <4|>3');
        Observer.Expect('6|8|<>4|<>3|1|20|4..6|2', '"==" no lower / "==" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerSameEnd_FirstOneStays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('<=3|<4', Short(IntegerList('<=3|<4')));
        Observer.Observe('<4|<=3', Short(IntegerList('<4|<=3')));
        Observer.Observe('<=3|1|<4', Short(IntegerList('<=3|1|<4')));
        Observer.Observe('<4|1|<=3', Short(IntegerList('<4|1|<=3')));
        Observer.Observe('3|<3|<4', Short(IntegerList('3|<3|<4')));
        Observer.Observe('<3|3|<4', Short(IntegerList('<3|3|<4')));
        Observer.Observe('<4|<3|3', Short(IntegerList('<4|<3|3')));
        Observer.Observe('<=3|<>4', Short(IntegerList('<=3|<>4')));
        Observer.Observe('<>4|<=3', Short(IntegerList('<>4|<=3')));
        Observer.Observe('<=3|<4|>4', Short(IntegerList('<=3|<4|>4')));
        Observer.Observe('>3|>=4', Short(IntegerList('>3|>=4')));
        Observer.Observe('>=4|>3', Short(IntegerList('>=4|>3')));
        Observer.Expect('<=3|<4', '"<=3" no lower / 3');
        Observer.Expect('<4|<=3', '"<4" no lower / 4');
        Observer.Expect('<=3|1|<4', '"<=3" no lower / 3');
        Observer.Expect('<4|1|<=3', '"<4" no lower / 4');
        Observer.Expect('3|<3|<4', '"<=3" no lower / 3');
        Observer.Expect('<3|3|<4', '"<=3" no lower / 3');
        Observer.Expect('<4|<3|3', '"<4" no lower / 4');
        Observer.Expect('<=3|<>4', 'both more than one range: <=3|>4');
        Observer.Expect('<>4|<=3', 'both more than one range: <>4');
        Observer.Expect('<=3|<4|>4', 'both more than one range: <=3|>4');
        Observer.Expect('>3|>=4', '3 / ">3" no upper');
        Observer.Expect('>=4|>3', '3 / ">3" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_BigIntegerGapAndThirdPart_OrderCounts()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("BigInteger Field", '<%2|>%1|%2', 3, 4, 7);
        Observer.Observe('<4|>3|4', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '<>%1|<>%2|%2', 3, 4, 7);
        Observer.Observe('<>3|<>4|4', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '>%1|%2|<%2', 3, 4, 7);
        Observer.Observe('>3|4|<4', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '>%1|<%2|%2', 3, 4, 7);
        Observer.Observe('>3|<4|4', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '<%2|>%1|%1', 3, 4, 7);
        Observer.Observe('<4|>3|3', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '>%1|%1|<%2', 3, 4, 7);
        Observer.Observe('>3|3|<4', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '<%2|>%1|%3', 3, 4, 7);
        Observer.Observe('<4|>3|7', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '%3|<%2|>%1|%2', 3, 4, 7);
        Observer.Observe('7|<4|>3|4', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '<=%1|<%2', 3, 4, 7);
        Observer.Observe('<=3|<4', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '<%2|<=%1', 3, 4, 7);
        Observer.Observe('<4|<=3', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '%2..%1|%3', 3, 4, 7);
        Observer.Observe('4..3|7', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '%2..%1|%1', 3, 4, 7);
        Observer.Observe('4..3|3', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Observer.Expect('<4|>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<>3|<>4|4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|4|<4', 'both more than one range: <4|>3');
        Observer.Expect('>3|<4|4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|3', 'both more than one range: <4|>3');
        Observer.Expect('>3|3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|7', 'both more than one range: <4|>3');
        Observer.Expect('7|<4|>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<=3|<4', '"<=3" no lower / 3');
        Observer.Expect('<4|<=3', '"<4" no lower / 4');
        Observer.Expect('4..3|7', 'both more than one range: 4..3|7');
        Observer.Expect('4..3|3', 'both 3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DurationGapAndThirdPart_OrderCounts()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Duration Field", '<%2|>%1|%2', 3, 4, 7);
        Observer.Observe('<4|>3|4', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '<>%1|<>%2|%2', 3, 4, 7);
        Observer.Observe('<>3|<>4|4', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '>%1|%2|<%2', 3, 4, 7);
        Observer.Observe('>3|4|<4', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '>%1|<%2|%2', 3, 4, 7);
        Observer.Observe('>3|<4|4', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '<%2|>%1|%1', 3, 4, 7);
        Observer.Observe('<4|>3|3', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '>%1|%1|<%2', 3, 4, 7);
        Observer.Observe('>3|3|<4', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '<%2|>%1|%3', 3, 4, 7);
        Observer.Observe('<4|>3|7', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '%3|<%2|>%1|%2', 3, 4, 7);
        Observer.Observe('7|<4|>3|4', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '<=%1|<%2', 3, 4, 7);
        Observer.Observe('<=3|<4', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '<%2|<=%1', 3, 4, 7);
        Observer.Observe('<4|<=3', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '%2..%1|%3', 3, 4, 7);
        Observer.Observe('4..3|7', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '%2..%1|%1', 3, 4, 7);
        Observer.Observe('4..3|3', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Observer.Expect('<4|>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<>3|<>4|4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|4|<4', 'both more than one range: <4 milliseconds|>3 milliseconds');
        Observer.Expect('>3|<4|4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|3', 'both more than one range: <4 milliseconds|>3 milliseconds');
        Observer.Expect('>3|3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|7', 'both more than one range: <4 milliseconds|>3 milliseconds');
        Observer.Expect('7|<4|>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<=3|<4', '"<=3 milliseconds" no lower / P0DT0H0M0.003S');
        Observer.Expect('<4|<=3', '"<4 milliseconds" no lower / P0DT0H0M0.004S');
        Observer.Expect('4..3|7', 'both more than one range: 4 milliseconds..3 milliseconds|7 milliseconds');
        Observer.Expect('4..3|3', 'both P0DT0H0M0.003S');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_OptionGapAndThirdPart_OrderCounts()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Option Field", '<%2|>%1|%2', 3, 4, 7);
        Observer.Observe('<4|>3|4', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '<>%1|<>%2|%2', 3, 4, 7);
        Observer.Observe('<>3|<>4|4', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '>%1|%2|<%2', 3, 4, 7);
        Observer.Observe('>3|4|<4', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '>%1|<%2|%2', 3, 4, 7);
        Observer.Observe('>3|<4|4', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '<%2|>%1|%1', 3, 4, 7);
        Observer.Observe('<4|>3|3', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '>%1|%1|<%2', 3, 4, 7);
        Observer.Observe('>3|3|<4', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '<%2|>%1|%3', 3, 4, 7);
        Observer.Observe('<4|>3|7', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '%3|<%2|>%1|%2', 3, 4, 7);
        Observer.Observe('7|<4|>3|4', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '<=%1|<%2', 3, 4, 7);
        Observer.Observe('<=3|<4', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '<%2|<=%1', 3, 4, 7);
        Observer.Observe('<4|<=3', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '%2..%1|%3', 3, 4, 7);
        Observer.Observe('4..3|7', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '%2..%1|%1', 3, 4, 7);
        Observer.Observe('4..3|3', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Observer.Expect('<4|>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<>3|<>4|4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|4|<4', 'both more than one range: <4|>Closed');
        Observer.Expect('>3|<4|4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|3', 'both more than one range: <4|>Closed');
        Observer.Expect('>3|3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|7', 'both more than one range: <4|>Closed');
        Observer.Expect('7|<4|>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<=3|<4', '"<=Closed" no lower / 3');
        Observer.Expect('<4|<=3', '"<4" no lower / 4');
        Observer.Expect('4..3|7', 'both more than one range: 4..Closed|7');
        Observer.Expect('4..3|3', 'both 3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_StatusGapAndThirdPart_OrderCounts()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Status Field", '<%2|>%1|%2', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('<4|>3|4', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '<>%1|<>%2|%2', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('<>3|<>4|4', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '>%1|%2|<%2', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('>3|4|<4', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '>%1|<%2|%2', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('>3|<4|4', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '<%2|>%1|%1', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('<4|>3|3', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '>%1|%1|<%2', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('>3|3|<4', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '<%2|>%1|%3', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('<4|>3|1', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '%3|<%2|>%1|%2', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('1|<4|>3|4', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '<=%1|<%2', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('<=3|<4', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '<%2|<=%1', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('<4|<=3', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '%2..%1|%3', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('4..3|1', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '%2..%1|%1', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft);
        Observer.Observe('4..3|3', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Observer.Expect('<4|>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<>3|<>4|4', '"==" no lower / "==" no upper');
        Observer.Expect('>3|4|<4', 'both more than one range: <Archived|>Closed');
        Observer.Expect('>3|<4|4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|3', 'both more than one range: <Archived|>Closed');
        Observer.Expect('>3|3|<4', '"==" no lower / "==" no upper');
        Observer.Expect('<4|>3|1', 'both more than one range: <Archived|>Closed');
        Observer.Expect('1|<4|>3|4', '"==" no lower / "==" no upper');
        Observer.Expect('<=3|<4', '"<=Closed" no lower / 3');
        Observer.Expect('<4|<=3', '"<Archived" no lower / 4');
        Observer.Expect('4..3|1', 'both more than one range: Draft|Archived..Closed');
        Observer.Expect('4..3|3', 'both 3');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerReversedRange_EveryPosition()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('5..3|1', Short(IntegerList('5..3|1')));
        Observer.Observe('1|5..3', Short(IntegerList('1|5..3')));
        Observer.Observe('5..3|3', Short(IntegerList('5..3|3')));
        Observer.Observe('3|5..3', Short(IntegerList('3|5..3')));
        Observer.Observe('5..3|4', Short(IntegerList('5..3|4')));
        Observer.Observe('4|5..3', Short(IntegerList('4|5..3')));
        Observer.Observe('5..3|5', Short(IntegerList('5..3|5')));
        Observer.Observe('5|5..3', Short(IntegerList('5|5..3')));
        Observer.Observe('5..3|7', Short(IntegerList('5..3|7')));
        Observer.Observe('7|5..3', Short(IntegerList('7|5..3')));
        Observer.Observe('5..3|1..2', Short(IntegerList('5..3|1..2')));
        Observer.Observe('1..2|5..3', Short(IntegerList('1..2|5..3')));
        Observer.Observe('5..3|1..3', Short(IntegerList('5..3|1..3')));
        Observer.Observe('1..3|5..3', Short(IntegerList('1..3|5..3')));
        Observer.Observe('5..3|3..4', Short(IntegerList('5..3|3..4')));
        Observer.Observe('3..4|5..3', Short(IntegerList('3..4|5..3')));
        Observer.Observe('5..3|4..6', Short(IntegerList('5..3|4..6')));
        Observer.Observe('4..6|5..3', Short(IntegerList('4..6|5..3')));
        Observer.Observe('5..3|5..7', Short(IntegerList('5..3|5..7')));
        Observer.Observe('5..7|5..3', Short(IntegerList('5..7|5..3')));
        Observer.Observe('5..3|6..7', Short(IntegerList('5..3|6..7')));
        Observer.Observe('6..7|5..3', Short(IntegerList('6..7|5..3')));
        Observer.Observe('5..3|2..6', Short(IntegerList('5..3|2..6')));
        Observer.Observe('2..6|5..3', Short(IntegerList('2..6|5..3')));
        Observer.Observe('5..3|..2', Short(IntegerList('5..3|..2')));
        Observer.Observe('..2|5..3', Short(IntegerList('..2|5..3')));
        Observer.Observe('5..3|..4', Short(IntegerList('5..3|..4')));
        Observer.Observe('..4|5..3', Short(IntegerList('..4|5..3')));
        Observer.Observe('5..3|4..', Short(IntegerList('5..3|4..')));
        Observer.Observe('4..|5..3', Short(IntegerList('4..|5..3')));
        Observer.Observe('5..3|6..', Short(IntegerList('5..3|6..')));
        Observer.Observe('6..|5..3', Short(IntegerList('6..|5..3')));
        Observer.Observe('5..3|4..2', Short(IntegerList('5..3|4..2')));
        Observer.Observe('4..2|5..3', Short(IntegerList('4..2|5..3')));
        Observer.Observe('5..3|5..3', Short(IntegerList('5..3|5..3')));
        Observer.Observe('5..3|7..6', Short(IntegerList('5..3|7..6')));
        Observer.Observe('7..6|5..3', Short(IntegerList('7..6|5..3')));
        Observer.Observe('3..1|2', Short(IntegerList('3..1|2')));
        Observer.Observe('2|3..1', Short(IntegerList('2|3..1')));
        Observer.Observe('5..3|1..2|4', Short(IntegerList('5..3|1..2|4')));
        Observer.Observe('4|5..3|7', Short(IntegerList('4|5..3|7')));
        Observer.Observe('9|5..3|1|4..2', Short(IntegerList('9|5..3|1|4..2')));
        Observer.Expect('5..3|1', 'both more than one range: 1|5..3');
        Observer.Expect('1|5..3', 'both more than one range: 1|5..3');
        Observer.Expect('5..3|3', 'both 3');
        Observer.Expect('3|5..3', 'both 3');
        Observer.Expect('5..3|4', 'both 4');
        Observer.Expect('4|5..3', 'both 4');
        Observer.Expect('5..3|5', 'both more than one range: 5..3|5');
        Observer.Expect('5|5..3', 'both 5');
        Observer.Expect('5..3|7', 'both more than one range: 5..3|7');
        Observer.Expect('7|5..3', 'both more than one range: 5..3|7');
        Observer.Expect('5..3|1..2', 'both more than one range: 1..2|5..3');
        Observer.Expect('1..2|5..3', 'both more than one range: 1..2|5..3');
        Observer.Expect('5..3|1..3', '1 / 3');
        Observer.Expect('1..3|5..3', '1 / 3');
        Observer.Expect('5..3|3..4', '3 / 4');
        Observer.Expect('3..4|5..3', '3 / 4');
        Observer.Expect('5..3|4..6', '4 / 6');
        Observer.Expect('4..6|5..3', '4 / 6');
        Observer.Expect('5..3|5..7', 'both more than one range: 5..3|5..7');
        Observer.Expect('5..7|5..3', '5 / 7');
        Observer.Expect('5..3|6..7', 'both more than one range: 5..3|6..7');
        Observer.Expect('6..7|5..3', 'both more than one range: 5..3|6..7');
        Observer.Expect('5..3|2..6', '2 / 6');
        Observer.Expect('2..6|5..3', '2 / 6');
        Observer.Expect('5..3|..2', 'both more than one range: <=2|5..3');
        Observer.Expect('..2|5..3', 'both more than one range: <=2|5..3');
        Observer.Expect('5..3|..4', '"<=4" no lower / 4');
        Observer.Expect('..4|5..3', '"<=4" no lower / 4');
        Observer.Expect('5..3|4..', '4 / ">=4" no upper');
        Observer.Expect('4..|5..3', '4 / ">=4" no upper');
        Observer.Expect('5..3|6..', 'both more than one range: 5..3|>=6');
        Observer.Expect('6..|5..3', 'both more than one range: 5..3|>=6');
        Observer.Expect('5..3|4..2', 'both more than one range: 4..2|5..3');
        Observer.Expect('4..2|5..3', 'both more than one range: 4..2|5..3');
        Observer.Expect('5..3|5..3', '5 / 3');
        Observer.Expect('5..3|7..6', 'both more than one range: 5..3|7..6');
        Observer.Expect('7..6|5..3', 'both more than one range: 5..3|7..6');
        Observer.Expect('3..1|2', 'both 2');
        Observer.Expect('2|3..1', 'both 2');
        Observer.Expect('5..3|1..2|4', 'both more than one range: 1..2|4');
        Observer.Expect('4|5..3|7', 'both more than one range: 4|7');
        Observer.Expect('9|5..3|1|4..2', 'both more than one range: 1|4..2|(5..3|9)');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DecimalReversedRange_EveryPosition()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('5..3|1', Short(DecimalList('5..3|1')));
        Observer.Observe('1|5..3', Short(DecimalList('1|5..3')));
        Observer.Observe('5..3|3', Short(DecimalList('5..3|3')));
        Observer.Observe('3|5..3', Short(DecimalList('3|5..3')));
        Observer.Observe('5..3|4', Short(DecimalList('5..3|4')));
        Observer.Observe('4|5..3', Short(DecimalList('4|5..3')));
        Observer.Observe('5..3|5', Short(DecimalList('5..3|5')));
        Observer.Observe('5|5..3', Short(DecimalList('5|5..3')));
        Observer.Observe('5..3|7', Short(DecimalList('5..3|7')));
        Observer.Observe('7|5..3', Short(DecimalList('7|5..3')));
        Observer.Observe('5..3|1..2', Short(DecimalList('5..3|1..2')));
        Observer.Observe('1..2|5..3', Short(DecimalList('1..2|5..3')));
        Observer.Observe('5..3|1..3', Short(DecimalList('5..3|1..3')));
        Observer.Observe('1..3|5..3', Short(DecimalList('1..3|5..3')));
        Observer.Observe('5..3|3..4', Short(DecimalList('5..3|3..4')));
        Observer.Observe('3..4|5..3', Short(DecimalList('3..4|5..3')));
        Observer.Observe('5..3|4..6', Short(DecimalList('5..3|4..6')));
        Observer.Observe('4..6|5..3', Short(DecimalList('4..6|5..3')));
        Observer.Observe('5..3|5..7', Short(DecimalList('5..3|5..7')));
        Observer.Observe('5..7|5..3', Short(DecimalList('5..7|5..3')));
        Observer.Observe('5..3|6..7', Short(DecimalList('5..3|6..7')));
        Observer.Observe('6..7|5..3', Short(DecimalList('6..7|5..3')));
        Observer.Observe('5..3|2..6', Short(DecimalList('5..3|2..6')));
        Observer.Observe('2..6|5..3', Short(DecimalList('2..6|5..3')));
        Observer.Observe('5..3|..2', Short(DecimalList('5..3|..2')));
        Observer.Observe('..2|5..3', Short(DecimalList('..2|5..3')));
        Observer.Observe('5..3|..4', Short(DecimalList('5..3|..4')));
        Observer.Observe('..4|5..3', Short(DecimalList('..4|5..3')));
        Observer.Observe('5..3|4..', Short(DecimalList('5..3|4..')));
        Observer.Observe('4..|5..3', Short(DecimalList('4..|5..3')));
        Observer.Observe('5..3|6..', Short(DecimalList('5..3|6..')));
        Observer.Observe('6..|5..3', Short(DecimalList('6..|5..3')));
        Observer.Observe('5..3|4..2', Short(DecimalList('5..3|4..2')));
        Observer.Observe('4..2|5..3', Short(DecimalList('4..2|5..3')));
        Observer.Observe('5..3|5..3', Short(DecimalList('5..3|5..3')));
        Observer.Observe('5..3|7..6', Short(DecimalList('5..3|7..6')));
        Observer.Observe('7..6|5..3', Short(DecimalList('7..6|5..3')));
        Observer.Observe('3..1|2', Short(DecimalList('3..1|2')));
        Observer.Observe('2|3..1', Short(DecimalList('2|3..1')));
        Observer.Observe('5..3|1..2|4', Short(DecimalList('5..3|1..2|4')));
        Observer.Observe('4|5..3|7', Short(DecimalList('4|5..3|7')));
        Observer.Observe('9|5..3|1|4..2', Short(DecimalList('9|5..3|1|4..2')));
        Observer.Expect('5..3|1', 'both more than one range: 1|5..3');
        Observer.Expect('1|5..3', 'both more than one range: 1|5..3');
        Observer.Expect('5..3|3', 'both 3');
        Observer.Expect('3|5..3', 'both 3');
        Observer.Expect('5..3|4', 'both 4');
        Observer.Expect('4|5..3', 'both 4');
        Observer.Expect('5..3|5', 'both more than one range: 5..3|5');
        Observer.Expect('5|5..3', 'both 5');
        Observer.Expect('5..3|7', 'both more than one range: 5..3|7');
        Observer.Expect('7|5..3', 'both more than one range: 5..3|7');
        Observer.Expect('5..3|1..2', 'both more than one range: 1..2|5..3');
        Observer.Expect('1..2|5..3', 'both more than one range: 1..2|5..3');
        Observer.Expect('5..3|1..3', '1 / 3');
        Observer.Expect('1..3|5..3', '1 / 3');
        Observer.Expect('5..3|3..4', '3 / 4');
        Observer.Expect('3..4|5..3', '3 / 4');
        Observer.Expect('5..3|4..6', '4 / 6');
        Observer.Expect('4..6|5..3', '4 / 6');
        Observer.Expect('5..3|5..7', 'both more than one range: 5..3|5..7');
        Observer.Expect('5..7|5..3', '5 / 7');
        Observer.Expect('5..3|6..7', 'both more than one range: 5..3|6..7');
        Observer.Expect('6..7|5..3', 'both more than one range: 5..3|6..7');
        Observer.Expect('5..3|2..6', '2 / 6');
        Observer.Expect('2..6|5..3', '2 / 6');
        Observer.Expect('5..3|..2', 'both more than one range: <=2|5..3');
        Observer.Expect('..2|5..3', 'both more than one range: <=2|5..3');
        Observer.Expect('5..3|..4', '"<=4" no lower / 4');
        Observer.Expect('..4|5..3', '"<=4" no lower / 4');
        Observer.Expect('5..3|4..', '4 / ">=4" no upper');
        Observer.Expect('4..|5..3', '4 / ">=4" no upper');
        Observer.Expect('5..3|6..', 'both more than one range: 5..3|>=6');
        Observer.Expect('6..|5..3', 'both more than one range: 5..3|>=6');
        Observer.Expect('5..3|4..2', 'both more than one range: 4..2|5..3');
        Observer.Expect('4..2|5..3', 'both more than one range: 4..2|5..3');
        Observer.Expect('5..3|5..3', '5 / 3');
        Observer.Expect('5..3|7..6', 'both more than one range: 5..3|7..6');
        Observer.Expect('7..6|5..3', 'both more than one range: 5..3|7..6');
        Observer.Expect('3..1|2', 'both 2');
        Observer.Expect('2|3..1', 'both 2');
        Observer.Expect('5..3|1..2|4', 'both more than one range: 1..2|4');
        Observer.Expect('4|5..3|7', 'both more than one range: 4|7');
        Observer.Expect('9|5..3|1|4..2', 'both more than one range: 1|4..2|(5..3|9)');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodeReversedRange_EveryPosition()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('A5..A3|A1', Short(CodeList('A5..A3|A1')));
        Observer.Observe('A1|A5..A3', Short(CodeList('A1|A5..A3')));
        Observer.Observe('A5..A3|A3', Short(CodeList('A5..A3|A3')));
        Observer.Observe('A3|A5..A3', Short(CodeList('A3|A5..A3')));
        Observer.Observe('A5..A3|A4', Short(CodeList('A5..A3|A4')));
        Observer.Observe('A4|A5..A3', Short(CodeList('A4|A5..A3')));
        Observer.Observe('A5..A3|A5', Short(CodeList('A5..A3|A5')));
        Observer.Observe('A5|A5..A3', Short(CodeList('A5|A5..A3')));
        Observer.Observe('A5..A3|A7', Short(CodeList('A5..A3|A7')));
        Observer.Observe('A7|A5..A3', Short(CodeList('A7|A5..A3')));
        Observer.Observe('A5..A3|A1..A2', Short(CodeList('A5..A3|A1..A2')));
        Observer.Observe('A1..A2|A5..A3', Short(CodeList('A1..A2|A5..A3')));
        Observer.Observe('A5..A3|A1..A3', Short(CodeList('A5..A3|A1..A3')));
        Observer.Observe('A1..A3|A5..A3', Short(CodeList('A1..A3|A5..A3')));
        Observer.Observe('A5..A3|A3..A4', Short(CodeList('A5..A3|A3..A4')));
        Observer.Observe('A3..A4|A5..A3', Short(CodeList('A3..A4|A5..A3')));
        Observer.Observe('A5..A3|A4..A6', Short(CodeList('A5..A3|A4..A6')));
        Observer.Observe('A4..A6|A5..A3', Short(CodeList('A4..A6|A5..A3')));
        Observer.Observe('A5..A3|A5..A7', Short(CodeList('A5..A3|A5..A7')));
        Observer.Observe('A5..A7|A5..A3', Short(CodeList('A5..A7|A5..A3')));
        Observer.Observe('A5..A3|A6..A7', Short(CodeList('A5..A3|A6..A7')));
        Observer.Observe('A6..A7|A5..A3', Short(CodeList('A6..A7|A5..A3')));
        Observer.Observe('A5..A3|A2..A6', Short(CodeList('A5..A3|A2..A6')));
        Observer.Observe('A2..A6|A5..A3', Short(CodeList('A2..A6|A5..A3')));
        Observer.Observe('A5..A3|..A2', Short(CodeList('A5..A3|..A2')));
        Observer.Observe('..A2|A5..A3', Short(CodeList('..A2|A5..A3')));
        Observer.Observe('A5..A3|..A4', Short(CodeList('A5..A3|..A4')));
        Observer.Observe('..A4|A5..A3', Short(CodeList('..A4|A5..A3')));
        Observer.Observe('A5..A3|A4..', Short(CodeList('A5..A3|A4..')));
        Observer.Observe('A4..|A5..A3', Short(CodeList('A4..|A5..A3')));
        Observer.Observe('A5..A3|A6..', Short(CodeList('A5..A3|A6..')));
        Observer.Observe('A6..|A5..A3', Short(CodeList('A6..|A5..A3')));
        Observer.Observe('A5..A3|A4..A2', Short(CodeList('A5..A3|A4..A2')));
        Observer.Observe('A4..A2|A5..A3', Short(CodeList('A4..A2|A5..A3')));
        Observer.Observe('A5..A3|A5..A3', Short(CodeList('A5..A3|A5..A3')));
        Observer.Observe('A5..A3|A7..A6', Short(CodeList('A5..A3|A7..A6')));
        Observer.Observe('A7..A6|A5..A3', Short(CodeList('A7..A6|A5..A3')));
        Observer.Observe('A3..A1|A2', Short(CodeList('A3..A1|A2')));
        Observer.Observe('A2|A3..A1', Short(CodeList('A2|A3..A1')));
        Observer.Observe('A5..A3|A1..A2|A4', Short(CodeList('A5..A3|A1..A2|A4')));
        Observer.Observe('A4|A5..A3|A7', Short(CodeList('A4|A5..A3|A7')));
        Observer.Observe('A9|A5..A3|A1|A4..A2', Short(CodeList('A9|A5..A3|A1|A4..A2')));
        Observer.Expect('A5..A3|A1', 'both more than one range: A1|A5..A3');
        Observer.Expect('A1|A5..A3', 'both more than one range: A1|A5..A3');
        Observer.Expect('A5..A3|A3', 'both A3');
        Observer.Expect('A3|A5..A3', 'both A3');
        Observer.Expect('A5..A3|A4', 'both A4');
        Observer.Expect('A4|A5..A3', 'both A4');
        Observer.Expect('A5..A3|A5', 'both more than one range: A5..A3|A5');
        Observer.Expect('A5|A5..A3', 'both A5');
        Observer.Expect('A5..A3|A7', 'both more than one range: A5..A3|A7');
        Observer.Expect('A7|A5..A3', 'both more than one range: A5..A3|A7');
        Observer.Expect('A5..A3|A1..A2', 'both more than one range: A1..A2|A5..A3');
        Observer.Expect('A1..A2|A5..A3', 'both more than one range: A1..A2|A5..A3');
        Observer.Expect('A5..A3|A1..A3', 'A1 / A3');
        Observer.Expect('A1..A3|A5..A3', 'A1 / A3');
        Observer.Expect('A5..A3|A3..A4', 'A3 / A4');
        Observer.Expect('A3..A4|A5..A3', 'A3 / A4');
        Observer.Expect('A5..A3|A4..A6', 'A4 / A6');
        Observer.Expect('A4..A6|A5..A3', 'A4 / A6');
        Observer.Expect('A5..A3|A5..A7', 'both more than one range: A5..A3|A5..A7');
        Observer.Expect('A5..A7|A5..A3', 'A5 / A7');
        Observer.Expect('A5..A3|A6..A7', 'both more than one range: A5..A3|A6..A7');
        Observer.Expect('A6..A7|A5..A3', 'both more than one range: A5..A3|A6..A7');
        Observer.Expect('A5..A3|A2..A6', 'A2 / A6');
        Observer.Expect('A2..A6|A5..A3', 'A2 / A6');
        Observer.Expect('A5..A3|..A2', 'both more than one range: <=A2|A5..A3');
        Observer.Expect('..A2|A5..A3', 'both more than one range: <=A2|A5..A3');
        Observer.Expect('A5..A3|..A4', '"<=A4" no lower / A4');
        Observer.Expect('..A4|A5..A3', '"<=A4" no lower / A4');
        Observer.Expect('A5..A3|A4..', 'A4 / ">=A4" no upper');
        Observer.Expect('A4..|A5..A3', 'A4 / ">=A4" no upper');
        Observer.Expect('A5..A3|A6..', 'both more than one range: A5..A3|>=A6');
        Observer.Expect('A6..|A5..A3', 'both more than one range: A5..A3|>=A6');
        Observer.Expect('A5..A3|A4..A2', 'both more than one range: A4..A2|A5..A3');
        Observer.Expect('A4..A2|A5..A3', 'both more than one range: A4..A2|A5..A3');
        Observer.Expect('A5..A3|A5..A3', 'A5 / A3');
        Observer.Expect('A5..A3|A7..A6', 'both more than one range: A5..A3|A7..A6');
        Observer.Expect('A7..A6|A5..A3', 'both more than one range: A5..A3|A7..A6');
        Observer.Expect('A3..A1|A2', 'both A2');
        Observer.Expect('A2|A3..A1', 'both A2');
        Observer.Expect('A5..A3|A1..A2|A4', 'both more than one range: A1..A2|A4');
        Observer.Expect('A4|A5..A3|A7', 'both more than one range: A4|A7');
        Observer.Expect('A9|A5..A3|A1|A4..A2', 'both more than one range: A1|A4..A2|(A5..A3|A9)');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodePatternsInAList_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('A*|B*', Short(CodeList('A*|B*')));
        Observer.Observe('B3|A*', Short(CodeList('B3|A*')));
        Observer.Observe('<>A*|B3', Short(CodeList('<>A*|B3')));
        Observer.Observe('B3|<>A*', Short(CodeList('B3|<>A*')));
        Observer.Observe('<>A*|<>B*', Short(CodeList('<>A*|<>B*')));
        Observer.Observe('<>@a3|B3', Short(CodeList('<>@a3|B3')));
        Observer.Observe('@b3|@a3', Short(CodeList('@b3|@a3')));
        Observer.Observe('*A|?3', Short(CodeList('*A|?3')));
        Observer.Observe('B3|A*|A3', Short(CodeList('B3|A*|A3')));
        Observer.Observe('B*|A*|A3', Short(CodeList('B*|A*|A3')));
        Observer.Observe('B3|A3|A1|A*', Short(CodeList('B3|A3|A1|A*')));
        Observer.Observe('A*|B*|A3|B3', Short(CodeList('A*|B*|A3|B3')));
        Observer.Observe('A1|A2|A3|A4|B*', Short(CodeList('A1|A2|A3|A4|B*')));
        Observer.Observe('B*|A4|A3|A2|A1', Short(CodeList('B*|A4|A3|A2|A1')));
        Observer.Observe('<>A*|A?|@a3|B3|B3', Short(CodeList('<>A*|A?|@a3|B3|B3')));
        Observer.Observe('A1|A3|A5|A7|A8|A9|B1|B3|B*', Short(CodeList('A1|A3|A5|A7|A8|A9|B1|B3|B*')));
        Observer.Expect('A*|B*', '"A*|B*" no lower / "A*|B*" no upper');
        Observer.Expect('B3|A*', '"B3|A*" no lower / "B3|A*" no upper');
        Observer.Expect('<>A*|B3', '"<>A*|B3" no lower / "<>A*|B3" no upper');
        Observer.Expect('B3|<>A*', '"B3|<>A*" no lower / "B3|<>A*" no upper');
        Observer.Expect('<>A*|<>B*', '"<>A*|<>B*" no lower / "<>A*|<>B*" no upper');
        Observer.Expect('<>@a3|B3', '"<>@A3|B3" no lower / "<>@A3|B3" no upper');
        Observer.Expect('@b3|@a3', '"@B3|@A3" no lower / "@B3|@A3" no upper');
        Observer.Expect('*A|?3', '"*A|?3" no lower / "*A|?3" no upper');
        Observer.Expect('B3|A*|A3', '"B3|A*|A3" no lower / "B3|A*|A3" no upper');
        Observer.Expect('B*|A*|A3', '"B*|A*|A3" no lower / "B*|A*|A3" no upper');
        Observer.Expect('B3|A3|A1|A*', '"B3|A3|A1|A*" no lower / "B3|A3|A1|A*" no upper');
        Observer.Expect('A*|B*|A3|B3', '"A*|B*|A3|B3" no lower / "A*|B*|A3|B3" no upper');
        Observer.Expect('A1|A2|A3|A4|B*', '"A1|A2|A3|A4|B*" no lower / "A1|A2|A3|A4|B*" no upper');
        Observer.Expect('B*|A4|A3|A2|A1', '"B*|A4|A3|A2|A1" no lower / "B*|A4|A3|A2|A1" no upper');
        Observer.Expect('<>A*|A?|@a3|B3|B3', '"<>A*|A?|@A3|B3|B3" no lower / "<>A*|A?|@A3|B3|B3" no upper');
        Observer.Expect('A1|A3|A5|A7|A8|A9|B1|B3|B*', '"A1|A3|A5|A7|A8|A9|B1|B3|B*" no lower / "A1|A3|A5|A7|A8|A9|B1|B3|B*" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodePatternBesideRanges_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('A1..A3|B*', Short(CodeList('A1..A3|B*')));
        Observer.Observe('B*|A1..A3', Short(CodeList('B*|A1..A3')));
        Observer.Observe('A3..A1|B*', Short(CodeList('A3..A1|B*')));
        Observer.Observe('A3..A3|B*', Short(CodeList('A3..A3|B*')));
        Observer.Observe('..A3|B*', Short(CodeList('..A3|B*')));
        Observer.Observe('B*|A3..', Short(CodeList('B*|A3..')));
        Observer.Observe('<A3|B*', Short(CodeList('<A3|B*')));
        Observer.Observe('<=A3|B*', Short(CodeList('<=A3|B*')));
        Observer.Observe('B*|>A3', Short(CodeList('B*|>A3')));
        Observer.Observe('B*|>=A3', Short(CodeList('B*|>=A3')));
        Observer.Observe('<>A3|B*', Short(CodeList('<>A3|B*')));
        Observer.Observe('A5..A7|<A3|<>B*|A4', Short(CodeList('A5..A7|<A3|<>B*|A4')));
        Observer.Expect('A1..A3|B*', '"A1..A3|B*" no lower / "A1..A3|B*" no upper');
        Observer.Expect('B*|A1..A3', '"B*|A1..A3" no lower / "B*|A1..A3" no upper');
        Observer.Expect('A3..A1|B*', '"A3..A1|B*" no lower / "A3..A1|B*" no upper');
        Observer.Expect('A3..A3|B*', '"A3..A3|B*" no lower / "A3..A3|B*" no upper');
        Observer.Expect('..A3|B*', '"..A3|B*" no lower / "..A3|B*" no upper');
        Observer.Expect('B*|A3..', '"B*|A3.." no lower / "B*|A3.." no upper');
        Observer.Expect('<A3|B*', '"<A3|B*" no lower / "<A3|B*" no upper');
        Observer.Expect('<=A3|B*', '"<=A3|B*" no lower / "<=A3|B*" no upper');
        Observer.Expect('B*|>A3', '"B*|>A3" no lower / "B*|>A3" no upper');
        Observer.Expect('B*|>=A3', '"B*|>=A3" no lower / "B*|>=A3" no upper');
        Observer.Expect('<>A3|B*', '"<>A3|B*" no lower / "<>A3|B*" no upper');
        Observer.Expect('A5..A7|<A3|<>B*|A4', '"A5..A7|<A3|<>B*|A4" no lower / "A5..A7|<A3|<>B*|A4" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextPatternsInAList_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('A*|B*', Short(TextList('A*|B*')));
        Observer.Observe('B3|A*', Short(TextList('B3|A*')));
        Observer.Observe('<>A*|B3', Short(TextList('<>A*|B3')));
        Observer.Observe('B3|<>A*', Short(TextList('B3|<>A*')));
        Observer.Observe('<>A*|<>B*', Short(TextList('<>A*|<>B*')));
        Observer.Observe('<>@a3|B3', Short(TextList('<>@a3|B3')));
        Observer.Observe('@b3|@a3', Short(TextList('@b3|@a3')));
        Observer.Observe('*A|?3', Short(TextList('*A|?3')));
        Observer.Observe('B3|A*|A3', Short(TextList('B3|A*|A3')));
        Observer.Observe('B*|A*|A3', Short(TextList('B*|A*|A3')));
        Observer.Observe('B3|A3|A1|A*', Short(TextList('B3|A3|A1|A*')));
        Observer.Observe('A*|B*|A3|B3', Short(TextList('A*|B*|A3|B3')));
        Observer.Observe('A1|A2|A3|A4|B*', Short(TextList('A1|A2|A3|A4|B*')));
        Observer.Observe('B*|A4|A3|A2|A1', Short(TextList('B*|A4|A3|A2|A1')));
        Observer.Observe('<>A*|A?|@a3|B3|B3', Short(TextList('<>A*|A?|@a3|B3|B3')));
        Observer.Observe('A1|A3|A5|A7|A8|A9|B1|B3|B*', Short(TextList('A1|A3|A5|A7|A8|A9|B1|B3|B*')));
        Observer.Expect('A*|B*', '"A*|B*" no lower / "A*|B*" no upper');
        Observer.Expect('B3|A*', '"B3|A*" no lower / "B3|A*" no upper');
        Observer.Expect('<>A*|B3', '"<>A*|B3" no lower / "<>A*|B3" no upper');
        Observer.Expect('B3|<>A*', '"B3|<>A*" no lower / "B3|<>A*" no upper');
        Observer.Expect('<>A*|<>B*', '"<>A*|<>B*" no lower / "<>A*|<>B*" no upper');
        Observer.Expect('<>@a3|B3', '"<>@a3|B3" no lower / "<>@a3|B3" no upper');
        Observer.Expect('@b3|@a3', '"@b3|@a3" no lower / "@b3|@a3" no upper');
        Observer.Expect('*A|?3', '"*A|?3" no lower / "*A|?3" no upper');
        Observer.Expect('B3|A*|A3', '"B3|A*|A3" no lower / "B3|A*|A3" no upper');
        Observer.Expect('B*|A*|A3', '"B*|A*|A3" no lower / "B*|A*|A3" no upper');
        Observer.Expect('B3|A3|A1|A*', '"B3|A3|A1|A*" no lower / "B3|A3|A1|A*" no upper');
        Observer.Expect('A*|B*|A3|B3', '"A*|B*|A3|B3" no lower / "A*|B*|A3|B3" no upper');
        Observer.Expect('A1|A2|A3|A4|B*', '"A1|A2|A3|A4|B*" no lower / "A1|A2|A3|A4|B*" no upper');
        Observer.Expect('B*|A4|A3|A2|A1', '"B*|A4|A3|A2|A1" no lower / "B*|A4|A3|A2|A1" no upper');
        Observer.Expect('<>A*|A?|@a3|B3|B3', '"<>A*|A?|@a3|B3|B3" no lower / "<>A*|A?|@a3|B3|B3" no upper');
        Observer.Expect('A1|A3|A5|A7|A8|A9|B1|B3|B*', '"A1|A3|A5|A7|A8|A9|B1|B3|B*" no lower / "A1|A3|A5|A7|A8|A9|B1|B3|B*" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextPatternBesideRanges_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('A1..A3|B*', Short(TextList('A1..A3|B*')));
        Observer.Observe('B*|A1..A3', Short(TextList('B*|A1..A3')));
        Observer.Observe('A3..A1|B*', Short(TextList('A3..A1|B*')));
        Observer.Observe('A3..A3|B*', Short(TextList('A3..A3|B*')));
        Observer.Observe('..A3|B*', Short(TextList('..A3|B*')));
        Observer.Observe('B*|A3..', Short(TextList('B*|A3..')));
        Observer.Observe('<A3|B*', Short(TextList('<A3|B*')));
        Observer.Observe('<=A3|B*', Short(TextList('<=A3|B*')));
        Observer.Observe('B*|>A3', Short(TextList('B*|>A3')));
        Observer.Observe('B*|>=A3', Short(TextList('B*|>=A3')));
        Observer.Observe('<>A3|B*', Short(TextList('<>A3|B*')));
        Observer.Observe('A5..A7|<A3|<>B*|A4', Short(TextList('A5..A7|<A3|<>B*|A4')));
        Observer.Expect('A1..A3|B*', '"A1..A3|B*" no lower / "A1..A3|B*" no upper');
        Observer.Expect('B*|A1..A3', '"B*|A1..A3" no lower / "B*|A1..A3" no upper');
        Observer.Expect('A3..A1|B*', '"A3..A1|B*" no lower / "A3..A1|B*" no upper');
        Observer.Expect('A3..A3|B*', '"A3..A3|B*" no lower / "A3..A3|B*" no upper');
        Observer.Expect('..A3|B*', '"..A3|B*" no lower / "..A3|B*" no upper');
        Observer.Expect('B*|A3..', '"B*|A3.." no lower / "B*|A3.." no upper');
        Observer.Expect('<A3|B*', '"<A3|B*" no lower / "<A3|B*" no upper');
        Observer.Expect('<=A3|B*', '"<=A3|B*" no lower / "<=A3|B*" no upper');
        Observer.Expect('B*|>A3', '"B*|>A3" no lower / "B*|>A3" no upper');
        Observer.Expect('B*|>=A3', '"B*|>=A3" no lower / "B*|>=A3" no upper');
        Observer.Expect('<>A3|B*', '"<>A3|B*" no lower / "<>A3|B*" no upper');
        Observer.Expect('A5..A7|<A3|<>B*|A4', '"A5..A7|<A3|<>B*|A4" no lower / "A5..A7|<A3|<>B*|A4" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DateBlankAndClosingDates_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Date Field", '%1|%2', 0D, 20260111D);
        Observer.Observe('blank|11', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1|%2', 20260111D, 0D);
        Observer.Observe('11|blank', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1..%2', 0D, 20260113D);
        Observer.Observe('blank..13', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1..%2|%3', 0D, 20260113D, 20260114D);
        Observer.Observe('blank..13|14', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1..%2|%3', 0D, 20260113D, 20260112D);
        Observer.Observe('blank..13|12', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1|%2', 20260113D, ClosingDate(20260113D));
        Observer.Observe('13|C13', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1|%2', ClosingDate(20260113D), 20260113D);
        Observer.Observe('C13|13', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1|%2', ClosingDate(20260113D), 20260114D);
        Observer.Observe('C13|14', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1..%2|%3', 20260111D, 20260113D, ClosingDate(20260113D));
        Observer.Observe('11..13|C13', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1..%2|%3', 20260111D, ClosingDate(20260113D), 20260113D);
        Observer.Observe('11..C13|13', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1..%2|%3', 20260111D, ClosingDate(20260113D), 20260114D);
        Observer.Observe('11..C13|14', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Universal.SetFilter("Date Field", '%1..%2|%3', ClosingDate(20260113D), 20260111D, 20260112D);
        Observer.Observe('C13..11|12', Short(ListBounds(Universal, Universal.FieldNo("Date Field"))));
        Observer.Expect('blank|11', 'both more than one range: ''''|01/11/26');
        Observer.Expect('11|blank', 'both more than one range: ''''|01/11/26');
        Observer.Expect('blank..13', ' / 2026-01-13');
        Observer.Expect('blank..13|14', 'both more than one range: ''''..01/13/26|01/14/26');
        Observer.Expect('blank..13|12', ' / 2026-01-13');
        Observer.Expect('13|C13', 'both more than one range: 01/13/26|C01/13/26');
        Observer.Expect('C13|13', 'both more than one range: 01/13/26|C01/13/26');
        Observer.Expect('C13|14', 'both more than one range: C01/13/26|01/14/26');
        Observer.Expect('11..13|C13', 'both more than one range: 01/11/26..01/13/26|C01/13/26');
        Observer.Expect('11..C13|13', '2026-01-11 / 2026-01-13');
        Observer.Expect('11..C13|14', 'both more than one range: 01/11/26..C01/13/26|01/14/26');
        Observer.Expect('C13..11|12', 'both 2026-01-12');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_UndeclaredOrdinalsAndFractions_Joined()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Status Field", '%1|%2', 9, 8);
        Observer.Observe('Status 9|8', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '%1|%2', 4, 5);
        Observer.Observe('Status 4|5', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '%1|%2', 9, 7);
        Observer.Observe('Status 7|9', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '<%1|>%2|%1', 9, 8);
        Observer.Observe('Status <9|>8|9', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Option Field", '%1|%2', 12, 11);
        Observer.Observe('Option 12|11', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '%1|%2', 13, 11);
        Observer.Observe('Option 11|13', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '%1|%2', 0, -1);
        Observer.Observe('Option -1|0', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Decimal Field", '%1|%2', 2.5, 2.50);
        Observer.Observe('Decimal 2.5|2.50', Short(ListBounds(Universal, Universal.FieldNo("Decimal Field"))));
        Universal.SetFilter("Decimal Field", '%1|%2', 3, 2.5);
        Observer.Observe('Decimal 3|2.5', Short(ListBounds(Universal, Universal.FieldNo("Decimal Field"))));
        Universal.SetFilter("Decimal Field", '%1..%2|%3', 2.5, 3, 2.75);
        Observer.Observe('Decimal 2.5..3|2.75', Short(ListBounds(Universal, Universal.FieldNo("Decimal Field"))));
        Universal.SetFilter("Decimal Field", '%1|%2..%3', -1, -2, 0);
        Observer.Observe('Decimal -1|-2..0', Short(ListBounds(Universal, Universal.FieldNo("Decimal Field"))));
        Universal.SetFilter("Integer Field", '%1|%2', 2147483647, 2147483646);
        Observer.Observe('Integer largest two', Short(ListBounds(Universal, Universal.FieldNo("Integer Field"))));
        Universal.SetFilter("BigInteger Field", '%1|%2', 9223372036854775807L, 9223372036854775806L);
        Observer.Observe('BigInteger largest two', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Observer.Expect('Status 9|8', '8 / 9');
        Observer.Expect('Status 4|5', '4 / 5');
        Observer.Expect('Status 7|9', 'both more than one range: 7|9');
        Observer.Expect('Status <9|>8|9', '"==" no lower / "==" no upper');
        Observer.Expect('Option 12|11', '11 / 12');
        Observer.Expect('Option 11|13', 'both more than one range: 11|13');
        Observer.Expect('Option -1|0', '-1 / 0');
        Observer.Expect('Decimal 2.5|2.50', 'both 2.5');
        Observer.Expect('Decimal 3|2.5', 'both more than one range: 2.5|3');
        Observer.Expect('Decimal 2.5..3|2.75', '2.5 / 3');
        Observer.Expect('Decimal -1|-2..0', '-2 / 0');
        Observer.Expect('Integer largest two', '2147483646 / 2147483647');
        Observer.Expect('BigInteger largest two', '9223372036854775806 / 9223372036854775807');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodePatternBesideBlank_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('''''|A*', Short(CodeList('''''|A*')));
        Observer.Observe('A*|''''', Short(CodeList('A*|''''')));
        Observer.Observe('<>''''|A*', Short(CodeList('<>''''|A*')));
        Observer.Observe('A*|<>''''', Short(CodeList('A*|<>''''')));
        Observer.Observe('''''|<>A*', Short(CodeList('''''|<>A*')));
        Observer.Observe('''''|A*|B3', Short(CodeList('''''|A*|B3')));
        Observer.Observe('''''..A3|B*', Short(CodeList('''''..A3|B*')));
        Observer.Observe('''''|@a3', Short(CodeList('''''|@a3')));
        Observer.Expect('''''|A*', '"''''|A*" no lower / "''''|A*" no upper');
        Observer.Expect('A*|''''', '"A*|''''" no lower / "A*|''''" no upper');
        Observer.Expect('<>''''|A*', '"<>''''|A*" no lower / "<>''''|A*" no upper');
        Observer.Expect('A*|<>''''', '"A*|<>''''" no lower / "A*|<>''''" no upper');
        Observer.Expect('''''|<>A*', '"''''|<>A*" no lower / "''''|<>A*" no upper');
        Observer.Expect('''''|A*|B3', '"''''|A*|B3" no lower / "''''|A*|B3" no upper');
        Observer.Expect('''''..A3|B*', '"''''..A3|B*" no lower / "''''..A3|B*" no upper');
        Observer.Expect('''''|@a3', '"''''|@A3" no lower / "''''|@A3" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodePatternBesidePunctuation_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('A_*|B.3', Short(CodeList('A_*|B.3')));
        Observer.Observe('B.3|A_*', Short(CodeList('B.3|A_*')));
        Observer.Observe('A-1|B*', Short(CodeList('A-1|B*')));
        Observer.Observe('''A B''|C*', Short(CodeList('''A B''|C*')));
        Observer.Expect('A_*|B.3', '"A_*|B.3" no lower / "A_*|B.3" no upper');
        Observer.Expect('B.3|A_*', '"B.3|A_*" no lower / "B.3|A_*" no upper');
        Observer.Expect('A-1|B*', '"A-1|B*" no lower / "A-1|B*" no upper');
        Observer.Expect('''A B''|C*', '"A B|C*" no lower / "A B|C*" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodePatternBesideQuotedValue_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('''A''''B''|C*', Short(CodeList('''A''''B''|C*')));
        Observer.Observe('C*|''A''''B''', Short(CodeList('C*|''A''''B''')));
        Observer.Observe('''A|B''|C*', Short(CodeList('''A|B''|C*')));
        Observer.Observe('''A(B''|C*', Short(CodeList('''A(B''|C*')));
        Observer.Observe('''A*''|C*', Short(CodeList('''A*''|C*')));
        Observer.Observe('''A ''|C*', Short(CodeList('''A ''|C*')));
        Observer.Observe(''' A''|C*', Short(CodeList(''' A''|C*')));
        Observer.Observe('Ä|C*', Short(CodeList('Ä|C*')));
        Observer.Observe('<>''A''''B''|C*', Short(CodeList('<>''A''''B''|C*')));
        Observer.Observe('''A''''B''..C|D*', Short(CodeList('''A''''B''..C|D*')));
        Observer.Expect('''A''''B''|C*', '"A''B|C*" no lower / "A''B|C*" no upper');
        Observer.Expect('C*|''A''''B''', '"C*|A''B" no lower / "C*|A''B" no upper');
        Observer.Expect('''A|B''|C*', '"''A|B''|C*" no lower / "''A|B''|C*" no upper');
        Observer.Expect('''A(B''|C*', '"''A(B''|C*" no lower / "''A(B''|C*" no upper');
        Observer.Expect('''A*''|C*', '"A*|C*" no lower / "A*|C*" no upper');
        Observer.Expect('''A ''|C*', '"A|C*" no lower / "A|C*" no upper');
        Observer.Expect(''' A''|C*', '"A|C*" no lower / "A|C*" no upper');
        Observer.Expect('Ä|C*', '"Ä|C*" no lower / "Ä|C*" no upper');
        Observer.Expect('<>''A''''B''|C*', '"<>A''B|C*" no lower / "<>A''B|C*" no upper');
        Observer.Expect('''A''''B''..C|D*', '"A''B..C|D*" no lower / "A''B..C|D*" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextPatternBesideBlank_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('''''|A*', Short(TextList('''''|A*')));
        Observer.Observe('A*|''''', Short(TextList('A*|''''')));
        Observer.Observe('<>''''|A*', Short(TextList('<>''''|A*')));
        Observer.Observe('A*|<>''''', Short(TextList('A*|<>''''')));
        Observer.Observe('''''|<>A*', Short(TextList('''''|<>A*')));
        Observer.Observe('''''|A*|B3', Short(TextList('''''|A*|B3')));
        Observer.Observe('''''..A3|B*', Short(TextList('''''..A3|B*')));
        Observer.Observe('''''|@a3', Short(TextList('''''|@a3')));
        Observer.Expect('''''|A*', '"''''|A*" no lower / "''''|A*" no upper');
        Observer.Expect('A*|''''', '"A*|''''" no lower / "A*|''''" no upper');
        Observer.Expect('<>''''|A*', '"<>''''|A*" no lower / "<>''''|A*" no upper');
        Observer.Expect('A*|<>''''', '"A*|<>''''" no lower / "A*|<>''''" no upper');
        Observer.Expect('''''|<>A*', '"''''|<>A*" no lower / "''''|<>A*" no upper');
        Observer.Expect('''''|A*|B3', '"''''|A*|B3" no lower / "''''|A*|B3" no upper');
        Observer.Expect('''''..A3|B*', '"''''..A3|B*" no lower / "''''..A3|B*" no upper');
        Observer.Expect('''''|@a3', '"''''|@a3" no lower / "''''|@a3" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextPatternBesidePunctuation_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('A_*|B.3', Short(TextList('A_*|B.3')));
        Observer.Observe('B.3|A_*', Short(TextList('B.3|A_*')));
        Observer.Observe('A-1|B*', Short(TextList('A-1|B*')));
        Observer.Observe('''A B''|C*', Short(TextList('''A B''|C*')));
        Observer.Expect('A_*|B.3', '"A_*|B.3" no lower / "A_*|B.3" no upper');
        Observer.Expect('B.3|A_*', '"B.3|A_*" no lower / "B.3|A_*" no upper');
        Observer.Expect('A-1|B*', '"A-1|B*" no lower / "A-1|B*" no upper');
        Observer.Expect('''A B''|C*', '"A B|C*" no lower / "A B|C*" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextPatternBesideQuotedValue_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('''A''''B''|C*', Short(TextList('''A''''B''|C*')));
        Observer.Observe('C*|''A''''B''', Short(TextList('C*|''A''''B''')));
        Observer.Observe('''A|B''|C*', Short(TextList('''A|B''|C*')));
        Observer.Observe('''A(B''|C*', Short(TextList('''A(B''|C*')));
        Observer.Observe('''A*''|C*', Short(TextList('''A*''|C*')));
        Observer.Observe('Ä|C*', Short(TextList('Ä|C*')));
        Observer.Observe('<>''A''''B''|C*', Short(TextList('<>''A''''B''|C*')));
        Observer.Observe('''A''''B''..C|D*', Short(TextList('''A''''B''..C|D*')));
        Observer.Expect('''A''''B''|C*', '"A''B|C*" no lower / "A''B|C*" no upper');
        Observer.Expect('C*|''A''''B''', '"C*|A''B" no lower / "C*|A''B" no upper');
        Observer.Expect('''A|B''|C*', '"''A|B''|C*" no lower / "''A|B''|C*" no upper');
        Observer.Expect('''A(B''|C*', '"''A(B''|C*" no lower / "''A(B''|C*" no upper');
        Observer.Expect('''A*''|C*', '"A*|C*" no lower / "A*|C*" no upper');
        Observer.Expect('Ä|C*', '"Ä|C*" no lower / "Ä|C*" no upper');
        Observer.Expect('<>''A''''B''|C*', '"<>A''B|C*" no lower / "<>A''B|C*" no upper');
        Observer.Expect('''A''''B''..C|D*', '"A''B..C|D*" no lower / "A''B..C|D*" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_IntegerSameLowerEnd_GreaterStays()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Integer Field", '>%1|>=%2', 3, 4, 2, 7);
        Observer.Observe('>3|>=4', Short(ListBounds(Universal, Universal.FieldNo("Integer Field"))));
        Universal.SetFilter("Integer Field", '>=%2|>%1', 3, 4, 2, 7);
        Observer.Observe('>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Integer Field"))));
        Universal.SetFilter("Integer Field", '>%1|>=%2|%3', 3, 4, 2, 7);
        Observer.Observe('>3|>=4|2', Short(ListBounds(Universal, Universal.FieldNo("Integer Field"))));
        Universal.SetFilter("Integer Field", '>=%2|>%1|%3', 3, 4, 2, 7);
        Observer.Observe('>=4|>3|2', Short(ListBounds(Universal, Universal.FieldNo("Integer Field"))));
        Universal.SetFilter("Integer Field", '%3|>=%2|>%1', 3, 4, 2, 7);
        Observer.Observe('2|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Integer Field"))));
        Universal.SetFilter("Integer Field", '>=%2|%3|>%1', 3, 4, 2, 7);
        Observer.Observe('>=4|2|>3', Short(ListBounds(Universal, Universal.FieldNo("Integer Field"))));
        Universal.SetFilter("Integer Field", '>=%2|>%1|%4', 3, 4, 2, 7);
        Observer.Observe('>=4|>3|7', Short(ListBounds(Universal, Universal.FieldNo("Integer Field"))));
        Universal.SetFilter("Integer Field", '%4|>=%2|>%1', 3, 4, 2, 7);
        Observer.Observe('7|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Integer Field"))));
        Observer.Expect('>3|>=4', '3 / ">3" no upper');
        Observer.Expect('>=4|>3', '3 / ">3" no upper');
        Observer.Expect('>3|>=4|2', 'both more than one range: 2|>3');
        Observer.Expect('>=4|>3|2', 'both more than one range: 2|>3');
        Observer.Expect('2|>=4|>3', 'both more than one range: 2|>3');
        Observer.Expect('>=4|2|>3', 'both more than one range: 2|>3');
        Observer.Expect('>=4|>3|7', '3 / ">3" no upper');
        Observer.Expect('7|>=4|>3', '3 / ">3" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_BigIntegerSameLowerEnd_GreaterStays()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("BigInteger Field", '>%1|>=%2', 3, 4, 2, 7);
        Observer.Observe('>3|>=4', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '>=%2|>%1', 3, 4, 2, 7);
        Observer.Observe('>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '>%1|>=%2|%3', 3, 4, 2, 7);
        Observer.Observe('>3|>=4|2', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '>=%2|>%1|%3', 3, 4, 2, 7);
        Observer.Observe('>=4|>3|2', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '%3|>=%2|>%1', 3, 4, 2, 7);
        Observer.Observe('2|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '>=%2|%3|>%1', 3, 4, 2, 7);
        Observer.Observe('>=4|2|>3', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '>=%2|>%1|%4', 3, 4, 2, 7);
        Observer.Observe('>=4|>3|7', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Universal.SetFilter("BigInteger Field", '%4|>=%2|>%1', 3, 4, 2, 7);
        Observer.Observe('7|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("BigInteger Field"))));
        Observer.Expect('>3|>=4', '3 / ">3" no upper');
        Observer.Expect('>=4|>3', '3 / ">3" no upper');
        Observer.Expect('>3|>=4|2', 'both more than one range: 2|>3');
        Observer.Expect('>=4|>3|2', 'both more than one range: 2|>3');
        Observer.Expect('2|>=4|>3', 'both more than one range: 2|>3');
        Observer.Expect('>=4|2|>3', 'both more than one range: 2|>3');
        Observer.Expect('>=4|>3|7', '3 / ">3" no upper');
        Observer.Expect('7|>=4|>3', '3 / ">3" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DurationSameLowerEnd_GreaterStays()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Duration Field", '>%1|>=%2', 3, 4, 2, 7);
        Observer.Observe('>3|>=4', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '>=%2|>%1', 3, 4, 2, 7);
        Observer.Observe('>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '>%1|>=%2|%3', 3, 4, 2, 7);
        Observer.Observe('>3|>=4|2', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '>=%2|>%1|%3', 3, 4, 2, 7);
        Observer.Observe('>=4|>3|2', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '%3|>=%2|>%1', 3, 4, 2, 7);
        Observer.Observe('2|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '>=%2|%3|>%1', 3, 4, 2, 7);
        Observer.Observe('>=4|2|>3', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '>=%2|>%1|%4', 3, 4, 2, 7);
        Observer.Observe('>=4|>3|7', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Universal.SetFilter("Duration Field", '%4|>=%2|>%1', 3, 4, 2, 7);
        Observer.Observe('7|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Duration Field"))));
        Observer.Expect('>3|>=4', 'P0DT0H0M0.003S / ">3 milliseconds" no upper');
        Observer.Expect('>=4|>3', 'P0DT0H0M0.003S / ">3 milliseconds" no upper');
        Observer.Expect('>3|>=4|2', 'both more than one range: 2 milliseconds|>3 milliseconds');
        Observer.Expect('>=4|>3|2', 'both more than one range: 2 milliseconds|>3 milliseconds');
        Observer.Expect('2|>=4|>3', 'both more than one range: 2 milliseconds|>3 milliseconds');
        Observer.Expect('>=4|2|>3', 'both more than one range: 2 milliseconds|>3 milliseconds');
        Observer.Expect('>=4|>3|7', 'P0DT0H0M0.003S / ">3 milliseconds" no upper');
        Observer.Expect('7|>=4|>3', 'P0DT0H0M0.003S / ">3 milliseconds" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_OptionSameLowerEnd_GreaterStays()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Option Field", '>%1|>=%2', 3, 4, 1, 7);
        Observer.Observe('>3|>=4', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '>=%2|>%1', 3, 4, 1, 7);
        Observer.Observe('>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '>%1|>=%2|%3', 3, 4, 1, 7);
        Observer.Observe('>3|>=4|1', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '>=%2|>%1|%3', 3, 4, 1, 7);
        Observer.Observe('>=4|>3|1', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '%3|>=%2|>%1', 3, 4, 1, 7);
        Observer.Observe('1|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '>=%2|%3|>%1', 3, 4, 1, 7);
        Observer.Observe('>=4|1|>3', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '>=%2|>%1|%4', 3, 4, 1, 7);
        Observer.Observe('>=4|>3|7', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Universal.SetFilter("Option Field", '%4|>=%2|>%1', 3, 4, 1, 7);
        Observer.Observe('7|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Option Field"))));
        Observer.Expect('>3|>=4', '3 / ">Closed" no upper');
        Observer.Expect('>=4|>3', '3 / ">Closed" no upper');
        Observer.Expect('>3|>=4|1', 'both more than one range: Draft|>Closed');
        Observer.Expect('>=4|>3|1', 'both more than one range: Draft|>Closed');
        Observer.Expect('1|>=4|>3', 'both more than one range: Draft|>Closed');
        Observer.Expect('>=4|1|>3', 'both more than one range: Draft|>Closed');
        Observer.Expect('>=4|>3|7', '3 / ">Closed" no upper');
        Observer.Expect('7|>=4|>3', '3 / ">Closed" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_StatusSameLowerEnd_GreaterStays()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Universal.SetFilter("Status Field", '>%1|>=%2', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft, 7);
        Observer.Observe('>3|>=4', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '>=%2|>%1', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft, 7);
        Observer.Observe('>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '>%1|>=%2|%3', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft, 7);
        Observer.Observe('>3|>=4|1', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '>=%2|>%1|%3', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft, 7);
        Observer.Observe('>=4|>3|1', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '%3|>=%2|>%1', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft, 7);
        Observer.Observe('1|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '>=%2|%3|>%1', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft, 7);
        Observer.Observe('>=4|1|>3', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '>=%2|>%1|%4', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft, 7);
        Observer.Observe('>=4|>3|7', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Universal.SetFilter("Status Field", '%4|>=%2|>%1', "ALT Status"::Closed, "ALT Status"::Archived, "ALT Status"::Draft, 7);
        Observer.Observe('7|>=4|>3', Short(ListBounds(Universal, Universal.FieldNo("Status Field"))));
        Observer.Expect('>3|>=4', '3 / ">Closed" no upper');
        Observer.Expect('>=4|>3', '3 / ">Closed" no upper');
        Observer.Expect('>3|>=4|1', 'both more than one range: Draft|>Closed');
        Observer.Expect('>=4|>3|1', 'both more than one range: Draft|>Closed');
        Observer.Expect('1|>=4|>3', 'both more than one range: Draft|>Closed');
        Observer.Expect('>=4|1|>3', 'both more than one range: Draft|>Closed');
        Observer.Expect('>=4|>3|7', '3 / ">Closed" no upper');
        Observer.Expect('7|>=4|>3', '3 / ">Closed" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodePatternSigns_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Observer.Observe('''a b*''|b3', Short(CodeList('''a b*''|b3')));
        Observer.Observe('é*|A3', Short(CodeList('é*|A3')));
        Observer.Observe('ä*|A3', Short(CodeList('ä*|A3')));
        Observer.Observe('B_*|A3', Short(CodeList('B_*|A3')));
        Observer.Observe('''B&*''|A3', Short(CodeList('''B&*''|A3')));
        Observer.Observe('''B)*''|A3', Short(CodeList('''B)*''|A3')));
        Observer.Observe('''B(*''|A3', Short(CodeList('''B(*''|A3')));
        Observer.Observe('''B|*''|A3', Short(CodeList('''B|*''|A3')));
        Observer.Observe('B.*|A3', Short(CodeList('B.*|A3')));
        Observer.Observe('B-*|A3', Short(CodeList('B-*|A3')));
        Observer.Observe('''B''''*''|A3', Short(CodeList('''B''''*''|A3')));
        Observer.Observe('''B=*''|A3', Short(CodeList('''B=*''|A3')));
        Observer.Observe('''B<*''|A3', Short(CodeList('''B<*''|A3')));
        Observer.Observe('B%*|A3', Short(CodeList('B%*|A3')));
        Observer.Observe('*|A3', Short(CodeList('*|A3')));
        Observer.Observe('?|A3', Short(CodeList('?|A3')));
        Observer.Observe('@a''b|A3', Short(CodeList('@a''b|A3')));
        Universal.SetFilter("Code Field", '%1|B3', 'a b*');
        Observer.Observe('%1=a b*', Short(ListBounds(Universal, Universal.FieldNo("Code Field"))));
        Universal.SetFilter("Code Field", '%1|B3', 'a&*');
        Observer.Observe('%1=a&*', Short(ListBounds(Universal, Universal.FieldNo("Code Field"))));
        Universal.SetFilter("Code Field", '%1|B3', 'a|*');
        Observer.Observe('%1=a|*', Short(ListBounds(Universal, Universal.FieldNo("Code Field"))));
        Universal.SetFilter("Code Field", '%1|B3', 'a)*');
        Observer.Observe('%1=a)*', Short(ListBounds(Universal, Universal.FieldNo("Code Field"))));
        Universal.SetFilter("Code Field", '%1|B3', 'a''*');
        Observer.Observe('%1=a''*', Short(ListBounds(Universal, Universal.FieldNo("Code Field"))));
        Observer.Expect('''a b*''|b3', '"A B*|B3" no lower / "A B*|B3" no upper');
        Observer.Expect('é*|A3', '"É*|A3" no lower / "É*|A3" no upper');
        Observer.Expect('ä*|A3', '"Ä*|A3" no lower / "Ä*|A3" no upper');
        Observer.Expect('B_*|A3', '"B_*|A3" no lower / "B_*|A3" no upper');
        Observer.Expect('''B&*''|A3', '"''B&*''|A3" no lower / "''B&*''|A3" no upper');
        Observer.Expect('''B)*''|A3', '"''B)*''|A3" no lower / "''B)*''|A3" no upper');
        Observer.Expect('''B(*''|A3', '"''B(*''|A3" no lower / "''B(*''|A3" no upper');
        Observer.Expect('''B|*''|A3', '"''B|*''|A3" no lower / "''B|*''|A3" no upper');
        Observer.Expect('B.*|A3', '"B.*|A3" no lower / "B.*|A3" no upper');
        Observer.Expect('B-*|A3', '"B-*|A3" no lower / "B-*|A3" no upper');
        Observer.Expect('''B''''*''|A3', '"B''*|A3" no lower / "B''*|A3" no upper');
        Observer.Expect('''B=*''|A3', '"''B=*''|A3" no lower / "''B=*''|A3" no upper');
        Observer.Expect('''B<*''|A3', '"''B<*''|A3" no lower / "''B<*''|A3" no upper');
        Observer.Expect('B%*|A3', '"B%*|A3" no lower / "B%*|A3" no upper');
        Observer.Expect('*|A3', '"*|A3" no lower / "*|A3" no upper');
        Observer.Expect('?|A3', '"?|A3" no lower / "?|A3" no upper');
        Observer.Expect('@a''b|A3', '"@A''B|A3" no lower / "@A''B|A3" no upper');
        Observer.Expect('%1=a b*', '"A B*|B3" no lower / "A B*|B3" no upper');
        Observer.Expect('%1=a&*', '"''A&*''|B3" no lower / "''A&*''|B3" no upper');
        Observer.Expect('%1=a|*', '"''A|*''|B3" no lower / "''A|*''|B3" no upper');
        Observer.Expect('%1=a)*', '"''A)*''|B3" no lower / "''A)*''|B3" no upper');
        Observer.Expect('%1=a''*', '"A''*|B3" no lower / "A''*|B3" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_CodePatternBlankAtTheEnds_NoBoundInQuotes()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Observer.Observe('''a* ''|b3', Short(CodeList('''a* ''|b3')));
        Observer.Observe('b3|'' a*''', Short(CodeList('b3|'' a*''')));
        Observer.Observe('<>''a* ''|b3', Short(CodeList('<>''a* ''|b3')));
        Universal.SetFilter("Code Field", '%1|B3', 'a* ');
        Observer.Observe('%1=a* ', Short(ListBounds(Universal, Universal.FieldNo("Code Field"))));
        Universal.SetFilter("Code Field", '%1|B3', ' a*');
        Observer.Observe('%1= a*', Short(ListBounds(Universal, Universal.FieldNo("Code Field"))));
        Observer.Expect('''a* ''|b3', '"''A* ''|B3" no lower / "''A* ''|B3" no upper');
        Observer.Expect('b3|'' a*''', '"B3|'' A*''" no lower / "B3|'' A*''" no upper');
        Observer.Expect('<>''a* ''|b3', '"<>''A* ''|B3" no lower / "<>''A* ''|B3" no upper');
        Observer.Expect('%1=a* ', '"A*|B3" no lower / "A*|B3" no upper');
        Observer.Expect('%1= a*', '"A*|B3" no lower / "A*|B3" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextPatternSigns_NoBoundListAsSet()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Observer.Observe('''a b*''|b3', Short(TextList('''a b*''|b3')));
        Observer.Observe('é*|A3', Short(TextList('é*|A3')));
        Observer.Observe('ä*|A3', Short(TextList('ä*|A3')));
        Observer.Observe('ß*|A3', Short(TextList('ß*|A3')));
        Observer.Observe('B_*|A3', Short(TextList('B_*|A3')));
        Observer.Observe('''B&*''|A3', Short(TextList('''B&*''|A3')));
        Observer.Observe('''B)*''|A3', Short(TextList('''B)*''|A3')));
        Observer.Observe('''B(*''|A3', Short(TextList('''B(*''|A3')));
        Observer.Observe('''B|*''|A3', Short(TextList('''B|*''|A3')));
        Observer.Observe('B.*|A3', Short(TextList('B.*|A3')));
        Observer.Observe('B-*|A3', Short(TextList('B-*|A3')));
        Observer.Observe('''B''''*''|A3', Short(TextList('''B''''*''|A3')));
        Observer.Observe('''B=*''|A3', Short(TextList('''B=*''|A3')));
        Observer.Observe('''B<*''|A3', Short(TextList('''B<*''|A3')));
        Observer.Observe('B%*|A3', Short(TextList('B%*|A3')));
        Observer.Observe('*|A3', Short(TextList('*|A3')));
        Observer.Observe('?|A3', Short(TextList('?|A3')));
        Observer.Observe('@a''b|A3', Short(TextList('@a''b|A3')));
        Universal.SetFilter("Text Field", '%1|B3', 'a b*');
        Observer.Observe('%1=a b*', Short(ListBounds(Universal, Universal.FieldNo("Text Field"))));
        Universal.SetFilter("Text Field", '%1|B3', 'a&*');
        Observer.Observe('%1=a&*', Short(ListBounds(Universal, Universal.FieldNo("Text Field"))));
        Universal.SetFilter("Text Field", '%1|B3', 'a|*');
        Observer.Observe('%1=a|*', Short(ListBounds(Universal, Universal.FieldNo("Text Field"))));
        Universal.SetFilter("Text Field", '%1|B3', 'a)*');
        Observer.Observe('%1=a)*', Short(ListBounds(Universal, Universal.FieldNo("Text Field"))));
        Universal.SetFilter("Text Field", '%1|B3', 'a''*');
        Observer.Observe('%1=a''*', Short(ListBounds(Universal, Universal.FieldNo("Text Field"))));
        Observer.Expect('''a b*''|b3', '"a b*|b3" no lower / "a b*|b3" no upper');
        Observer.Expect('é*|A3', '"é*|A3" no lower / "é*|A3" no upper');
        Observer.Expect('ä*|A3', '"ä*|A3" no lower / "ä*|A3" no upper');
        Observer.Expect('ß*|A3', '"ß*|A3" no lower / "ß*|A3" no upper');
        Observer.Expect('B_*|A3', '"B_*|A3" no lower / "B_*|A3" no upper');
        Observer.Expect('''B&*''|A3', '"''B&*''|A3" no lower / "''B&*''|A3" no upper');
        Observer.Expect('''B)*''|A3', '"''B)*''|A3" no lower / "''B)*''|A3" no upper');
        Observer.Expect('''B(*''|A3', '"''B(*''|A3" no lower / "''B(*''|A3" no upper');
        Observer.Expect('''B|*''|A3', '"''B|*''|A3" no lower / "''B|*''|A3" no upper');
        Observer.Expect('B.*|A3', '"B.*|A3" no lower / "B.*|A3" no upper');
        Observer.Expect('B-*|A3', '"B-*|A3" no lower / "B-*|A3" no upper');
        Observer.Expect('''B''''*''|A3', '"B''*|A3" no lower / "B''*|A3" no upper');
        Observer.Expect('''B=*''|A3', '"''B=*''|A3" no lower / "''B=*''|A3" no upper');
        Observer.Expect('''B<*''|A3', '"''B<*''|A3" no lower / "''B<*''|A3" no upper');
        Observer.Expect('B%*|A3', '"B%*|A3" no lower / "B%*|A3" no upper');
        Observer.Expect('*|A3', '"*|A3" no lower / "*|A3" no upper');
        Observer.Expect('?|A3', '"?|A3" no lower / "?|A3" no upper');
        Observer.Expect('@a''b|A3', '"@a''b|A3" no lower / "@a''b|A3" no upper');
        Observer.Expect('%1=a b*', '"a b*|B3" no lower / "a b*|B3" no upper');
        Observer.Expect('%1=a&*', '"''a&*''|B3" no lower / "''a&*''|B3" no upper');
        Observer.Expect('%1=a|*', '"''a|*''|B3" no lower / "''a|*''|B3" no upper');
        Observer.Expect('%1=a)*', '"''a)*''|B3" no lower / "''a)*''|B3" no upper');
        Observer.Expect('%1=a''*', '"a''*|B3" no lower / "a''*|B3" no upper');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_TextPatternBlankAtTheEnds_NoBoundInQuotes()
    var
        Observer: Codeunit "Probe Observer";
        Universal: Record "ALT Universal";
    begin
        Initialize();
        Observer.Observe('''a* ''|b3', Short(TextList('''a* ''|b3')));
        Observer.Observe('b3|'' a*''', Short(TextList('b3|'' a*''')));
        Observer.Observe('<>''a* ''|b3', Short(TextList('<>''a* ''|b3')));
        Universal.SetFilter("Text Field", '%1|B3', 'a* ');
        Observer.Observe('%1=a* ', Short(ListBounds(Universal, Universal.FieldNo("Text Field"))));
        Universal.SetFilter("Text Field", '%1|B3', ' a*');
        Observer.Observe('%1= a*', Short(ListBounds(Universal, Universal.FieldNo("Text Field"))));
        Observer.Expect('''a* ''|b3', '"''a* ''|b3" no lower / "''a* ''|b3" no upper');
        Observer.Expect('b3|'' a*''', '"b3|'' a*''" no lower / "b3|'' a*''" no upper');
        Observer.Expect('<>''a* ''|b3', '"<>''a* ''|b3" no lower / "<>''a* ''|b3" no upper');
        Observer.Expect('%1=a* ', '"''a* ''|B3" no lower / "''a* ''|B3" no upper');
        Observer.Expect('%1= a*', '"'' a*''|B3" no lower / "'' a*''|B3" no upper');
        Observer.Verify();
    end;
}
