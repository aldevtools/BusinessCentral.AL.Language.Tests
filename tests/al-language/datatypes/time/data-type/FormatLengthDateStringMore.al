// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-string-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); helper codeunit 96388 "FLN Fmt" (FormatLengthHelper.al); own table 87290 "FLN Date Row", codeunit 87291
// Probe: runner issue 9781, next to FormatLengthDateString.al. Measured on BC 27.5, 28.5 and 29.0; every literal asserted below is what BC produced.
// Facts: Format(Value, Length, FormatString) for the Date strings '<Day,2><Month,2><Year4>', '<Year,2><Month,2><Day,2>',
//   '<Day,2>.<Month,2>.<Year4>.', '<Day,2>/<Month,2>/<Year4>' and '-<Month,2>-<Day,2>' (a defined Date with day and month below 10,
//   another Date, a closing Date, 0D; lengths equal to, shorter and longer than the text, both signs), the first string on a Date
//   field of a temporary record (directly and as a StrSubstNo argument, under GlobalLanguage 1033) and on a DateTime, and the Time
//   strings with <Hours,2>, <Hours24>, <Hours24,2> and <Filler Character,0> on a Time, 0T and a DateTime.
//   Date_MonthYear4_* (the last two tests): '<Month,2>/<Year4>' (text of 7 characters) on 2026-11-23, 2027-01-07, 2026-12-31 and 0D, lengths 0, 1 to 12
//   and negative ones (runner issue 9781, corpus issue 2251). These two tests were measured on BC 28.5 only; 27.5 and 29.0 first run in CI.
// Results: see the Expect lines of each test.
// BC versions: 27.5, 28.5, 29.0

table 87290 "FLN Date Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Doc Date"; Date) { }
        field(3; "Doc Time"; Time) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 87291 "FLN Date String Lengths 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // '<Day,2><Month,2><Year4>' on 2026-03-07 (day and month below 10) and on 2025-12-31.
    [Test]
    procedure Date_DayMonthYear4_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        D2: Date;
        S: Text;
    begin
        D := DMY2Date(7, 3, 2026);
        D2 := DMY2Date(31, 12, 2025);
        S := '<Day,2><Month,2><Year4>';
        Observer.Observe('D L=0', F.DateS(D, 0, S));
        Observer.Observe('D L=8', F.DateS(D, 8, S));
        Observer.Observe('D L=1', F.DateS(D, 1, S));
        Observer.Observe('D L=6', F.DateS(D, 6, S));
        Observer.Observe('D L=7', F.DateS(D, 7, S));
        Observer.Observe('D L=9', F.DateS(D, 9, S));
        Observer.Observe('D L=11', F.DateS(D, 11, S));
        Observer.Observe('D L=-8', F.DateS(D, -8, S));
        Observer.Observe('D L=-1', F.DateS(D, -1, S));
        Observer.Observe('D L=-6', F.DateS(D, -6, S));
        Observer.Observe('D L=-7', F.DateS(D, -7, S));
        Observer.Observe('D L=-9', F.DateS(D, -9, S));
        Observer.Observe('D L=-11', F.DateS(D, -11, S));
        Observer.Observe('D2 L=8', F.DateS(D2, 8, S));
        Observer.Observe('D2 L=-8', F.DateS(D2, -8, S));
        Observer.Expect('D L=0', '[07032026]');
        Observer.Expect('D L=8', '[07032026]');
        Observer.Expect('D L=1', '[0]');
        Observer.Expect('D L=6', '[070320]');
        Observer.Expect('D L=7', '[0703202]');
        Observer.Expect('D L=9', '[ 07032026]');
        Observer.Expect('D L=11', '[   07032026]');
        Observer.Expect('D L=-8', '[07032026]');
        Observer.Expect('D L=-1', '[0]');
        Observer.Expect('D L=-6', '[070320]');
        Observer.Expect('D L=-7', '[0703202]');
        Observer.Expect('D L=-9', '[07032026]');
        Observer.Expect('D L=-11', '[07032026]');
        Observer.Expect('D2 L=8', '[31122025]');
        Observer.Expect('D2 L=-8', '[31122025]');
        Observer.Verify();
    end;

    // '<Day,2><Month,2><Year4>' on ClosingDate(2026-03-07) and on 0D.
    [Test]
    procedure Date_DayMonthYear4_ClosingAndBlank()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        S: Text;
    begin
        D := DMY2Date(7, 3, 2026);
        S := '<Day,2><Month,2><Year4>';
        Observer.Observe('closing L=0', F.DateS(ClosingDate(D), 0, S));
        Observer.Observe('closing L=8', F.DateS(ClosingDate(D), 8, S));
        Observer.Observe('closing L=9', F.DateS(ClosingDate(D), 9, S));
        Observer.Observe('closing L=6', F.DateS(ClosingDate(D), 6, S));
        Observer.Observe('closing L=-8', F.DateS(ClosingDate(D), -8, S));
        Observer.Observe('closing L=-9', F.DateS(ClosingDate(D), -9, S));
        Observer.Observe('0D L=0', F.DateS(0D, 0, S));
        Observer.Observe('0D L=1', F.DateS(0D, 1, S));
        Observer.Observe('0D L=5', F.DateS(0D, 5, S));
        Observer.Observe('0D L=8', F.DateS(0D, 8, S));
        Observer.Observe('0D L=-5', F.DateS(0D, -5, S));
        Observer.Observe('0D L=-8', F.DateS(0D, -8, S));
        Observer.Expect('closing L=0', '[07032026]');
        Observer.Expect('closing L=8', '[07032026]');
        Observer.Expect('closing L=9', '[ 07032026]');
        Observer.Expect('closing L=6', '[070320]');
        Observer.Expect('closing L=-8', '[07032026]');
        Observer.Expect('closing L=-9', '[07032026]');
        Observer.Expect('0D L=0', '[]');
        Observer.Expect('0D L=1', '[ ]');
        Observer.Expect('0D L=5', '[     ]');
        Observer.Expect('0D L=8', '[        ]');
        Observer.Expect('0D L=-5', '[]');
        Observer.Expect('0D L=-8', '[]');
        Observer.Verify();
    end;

    // the reported shape: a Date field of a temporary record, a literal format string, Length 8, under GlobalLanguage 1033, directly and as a
    // StrSubstNo argument; and the twin control '<Year4><Month,2><Day,2>' on the same field.
    [Test]
    procedure DateField_DayMonthYear4_Length8()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "FLN Date Row" temporary;
        OldLanguage: Integer;
    begin
        OldLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row."Entry No." := 1;
        Row."Doc Date" := DMY2Date(7, 3, 2026);
        Row.Insert();
        Row.FindFirst();
        Observer.Observe('direct', '[' + Format(Row."Doc Date", 8, '<Day,2><Month,2><Year4>') + ']');
        Observer.Observe('strsubstno', '[' + StrSubstNo('%1%2', 'X', Format(Row."Doc Date", 8, '<Day,2><Month,2><Year4>')) + ']');
        Observer.Observe('direct -8', '[' + Format(Row."Doc Date", -8, '<Day,2><Month,2><Year4>') + ']');
        Observer.Observe('direct 6', '[' + Format(Row."Doc Date", 6, '<Day,2><Month,2><Year4>') + ']');
        Observer.Observe('twin Y4MD', '[' + Format(Row."Doc Date", 8, '<Year4><Month,2><Day,2>') + ']');
        Observer.Observe('twin Y4MD strsubstno', '[' + StrSubstNo('%1%2', 'X', Format(Row."Doc Date", 8, '<Year4><Month,2><Day,2>')) + ']');
        Row."Doc Date" := 0D;
        Observer.Observe('0D direct', '[' + Format(Row."Doc Date", 8, '<Day,2><Month,2><Year4>') + ']');
        Observer.Observe('0D strsubstno', '[' + StrSubstNo('%1%2', 'X', Format(Row."Doc Date", 8, '<Day,2><Month,2><Year4>')) + ']');
        GlobalLanguage(OldLanguage);
        Observer.Expect('direct', '[07032026]');
        Observer.Expect('strsubstno', '[X07032026]');
        Observer.Expect('direct -8', '[07032026]');
        Observer.Expect('direct 6', '[070320]');
        Observer.Expect('twin Y4MD', '[20260307]');
        Observer.Expect('twin Y4MD strsubstno', '[X20260307]');
        Observer.Expect('0D direct', '[        ]');
        Observer.Expect('0D strsubstno', '[X        ]');
        Observer.Verify();
    end;

    // '<Year,2><Month,2><Day,2>' (length 6) on 2026-03-07, 2025-12-31 and 0D.
    [Test]
    procedure Date_Year2MonthDay_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        D2: Date;
        S: Text;
    begin
        D := DMY2Date(7, 3, 2026);
        D2 := DMY2Date(31, 12, 2025);
        S := '<Year,2><Month,2><Day,2>';
        Observer.Observe('D L=0', F.DateS(D, 0, S));
        Observer.Observe('D L=6', F.DateS(D, 6, S));
        Observer.Observe('D L=5', F.DateS(D, 5, S));
        Observer.Observe('D L=9', F.DateS(D, 9, S));
        Observer.Observe('D L=-6', F.DateS(D, -6, S));
        Observer.Observe('D L=-5', F.DateS(D, -5, S));
        Observer.Observe('D L=-9', F.DateS(D, -9, S));
        Observer.Observe('D2 L=6', F.DateS(D2, 6, S));
        Observer.Observe('D2 L=-6', F.DateS(D2, -6, S));
        Observer.Observe('closing L=6', F.DateS(ClosingDate(D), 6, S));
        Observer.Observe('0D L=0', F.DateS(0D, 0, S));
        Observer.Observe('0D L=6', F.DateS(0D, 6, S));
        Observer.Observe('0D L=5', F.DateS(0D, 5, S));
        Observer.Observe('0D L=9', F.DateS(0D, 9, S));
        Observer.Observe('0D L=-6', F.DateS(0D, -6, S));
        Observer.Expect('D L=0', '[260307]');
        Observer.Expect('D L=6', '[260307]');
        Observer.Expect('D L=5', '[26030]');
        Observer.Expect('D L=9', '[   260307]');
        Observer.Expect('D L=-6', '[260307]');
        Observer.Expect('D L=-5', '[26030]');
        Observer.Expect('D L=-9', '[260307]');
        Observer.Expect('D2 L=6', '[251231]');
        Observer.Expect('D2 L=-6', '[251231]');
        Observer.Expect('closing L=6', '[260307]');
        Observer.Expect('0D L=0', '[]');
        Observer.Expect('0D L=6', '[      ]');
        Observer.Expect('0D L=5', '[     ]');
        Observer.Expect('0D L=9', '[         ]');
        Observer.Expect('0D L=-6', '[]');
        Observer.Verify();
    end;

    // '<Day,2>.<Month,2>.<Year4>.' (length 11) on 2026-03-07, 2025-12-31 and 0D.
    [Test]
    procedure Date_DotsTrailingDot_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        D2: Date;
        S: Text;
    begin
        D := DMY2Date(7, 3, 2026);
        D2 := DMY2Date(31, 12, 2025);
        S := '<Day,2>.<Month,2>.<Year4>.';
        Observer.Observe('D L=0', F.DateS(D, 0, S));
        Observer.Observe('D L=11', F.DateS(D, 11, S));
        Observer.Observe('D L=10', F.DateS(D, 10, S));
        Observer.Observe('D L=14', F.DateS(D, 14, S));
        Observer.Observe('D L=-11', F.DateS(D, -11, S));
        Observer.Observe('D L=-10', F.DateS(D, -10, S));
        Observer.Observe('D L=-14', F.DateS(D, -14, S));
        Observer.Observe('D2 L=11', F.DateS(D2, 11, S));
        Observer.Observe('D2 L=-11', F.DateS(D2, -11, S));
        Observer.Observe('closing L=11', F.DateS(ClosingDate(D), 11, S));
        Observer.Observe('0D L=0', F.DateS(0D, 0, S));
        Observer.Observe('0D L=11', F.DateS(0D, 11, S));
        Observer.Observe('0D L=10', F.DateS(0D, 10, S));
        Observer.Observe('0D L=14', F.DateS(0D, 14, S));
        Observer.Observe('0D L=-11', F.DateS(0D, -11, S));
        Observer.Expect('D L=0', '[07.03.2026.]');
        Observer.Expect('D L=11', '[07.03.2026.]');
        Observer.Expect('D L=10', '[07.03.2026]');
        Observer.Expect('D L=14', '[   07.03.2026.]');
        Observer.Expect('D L=-11', '[07.03.2026.]');
        Observer.Expect('D L=-10', '[07.03.2026]');
        Observer.Expect('D L=-14', '[07.03.2026.]');
        Observer.Expect('D2 L=11', '[31.12.2025.]');
        Observer.Expect('D2 L=-11', '[31.12.2025.]');
        Observer.Expect('closing L=11', '[07.03.2026.]');
        Observer.Expect('0D L=0', '[]');
        Observer.Expect('0D L=11', '[           ]');
        Observer.Expect('0D L=10', '[          ]');
        Observer.Expect('0D L=14', '[              ]');
        Observer.Expect('0D L=-11', '[]');
        Observer.Verify();
    end;

    // '<Day,2>/<Month,2>/<Year4>' (length 10) on 2026-03-07, 2025-12-31 and 0D.
    [Test]
    procedure Date_Slashes_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        D2: Date;
        S: Text;
    begin
        D := DMY2Date(7, 3, 2026);
        D2 := DMY2Date(31, 12, 2025);
        S := '<Day,2>/<Month,2>/<Year4>';
        Observer.Observe('D L=0', F.DateS(D, 0, S));
        Observer.Observe('D L=10', F.DateS(D, 10, S));
        Observer.Observe('D L=9', F.DateS(D, 9, S));
        Observer.Observe('D L=13', F.DateS(D, 13, S));
        Observer.Observe('D L=-10', F.DateS(D, -10, S));
        Observer.Observe('D L=-9', F.DateS(D, -9, S));
        Observer.Observe('D L=-13', F.DateS(D, -13, S));
        Observer.Observe('D2 L=10', F.DateS(D2, 10, S));
        Observer.Observe('D2 L=-10', F.DateS(D2, -10, S));
        Observer.Observe('closing L=10', F.DateS(ClosingDate(D), 10, S));
        Observer.Observe('0D L=0', F.DateS(0D, 0, S));
        Observer.Observe('0D L=10', F.DateS(0D, 10, S));
        Observer.Observe('0D L=9', F.DateS(0D, 9, S));
        Observer.Observe('0D L=13', F.DateS(0D, 13, S));
        Observer.Observe('0D L=-10', F.DateS(0D, -10, S));
        Observer.Expect('D L=0', '[07/03/2026]');
        Observer.Expect('D L=10', '[07/03/2026]');
        Observer.Expect('D L=9', '[07/03/202]');
        Observer.Expect('D L=13', '[   07/03/2026]');
        Observer.Expect('D L=-10', '[07/03/2026]');
        Observer.Expect('D L=-9', '[07/03/202]');
        Observer.Expect('D L=-13', '[07/03/2026]');
        Observer.Expect('D2 L=10', '[31/12/2025]');
        Observer.Expect('D2 L=-10', '[31/12/2025]');
        Observer.Expect('closing L=10', '[07/03/2026]');
        Observer.Expect('0D L=0', '[]');
        Observer.Expect('0D L=10', '[          ]');
        Observer.Expect('0D L=9', '[         ]');
        Observer.Expect('0D L=13', '[             ]');
        Observer.Expect('0D L=-10', '[]');
        Observer.Verify();
    end;

    // '-<Month,2>-<Day,2>' (length 6) on 2026-03-07, 2025-12-31 and 0D.
    [Test]
    procedure Date_DashMonthDay_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        D2: Date;
        S: Text;
    begin
        D := DMY2Date(7, 3, 2026);
        D2 := DMY2Date(31, 12, 2025);
        S := '-<Month,2>-<Day,2>';
        Observer.Observe('D L=0', F.DateS(D, 0, S));
        Observer.Observe('D L=6', F.DateS(D, 6, S));
        Observer.Observe('D L=5', F.DateS(D, 5, S));
        Observer.Observe('D L=9', F.DateS(D, 9, S));
        Observer.Observe('D L=-6', F.DateS(D, -6, S));
        Observer.Observe('D L=-5', F.DateS(D, -5, S));
        Observer.Observe('D L=-9', F.DateS(D, -9, S));
        Observer.Observe('D2 L=6', F.DateS(D2, 6, S));
        Observer.Observe('D2 L=-6', F.DateS(D2, -6, S));
        Observer.Observe('closing L=6', F.DateS(ClosingDate(D), 6, S));
        Observer.Observe('0D L=0', F.DateS(0D, 0, S));
        Observer.Observe('0D L=6', F.DateS(0D, 6, S));
        Observer.Observe('0D L=5', F.DateS(0D, 5, S));
        Observer.Observe('0D L=9', F.DateS(0D, 9, S));
        Observer.Observe('0D L=-6', F.DateS(0D, -6, S));
        Observer.Expect('D L=0', '[-03-07]');
        Observer.Expect('D L=6', '[-03-07]');
        Observer.Expect('D L=5', '[-03-0]');
        Observer.Expect('D L=9', '[   -03-07]');
        Observer.Expect('D L=-6', '[-03-07]');
        Observer.Expect('D L=-5', '[-03-0]');
        Observer.Expect('D L=-9', '[-03-07]');
        Observer.Expect('D2 L=6', '[-12-31]');
        Observer.Expect('D2 L=-6', '[-12-31]');
        Observer.Expect('closing L=6', '[-03-07]');
        Observer.Expect('0D L=0', '[]');
        Observer.Expect('0D L=6', '[      ]');
        Observer.Expect('0D L=5', '[     ]');
        Observer.Expect('0D L=9', '[         ]');
        Observer.Expect('0D L=-6', '[]');
        Observer.Verify();
    end;

    // '<Day,2><Month,2><Year4>' (date codes only) on CreateDateTime(2026-03-07, 13:05:09) and on 0DT.
    [Test]
    procedure DateTime_DayMonthYear4_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        DT: DateTime;
        S: Text;
    begin
        DT := CreateDateTime(DMY2Date(7, 3, 2026), 130509T);
        S := '<Day,2><Month,2><Year4>';
        Observer.Observe('DT L=0', F.DateTimeS(DT, 0, S));
        Observer.Observe('DT L=8', F.DateTimeS(DT, 8, S));
        Observer.Observe('DT L=7', F.DateTimeS(DT, 7, S));
        Observer.Observe('DT L=11', F.DateTimeS(DT, 11, S));
        Observer.Observe('DT L=-8', F.DateTimeS(DT, -8, S));
        Observer.Observe('DT L=-7', F.DateTimeS(DT, -7, S));
        Observer.Observe('DT L=-11', F.DateTimeS(DT, -11, S));
        Observer.Observe('0DT L=0', F.DateTimeS(0DT, 0, S));
        Observer.Observe('0DT L=8', F.DateTimeS(0DT, 8, S));
        Observer.Observe('0DT L=-8', F.DateTimeS(0DT, -8, S));
        Observer.Expect('DT L=0', '[07032026]');
        Observer.Expect('DT L=8', '[07032026]');
        Observer.Expect('DT L=7', '[0703202]');
        Observer.Expect('DT L=11', '[   07032026]');
        Observer.Expect('DT L=-8', '[07032026]');
        Observer.Expect('DT L=-7', '[0703202]');
        Observer.Expect('DT L=-11', '[07032026]');
        Observer.Expect('0DT L=0', '[]');
        Observer.Expect('0DT L=8', '[        ]');
        Observer.Expect('0DT L=-8', '[]');
        Observer.Verify();
    end;

    // '<Hours,2><Minutes,2><Seconds,2>' on a Time 13:05:09, 09:05:09 and 0T.
    [Test]
    procedure Time_Hours2_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        T: Time;
        S: Text;
    begin
        T := 130509T;
        S := '<Hours,2><Minutes,2><Seconds,2>';
        Observer.Observe('T L=0', F.TimeS(T, 0, S));
        Observer.Observe('T L=6', F.TimeS(T, 6, S));
        Observer.Observe('T L=4', F.TimeS(T, 4, S));
        Observer.Observe('T L=8', F.TimeS(T, 8, S));
        Observer.Observe('T L=-6', F.TimeS(T, -6, S));
        Observer.Observe('T9 L=0', F.TimeS(090509T, 0, S));
        Observer.Observe('T9 L=6', F.TimeS(090509T, 6, S));
        Observer.Observe('0T L=0', F.TimeS(0T, 0, S));
        Observer.Observe('0T L=6', F.TimeS(0T, 6, S));
        Observer.Expect('T L=0', '[130509]');
        Observer.Expect('T L=6', '[130509]');
        Observer.Expect('T L=4', '[1305]');
        Observer.Expect('T L=8', '[  130509]');
        Observer.Expect('T L=-6', '[130509]');
        Observer.Expect('T9 L=0', '[ 90509]');
        Observer.Expect('T9 L=6', '[ 90509]');
        Observer.Expect('0T L=0', '[ 00000]');
        Observer.Expect('0T L=6', '[ 00000]');
        Observer.Verify();
    end;

    // '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2>' (length 8) on a Time 13:05:09 and 09:05:09, 0T, a DateTime and 0DT.
    [Test]
    procedure Time_String1_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        T: Time;
        DT: DateTime;
        DT9: DateTime;
        S: Text;
    begin
        T := 130509T;
        DT := CreateDateTime(DMY2Date(7, 3, 2026), 130509T);
        DT9 := CreateDateTime(DMY2Date(7, 3, 2026), 090509T);
        S := '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2>';
        Observer.Observe('T L=0', F.TimeS(T, 0, S));
        Observer.Observe('T L=8', F.TimeS(T, 8, S));
        Observer.Observe('T L=7', F.TimeS(T, 7, S));
        Observer.Observe('T L=-8', F.TimeS(T, -8, S));
        Observer.Observe('T9 L=0', F.TimeS(090509T, 0, S));
        Observer.Observe('T9 L=8', F.TimeS(090509T, 8, S));
        Observer.Observe('0T L=0', F.TimeS(0T, 0, S));
        Observer.Observe('0T L=8', F.TimeS(0T, 8, S));
        Observer.Observe('DT L=0', F.DateTimeS(DT, 0, S));
        Observer.Observe('DT L=8', F.DateTimeS(DT, 8, S));
        Observer.Observe('DT9 L=8', F.DateTimeS(DT9, 8, S));
        Observer.Observe('0DT L=8', F.DateTimeS(0DT, 8, S));
        Observer.Expect('T L=0', '[13:05:09]');
        Observer.Expect('T L=8', '[13:05:09]');
        Observer.Expect('T L=7', '[13:05:0]');
        Observer.Expect('T L=-8', '[13:05:09]');
        Observer.Expect('T9 L=0', '[09:05:09]');
        Observer.Expect('T9 L=8', '[09:05:09]');
        Observer.Expect('0T L=0', '[00:00:00]');
        Observer.Expect('0T L=8', '[00:00:00]');
        Observer.Expect('DT L=0', '[13:05:09]');
        Observer.Expect('DT L=8', '[13:05:09]');
        Observer.Expect('DT9 L=8', '[09:05:09]');
        Observer.Expect('0DT L=8', '[        ]');
        Observer.Verify();
    end;

    // '<Hours24,2><Filler Character,0><Minutes,2><Seconds,2>' (length 6) on a Time 13:05:09 and 09:05:09, 0T, a DateTime and 0DT.
    [Test]
    procedure Time_String2_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        T: Time;
        DT: DateTime;
        DT9: DateTime;
        S: Text;
    begin
        T := 130509T;
        DT := CreateDateTime(DMY2Date(7, 3, 2026), 130509T);
        DT9 := CreateDateTime(DMY2Date(7, 3, 2026), 090509T);
        S := '<Hours24,2><Filler Character,0><Minutes,2><Seconds,2>';
        Observer.Observe('T L=0', F.TimeS(T, 0, S));
        Observer.Observe('T L=6', F.TimeS(T, 6, S));
        Observer.Observe('T L=5', F.TimeS(T, 5, S));
        Observer.Observe('T L=-6', F.TimeS(T, -6, S));
        Observer.Observe('T9 L=0', F.TimeS(090509T, 0, S));
        Observer.Observe('T9 L=6', F.TimeS(090509T, 6, S));
        Observer.Observe('0T L=0', F.TimeS(0T, 0, S));
        Observer.Observe('0T L=6', F.TimeS(0T, 6, S));
        Observer.Observe('DT L=0', F.DateTimeS(DT, 0, S));
        Observer.Observe('DT L=6', F.DateTimeS(DT, 6, S));
        Observer.Observe('DT9 L=6', F.DateTimeS(DT9, 6, S));
        Observer.Observe('0DT L=6', F.DateTimeS(0DT, 6, S));
        Observer.Expect('T L=0', '[130509]');
        Observer.Expect('T L=6', '[130509]');
        Observer.Expect('T L=5', '[13050]');
        Observer.Expect('T L=-6', '[130509]');
        Observer.Expect('T9 L=0', '[090509]');
        Observer.Expect('T9 L=6', '[090509]');
        Observer.Expect('0T L=0', '[000000]');
        Observer.Expect('0T L=6', '[000000]');
        Observer.Expect('DT L=0', '[130509]');
        Observer.Expect('DT L=6', '[130509]');
        Observer.Expect('DT9 L=6', '[090509]');
        Observer.Expect('0DT L=6', '[      ]');
        Observer.Verify();
    end;

    // '<Hours24>:<Minutes,2>:<Seconds,2>' (length 8) on a Time 13:05:09 and 09:05:09, 0T, a DateTime and 0DT.
    [Test]
    procedure Time_String3_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        T: Time;
        DT: DateTime;
        DT9: DateTime;
        S: Text;
    begin
        T := 130509T;
        DT := CreateDateTime(DMY2Date(7, 3, 2026), 130509T);
        DT9 := CreateDateTime(DMY2Date(7, 3, 2026), 090509T);
        S := '<Hours24>:<Minutes,2>:<Seconds,2>';
        Observer.Observe('T L=0', F.TimeS(T, 0, S));
        Observer.Observe('T L=8', F.TimeS(T, 8, S));
        Observer.Observe('T L=7', F.TimeS(T, 7, S));
        Observer.Observe('T L=-8', F.TimeS(T, -8, S));
        Observer.Observe('T9 L=0', F.TimeS(090509T, 0, S));
        Observer.Observe('T9 L=8', F.TimeS(090509T, 8, S));
        Observer.Observe('0T L=0', F.TimeS(0T, 0, S));
        Observer.Observe('0T L=8', F.TimeS(0T, 8, S));
        Observer.Observe('DT L=0', F.DateTimeS(DT, 0, S));
        Observer.Observe('DT L=8', F.DateTimeS(DT, 8, S));
        Observer.Observe('DT9 L=8', F.DateTimeS(DT9, 8, S));
        Observer.Observe('0DT L=8', F.DateTimeS(0DT, 8, S));
        Observer.Expect('T L=0', '[13:05:09]');
        Observer.Expect('T L=8', '[13:05:09]');
        Observer.Expect('T L=7', '[13:05:0]');
        Observer.Expect('T L=-8', '[13:05:09]');
        Observer.Expect('T9 L=0', '[9:05:09]');
        Observer.Expect('T9 L=8', '[ 9:05:09]');
        Observer.Expect('0T L=0', '[0:00:00]');
        Observer.Expect('0T L=8', '[ 0:00:00]');
        Observer.Expect('DT L=0', '[13:05:09]');
        Observer.Expect('DT L=8', '[13:05:09]');
        Observer.Expect('DT9 L=8', '[ 9:05:09]');
        Observer.Expect('0DT L=8', '[        ]');
        Observer.Verify();
    end;

    // '<Hours24,2>:<Minutes,2>:<Seconds,2>' (length 8) on a Time 13:05:09 and 09:05:09, 0T, a DateTime and 0DT.
    [Test]
    procedure Time_String4_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        T: Time;
        DT: DateTime;
        DT9: DateTime;
        S: Text;
    begin
        T := 130509T;
        DT := CreateDateTime(DMY2Date(7, 3, 2026), 130509T);
        DT9 := CreateDateTime(DMY2Date(7, 3, 2026), 090509T);
        S := '<Hours24,2>:<Minutes,2>:<Seconds,2>';
        Observer.Observe('T L=0', F.TimeS(T, 0, S));
        Observer.Observe('T L=8', F.TimeS(T, 8, S));
        Observer.Observe('T L=7', F.TimeS(T, 7, S));
        Observer.Observe('T L=-8', F.TimeS(T, -8, S));
        Observer.Observe('T9 L=0', F.TimeS(090509T, 0, S));
        Observer.Observe('T9 L=8', F.TimeS(090509T, 8, S));
        Observer.Observe('0T L=0', F.TimeS(0T, 0, S));
        Observer.Observe('0T L=8', F.TimeS(0T, 8, S));
        Observer.Observe('DT L=0', F.DateTimeS(DT, 0, S));
        Observer.Observe('DT L=8', F.DateTimeS(DT, 8, S));
        Observer.Observe('DT9 L=8', F.DateTimeS(DT9, 8, S));
        Observer.Observe('0DT L=8', F.DateTimeS(0DT, 8, S));
        Observer.Expect('T L=0', '[13:05:09]');
        Observer.Expect('T L=8', '[13:05:09]');
        Observer.Expect('T L=7', '[13:05:0]');
        Observer.Expect('T L=-8', '[13:05:09]');
        Observer.Expect('T9 L=0', '[ 9:05:09]');
        Observer.Expect('T9 L=8', '[ 9:05:09]');
        Observer.Expect('0T L=0', '[ 0:00:00]');
        Observer.Expect('0T L=8', '[ 0:00:00]');
        Observer.Expect('DT L=0', '[13:05:09]');
        Observer.Expect('DT L=8', '[13:05:09]');
        Observer.Expect('DT9 L=8', '[09:05:09]');
        Observer.Expect('0DT L=8', '[        ]');
        Observer.Verify();
    end;

    // '<Hours24,2><Minutes,2>' (length 4) on a Time 13:05:09 and 09:05:09, 0T, a DateTime and 0DT.
    [Test]
    procedure Time_String5_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        T: Time;
        DT: DateTime;
        DT9: DateTime;
        S: Text;
    begin
        T := 130509T;
        DT := CreateDateTime(DMY2Date(7, 3, 2026), 130509T);
        DT9 := CreateDateTime(DMY2Date(7, 3, 2026), 090509T);
        S := '<Hours24,2><Minutes,2>';
        Observer.Observe('T L=0', F.TimeS(T, 0, S));
        Observer.Observe('T L=4', F.TimeS(T, 4, S));
        Observer.Observe('T L=3', F.TimeS(T, 3, S));
        Observer.Observe('T L=-4', F.TimeS(T, -4, S));
        Observer.Observe('T9 L=0', F.TimeS(090509T, 0, S));
        Observer.Observe('T9 L=4', F.TimeS(090509T, 4, S));
        Observer.Observe('0T L=0', F.TimeS(0T, 0, S));
        Observer.Observe('0T L=4', F.TimeS(0T, 4, S));
        Observer.Observe('DT L=0', F.DateTimeS(DT, 0, S));
        Observer.Observe('DT L=4', F.DateTimeS(DT, 4, S));
        Observer.Observe('DT9 L=4', F.DateTimeS(DT9, 4, S));
        Observer.Observe('0DT L=4', F.DateTimeS(0DT, 4, S));
        Observer.Expect('T L=0', '[1305]');
        Observer.Expect('T L=4', '[1305]');
        Observer.Expect('T L=3', '[130]');
        Observer.Expect('T L=-4', '[1305]');
        Observer.Expect('T9 L=0', '[ 905]');
        Observer.Expect('T9 L=4', '[ 905]');
        Observer.Expect('0T L=0', '[ 000]');
        Observer.Expect('0T L=4', '[ 000]');
        Observer.Expect('DT L=0', '[1305]');
        Observer.Expect('DT L=4', '[1305]');
        Observer.Expect('DT9 L=4', '[0905]');
        Observer.Expect('0DT L=4', '[    ]');
        Observer.Verify();
    end;

    // '<Hours,2>:<Minutes,2>:<Seconds,2>' (length 8) on a Time 13:05:09 and 09:05:09, 0T, a DateTime and 0DT.
    [Test]
    procedure Time_String6_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        T: Time;
        DT: DateTime;
        DT9: DateTime;
        S: Text;
    begin
        T := 130509T;
        DT := CreateDateTime(DMY2Date(7, 3, 2026), 130509T);
        DT9 := CreateDateTime(DMY2Date(7, 3, 2026), 090509T);
        S := '<Hours,2>:<Minutes,2>:<Seconds,2>';
        Observer.Observe('T L=0', F.TimeS(T, 0, S));
        Observer.Observe('T L=8', F.TimeS(T, 8, S));
        Observer.Observe('T L=7', F.TimeS(T, 7, S));
        Observer.Observe('T L=-8', F.TimeS(T, -8, S));
        Observer.Observe('T9 L=0', F.TimeS(090509T, 0, S));
        Observer.Observe('T9 L=8', F.TimeS(090509T, 8, S));
        Observer.Observe('0T L=0', F.TimeS(0T, 0, S));
        Observer.Observe('0T L=8', F.TimeS(0T, 8, S));
        Observer.Observe('DT L=0', F.DateTimeS(DT, 0, S));
        Observer.Observe('DT L=8', F.DateTimeS(DT, 8, S));
        Observer.Observe('DT9 L=8', F.DateTimeS(DT9, 8, S));
        Observer.Observe('0DT L=8', F.DateTimeS(0DT, 8, S));
        Observer.Expect('T L=0', '[13:05:09]');
        Observer.Expect('T L=8', '[13:05:09]');
        Observer.Expect('T L=7', '[13:05:0]');
        Observer.Expect('T L=-8', '[13:05:09]');
        Observer.Expect('T9 L=0', '[ 9:05:09]');
        Observer.Expect('T9 L=8', '[ 9:05:09]');
        Observer.Expect('0T L=0', '[ 0:00:00]');
        Observer.Expect('0T L=8', '[ 0:00:00]');
        Observer.Expect('DT L=0', '[13:05:09]');
        Observer.Expect('DT L=8', '[13:05:09]');
        Observer.Expect('DT9 L=8', '[09:05:09]');
        Observer.Expect('0DT L=8', '[        ]');
        Observer.Verify();
    end;

    // '<Month,2>/<Year4>' (text of 7 characters, for example 11/2026) on 2026-11-23: length 0, 1 to 12 and some negative lengths.
    [Test]
    procedure Date_MonthYear4_Lengths()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        S: Text;
    begin
        D := DMY2Date(23, 11, 2026);
        S := '<Month,2>/<Year4>';
        Observer.Observe('D L=0', F.DateS(D, 0, S));
        Observer.Observe('D L=1', F.DateS(D, 1, S));
        Observer.Observe('D L=2', F.DateS(D, 2, S));
        Observer.Observe('D L=3', F.DateS(D, 3, S));
        Observer.Observe('D L=4', F.DateS(D, 4, S));
        Observer.Observe('D L=5', F.DateS(D, 5, S));
        Observer.Observe('D L=6', F.DateS(D, 6, S));
        Observer.Observe('D L=7', F.DateS(D, 7, S));
        Observer.Observe('D L=8', F.DateS(D, 8, S));
        Observer.Observe('D L=9', F.DateS(D, 9, S));
        Observer.Observe('D L=10', F.DateS(D, 10, S));
        Observer.Observe('D L=11', F.DateS(D, 11, S));
        Observer.Observe('D L=12', F.DateS(D, 12, S));
        Observer.Observe('D L=-1', F.DateS(D, -1, S));
        Observer.Observe('D L=-3', F.DateS(D, -3, S));
        Observer.Observe('D L=-6', F.DateS(D, -6, S));
        Observer.Observe('D L=-7', F.DateS(D, -7, S));
        Observer.Observe('D L=-8', F.DateS(D, -8, S));
        Observer.Observe('D L=-12', F.DateS(D, -12, S));
        Observer.Expect('D L=0', '[11/2026]');
        Observer.Expect('D L=1', '[1]');
        Observer.Expect('D L=2', '[11]');
        Observer.Expect('D L=3', '[11/]');
        Observer.Expect('D L=4', '[11/2]');
        Observer.Expect('D L=5', '[11/20]');
        Observer.Expect('D L=6', '[11/202]');
        Observer.Expect('D L=7', '[11/2026]');
        Observer.Expect('D L=8', '[ 11/2026]');
        Observer.Expect('D L=9', '[  11/2026]');
        Observer.Expect('D L=10', '[   11/2026]');
        Observer.Expect('D L=11', '[    11/2026]');
        Observer.Expect('D L=12', '[     11/2026]');
        Observer.Expect('D L=-1', '[1]');
        Observer.Expect('D L=-3', '[11/]');
        Observer.Expect('D L=-6', '[11/202]');
        Observer.Expect('D L=-7', '[11/2026]');
        Observer.Expect('D L=-8', '[11/2026]');
        Observer.Expect('D L=-12', '[11/2026]');
        Observer.Verify();
    end;

    // '<Month,2>/<Year4>' on 2027-01-07 (month below 10, text 01/2027) and 2026-12-31 (12/2026): lengths below, equal to and above 7, both signs; and on 0D.
    [Test]
    procedure Date_MonthYear4_OtherDatesAndBlank()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D2: Date;
        D3: Date;
        S: Text;
    begin
        D2 := DMY2Date(7, 1, 2027);
        D3 := DMY2Date(31, 12, 2026);
        S := '<Month,2>/<Year4>';
        Observer.Observe('D2 L=0', F.DateS(D2, 0, S));
        Observer.Observe('D2 L=3', F.DateS(D2, 3, S));
        Observer.Observe('D2 L=6', F.DateS(D2, 6, S));
        Observer.Observe('D2 L=7', F.DateS(D2, 7, S));
        Observer.Observe('D2 L=8', F.DateS(D2, 8, S));
        Observer.Observe('D2 L=12', F.DateS(D2, 12, S));
        Observer.Observe('D2 L=-3', F.DateS(D2, -3, S));
        Observer.Observe('D2 L=-7', F.DateS(D2, -7, S));
        Observer.Observe('D2 L=-8', F.DateS(D2, -8, S));
        Observer.Observe('D2 L=-12', F.DateS(D2, -12, S));
        Observer.Observe('D3 L=0', F.DateS(D3, 0, S));
        Observer.Observe('D3 L=3', F.DateS(D3, 3, S));
        Observer.Observe('D3 L=6', F.DateS(D3, 6, S));
        Observer.Observe('D3 L=7', F.DateS(D3, 7, S));
        Observer.Observe('D3 L=8', F.DateS(D3, 8, S));
        Observer.Observe('D3 L=12', F.DateS(D3, 12, S));
        Observer.Observe('D3 L=-3', F.DateS(D3, -3, S));
        Observer.Observe('D3 L=-7', F.DateS(D3, -7, S));
        Observer.Observe('D3 L=-8', F.DateS(D3, -8, S));
        Observer.Observe('D3 L=-12', F.DateS(D3, -12, S));
        Observer.Observe('0D L=0', F.DateS(0D, 0, S));
        Observer.Observe('0D L=3', F.DateS(0D, 3, S));
        Observer.Observe('0D L=7', F.DateS(0D, 7, S));
        Observer.Observe('0D L=12', F.DateS(0D, 12, S));
        Observer.Observe('0D L=-3', F.DateS(0D, -3, S));
        Observer.Observe('0D L=-7', F.DateS(0D, -7, S));
        Observer.Observe('0D L=-12', F.DateS(0D, -12, S));
        Observer.Expect('D2 L=0', '[01/2027]');
        Observer.Expect('D2 L=3', '[01/]');
        Observer.Expect('D2 L=6', '[01/202]');
        Observer.Expect('D2 L=7', '[01/2027]');
        Observer.Expect('D2 L=8', '[ 01/2027]');
        Observer.Expect('D2 L=12', '[     01/2027]');
        Observer.Expect('D2 L=-3', '[01/]');
        Observer.Expect('D2 L=-7', '[01/2027]');
        Observer.Expect('D2 L=-8', '[01/2027]');
        Observer.Expect('D2 L=-12', '[01/2027]');
        Observer.Expect('D3 L=0', '[12/2026]');
        Observer.Expect('D3 L=3', '[12/]');
        Observer.Expect('D3 L=6', '[12/202]');
        Observer.Expect('D3 L=7', '[12/2026]');
        Observer.Expect('D3 L=8', '[ 12/2026]');
        Observer.Expect('D3 L=12', '[     12/2026]');
        Observer.Expect('D3 L=-3', '[12/]');
        Observer.Expect('D3 L=-7', '[12/2026]');
        Observer.Expect('D3 L=-8', '[12/2026]');
        Observer.Expect('D3 L=-12', '[12/2026]');
        Observer.Expect('0D L=0', '[]');
        Observer.Expect('0D L=3', '[   ]');
        Observer.Expect('0D L=7', '[       ]');
        Observer.Expect('0D L=12', '[            ]');
        Observer.Expect('0D L=-3', '[]');
        Observer.Expect('0D L=-7', '[]');
        Observer.Expect('0D L=-12', '[]');
        Observer.Verify();
    end;

}
