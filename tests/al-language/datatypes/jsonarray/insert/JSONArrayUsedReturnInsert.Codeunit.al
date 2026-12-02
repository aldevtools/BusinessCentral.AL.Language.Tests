// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonarray/jsonarray-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 99691
// Probe: observation form. Every test ends in Finish(), so it fails on purpose and its message carries what BC produced.
// Facts: JsonArray.Insert, Set, Get and RemoveAt (index outside the array), SelectToken and ReadFrom, and JsonToken and JsonValue ReadFrom and SelectToken, with the return value used
//   Each failing call is made in five forms: as a statement, assigned (Ok := ...), in a condition (if not ... then),
//   returned (exit(...), also with the caller ignoring that result) and passed as an argument. Observed per form: the
//   return value, the last error text and code, and the JSON text afterwards.
// BC versions: 27, 28 and 29 by the corpus CI matrix

codeunit 56365 "JSON Array Used Return Insert"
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

    local procedure ArrayInsert_IndexAboveCount_Exit(var R: JsonArray): Boolean
    begin
        exit(R.Insert(5, 9));
    end;

    [Test]
    procedure ArrayInsert_IndexAboveCount_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
        Ok: Boolean;
    begin
        R.Add(1);
        R.Add(2);
        ClearLastError();
        Ok := true;
        Ok := R.Insert(5, 9);
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()));
        ClearLastError();
        if not R.Insert(5, 9) then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ArrayInsert_IndexAboveCount_Exit(R)));
        ArrayInsert_IndexAboveCount_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.Insert(5, 9)));
        Observer.Observe('format', Format(R.Insert(5, 9)));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', '');
        Observer.Expect('assign_last_code', '');
        Observer.Expect('assign_state', '[1,2]');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', '');
        Observer.Expect('end_state', '[1,2]');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayInsert_IndexAboveCount_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
    begin
        R.Add(1);
        R.Add(2);
        asserterror R.Insert(5, 9);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()));
        Observer.Expect('statement|text', 'Index out of bounds.');
        Observer.Expect('statement|code', 'IndexOutOfBounds');
        Observer.Expect('state', '[1,2]');
        Observer.Verify();
    end;

    local procedure ArrayInsert_NegativeIndex_Exit(var R: JsonArray): Boolean
    begin
        exit(R.Insert(-1, 9));
    end;

    [Test]
    procedure ArrayInsert_NegativeIndex_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
        Ok: Boolean;
    begin
        R.Add(1);
        R.Add(2);
        ClearLastError();
        Ok := true;
        Ok := R.Insert(-1, 9);
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()));
        ClearLastError();
        if not R.Insert(-1, 9) then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ArrayInsert_NegativeIndex_Exit(R)));
        ArrayInsert_NegativeIndex_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.Insert(-1, 9)));
        Observer.Observe('format', Format(R.Insert(-1, 9)));
        Observer.Observe('end_last_text', GetLastErrorText());
        Observer.Observe('end_state', Txt(R.AsToken()));
        Observer.Expect('assign', 'No');
        Observer.Expect('assign_last_text', '');
        Observer.Expect('assign_last_code', '');
        Observer.Expect('assign_state', '[1,2]');
        Observer.Expect('if_not', 'then branch');
        Observer.Expect('exit', 'No');
        Observer.Expect('exit_result_ignored', 'no error');
        Observer.Expect('argument', 'false');
        Observer.Expect('format', 'No');
        Observer.Expect('end_last_text', '');
        Observer.Expect('end_state', '[1,2]');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayInsert_NegativeIndex_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
    begin
        R.Add(1);
        R.Add(2);
        asserterror R.Insert(-1, 9);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()));
        Observer.Expect('statement|text', 'Index out of bounds.');
        Observer.Expect('statement|code', 'IndexOutOfBounds');
        Observer.Expect('state', '[1,2]');
        Observer.Verify();
    end;
}
