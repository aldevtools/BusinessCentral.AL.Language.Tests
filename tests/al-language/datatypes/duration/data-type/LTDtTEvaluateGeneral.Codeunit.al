// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-joker-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Topic: Evaluate of Date, Time, DateTime, Duration, DateFormula with valid and invalid input
// BC versions: 29 (27 and 28 by CI)

codeunit 57047 "LT DtT Evaluate General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure EDU(Txt: Text; Fmt: Integer): Text
    var
        Du: Duration;
        Ok: Boolean;
    begin
        Ok := Evaluate(Du, Txt, Fmt);
        exit(Format(Ok) + '|' + Format(Du, 0, 9));
    end;

    // Corpus issue 672 item 20: Evaluate of Duration texts with short unit names (d, m, min, sec, s, ms, milli, millis), a fraction
    // of milliseconds, and a fractional second followed by milliseconds (the Microsoft Learn example).
    [Test]
    procedure BT_Duration_UnitAbbreviations()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('learn example', EDU('2days 4hours 3.7 seconds 17 milliseconds', 0));
        Observer.Observe('3.7 seconds 17 milliseconds', EDU('3.7 seconds 17 milliseconds', 0));
        Observer.Observe('1 d', EDU('1 d', 0));
        Observer.Observe('1 m', EDU('1 m', 0));
        Observer.Observe('1 min', EDU('1 min', 0));
        Observer.Observe('1 mins', EDU('1 mins', 0));
        Observer.Observe('1 sec', EDU('1 sec', 0));
        Observer.Observe('1 s', EDU('1 s', 0));
        Observer.Observe('5 ms', EDU('5 ms', 0));
        Observer.Observe('5 milli', EDU('5 milli', 0));
        Observer.Observe('5 millis', EDU('5 millis', 0));
        Observer.Observe('1.5 milliseconds', EDU('1.5 milliseconds', 0));
        Observer.Observe('1.5 seconds', EDU('1.5 seconds', 0));
        Observer.Observe('2 days 3 h 4 min 5 sec 6 ms', EDU('2 days 3 h 4 min 5 sec 6 ms', 0));
        Observer.Observe('1 D', EDU('1 D', 0));
        Observer.Observe('1 HOUR', EDU('1 HOUR', 0));
        Observer.Observe('1 week', EDU('1 week', 0));
        Observer.Expect('learn example', 'Yes|P2DT4H0M3.717S');
        Observer.Expect('3.7 seconds 17 milliseconds', 'Yes|P0DT0H0M3.717S');
        Observer.Expect('1 d', 'Yes|P1DT0H0M0.0S');
        Observer.Expect('1 m', 'Yes|P0DT0H1M0.0S');
        Observer.Expect('1 min', 'Yes|P0DT0H1M0.0S');
        Observer.Expect('1 mins', 'No|P0DT0H0M0.0S');
        Observer.Expect('1 sec', 'Yes|P0DT0H0M1.0S');
        Observer.Expect('1 s', 'Yes|P0DT0H0M1.0S');
        Observer.Expect('5 ms', 'No|P0DT0H0M0.0S');
        Observer.Expect('5 milli', 'Yes|P0DT0H0M0.005S');
        Observer.Expect('5 millis', 'Yes|P0DT0H0M0.005S');
        Observer.Expect('1.5 milliseconds', 'No|P0DT0H0M0.0S');
        Observer.Expect('1.5 seconds', 'Yes|P0DT0H0M1.5S');
        Observer.Expect('2 days 3 h 4 min 5 sec 6 ms', 'No|P0DT0H0M0.0S');
        Observer.Expect('1 D', 'Yes|P1DT0H0M0.0S');
        Observer.Expect('1 HOUR', 'Yes|P0DT1H0M0.0S');
        Observer.Expect('1 week', 'No|P0DT0H0M0.0S');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvalDuration(Txt: Text; Fmt: Integer; var Du: Duration)
    begin
        Evaluate(Du, Txt, Fmt);
    end;

    local procedure EvalDurationErr(Txt: Text; Fmt: Integer): Text
    var
        Du: Duration;
    begin
        ClearLastError();
        if TryEvalDuration(Txt, Fmt, Du) then
            exit('ok|' + Format(Du, 0, 9));
        exit('err|' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryFormatDuration(Du: Duration; Fmt: Integer; var Result: Text)
    begin
        Result := Format(Du, 0, Fmt);
    end;

    local procedure FormatDurationErr(Ms: BigInteger; Fmt: Integer): Text
    var
        Du: Duration;
        Result: Text;
    begin
        Du := Ms;
        ClearLastError();
        if TryFormatDuration(Du, Fmt, Result) then
            exit('ok|' + Result);
        exit('err|' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    // Corpus issue 672 item 25 (AL issue 6707): Evaluate of a number text above the Integer maximum into a Duration (a plain number is
    // read in hours unless format 9 is given), and Format of a Duration at and above the largest .NET TimeSpan (922337203685477 ms).
    [Test]
    procedure BT_Duration_BeyondTimeSpan()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('eval 3000000000 fmt 0', EvalDurationErr('3000000000', 0));
        Observer.Observe('eval 3000000000 fmt 9', EvalDurationErr('3000000000', 9));
        Observer.Observe('eval 2147483647 fmt 0', EvalDurationErr('2147483647', 0));
        Observer.Observe('eval 256204778 fmt 0', EvalDurationErr('256204778', 0));
        Observer.Observe('eval 256204779 fmt 0', EvalDurationErr('256204779', 0));
        Observer.Observe('format max timespan 0', FormatDurationErr(922337203685477L, 0));
        Observer.Observe('format max timespan 9', FormatDurationErr(922337203685477L, 9));
        Observer.Observe('format above timespan 0', FormatDurationErr(922337203685478L, 0));
        Observer.Observe('format above timespan 9', FormatDurationErr(922337203685478L, 9));
        Observer.Observe('format 3e15 ms 0', FormatDurationErr(3000000000000000L, 0));
        Observer.Expect('eval 3000000000 fmt 0', 'ok|P125000000DT0H0M0.0S');
        Observer.Expect('eval 3000000000 fmt 9', 'err|The value "3000000000" can''t be evaluated into type Duration.|Evaluate');
        Observer.Expect('eval 2147483647 fmt 0', 'ok|P89478485DT7H0M0.0S');
        Observer.Expect('eval 256204778 fmt 0', 'ok|P10675199DT2H0M0.0S');
        Observer.Expect('eval 256204779 fmt 0', 'ok|P10675199DT3H0M0.0S');
        Observer.Expect('format max timespan 0', 'ok|10675199 days 2 hours 48 minutes 5 seconds 477 milliseconds');
        Observer.Expect('format max timespan 9', 'ok|P10675199DT2H48M5.477S');
        Observer.Expect('format above timespan 0', 'ok|10675199 days 2 hours 48 minutes 5 seconds 478 milliseconds');
        Observer.Expect('format above timespan 9', 'ok|P10675199DT2H48M5.478S');
        Observer.Expect('format 3e15 ms 0', 'ok|34722222 days 5 hours 20 minutes');
        Observer.Verify();
    end;
}
