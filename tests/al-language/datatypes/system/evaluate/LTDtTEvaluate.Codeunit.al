// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-joker-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Topic: Evaluate of Date, Time, DateTime, Duration, DateFormula with valid and invalid input
// BC versions: 29 (27 and 28 by CI)

codeunit 73805 "LT DtT Evaluate"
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

    [Test]
    procedure Date_Default_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        Observer.Observe('empty', Format(Evaluate(D, '')));
        Observer.Observe('empty value', Format(D, 0, 9));
        Observer.Observe('iso', Format(Evaluate(D, '2024-03-05')));
        Observer.Observe('iso value', Format(D, 0, 9));
        Observer.Observe('text', Format(Evaluate(D, 'abc')));
        Observer.Observe('text value', Format(D, 0, 9));
        Observer.Observe('closing', Format(Evaluate(D, 'C2024-03-05')));
        Observer.Observe('closing value', Format(D, 0, 9));
        Observer.Observe('formatted', Format(Evaluate(D, Format(20240305D))));
        Observer.Observe('formatted value', Format(D, 0, 9));
        Observer.Observe('formatted 0', Format(Evaluate(D, Format(20240305D, 0, 0))));
        Observer.Observe('formatted 0 value', Format(D, 0, 9));
        Observer.Observe('formatted 1', Format(Evaluate(D, Format(20240305D, 0, 1))));
        Observer.Observe('formatted 1 value', Format(D, 0, 9));
        Observer.Observe('formatted 4', Format(Evaluate(D, Format(20240305D, 0, 4))));
        Observer.Observe('formatted 4 value', Format(D, 0, 9));
        Observer.Expect('empty', 'Yes');
        Observer.Expect('empty value', '');
        Observer.Expect('iso', 'Yes');
        Observer.Expect('iso value', '2024-03-05');
        Observer.Expect('text', 'No');
        Observer.Expect('text value', '2024-03-05');
        Observer.Expect('closing', 'No');
        Observer.Expect('closing value', '2024-03-05');
        Observer.Expect('formatted', 'Yes');
        Observer.Expect('formatted value', '2024-03-05');
        Observer.Expect('formatted 0', 'Yes');
        Observer.Expect('formatted 0 value', '2024-03-05');
        Observer.Expect('formatted 1', 'Yes');
        Observer.Expect('formatted 1 value', '2024-03-05');
        Observer.Expect('formatted 4', 'No');
        Observer.Expect('formatted 4 value', '2024-03-05');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Evaluate_Raises()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        asserterror Evaluate(D, 'abc');
        Observer.ObserveError('abc');
        Observer.Expect('abc|text', 'The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('abc|code', 'Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Observer.Observe('ms number 9', EDU('1500', 9));
        Observer.Observe('ms number 0', EDU('1500', 0));
        Observer.Observe('ms zero', EDU('0', 9));
        Observer.Observe('negative', EDU('-1500', 9));
        Observer.Observe('big', EDU('31536000000', 9));
        Observer.Observe('1 hour', EDU('1 hour', 0));
        Observer.Observe('1 hours', EDU('1 hours', 0));
        Observer.Observe('2 hours 30 minutes', EDU('2 hours 30 minutes', 0));
        Observer.Observe('1 day', EDU('1 day', 0));
        Observer.Observe('1 days 2 hours', EDU('1 days 2 hours', 0));
        Observer.Observe('1 minute', EDU('1 minute', 0));
        Observer.Observe('1 second', EDU('1 second', 0));
        Observer.Observe('1 seconds 5 milliseconds', EDU('1 seconds 5 milliseconds', 0));
        Observer.Observe('5 milliseconds', EDU('5 milliseconds', 0));
        Observer.Observe('1 h', EDU('1 h', 0));
        Observer.Observe('1h', EDU('1h', 0));
        Observer.Observe('1 hour 1 hour', EDU('1 hour 1 hour', 0));
        Observer.Observe('1 minute 1 hour', EDU('1 minute 1 hour', 0));
        Observer.Observe('1.5 hours', EDU('1.5 hours', 0));
        Observer.Observe('-1 hour', EDU('-1 hour', 0));
        Observer.Observe('empty', EDU('', 0));
        Observer.Observe('empty 9', EDU('', 9));
        Observer.Observe('text', EDU('abc', 0));
        Observer.Observe('text 9', EDU('abc', 9));
        Observer.Observe('1.5 in 9', EDU('1.5', 9));
        Observer.Observe('1 hour in 9', EDU('1 hour', 9));
        Observer.Observe('formatted', EDU(Format(Duration_From(5400000)), 0));
        Observer.Observe('formatted 9', EDU(Format(Duration_From(5400000), 0, 9), 9));
        for I := 0 to 3 do
            Observer.Observe('1500 fmt ' + Format(I), EDU('1500', I));
        Observer.Expect('ms number 9', 'No|P0DT0H0M0.0S');
        Observer.Expect('ms number 0', 'Yes|P62DT12H0M0.0S');
        Observer.Expect('ms zero', 'No|P0DT0H0M0.0S');
        Observer.Expect('negative', 'No|P0DT0H0M0.0S');
        Observer.Expect('big', 'No|P0DT0H0M0.0S');
        Observer.Expect('1 hour', 'Yes|P0DT1H0M0.0S');
        Observer.Expect('1 hours', 'Yes|P0DT1H0M0.0S');
        Observer.Expect('2 hours 30 minutes', 'Yes|P0DT2H30M0.0S');
        Observer.Expect('1 day', 'Yes|P1DT0H0M0.0S');
        Observer.Expect('1 days 2 hours', 'Yes|P1DT2H0M0.0S');
        Observer.Expect('1 minute', 'Yes|P0DT0H1M0.0S');
        Observer.Expect('1 second', 'Yes|P0DT0H0M1.0S');
        Observer.Expect('1 seconds 5 milliseconds', 'Yes|P0DT0H0M1.005S');
        Observer.Expect('5 milliseconds', 'Yes|P0DT0H0M0.005S');
        Observer.Expect('1 h', 'Yes|P0DT1H0M0.0S');
        Observer.Expect('1h', 'Yes|P0DT1H0M0.0S');
        Observer.Expect('1 hour 1 hour', 'No|P0DT0H0M0.0S');
        Observer.Expect('1 minute 1 hour', 'Yes|P0DT1H1M0.0S');
        Observer.Expect('1.5 hours', 'Yes|P0DT1H30M0.0S');
        Observer.Expect('-1 hour', 'Yes|-P0DT1H0M0.0S');
        Observer.Expect('empty', 'Yes|P0DT0H0M0.0S');
        Observer.Expect('empty 9', 'No|P0DT0H0M0.0S');
        Observer.Expect('text', 'No|P0DT0H0M0.0S');
        Observer.Expect('text 9', 'No|P0DT0H0M0.0S');
        Observer.Expect('1.5 in 9', 'No|P0DT0H0M0.0S');
        Observer.Expect('1 hour in 9', 'No|P0DT0H0M0.0S');
        Observer.Expect('formatted', 'Yes|P0DT1H30M0.0S');
        Observer.Expect('formatted 9', 'Yes|P0DT1H30M0.0S');
        Observer.Expect('1500 fmt 0', 'Yes|P62DT12H0M0.0S');
        Observer.Expect('1500 fmt 1', 'Yes|P62DT12H0M0.0S');
        Observer.Expect('1500 fmt 2', 'Yes|P62DT12H0M0.0S');
        Observer.Expect('1500 fmt 3', 'Yes|P62DT12H0M0.0S');
        Observer.Verify();
    end;

    local procedure Duration_From(Ms: BigInteger): Duration
    begin
        exit(Ms);
    end;

    [Test]
    procedure DateFormula_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        DF: DateFormula;
    begin
        Observer.Observe('1D', Format(Evaluate(DF, '<1D>')) + '|' + Format(DF));
        Observer.Observe('1D 9', Format(Evaluate(DF, '<1D>', 9)) + '|' + Format(DF, 0, 9));
        Observer.Observe('-1M+CM', Format(Evaluate(DF, '<-1M+CM>')) + '|' + Format(DF));
        Observer.Observe('1Y+1Q+1M+1W+1D', Format(Evaluate(DF, '<1Y+1Q+1M+1W+1D>')) + '|' + Format(DF));
        Observer.Observe('lower', Format(Evaluate(DF, '<1d>')) + '|' + Format(DF));
        Observer.Observe('no brackets', Format(Evaluate(DF, '1D')) + '|' + Format(DF));
        Observer.Observe('CM', Format(Evaluate(DF, 'CM')) + '|' + Format(DF));
        Observer.Observe('empty', Format(Evaluate(DF, '')) + '|' + Format(DF));
        Observer.Observe('after empty clear', Format(Evaluate(DF, '<1D>')) + '|' + Format(DF));
        Observer.Observe('MON', Format(Evaluate(DF, '<MON>')) + '|' + Format(DF));
        Observer.Observe('WD3', Format(Evaluate(DF, '<WD3>')) + '|' + Format(DF));
        Observer.Observe('-WD3', Format(Evaluate(DF, '<-WD3>')) + '|' + Format(DF));
        Observer.Observe('0D', Format(Evaluate(DF, '<0D>')) + '|' + Format(DF));
        Observer.Observe('+1D', Format(Evaluate(DF, '<+1D>')) + '|' + Format(DF));
        Observer.Observe('1D+1D', Format(Evaluate(DF, '<1D+1D>')) + '|' + Format(DF));
        Observer.Observe('bad', Format(Evaluate(DF, '<foo>')) + '|' + Format(DF));
        Observer.Observe('length', Format(StrLen(Format(DF))));
        Observer.Observe('spaces', Format(Evaluate(DF, '< 1D >')) + '|' + Format(DF));
        Observer.Observe('1D 9 empty', Format(Evaluate(DF, '', 9)) + '|' + Format(DF));
        Observer.Observe('1D 9 bad', Format(Evaluate(DF, 'x', 9)) + '|' + Format(DF));
        Observer.Expect('1D', 'Yes|1D');
        Observer.Expect('1D 9', 'Yes|1D');
        Observer.Expect('-1M+CM', 'Yes|-1M+CM');
        Observer.Expect('1Y+1Q+1M+1W+1D', 'Yes|1Y+1Q+1M+1W+1D');
        Observer.Expect('lower', 'Yes|1D');
        Observer.Expect('no brackets', 'Yes|1D');
        Observer.Expect('CM', 'Yes|CM');
        Observer.Expect('empty', 'Yes|');
        Observer.Expect('after empty clear', 'Yes|1D');
        Observer.Expect('MON', 'No|1D');
        Observer.Expect('WD3', 'Yes|WD3');
        Observer.Expect('-WD3', 'Yes|-WD3');
        Observer.Expect('0D', 'Yes|0D');
        Observer.Expect('+1D', 'Yes|+1D');
        Observer.Expect('1D+1D', 'Yes|1D+1D');
        Observer.Expect('bad', 'No|1D+1D');
        Observer.Expect('length', '5');
        Observer.Expect('spaces', 'Yes|1D');
        Observer.Expect('1D 9 empty', 'Yes|');
        Observer.Expect('1D 9 bad', 'No|');
        Observer.Verify();
    end;
}
