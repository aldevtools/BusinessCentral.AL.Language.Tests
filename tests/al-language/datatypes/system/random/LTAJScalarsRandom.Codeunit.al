// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Facts: Evaluate into a Decimal for texts with letters or a slash (result, variable, error text and code); Evaluate of a date text into a Time; JsonValue.AsDecimal / AsInteger on JSON strings; Format with <Filler Character,0> on Date, Time and DateTime; Random with a Decimal argument (range only).
// Writer QR (2026-10-21), QR_* tests: Evaluate into a Time of the AM/PM forms with a narrow no-break space (Char 8239) and the round trip of
//   Format(Time) through Evaluate, with no format number and with 9. BC: with no number every h:mm[:ss] AM/PM form is read whatever the
//   separator (narrow no-break space, plain space, none, lower case pm, a trailing ~), 13:00:00 PM is rejected; with 9 every AM/PM form is
//   rejected (variable kept). Format(Time) has a plain space before AM/PM (no 8239) and reads back.
// BC versions: 27.5+

codeunit 56318 "LT AJ Scalars Random"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure ObserveRandom(A: Decimal)
    var
        Index: Integer;
        R: Integer;
        MinR: Integer;
        MaxR: Integer;
    begin
        MinR := 1000;
        MaxR := -1000;
        ClearLastError();
        for Index := 1 to 600 do begin
            if not TryRandom(A, R) then begin
                Observer.ObserveError('Random(' + Format(A) + ') at ' + Format(Index));
                break;
            end;
            if R < MinR then
                MinR := R;
            if R > MaxR then
                MaxR := R;
        end;
        Observer.Observe('Random(' + Format(A) + ') min|max', Format(MinR) + '|' + Format(MaxR));
    end;

    [TryFunction]
    local procedure TryRandom(A: Decimal; var R: Integer)
    begin
        R := Random(A);
    end;

    [Test]
    procedure Random_Decimal_0_4()
    begin
        ObserveRandom(0.4);
        Observer.Expect('Random(0.4) at 1|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.4 to System.Int32.');
        Observer.Expect('Random(0.4) at 1|code', 'ConversionCast');
        Observer.Expect('Random(0.4) min|max', '1000|-1000');
        Observer.Verify();
    end;

    [Test]
    procedure Random_Decimal_1_0()
    begin
        ObserveRandom(1.0);
        Observer.Expect('Random(1) min|max', '1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Random_Decimal_1_5()
    begin
        ObserveRandom(1.5);
        Observer.Expect('Random(1.5) at 1|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32.');
        Observer.Expect('Random(1.5) at 1|code', 'ConversionCast');
        Observer.Expect('Random(1.5) min|max', '1000|-1000');
        Observer.Verify();
    end;

    [Test]
    procedure Random_Decimal_2_5()
    begin
        ObserveRandom(2.5);
        Observer.Expect('Random(2.5) at 1|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('Random(2.5) at 1|code', 'ConversionCast');
        Observer.Expect('Random(2.5) min|max', '1000|-1000');
        Observer.Verify();
    end;

    [Test]
    procedure Random_Decimal_2_9()
    begin
        ObserveRandom(2.9);
        Observer.Expect('Random(2.9) at 1|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.9 to System.Int32.');
        Observer.Expect('Random(2.9) at 1|code', 'ConversionCast');
        Observer.Expect('Random(2.9) min|max', '1000|-1000');
        Observer.Verify();
    end;

    [Test]
    procedure Random_Decimal_3_0()
    begin
        ObserveRandom(3.0);
        Observer.Expect('Random(3) min|max', '1|3');
        Observer.Verify();
    end;
}
