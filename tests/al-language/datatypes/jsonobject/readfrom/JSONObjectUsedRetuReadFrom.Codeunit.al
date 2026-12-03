// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 99690
// Probe: observation form. Every test ends in Finish(), so it fails on purpose and its message carries what BC produced.
// Facts: JsonObject.Add (duplicate key), Replace, Get and Remove (missing key), SelectToken (missing and unclosed path) and ReadFrom (invalid text) with the return value used
//   Each failing call is made in five forms: as a statement, assigned (Ok := ...), in a condition (if not ... then),
//   returned (exit(...), also with the caller ignoring that result) and passed as an argument. Observed per form: the
//   return value, the last error text and code, and the JSON text afterwards.
// BC versions: 27, 28 and 29 by the corpus CI matrix

codeunit 56369 "JSON Object Used Retu ReadFrom"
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

    local procedure ObjectReadFrom_InvalidText_Exit(var R: JsonObject): Boolean
    begin
        exit(R.ReadFrom('{"a":'));
    end;

    [Test]
    procedure ObjectReadFrom_InvalidText_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonObject;
        Ok: Boolean;
    begin
        R.Add('a', 1);
        R.Add('b', 'x');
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
        Observer.Observe('exit', Format(ObjectReadFrom_InvalidText_Exit(R)));
        ObjectReadFrom_InvalidText_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.ReadFrom('{"a":')));
        Observer.Observe('format', Format(R.ReadFrom('{"a":')));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', 'The data does not represent a valid JSON token.');
        Observer.Expect('assign_last_code', 'InvalidJsonData');
        Observer.Expect('assign_state', '{"a":1,"b":"x"}');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', 'The data does not represent a valid JSON token.');
        Observer.Expect('end_state', '{"a":1,"b":"x"}');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectReadFrom_InvalidText_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonObject;
    begin
        R.Add('a', 1);
        R.Add('b', 'x');
        asserterror R.ReadFrom('{"a":');
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()));
        Observer.Expect('statement|text', 'The data does not represent a valid JSON token.');
        Observer.Expect('statement|code', 'InvalidJsonData');
        Observer.Expect('state', '{"a":1,"b":"x"}');
        Observer.Verify();
    end;
}
