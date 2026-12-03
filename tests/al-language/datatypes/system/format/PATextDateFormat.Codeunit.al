// Observe-only probes (writer A). Rows: Format milliseconds/standard numbers, Trim, text edge functions, DelChr,
// time zone of CreateDateTime, closing dates, Date2DWY, CalcDate, DateFormula Evaluate, Format strings, Option format.
table 69802 "PA Fmt Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Opt; Option) { OptionMembers = Alpha,Beta,Gamma; OptionCaption = 'First,Second,Third'; }
        field(3; OptNoCaption; Option) { OptionMembers = Xx,Yy; }
        field(4; Dec; Decimal) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 69804 "PA Text Date Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Format_MillisecondsTimeDateTimeDuration()
    var
        O: Codeunit "Probe Observer";
        T: Time;
        Dt: DateTime;
        Du: Duration;
    begin
        T := 120000T + 7;
        O.Observe('time_7ms_f9', Format(T, 0, 9));
        O.Observe('time_7ms_f2', Format(T, 0, 2));
        O.Observe('time_7ms_f0', Format(T, 0, 0));
        T := 120000T;
        O.Observe('time_0ms_f9', Format(T, 0, 9));
        O.Observe('time_0ms_f2', Format(T, 0, 2));
        T := 120000T + 120;
        O.Observe('time_120ms_f9', Format(T, 0, 9));
        T := 120000T + 500;
        O.Observe('time_500ms_f9', Format(T, 0, 9));
        Dt := CreateDateTime(DMY2Date(15, 1, 2024), 120000T + 7);
        O.Observe('dt_7ms_f9', Format(Dt, 0, 9));
        O.Observe('dt_7ms_f0', Format(Dt, 0, 0));
        Dt := CreateDateTime(DMY2Date(15, 1, 2024), 120000T + 500);
        O.Observe('dt_500ms_f9', Format(Dt, 0, 9));
        Dt := CreateDateTime(DMY2Date(15, 1, 2024), 120000T);
        O.Observe('dt_0ms_f9', Format(Dt, 0, 9));
        Du := 1500;
        O.Observe('dur_1500_f9', Format(Du, 0, 9));
        Du := 12;
        O.Observe('dur_12_f9', Format(Du, 0, 9));
        Du := 1;
        O.Observe('dur_1_f9', Format(Du, 0, 9));
        Du := 999;
        O.Observe('dur_999_f9', Format(Du, 0, 9));
        Du := 5;
        O.Observe('dur_5_f9', Format(Du, 0, 9));
        Du := 100;
        O.Observe('dur_100_f9', Format(Du, 0, 9));
        Du := 1000;
        O.Observe('dur_1000_f9', Format(Du, 0, 9));
        Du := 60000;
        O.Observe('dur_60000_f9', Format(Du, 0, 9));
        Du := 90061001;
        O.Observe('dur_1d1h1m1s1ms_f9', Format(Du, 0, 9));
        O.Expect('time_7ms_f9', '12:00:00.007');
        O.Expect('time_7ms_f2', '120000.007T');
        O.Expect('time_7ms_f0', '12:00:00 PM');
        O.Expect('time_0ms_f9', '12:00:00');
        O.Expect('time_0ms_f2', '120000T');
        O.Expect('time_120ms_f9', '12:00:00.12');
        O.Expect('time_500ms_f9', '12:00:00.5');
        O.Expect('dt_7ms_f9', '2024-01-15T12:00:00.007Z');
        O.Expect('dt_7ms_f0', '01/15/24 12:00 PM');
        O.Expect('dt_500ms_f9', '2024-01-15T12:00:00.5Z');
        O.Expect('dt_0ms_f9', '2024-01-15T12:00:00Z');
        O.Expect('dur_1500_f9', 'P0DT0H0M1.5S');
        O.Expect('dur_12_f9', 'P0DT0H0M0.012S');
        O.Expect('dur_1_f9', 'P0DT0H0M0.001S');
        O.Expect('dur_999_f9', 'P0DT0H0M0.999S');
        O.Expect('dur_5_f9', 'P0DT0H0M0.005S');
        O.Expect('dur_100_f9', 'P0DT0H0M0.1S');
        O.Expect('dur_1000_f9', 'P0DT0H0M1.0S');
        O.Expect('dur_60000_f9', 'P0DT0H1M0.0S');
        O.Expect('dur_1d1h1m1s1ms_f9', 'P1DT1H1M1.001S');
        O.Verify();
    end;

    [Test]
    procedure Format_StandardNumbers_Time()
    var
        O: Codeunit "Probe Observer";
        T: Time;
        i: Integer;
    begin
        T := 134509T + 7;
        for i := 0 to 10 do
            O.Observe('time_fmt_' + Format(i), FmtTime(T, i));
        T := 134509T;
        for i := 0 to 10 do
            O.Observe('time_0ms_fmt_' + Format(i), FmtTime(T, i));
        O.Expect('time_fmt_0', '[ 1:45:09 PM]');
        O.Expect('time_fmt_1', '[ 1:45:09.007 PM]');
        O.Expect('time_fmt_2', '[134509.007T]');
        O.Expect('time_fmt_3', 'ERR:Standard format number 3 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_fmt_4', 'ERR:Standard format number 4 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_fmt_5', 'ERR:Standard format number 5 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_fmt_6', 'ERR:Standard format number 6 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_fmt_7', 'ERR:Standard format number 7 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_fmt_8', 'ERR:Standard format number 8 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_fmt_9', '[13:45:09.007]');
        O.Expect('time_fmt_10', 'ERR:Standard format number 10 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_0ms_fmt_0', '[ 1:45:09 PM]');
        O.Expect('time_0ms_fmt_1', '[ 1:45:09 PM]');
        O.Expect('time_0ms_fmt_2', '[134509T]');
        O.Expect('time_0ms_fmt_3', 'ERR:Standard format number 3 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_0ms_fmt_4', 'ERR:Standard format number 4 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_0ms_fmt_5', 'ERR:Standard format number 5 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_0ms_fmt_6', 'ERR:Standard format number 6 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_0ms_fmt_7', 'ERR:Standard format number 7 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_0ms_fmt_8', 'ERR:Standard format number 8 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Expect('time_0ms_fmt_9', '[13:45:09]');
        O.Expect('time_0ms_fmt_10', 'ERR:Standard format number 10 does not exist for the type ''Time''./InvalidStandardFormat');
        O.Verify();
    end;

    local procedure FmtTime(T: Time; N: Integer): Text
    var
        R: Text;
    begin
        if FmtTimeF(T, N, R) then
            exit('[' + R + ']');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure FmtTimeF(T: Time; N: Integer; var R: Text)
    begin
        R := Format(T, 0, N);
    end;

    [Test]
    procedure Format_StandardNumbers_DateTime()
    var
        O: Codeunit "Probe Observer";
        Dt: DateTime;
        i: Integer;
    begin
        Dt := CreateDateTime(DMY2Date(5, 3, 2024), 134509T + 7);
        for i := 0 to 10 do
            O.Observe('dt_fmt_' + Format(i), FmtDt(Dt, i));
        Dt := CreateDateTime(DMY2Date(5, 3, 2024), 134509T);
        for i := 0 to 10 do
            O.Observe('dt_0ms_fmt_' + Format(i), FmtDt(Dt, i));
        O.Expect('dt_fmt_0', '[03/05/24 01:45 PM]');
        O.Expect('dt_fmt_1', '[03/05/24 01:45:09.007 PM]');
        O.Expect('dt_fmt_2', '[03/05/24 01:45 PM]');
        O.Expect('dt_fmt_3', '[03/05/24 01:45:09 PM]');
        O.Expect('dt_fmt_4', 'ERR:Standard format number 4 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_fmt_5', 'ERR:Standard format number 5 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_fmt_6', 'ERR:Standard format number 6 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_fmt_7', 'ERR:Standard format number 7 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_fmt_8', 'ERR:Standard format number 8 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_fmt_9', '[2024-03-05T13:45:09.007Z]');
        O.Expect('dt_fmt_10', 'ERR:Standard format number 10 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_0ms_fmt_0', '[03/05/24 01:45 PM]');
        O.Expect('dt_0ms_fmt_1', '[03/05/24 01:45:09 PM]');
        O.Expect('dt_0ms_fmt_2', '[03/05/24 01:45 PM]');
        O.Expect('dt_0ms_fmt_3', '[03/05/24 01:45:09 PM]');
        O.Expect('dt_0ms_fmt_4', 'ERR:Standard format number 4 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_0ms_fmt_5', 'ERR:Standard format number 5 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_0ms_fmt_6', 'ERR:Standard format number 6 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_0ms_fmt_7', 'ERR:Standard format number 7 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_0ms_fmt_8', 'ERR:Standard format number 8 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Expect('dt_0ms_fmt_9', '[2024-03-05T13:45:09Z]');
        O.Expect('dt_0ms_fmt_10', 'ERR:Standard format number 10 does not exist for the type ''DateTime''./InvalidStandardFormat');
        O.Verify();
    end;

    local procedure FmtDt(T: DateTime; N: Integer): Text
    var
        R: Text;
    begin
        if FmtDtF(T, N, R) then
            exit('[' + R + ']');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure FmtDtF(T: DateTime; N: Integer; var R: Text)
    begin
        R := Format(T, 0, N);
    end;

    [Test]
    procedure Format_StandardNumbers_DurationAndDate()
    var
        O: Codeunit "Probe Observer";
        Du: Duration;
        D: Date;
        i: Integer;
    begin
        Du := 90061001;
        for i := 0 to 10 do
            O.Observe('duration_fmt_' + Format(i), FmtDu(Du, i));
        D := DMY2Date(5, 3, 2024);
        for i := 0 to 12 do
            O.Observe('date_fmt_' + Format(i), FmtD(D, i));
        O.Expect('duration_fmt_0', '[1 day 1 hour 1 minute 1 second 1 millisecond]');
        O.Expect('duration_fmt_1', '[1 day 1 hour 1 minute 1 second 1 millisecond]');
        O.Expect('duration_fmt_2', '[1 0 1 2 1 4 1 6 1 8]');
        O.Expect('duration_fmt_3', 'ERR:Standard format number 3 does not exist for the type ''Duration''./InvalidStandardFormat');
        O.Expect('duration_fmt_4', 'ERR:Standard format number 4 does not exist for the type ''Duration''./InvalidStandardFormat');
        O.Expect('duration_fmt_5', 'ERR:Standard format number 5 does not exist for the type ''Duration''./InvalidStandardFormat');
        O.Expect('duration_fmt_6', 'ERR:Standard format number 6 does not exist for the type ''Duration''./InvalidStandardFormat');
        O.Expect('duration_fmt_7', 'ERR:Standard format number 7 does not exist for the type ''Duration''./InvalidStandardFormat');
        O.Expect('duration_fmt_8', 'ERR:Standard format number 8 does not exist for the type ''Duration''./InvalidStandardFormat');
        O.Expect('duration_fmt_9', '[P1DT1H1M1.001S]');
        O.Expect('duration_fmt_10', 'ERR:Standard format number 10 does not exist for the type ''Duration''./InvalidStandardFormat');
        O.Expect('date_fmt_0', '[03/05/24]');
        O.Expect('date_fmt_1', '[03/05/24]');
        O.Expect('date_fmt_2', '[030524D]');
        O.Expect('date_fmt_3', '[24/03/05]');
        O.Expect('date_fmt_4', '[March 5, 2024]');
        O.Expect('date_fmt_5', '[030524]');
        O.Expect('date_fmt_6', '[240305]');
        O.Expect('date_fmt_7', '[Mar 5, 2024]');
        O.Expect('date_fmt_8', 'ERR:Standard format number 8 does not exist for the type ''Date''./InvalidStandardFormat');
        O.Expect('date_fmt_9', '[2024-03-05]');
        O.Expect('date_fmt_10', 'ERR:Standard format number 10 does not exist for the type ''Date''./InvalidStandardFormat');
        O.Expect('date_fmt_11', 'ERR:Standard format number 11 does not exist for the type ''Date''./InvalidStandardFormat');
        O.Expect('date_fmt_12', 'ERR:Standard format number 12 does not exist for the type ''Date''./InvalidStandardFormat');
        O.Verify();
    end;

    local procedure FmtDu(T: Duration; N: Integer): Text
    var
        R: Text;
    begin
        if FmtDuF(T, N, R) then
            exit('[' + R + ']');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure FmtDuF(T: Duration; N: Integer; var R: Text)
    begin
        R := Format(T, 0, N);
    end;

    local procedure FmtD(T: Date; N: Integer): Text
    var
        R: Text;
    begin
        if FmtDF(T, N, R) then
            exit('[' + R + ']');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure FmtDF(T: Date; N: Integer; var R: Text)
    begin
        R := Format(T, 0, N);
    end;

    [Test]
    procedure Format_FormatStrings_Date()
    var
        O: Codeunit "Probe Observer";
        D: Date;
    begin
        D := DMY2Date(5, 3, 2005);
        O.Observe('day', Format(D, 0, '<Day>'));
        O.Observe('day_2', Format(D, 0, '<Day,2>'));
        O.Observe('month', Format(D, 0, '<Month>'));
        O.Observe('month_2', Format(D, 0, '<Month,2>'));
        O.Observe('year', Format(D, 0, '<Year>'));
        O.Observe('year_2005_year4', Format(D, 0, '<Year4>'));
        O.Observe('year_1999', Format(DMY2Date(5, 3, 1999), 0, '<Year>'));
        O.Observe('year_1905', Format(DMY2Date(5, 3, 1905), 0, '<Year>'));
        O.Observe('year_2105', Format(DMY2Date(5, 3, 2105), 0, '<Year>'));
        O.Observe('year_2009', Format(DMY2Date(5, 3, 2009), 0, '<Year>'));
        O.Observe('year_1930', Format(DMY2Date(5, 3, 1930), 0, '<Year>'));
        O.Observe('year_1929', Format(DMY2Date(5, 3, 1929), 0, '<Year>'));
        O.Observe('year_2029', Format(DMY2Date(5, 3, 2029), 0, '<Year>'));
        O.Observe('year_2030', Format(DMY2Date(5, 3, 2030), 0, '<Year>'));
        O.Observe('year_2000', Format(DMY2Date(5, 3, 2000), 0, '<Year>'));
        O.Observe('year_2001', Format(DMY2Date(5, 3, 2001), 0, '<Year>'));
        O.Observe('month_text', Format(D, 0, '<Month Text>'));
        O.Observe('closing_date_text', Format(ClosingDate(D), 0, '<Day>.<Month>.<Year4>'));
        O.Expect('day', '5');
        O.Expect('day_2', '05');
        O.Expect('month', '3');
        O.Expect('month_2', '03');
        O.Expect('year', '05');
        O.Expect('year_2005_year4', '2005');
        O.Expect('year_1999', '99');
        O.Expect('year_1905', '1905');
        O.Expect('year_2105', '2105');
        O.Expect('year_2009', '09');
        O.Expect('year_1930', '1930');
        O.Expect('year_1929', '1929');
        O.Expect('year_2029', '29');
        O.Expect('year_2030', '30');
        O.Expect('year_2000', '00');
        O.Expect('year_2001', '01');
        O.Expect('month_text', 'March');
        O.Expect('closing_date_text', '5.3.2005');
        O.Verify();
    end;

    [Test]
    procedure Format_FormatStrings_Number()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('sign_positive', Format(5, 0, '<Sign><Integer>'));
        O.Observe('sign_zero', Format(0, 0, '<Sign><Integer>'));
        O.Observe('sign_negative', Format(-5, 0, '<Sign><Integer>'));
        O.Observe('sign_pos_char', Format(5, 0, '<Sign,1><Integer>'));
        O.Observe('sign_pos_dec', Format(5.5, 0, '<Sign><Integer><Decimals>'));
        O.Observe('decimals_without_width', Format(1234.5, 0, '<Integer><Decimals>'));
        O.Observe('decimals_2', Format(1234.567, 0, '<Integer><Decimals,3>'));
        O.Observe('decimals_2_wide', Format(1234.5, 0, '<Integer><Decimals,5>'));
        O.Observe('integer_thousand', Format(1234567, 0, '<Integer Thousand>'));
        O.Observe('integer_thousand_width_10', Format(1234567, 0, '<Integer Thousand,10>'));
        O.Observe('integer_thousand_width_3', Format(1234567, 0, '<Integer Thousand,3>'));
        O.Observe('integer_width_5', Format(42, 0, '<Integer,5>'));
        asserterror O.Observe('integer_width_5_fill_0', Format(42, 0, '<Integer,5><Filler Character 0>'));
        O.ObserveError('integer_width_5_fill_0');
        asserterror O.Observe('integer_width_5_fill_x', Format(42, 0, '<Integer,5><Filler Character x>'));
        O.ObserveError('integer_width_5_fill_x');
        O.Observe('standard_format_1', Format(1234567.891, 0, 1));
        O.Observe('standard_format_2', Format(1234567.891, 0, 2));
        O.Observe('standard_format_0', Format(1234567.891, 0, 0));
        O.Observe('precision_decimals_neg', Format(-0.5, 0, '<Sign><Integer><Decimals>'));
        O.Observe('standard_format_3', Format(1234567.891, 0, 3));
        O.Observe('standard_format_4', Format(1234567.891, 0, 4));
        O.Expect('sign_positive', '5');
        O.Expect('sign_zero', '0');
        O.Expect('sign_negative', '-5');
        O.Expect('sign_pos_char', ' 5');
        O.Expect('sign_pos_dec', '5.5');
        O.Expect('decimals_without_width', '1234.5');
        O.Expect('decimals_2', '1234***');
        O.Expect('decimals_2_wide', '1234.5000');
        O.Expect('integer_thousand', '1,234,567');
        O.Expect('integer_thousand_width_10', ' 1,234,567');
        O.Expect('integer_thousand_width_3', '***');
        O.Expect('integer_width_5', '   42');
        O.Expect('integer_width_5_fill_0|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer,5><Filler Character 0>');
        O.Expect('integer_width_5_fill_0|code', 'InvalidFormatString');
        O.Expect('integer_width_5_fill_x|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer,5><Filler Character x>');
        O.Expect('integer_width_5_fill_x|code', 'InvalidFormatString');
        O.Expect('standard_format_1', '1234567.891');
        O.Expect('standard_format_2', '1234567.891');
        O.Expect('standard_format_0', '1,234,567.891');
        O.Expect('precision_decimals_neg', '-0.5');
        O.Expect('standard_format_3', '1,234,567.891 ');
        O.Expect('standard_format_4', '1234567.891 ');
        O.Verify();
    end;

    [Test]
    procedure Format_OptionFieldAndOptionVariable()
    var
        O: Codeunit "Probe Observer";
        R: Record "PA Fmt Row";
        Opt: Option Red,Green,Blue;
        i: Integer;
    begin
        R.Opt := R.Opt::Beta;
        R.OptNoCaption := R.OptNoCaption::Yy;
        O.Observe('field_default', Format(R.Opt));
        O.Observe('field_f0', Format(R.Opt, 0, 0));
        O.Observe('field_f1', Format(R.Opt, 0, 1));
        O.Observe('field_f2', Format(R.Opt, 0, 2));
        O.Observe('field_f9', Format(R.Opt, 0, 9));
        O.Observe('field_len3', Format(R.Opt, 3));
        O.Observe('field_len3_f2', Format(R.Opt, 3, 2));
        O.Observe('field_nocaption_default', Format(R.OptNoCaption));
        O.Observe('field_nocaption_f9', Format(R.OptNoCaption, 0, 9));
        Opt := Opt::Green;
        O.Observe('var_default', Format(Opt));
        O.Observe('var_f9', Format(Opt, 0, 9));
        O.Observe('var_f2', Format(Opt, 0, 2));
        asserterror O.Observe('integer_cast_default', Format(R.Opt, 0, '<Integer>'));
        O.ObserveError('integer_cast_default');
        O.Observe('field_caption_via_record_format', Format(R));
        O.Expect('field_default', 'Second');
        O.Expect('field_f0', 'Second');
        O.Expect('field_f1', 'Second');
        O.Expect('field_f2', '1');
        O.Expect('field_f9', '1');
        O.Expect('field_len3', 'Sec');
        O.Expect('field_len3_f2', '1  ');
        O.Expect('field_nocaption_default', 'Yy');
        O.Expect('field_nocaption_f9', '1');
        O.Expect('var_default', 'Green');
        O.Expect('var_f9', '1');
        O.Expect('var_f2', '1');
        O.Expect('integer_cast_default|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer>');
        O.Expect('integer_cast_default|code', 'InvalidFormatString');
        O.Expect('field_caption_via_record_format', '0\tSecond\tYy\t0');
        O.Verify();
    end;

    [Test]
    procedure Format_DecimalInRecordFormat()
    var
        O: Codeunit "Probe Observer";
        R: Record "PA Fmt Row";
    begin
        R.Id := 1;
        R.Dec := 1234.5;
        O.Observe('format_decimal_default', Format(R.Dec));
        O.Observe('format_decimal_f9', Format(R.Dec, 0, 9));
        O.Observe('format_decimal_f1', Format(R.Dec, 0, 1));
        O.Observe('format_record', Format(R));
        O.Expect('format_decimal_default', '1,234.5');
        O.Expect('format_decimal_f9', '1234.5');
        O.Expect('format_decimal_f1', '1234.5');
        O.Expect('format_record', '1\tFirst\tXx\t1,234.5');
        O.Verify();
    end;
}
