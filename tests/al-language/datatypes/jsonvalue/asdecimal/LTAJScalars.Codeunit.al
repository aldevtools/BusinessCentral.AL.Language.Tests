// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Facts: Evaluate into a Decimal for texts with letters or a slash (result, variable, error text and code); Evaluate of a date text into a Time; JsonValue.AsDecimal / AsInteger on JSON strings; Format with <Filler Character,0> on Date, Time and DateTime; Random with a Decimal argument (range only).
// Writer QR (2026-10-21), QR_* tests: Evaluate into a Time of the AM/PM forms with a narrow no-break space (Char 8239) and the round trip of
//   Format(Time) through Evaluate, with no format number and with 9. BC: with no number every h:mm[:ss] AM/PM form is read whatever the
//   separator (narrow no-break space, plain space, none, lower case pm, a trailing ~), 13:00:00 PM is rejected; with 9 every AM/PM form is
//   rejected (variable kept). Format(Time) has a plain space before AM/PM (no 8239) and reads back.
// BC versions: 27.5+

codeunit 79000 "LT AJ Scalars"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure ObserveJsonString(JKey: Text)
    var
        Obj: JsonObject;
        Tok: JsonToken;
        Val: JsonValue;
        D: Decimal;
        I: Integer;
    begin
        Obj.ReadFrom('{"a":"100.00","b":"4","c":"abc","d":"","e":" 7 ","f":"1e2","g":"-3.5"}');
        Obj.Get(JKey, Tok);
        Val := Tok.AsValue();
        Observer.Observe(JKey + ' AsText', Val.AsText());
        D := -1;
        ClearLastError();
        if TryDecimal(Val, D) then
            Observer.Observe(JKey + ' AsDecimal', 'ok ' + Format(D, 0, 9))
        else
            Observer.Observe(JKey + ' AsDecimal', GetLastErrorText() + '|' + GetLastErrorCode());
        I := -1;
        ClearLastError();
        if TryInteger(Val, I) then
            Observer.Observe(JKey + ' AsInteger', 'ok ' + Format(I))
        else
            Observer.Observe(JKey + ' AsInteger', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
    end;

    [Test]
    procedure JsonValue_String_100_00_AsDecimalAndInteger()
    begin
        ObserveJsonString('a');
        Observer.Expect('a AsText', '100.00');
        Observer.Expect('a AsDecimal', 'ok 100');
        Observer.Expect('a AsInteger', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_String_4_AsDecimalAndInteger()
    begin
        ObserveJsonString('b');
        Observer.Expect('b AsText', '4');
        Observer.Expect('b AsDecimal', 'ok 4');
        Observer.Expect('b AsInteger', 'ok 4');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_String_Letters_AsDecimalAndInteger()
    begin
        ObserveJsonString('c');
        Observer.Expect('c AsText', 'abc');
        Observer.Expect('c AsDecimal', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('c AsInteger', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_String_Empty_AsDecimalAndInteger()
    begin
        ObserveJsonString('d');
        Observer.Expect('d AsText', '');
        Observer.Expect('d AsDecimal', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('d AsInteger', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_String_Padded_AsDecimalAndInteger()
    begin
        ObserveJsonString('e');
        Observer.Expect('e AsText', ' 7 ');
        Observer.Expect('e AsDecimal', 'ok 7');
        Observer.Expect('e AsInteger', 'ok 7');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_String_Exponent_AsDecimalAndInteger()
    begin
        ObserveJsonString('f');
        Observer.Expect('f AsText', '1e2');
        Observer.Expect('f AsDecimal', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('f AsInteger', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_String_Negative_AsDecimalAndInteger()
    begin
        ObserveJsonString('g');
        Observer.Expect('g AsText', '-3.5');
        Observer.Expect('g AsDecimal', 'ok -3.5');
        Observer.Expect('g AsInteger', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryDecimal(Val: JsonValue; var D: Decimal)
    begin
        D := Val.AsDecimal();
    end;

    [TryFunction]
    local procedure TryInteger(Val: JsonValue; var I: Integer)
    begin
        I := Val.AsInteger();
    end;
}
