// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonarray/jsonarray-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 99691
// Probe: observation form. Every test ends in Finish(), so it fails on purpose and its message carries what BC produced.
// Facts: JsonArray.Insert, Set, Get and RemoveAt (index outside the array), SelectToken and ReadFrom, and JsonToken and JsonValue ReadFrom and SelectToken, with the return value used
//   Each failing call is made in five forms: as a statement, assigned (Ok := ...), in a condition (if not ... then),
//   returned (exit(...), also with the caller ignoring that result) and passed as an argument. Observed per form: the
//   return value, the last error text and code, and the JSON text afterwards.
// BC versions: 27, 28 and 29 by the corpus CI matrix

codeunit 56363 "JSON Array Used Retur ReadFrom"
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

    local procedure ArrayReadFrom_InvalidText_Exit(var R: JsonArray): Boolean
    begin
        exit(R.ReadFrom('[1,'));
    end;

    [Test]
    procedure ArrayReadFrom_InvalidText_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
        Ok: Boolean;
    begin
        R.Add(1);
        R.Add(2);
        ClearLastError();
        Ok := true;
        Ok := R.ReadFrom('[1,');
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()));
        ClearLastError();
        if not R.ReadFrom('[1,') then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ArrayReadFrom_InvalidText_Exit(R)));
        ArrayReadFrom_InvalidText_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.ReadFrom('[1,')));
        Observer.Observe('format', Format(R.ReadFrom('[1,')));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', 'The data does not represent a valid JSON token.');
        Observer.Expect('assign_last_code', 'InvalidJsonData');
        Observer.Expect('assign_state', '[1,2]');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', 'The data does not represent a valid JSON token.');
        Observer.Expect('end_state', '[1,2]');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayReadFrom_InvalidText_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
    begin
        R.Add(1);
        R.Add(2);
        asserterror R.ReadFrom('[1,');
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()));
        Observer.Expect('statement|text', 'The data does not represent a valid JSON token.');
        Observer.Expect('statement|code', 'InvalidJsonData');
        Observer.Expect('state', '[1,2]');
        Observer.Verify();
    end;

    local procedure TokenReadFrom_InvalidText_Exit(var R: JsonToken): Boolean
    begin
        exit(R.ReadFrom('{"a":'));
    end;

    [Test]
    procedure TokenReadFrom_InvalidText_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonToken;
        Ok: Boolean;
    begin
        R.ReadFrom('{"a":1}');
        ClearLastError();
        Ok := true;
        Ok := R.ReadFrom('{"a":');
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R));
        ClearLastError();
        if not R.ReadFrom('{"a":') then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(TokenReadFrom_InvalidText_Exit(R)));
        TokenReadFrom_InvalidText_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.ReadFrom('{"a":')));
        Observer.Observe('format', Format(R.ReadFrom('{"a":')));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', 'The data does not represent a valid JSON token.');
        Observer.Expect('assign_last_code', 'InvalidJsonData');
        Observer.Expect('assign_state', '{"a":1}');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', 'The data does not represent a valid JSON token.');
        Observer.Expect('end_state', '{"a":1}');
        Observer.Verify();
    end;

    [Test]
    procedure TokenReadFrom_InvalidText_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonToken;
    begin
        R.ReadFrom('{"a":1}');
        asserterror R.ReadFrom('{"a":');
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R));
        Observer.Expect('statement|text', 'The data does not represent a valid JSON token.');
        Observer.Expect('statement|code', 'InvalidJsonData');
        Observer.Expect('state', '{"a":1}');
        Observer.Verify();
    end;

    local procedure ValueReadFrom_InvalidText_Exit(var R: JsonValue): Boolean
    begin
        exit(R.ReadFrom('{"a":'));
    end;

    [Test]
    procedure ValueReadFrom_InvalidText_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonValue;
        Ok: Boolean;
    begin
        R.SetValue(7);
        ClearLastError();
        Ok := true;
        Ok := R.ReadFrom('{"a":');
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()));
        ClearLastError();
        if not R.ReadFrom('{"a":') then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ValueReadFrom_InvalidText_Exit(R)));
        ValueReadFrom_InvalidText_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.ReadFrom('{"a":')));
        Observer.Observe('format', Format(R.ReadFrom('{"a":')));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', 'The data does not represent a valid JSON token.');
        Observer.Expect('assign_last_code', 'InvalidJsonData');
        Observer.Expect('assign_state', '7');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', 'The data does not represent a valid JSON token.');
        Observer.Expect('end_state', '7');
        Observer.Verify();
    end;

    [Test]
    procedure ValueReadFrom_InvalidText_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonValue;
    begin
        R.SetValue(7);
        asserterror R.ReadFrom('{"a":');
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()));
        Observer.Expect('statement|text', 'The data does not represent a valid JSON token.');
        Observer.Expect('statement|code', 'InvalidJsonData');
        Observer.Expect('state', '7');
        Observer.Verify();
    end;
}
