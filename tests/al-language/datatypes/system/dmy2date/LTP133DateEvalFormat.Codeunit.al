// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-dmy2date-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); declares enum 74044, table 74045
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: DMY2Date with one or two arguments (day, then day and month; the rest comes from today or from WorkDate, compared as relations, never as dates of today); Evaluate of decimal-looking text into Integer and BigInteger; Format of a Record with a field of every scalar type (defaults, filled, temporary, with a length, with standard formats)
// BC versions: 29 (27 and 28 by CI)

enum 74044 "LT P133 Kind"
{
    Extensible = true;

    value(0; None) { }
    value(1; First) { Caption = 'First Caption'; }
    value(2; Second) { }
}

table 74045 "LT P133 All Types"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[20]) { }
        field(3; Cd; Code[10]) { }
        field(4; Dec; Decimal) { }
        field(5; Bool; Boolean) { }
        field(6; Opt; Option) { OptionMembers = Zero,One,Two; }
        field(7; Kind; Enum "LT P133 Kind") { }
        field(8; Dt; Date) { }
        field(9; Tm; Time) { }
        field(10; DtTm; DateTime) { }
        field(11; Big; BigInteger) { }
        field(12; G; Guid) { }
        field(13; Dur; Duration) { }
        field(14; Bl; Blob) { }
        field(15; Rid; RecordId) { }
        field(16; Int2; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 90541 "LT NP3 Fmt Flow"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Cd; Code[10]) { }
        field(3; Dt; Date) { }
        field(4; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT P133 All Types");
        }
        field(5; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 74046 "LT P133 Date Eval Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryDay(Day: Integer; var Result: Date)
    begin
        Result := DMY2Date(Day);
    end;

    [TryFunction]
    local procedure TryDayMonth(Day: Integer; Month: Integer; var Result: Date)
    begin
        Result := DMY2Date(Day, Month);
    end;

    [TryFunction]
    local procedure TryDayMonthYear(Day: Integer; Month: Integer; Year: Integer; var Result: Date)
    begin
        Result := DMY2Date(Day, Month, Year);
    end;

    // The text of an error with the year of today hidden.
    local procedure Scrubbed(): Text
    begin
        exit(GetLastErrorText().Replace(Format(Date2DMY(Today(), 3)), '<year>'));
    end;

    local procedure Relation(Value: Date; Reference: Date; DayOf: Integer): Text
    begin
        exit(Format(Date2DMY(Value, 1)) + '|month same=' + Format(Date2DMY(Value, 2) = Date2DMY(Reference, 2)) + '|year same=' + Format(Date2DMY(Value, 3) = Date2DMY(Reference, 3)));
    end;

    [Test]
    procedure P133_DMY2Date_DayOnly_And_DayMonth_RelativeToToday()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        Observer.Observe('day 15', Relation(DMY2Date(15), Today(), 15));
        Observer.Observe('day 1', Relation(DMY2Date(1), Today(), 1));
        Observer.Observe('day 28', Relation(DMY2Date(28), Today(), 28));
        Observer.Observe('day 15 month 3', Format(Date2DMY(DMY2Date(15, 3), 1)) + '/' + Format(Date2DMY(DMY2Date(15, 3), 2)));
        Observer.Observe('day 15 month 3 year is today year', Format(Date2DMY(DMY2Date(15, 3), 3) = Date2DMY(Today(), 3)));
        Observer.Observe('day 1 month 12 year is today year', Format(Date2DMY(DMY2Date(1, 12), 3) = Date2DMY(Today(), 3)));
        Observer.Observe('day 28 month 2 year is today year', Format(Date2DMY(DMY2Date(28, 2), 3) = Date2DMY(Today(), 3)));
        Observer.Observe('three args same as two for the year of today', Format(DMY2Date(15, 3) = DMY2Date(15, 3, Date2DMY(Today(), 3))));
        Observer.Observe('one arg same as three for month and year of today', Format(DMY2Date(15) = DMY2Date(15, Date2DMY(Today(), 2), Date2DMY(Today(), 3))));
        Observer.Observe('day 15 ok', Format(TryDay(15, D)));
        Observer.Expect('day 15', '15|month same=Yes|year same=Yes');
        Observer.Expect('day 1', '1|month same=Yes|year same=Yes');
        Observer.Expect('day 28', '28|month same=Yes|year same=Yes');
        Observer.Expect('day 15 month 3', '15/3');
        Observer.Expect('day 15 month 3 year is today year', 'Yes');
        Observer.Expect('day 1 month 12 year is today year', 'Yes');
        Observer.Expect('day 28 month 2 year is today year', 'Yes');
        Observer.Expect('three args same as two for the year of today', 'Yes');
        Observer.Expect('one arg same as three for month and year of today', 'Yes');
        Observer.Expect('day 15 ok', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P133_DMY2Date_DayOnly_FollowsWorkDateOrToday()
    var
        Observer: Codeunit "Probe Observer";
        OldWorkDate: Date;
    begin
        OldWorkDate := WorkDate();
        WorkDate(DMY2Date(10, 2, 2000));
        Observer.Observe('day only: month is workdate month', Format(Date2DMY(DMY2Date(15), 2) = 2));
        Observer.Observe('day only: year is workdate year', Format(Date2DMY(DMY2Date(15), 3) = 2000));
        Observer.Observe('day only: month is today month', Format(Date2DMY(DMY2Date(15), 2) = Date2DMY(Today(), 2)));
        Observer.Observe('day only: year is today year', Format(Date2DMY(DMY2Date(15), 3) = Date2DMY(Today(), 3)));
        Observer.Observe('day month: year is workdate year', Format(Date2DMY(DMY2Date(15, 3), 3) = 2000));
        Observer.Observe('day month: year is today year', Format(Date2DMY(DMY2Date(15, 3), 3) = Date2DMY(Today(), 3)));
        WorkDate(OldWorkDate);
        Observer.Expect('day only: month is workdate month', 'No');
        Observer.Expect('day only: year is workdate year', 'No');
        Observer.Expect('day only: month is today month', 'Yes');
        Observer.Expect('day only: year is today year', 'Yes');
        Observer.Expect('day month: year is workdate year', 'No');
        Observer.Expect('day month: year is today year', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P133_DMY2Date_ShortForms_Errors()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
        LastDay: Text;
    begin
        // With the day alone, DMY2Date takes the month of Today, so the upper bound of the day is the length of the
        // current month (31 in October, 30 in November): build it from Today instead of fixing it.
        LastDay := Format(Date2DMY(CalcDate('<CM>', Today()), 1));
        Observer.Observe('day 0 ok', Format(TryDay(0, D)));
        Observer.Observe('day 0 error', Scrubbed());
        ClearLastError();
        Observer.Observe('day 32 ok', Format(TryDay(32, D)));
        Observer.Observe('day 32 error', Scrubbed());
        ClearLastError();
        Observer.Observe('day -1 ok', Format(TryDay(-1, D)));
        Observer.Observe('day -1 error', Scrubbed());
        ClearLastError();
        Observer.Observe('15 month 0 ok', Format(TryDayMonth(15, 0, D)));
        Observer.Observe('15 month 0 error', Scrubbed());
        ClearLastError();
        Observer.Observe('15 month 13 ok', Format(TryDayMonth(15, 13, D)));
        Observer.Observe('15 month 13 error', Scrubbed());
        ClearLastError();
        Observer.Observe('0 month 3 ok', Format(TryDayMonth(0, 3, D)));
        Observer.Observe('0 month 3 error', Scrubbed());
        ClearLastError();
        Observer.Observe('32 month 3 ok', Format(TryDayMonth(32, 3, D)));
        Observer.Observe('32 month 3 error', Scrubbed());
        ClearLastError();
        Observer.Observe('31 month 4 ok', Format(TryDayMonth(31, 4, D)));
        Observer.Observe('31 month 4 error', Scrubbed());
        ClearLastError();
        Observer.Observe('30 month 2 ok', Format(TryDayMonth(30, 2, D)));
        Observer.Observe('30 month 2 error', Scrubbed());
        ClearLastError();
        Observer.Observe('all three 30.2.2023 ok', Format(TryDayMonthYear(30, 2, 2023, D)));
        Observer.Observe('all three 30.2.2023 error', GetLastErrorText());
        ClearLastError();
        Observer.Expect('day 0 ok', 'No');
        Observer.Expect('day 0 error', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to ' + LastDay + '.');
        Observer.Expect('day 32 ok', 'No');
        Observer.Expect('day 32 error', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 32. The permitted range is: from 1 to ' + LastDay + '.');
        Observer.Expect('day -1 ok', 'No');
        Observer.Expect('day -1 error', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to ' + LastDay + '.');
        Observer.Expect('15 month 0 ok', 'No');
        Observer.Expect('15 month 0 error', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 12.');
        Observer.Expect('15 month 13 ok', 'No');
        Observer.Expect('15 month 13 error', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 13. The permitted range is: from 1 to 12.');
        Observer.Expect('0 month 3 ok', 'No');
        Observer.Expect('0 month 3 error', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 31.');
        Observer.Expect('32 month 3 ok', 'No');
        Observer.Expect('32 month 3 error', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 32. The permitted range is: from 1 to 31.');
        Observer.Expect('31 month 4 ok', 'No');
        Observer.Expect('31 month 4 error', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 31. The permitted range is: from 1 to 30.');
        Observer.Expect('30 month 2 ok', 'No');
        Observer.Expect('30 month 2 error', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 30. The permitted range is: from 1 to 28.');
        Observer.Expect('all three 30.2.2023 ok', 'No');
        Observer.Expect('all three 30.2.2023 error', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 30. The permitted range is: from 1 to 28.');
        Observer.Verify();
    end;

    // al-runner issue 6924: DMY2Date with all three arguments where one or more parts are out of range (a day and a month out of range together,
    // the 31st of February in a leap year, day 0, month 13, year 0, and a valid day and month in year 0). Result: ok and the date, or the error text and code.
    local procedure P133Dmy(Day: Integer; Month: Integer; Year: Integer): Text
    var
        D: Date;
        R: Text;
    begin
        ClearLastError();
        if TryDayMonthYear(Day, Month, Year, D) then
            R := 'ok|' + Format(D, 0, 9)
        else
            R := GetLastErrorText() + '|' + GetLastErrorCode();
        ClearLastError();
        exit(R);
    end;

    [Test]
    procedure P133_DMY2Date_ThreeArgs_OutOfRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('57.52.2076', P133Dmy(57, 52, 2076));
        Observer.Observe('31.2.2024', P133Dmy(31, 2, 2024));
        Observer.Observe('29.2.2024', P133Dmy(29, 2, 2024));
        Observer.Observe('0.1.2024', P133Dmy(0, 1, 2024));
        Observer.Observe('1.13.2024', P133Dmy(1, 13, 2024));
        Observer.Observe('1.1.0', P133Dmy(1, 1, 0));
        Observer.Expect('57.52.2076', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 52. The permitted range is: from 1 to 12.|OutsidePermittedRange');
        Observer.Expect('31.2.2024', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 31. The permitted range is: from 1 to 29.|OutsidePermittedRange');
        Observer.Expect('29.2.2024', 'ok|2024-02-29');
        Observer.Expect('0.1.2024', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 31.|OutsidePermittedRange');
        Observer.Expect('1.13.2024', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 13. The permitted range is: from 1 to 12.|OutsidePermittedRange');
        Observer.Expect('1.1.0', 'ok|0001-01-02');
        Observer.Verify();
    end;

    [Test]
    procedure P133_DMY2Date_ThreeArgs_SeveralPartsOutOfRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('32.13.2024', P133Dmy(32, 13, 2024));
        Observer.Observe('0.0.2024', P133Dmy(0, 0, 2024));
        Observer.Observe('57.52.0', P133Dmy(57, 52, 0));
        Observer.Observe('31.2.0', P133Dmy(31, 2, 0));
        Observer.Observe('1.1.10000', P133Dmy(1, 1, 10000));
        Observer.Observe('1.1.-1', P133Dmy(1, 1, -1));
        Observer.Observe('31.12.9999', P133Dmy(31, 12, 9999));
        Observer.Observe('1.1.1', P133Dmy(1, 1, 1));
        Observer.Expect('32.13.2024', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 13. The permitted range is: from 1 to 12.|OutsidePermittedRange');
        Observer.Expect('0.0.2024', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 12.|OutsidePermittedRange');
        Observer.Expect('57.52.0', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 52. The permitted range is: from 1 to 12.|OutsidePermittedRange');
        Observer.Expect('31.2.0', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.|OutsidePermittedRange');
        Observer.Expect('1.1.10000', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 10000. The permitted range is: from 1 to 9999.|OutsidePermittedRange');
        Observer.Expect('1.1.-1', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 9999.|OutsidePermittedRange');
        Observer.Expect('31.12.9999', 'ok|9999-12-31');
        Observer.Expect('1.1.1', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure P133_DMY2Date_ThreeArgs_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        asserterror D := DMY2Date(57, 52, 2076);
        Observer.ObserveError('57.52.2076');
        asserterror D := DMY2Date(31, 2, 2024);
        Observer.ObserveError('31.2.2024');
        asserterror D := DMY2Date(0, 1, 2024);
        Observer.ObserveError('0.1.2024');
        asserterror D := DMY2Date(1, 13, 2024);
        Observer.ObserveError('1.13.2024');
        Observer.Expect('57.52.2076|text', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 52. The permitted range is: from 1 to 12.');
        Observer.Expect('57.52.2076|code', 'OutsidePermittedRange');
        Observer.Expect('31.2.2024|text', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 31. The permitted range is: from 1 to 29.');
        Observer.Expect('31.2.2024|code', 'OutsidePermittedRange');
        Observer.Expect('0.1.2024|text', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 31.');
        Observer.Expect('0.1.2024|code', 'OutsidePermittedRange');
        Observer.Expect('1.13.2024|text', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 13. The permitted range is: from 1 to 12.');
        Observer.Expect('1.13.2024|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    local procedure P133Parts(D: Date): Text
    begin
        if D = 0D then
            exit('0D');
        exit(Format(Date2DMY(D, 1)) + '.' + Format(Date2DMY(D, 2)) + '.' + Format(Date2DMY(D, 3)));
    end;

    // Year 0: DMY2Date(1, 1, 0) does not raise, with literal or variable arguments and inside a TryFunction: it gives a date whose Date2DMY
    // parts are 1, 1 and 0 and that Format(D, 0, 9) writes as 0001-01-02 (DMY2Date(1, 1, 1) is 0D). Any other day and month in year 0
    // (15.6.0, 31.2.0) raises the parameter 3 error.
    [Test]
    procedure P133_DMY2Date_YearZero_LiteralArgs_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        D := DMY2Date(1, 1, 0);
        Observer.Observe('1.1.0 literal', P133Parts(D) + '|' + Format(D, 0, 9));
        asserterror D := DMY2Date(15, 6, 0);
        Observer.ObserveError('15.6.0 literal');
        Observer.Expect('1.1.0 literal', '1.1.0|0001-01-02');
        Observer.Expect('15.6.0 literal|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.');
        Observer.Expect('15.6.0 literal|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure P133_DMY2Date_YearZero_VariableArgs_Direct()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
        Day: Integer;
        Month: Integer;
        Year: Integer;
    begin
        Day := 1;
        Month := 1;
        Year := 0;
        D := DMY2Date(Day, Month, Year);
        Observer.Observe('1.1.0 variables', P133Parts(D) + '|' + Format(D, 0, 9));
        Observer.Expect('1.1.0 variables', '1.1.0|0001-01-02');
        Observer.Verify();
    end;

    [Test]
    procedure P133_DMY2Date_YearZero_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryDayMonthYear(1, 1, 0, D);
        Observer.Observe('try 1.1.0', Format(Ok) + '|' + P133Parts(D) + '|' + GetLastErrorText());
        ClearLastError();
        Ok := TryDayMonthYear(15, 6, 0, D);
        Observer.Observe('try 15.6.0', Format(Ok) + '|' + P133Parts(D) + '|' + GetLastErrorText());
        ClearLastError();
        Observer.Expect('try 1.1.0', 'Yes|1.1.0|');
        Observer.Expect('try 15.6.0', 'No|1.1.0|The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.');
        Observer.Verify();
    end;

    [Test]
    procedure P133_DMY2Date_YearOne()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        D := DMY2Date(1, 1, 1);
        Observer.Observe('1.1.1 parts', P133Parts(D));
        Observer.Observe('1.1.1 is 0D', Format(D = 0D));
        Observer.Observe('1.1.1 format', Format(D, 0, 9));
        D := DMY2Date(2, 1, 1);
        Observer.Observe('2.1.1 format', Format(D, 0, 9));
        Observer.Expect('1.1.1 parts', '0D');
        Observer.Expect('1.1.1 is 0D', 'Yes');
        Observer.Expect('1.1.1 format', '');
        Observer.Expect('2.1.1 format', '0001-01-02');
        Observer.Verify();
    end;
}
