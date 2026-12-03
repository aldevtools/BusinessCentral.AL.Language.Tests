// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 99690
// Probe: observation form. Every test ends in Finish(), so it fails on purpose and its message carries what BC produced.
// Facts: JsonObject.Add (duplicate key), Replace, Get and Remove (missing key), SelectToken (missing and unclosed path) and ReadFrom (invalid text) with the return value used
//   Each failing call is made in five forms: as a statement, assigned (Ok := ...), in a condition (if not ... then),
//   returned (exit(...), also with the caller ignoring that result) and passed as an argument. Observed per form: the
//   return value, the last error text and code, and the JSON text afterwards.
// BC versions: 27, 28 and 29 by the corpus CI matrix

codeunit 56367 "JSON Object Used R SelectToken"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Txt(T: JsonToken): Text
    var
        R: Text;
    begin
        T.WriteTo(R);
        exit(R);
    end;

    local procedure TakeBoolean(B: Boolean): Text
    begin
        if B then
            exit('true');
        exit('false');
    end;

    local procedure ObjectSelectToken_MissingPath_Exit(var R: JsonObject): Boolean
    var
        T: JsonToken;
    begin
        exit(R.SelectToken('zz', T));
    end;

    [Test]
    procedure ObjectSelectToken_MissingPath_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonObject;
        Marker: JsonValue;
        T: JsonToken;
        Ok: Boolean;
    begin
        R.Add('a', 1);
        R.Add('b', 'x');
        Marker.SetValue('marker');
        T := Marker.AsToken();
        ClearLastError();
        Ok := true;
        Ok := R.SelectToken('zz', T);
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        ClearLastError();
        if not R.SelectToken('zz', T) then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ObjectSelectToken_MissingPath_Exit(R)));
        ObjectSelectToken_MissingPath_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.SelectToken('zz', T)));
        Observer.Observe('format', Format(R.SelectToken('zz', T)));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', '');
        Observer.Expect('assign_last_code', '');
        Observer.Expect('assign_state', '{"a":1,"b":"x"} / "marker"');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', '');
        Observer.Expect('end_state', '{"a":1,"b":"x"} / "marker"');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectSelectToken_MissingPath_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonObject;
        Marker: JsonValue;
        T: JsonToken;
    begin
        R.Add('a', 1);
        R.Add('b', 'x');
        Marker.SetValue('marker');
        T := Marker.AsToken();
        asserterror R.SelectToken('zz', T);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('statement|text', 'The JSON path ''zz'' does not match any tokens.');
        Observer.Expect('statement|code', 'InvalidJsonPathSelection');
        Observer.Expect('state', '{"a":1,"b":"x"} / "marker"');
        Observer.Verify();
    end;

    local procedure ObjectSelectToken_UnclosedPath_Exit(var R: JsonObject): Boolean
    var
        T: JsonToken;
    begin
        exit(R.SelectToken('a[', T));
    end;

    [Test]
    procedure ObjectSelectToken_UnclosedPath_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonObject;
        Marker: JsonValue;
        T: JsonToken;
        Ok: Boolean;
    begin
        R.Add('a', 1);
        R.Add('b', 'x');
        Marker.SetValue('marker');
        T := Marker.AsToken();
        ClearLastError();
        Ok := true;
        Ok := R.SelectToken('a[', T);
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        ClearLastError();
        if not R.SelectToken('a[', T) then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ObjectSelectToken_UnclosedPath_Exit(R)));
        ObjectSelectToken_UnclosedPath_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.SelectToken('a[', T)));
        Observer.Observe('format', Format(R.SelectToken('a[', T)));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('assign_last_code', 'InvalidOperation');
        Observer.Expect('assign_state', '{"a":1,"b":"x"} / "marker"');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('end_state', '{"a":1,"b":"x"} / "marker"');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectSelectToken_UnclosedPath_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonObject;
        Marker: JsonValue;
        T: JsonToken;
    begin
        R.Add('a', 1);
        R.Add('b', 'x');
        Marker.SetValue('marker');
        T := Marker.AsToken();
        asserterror R.SelectToken('a[', T);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('statement|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('statement|code', 'InvalidOperation');
        Observer.Expect('state', '{"a":1,"b":"x"} / "marker"');
        Observer.Verify();
    end;
}
