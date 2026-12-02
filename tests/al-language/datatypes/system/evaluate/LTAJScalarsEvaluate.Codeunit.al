// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Facts: Evaluate into a Decimal for texts with letters or a slash (result, variable, error text and code); Evaluate of a date text into a Time; JsonValue.AsDecimal / AsInteger on JSON strings; Format with <Filler Character,0> on Date, Time and DateTime; Random with a Decimal argument (range only).
// Writer QR (2026-10-21), QR_* tests: Evaluate into a Time of the AM/PM forms with a narrow no-break space (Char 8239) and the round trip of
//   Format(Time) through Evaluate, with no format number and with 9. BC: with no number every h:mm[:ss] AM/PM form is read whatever the
//   separator (narrow no-break space, plain space, none, lower case pm, a trailing ~), 13:00:00 PM is rejected; with 9 every AM/PM form is
//   rejected (variable kept). Format(Time) has a plain space before AM/PM (no 8239) and reads back.
// BC versions: 27.5+

codeunit 56319 "LT AJ Scalars Evaluate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure ObserveEvaluateDecimal(T: Text)
    var
        D: Decimal;
        Ok: Boolean;
    begin
        D := 99;
        Ok := Evaluate(D, T);
        Observer.Observe(T + ' bool', Format(Ok) + '|' + Format(D));
        D := 99;
        ClearLastError();
        if TryEvaluateDecimal(T, D) then
            Observer.Observe(T + ' statement', 'no error|' + Format(D))
        else begin
            Observer.ObserveError(T + ' statement');
            Observer.Observe(T + ' value after', Format(D));
        end;
    end;

    [Test]
    procedure Evaluate_Decimal_Slash_Texts()
    begin
        ObserveEvaluateDecimal('New/Updated');
        ObserveEvaluateDecimal('12/5');
        ObserveEvaluateDecimal('1/2');
        Observer.Expect('New/Updated bool', 'No|99');
        Observer.Expect('New/Updated statement|text', 'The value "New/Updated" can''t be evaluated into type Decimal.');
        Observer.Expect('New/Updated statement|code', 'Evaluate');
        Observer.Expect('New/Updated value after', '99');
        Observer.Expect('12/5 bool', 'No|99');
        Observer.Expect('12/5 statement|text', 'The value "12/5" can''t be evaluated into type Decimal.');
        Observer.Expect('12/5 statement|code', 'Evaluate');
        Observer.Expect('12/5 value after', '99');
        Observer.Expect('1/2 bool', 'No|99');
        Observer.Expect('1/2 statement|text', 'The value "1/2" can''t be evaluated into type Decimal.');
        Observer.Expect('1/2 statement|code', 'Evaluate');
        Observer.Expect('1/2 value after', '99');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Decimal_Letter_Texts()
    begin
        ObserveEvaluateDecimal('abc1');
        ObserveEvaluateDecimal('1abc');
        ObserveEvaluateDecimal('5-');
        Observer.Expect('abc1 bool', 'No|99');
        Observer.Expect('abc1 statement|text', 'The value "abc1" can''t be evaluated into type Decimal.');
        Observer.Expect('abc1 statement|code', 'Evaluate');
        Observer.Expect('abc1 value after', '99');
        Observer.Expect('1abc bool', 'No|99');
        Observer.Expect('1abc statement|text', 'The value "1abc" can''t be evaluated into type Decimal.');
        Observer.Expect('1abc statement|code', 'Evaluate');
        Observer.Expect('1abc value after', '99');
        Observer.Expect('5- bool', 'Yes|-5');
        Observer.Expect('5- statement', 'no error|-5');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvaluateDecimal(T: Text; var D: Decimal)
    begin
        Evaluate(D, T);
    end;

    [TryFunction]
    local procedure TryEvaluateTime(T: Text; var Tm: Time)
    begin
        Evaluate(Tm, T);
    end;

    [Test]
    procedure Evaluate_Time_FromDateText()
    var
        Tm: Time;
        Ok: Boolean;
    begin
        Tm := 120000T;
        Ok := Evaluate(Tm, '2021-12-19');
        Observer.Observe('date text bool', Format(Ok) + '|' + Format(Tm, 0, 9));
        Tm := 120000T;
        ClearLastError();
        if TryEvaluateTime('2021-12-19', Tm) then
            Observer.Observe('date text statement', 'no error|' + Format(Tm, 0, 9))
        else
            Observer.ObserveError('date text statement');
        Tm := 120000T;
        Ok := Evaluate(Tm, '2021-12-19', 9);
        Observer.Observe('date text fmt 9', Format(Ok) + '|' + Format(Tm, 0, 9));
        Tm := 120000T;
        Ok := Evaluate(Tm, '12/19/21');
        Observer.Observe('us date text', Format(Ok) + '|' + Format(Tm, 0, 9));
        Observer.Expect('date text bool', 'Yes|20:21:12.19');
        Observer.Expect('date text statement', 'no error|20:21:12.19');
        Observer.Expect('date text fmt 9', 'No|12:00:00');
        Observer.Expect('us date text', 'Yes|12:19:21');
        Observer.Verify();
    end;

    // Writer QR (2026-10-21): Evaluate into a Time of texts whose AM/PM is set off by a narrow no-break space (Char 8239, written ~ in
    // the names), the form Format gives a Time on the BC service tier; with no format number and with 9. Time before each call: 08:00:00.
    local procedure QrNn(T: Text): Text
    var
        Sp: Text[1];
    begin
        Sp[1] := 8239;
        exit(T.Replace('~', Sp));
    end;

    local procedure ObserveTimeNn(T: Text)
    var
        Tm: Time;
        Ok: Boolean;
    begin
        Tm := 080000T;
        Ok := Evaluate(Tm, QrNn(T));
        Observer.Observe('[' + T + ']', Format(Ok) + '|' + Format(Tm, 0, 9));
        Tm := 080000T;
        Ok := Evaluate(Tm, QrNn(T), 9);
        Observer.Observe('[' + T + '] 9', Format(Ok) + '|' + Format(Tm, 0, 9));
    end;

    [Test]
    procedure QR_Evaluate_Time_NarrowNoBreakSpace()
    begin
        ObserveTimeNn('12:00:00~PM');
        ObserveTimeNn('12:00:00~AM');
        ObserveTimeNn('1:05:09~PM');
        ObserveTimeNn('12:00~PM');
        ObserveTimeNn('11:59:59~PM');
        ObserveTimeNn(' 1:45:06~PM');
        ObserveTimeNn('12:00:00~pm');
        ObserveTimeNn('12:00:00PM');
        ObserveTimeNn('12:00:00 PM');
        ObserveTimeNn('13:00:00~PM');
        ObserveTimeNn('0:30:00~AM');
        ObserveTimeNn('12:00:00~PM~');
        Observer.Expect('[12:00:00~PM]', 'Yes|12:00:00');
        Observer.Expect('[12:00:00~PM] 9', 'No|08:00:00');
        Observer.Expect('[12:00:00~AM]', 'Yes|00:00:00');
        Observer.Expect('[12:00:00~AM] 9', 'No|08:00:00');
        Observer.Expect('[1:05:09~PM]', 'Yes|13:05:09');
        Observer.Expect('[1:05:09~PM] 9', 'No|08:00:00');
        Observer.Expect('[12:00~PM]', 'Yes|12:00:00');
        Observer.Expect('[12:00~PM] 9', 'No|08:00:00');
        Observer.Expect('[11:59:59~PM]', 'Yes|23:59:59');
        Observer.Expect('[11:59:59~PM] 9', 'No|08:00:00');
        Observer.Expect('[ 1:45:06~PM]', 'Yes|13:45:06');
        Observer.Expect('[ 1:45:06~PM] 9', 'No|08:00:00');
        Observer.Expect('[12:00:00~pm]', 'Yes|12:00:00');
        Observer.Expect('[12:00:00~pm] 9', 'No|08:00:00');
        Observer.Expect('[12:00:00PM]', 'Yes|12:00:00');
        Observer.Expect('[12:00:00PM] 9', 'No|08:00:00');
        Observer.Expect('[12:00:00 PM]', 'Yes|12:00:00');
        Observer.Expect('[12:00:00 PM] 9', 'No|08:00:00');
        Observer.Expect('[13:00:00~PM]', 'No|08:00:00');
        Observer.Expect('[13:00:00~PM] 9', 'No|08:00:00');
        Observer.Expect('[0:30:00~AM]', 'Yes|00:30:00');
        Observer.Expect('[0:30:00~AM] 9', 'No|08:00:00');
        Observer.Expect('[12:00:00~PM~]', 'Yes|12:00:00');
        Observer.Expect('[12:00:00~PM~] 9', 'No|08:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure QR_Evaluate_Time_FormatRoundTrip()
    var
        Tm: Time;
        Back: Time;
        Sp: Text[1];
        Ok: Boolean;
    begin
        Sp[1] := 8239;
        Tm := 134506T;
        Observer.Observe('format has nnbsp', Format(StrPos(Format(Tm), Sp) > 0));
        Observer.Observe('format with ~', Format(Tm).Replace(Sp, '~'));
        Ok := Evaluate(Back, Format(Tm));
        Observer.Observe('round trip', Format(Ok) + '|' + Format(Back, 0, 9));
        Tm := 000000T;
        Observer.Observe('midnight with ~', Format(Tm).Replace(Sp, '~'));
        Ok := Evaluate(Back, Format(Tm));
        Observer.Observe('midnight round trip', Format(Ok) + '|' + Format(Back, 0, 9));
        Tm := 120000T;
        Ok := Evaluate(Back, Format(Tm));
        Observer.Observe('noon round trip', Format(Ok) + '|' + Format(Back, 0, 9));
        Ok := Evaluate(Back, Format(Tm), 9);
        Observer.Observe('noon round trip 9', Format(Ok) + '|' + Format(Back, 0, 9));
        Ok := Evaluate(Back, Format(Tm, 0, 9), 9);
        Observer.Observe('noon xml round trip 9', Format(Ok) + '|' + Format(Back, 0, 9));
        Observer.Expect('format has nnbsp', 'No');
        Observer.Expect('format with ~', ' 1:45:06 PM');
        Observer.Expect('round trip', 'Yes|13:45:06');
        Observer.Expect('midnight with ~', '12:00:00 AM');
        Observer.Expect('midnight round trip', 'Yes|00:00:00');
        Observer.Expect('noon round trip', 'Yes|12:00:00');
        Observer.Expect('noon round trip 9', 'No|12:00:00');
        Observer.Expect('noon xml round trip 9', 'Yes|12:00:00');
        Observer.Verify();
    end;
}
