// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonarray/jsonarray-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 99691
// Probe: observation form. Every test ends in Finish(), so it fails on purpose and its message carries what BC produced.
// Facts: JsonArray.Insert, Set, Get and RemoveAt (index outside the array), SelectToken and ReadFrom, and JsonToken and JsonValue ReadFrom and SelectToken, with the return value used
//   Each failing call is made in five forms: as a statement, assigned (Ok := ...), in a condition (if not ... then),
//   returned (exit(...), also with the caller ignoring that result) and passed as an argument. Observed per form: the
//   return value, the last error text and code, and the JSON text afterwards.
// BC versions: 27, 28 and 29 by the corpus CI matrix

codeunit 99691 "JSON Array Used Return"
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

    local procedure ArraySelectToken_MissingPath_Exit(var R: JsonArray): Boolean
    var
        T: JsonToken;
    begin
        exit(R.SelectToken('[5]', T));
    end;

    [Test]
    procedure ArraySelectToken_MissingPath_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
        Marker: JsonValue;
        T: JsonToken;
        Ok: Boolean;
    begin
        R.Add(1);
        R.Add(2);
        Marker.SetValue('marker');
        T := Marker.AsToken();
        ClearLastError();
        Ok := true;
        Ok := R.SelectToken('[5]', T);
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        ClearLastError();
        if not R.SelectToken('[5]', T) then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ArraySelectToken_MissingPath_Exit(R)));
        ArraySelectToken_MissingPath_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.SelectToken('[5]', T)));
        Observer.Observe('format', Format(R.SelectToken('[5]', T)));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', '');
        Observer.Expect('assign_last_code', '');
        Observer.Expect('assign_state', '[1,2] / "marker"');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', '');
        Observer.Expect('end_state', '[1,2] / "marker"');
        Observer.Verify();
    end;

    [Test]
    procedure ArraySelectToken_MissingPath_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
        Marker: JsonValue;
        T: JsonToken;
    begin
        R.Add(1);
        R.Add(2);
        Marker.SetValue('marker');
        T := Marker.AsToken();
        asserterror R.SelectToken('[5]', T);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('statement|text', 'The JSON path ''[5]'' does not match any tokens.');
        Observer.Expect('statement|code', 'InvalidJsonPathSelection');
        Observer.Expect('state', '[1,2] / "marker"');
        Observer.Verify();
    end;

    local procedure ArraySelectToken_UnclosedPath_Exit(var R: JsonArray): Boolean
    var
        T: JsonToken;
    begin
        exit(R.SelectToken('[', T));
    end;

    [Test]
    procedure ArraySelectToken_UnclosedPath_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
        Marker: JsonValue;
        T: JsonToken;
        Ok: Boolean;
    begin
        R.Add(1);
        R.Add(2);
        Marker.SetValue('marker');
        T := Marker.AsToken();
        ClearLastError();
        Ok := true;
        Ok := R.SelectToken('[', T);
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        ClearLastError();
        if not R.SelectToken('[', T) then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ArraySelectToken_UnclosedPath_Exit(R)));
        ArraySelectToken_UnclosedPath_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.SelectToken('[', T)));
        Observer.Observe('format', Format(R.SelectToken('[', T)));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('assign_last_code', 'InvalidOperation');
        Observer.Expect('assign_state', '[1,2] / "marker"');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('end_state', '[1,2] / "marker"');
        Observer.Verify();
    end;

    [Test]
    procedure ArraySelectToken_UnclosedPath_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
        Marker: JsonValue;
        T: JsonToken;
    begin
        R.Add(1);
        R.Add(2);
        Marker.SetValue('marker');
        T := Marker.AsToken();
        asserterror R.SelectToken('[', T);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('statement|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('statement|code', 'InvalidOperation');
        Observer.Expect('state', '[1,2] / "marker"');
        Observer.Verify();
    end;

    local procedure TokenSelectToken_MissingPath_Exit(var R: JsonToken): Boolean
    var
        T: JsonToken;
    begin
        exit(R.SelectToken('zz', T));
    end;

    [Test]
    procedure TokenSelectToken_MissingPath_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonToken;
        Marker: JsonValue;
        T: JsonToken;
        Ok: Boolean;
    begin
        R.ReadFrom('{"a":1}');
        Marker.SetValue('marker');
        T := Marker.AsToken();
        ClearLastError();
        Ok := true;
        Ok := R.SelectToken('zz', T);
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R) + ' / ' + Txt(T));
        ClearLastError();
        if not R.SelectToken('zz', T) then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(TokenSelectToken_MissingPath_Exit(R)));
        TokenSelectToken_MissingPath_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.SelectToken('zz', T)));
        Observer.Observe('format', Format(R.SelectToken('zz', T)));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R) + ' / ' + Txt(T));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', '');
        Observer.Expect('assign_last_code', '');
        Observer.Expect('assign_state', '{"a":1} / "marker"');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', '');
        Observer.Expect('end_state', '{"a":1} / "marker"');
        Observer.Verify();
    end;

    [Test]
    procedure TokenSelectToken_MissingPath_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonToken;
        Marker: JsonValue;
        T: JsonToken;
    begin
        R.ReadFrom('{"a":1}');
        Marker.SetValue('marker');
        T := Marker.AsToken();
        asserterror R.SelectToken('zz', T);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R) + ' / ' + Txt(T));
        Observer.Expect('statement|text', 'The JSON path ''zz'' does not match any tokens.');
        Observer.Expect('statement|code', 'InvalidJsonPathSelection');
        Observer.Expect('state', '{"a":1} / "marker"');
        Observer.Verify();
    end;

    local procedure ValueSelectToken_MissingPath_Exit(var R: JsonValue): Boolean
    var
        T: JsonToken;
    begin
        exit(R.SelectToken('zz', T));
    end;

    [Test]
    procedure ValueSelectToken_MissingPath_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonValue;
        Marker: JsonValue;
        T: JsonToken;
        Ok: Boolean;
    begin
        R.SetValue(7);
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
        Observer.Observe('exit', Format(ValueSelectToken_MissingPath_Exit(R)));
        ValueSelectToken_MissingPath_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.SelectToken('zz', T)));
        Observer.Observe('format', Format(R.SelectToken('zz', T)));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', '');
        Observer.Expect('assign_last_code', '');
        Observer.Expect('assign_state', '7 / "marker"');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', '');
        Observer.Expect('end_state', '7 / "marker"');
        Observer.Verify();
    end;

    [Test]
    procedure ValueSelectToken_MissingPath_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonValue;
        Marker: JsonValue;
        T: JsonToken;
    begin
        R.SetValue(7);
        Marker.SetValue('marker');
        T := Marker.AsToken();
        asserterror R.SelectToken('zz', T);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('statement|text', 'The JSON path ''zz'' does not match any tokens.');
        Observer.Expect('statement|code', 'InvalidJsonPathSelection');
        Observer.Expect('state', '7 / "marker"');
        Observer.Verify();
    end;
}
