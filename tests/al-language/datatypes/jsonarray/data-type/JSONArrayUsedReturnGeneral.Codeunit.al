// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonarray/jsonarray-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 99691
// Probe: observation form. Every test ends in Finish(), so it fails on purpose and its message carries what BC produced.
// Facts: JsonArray.Insert, Set, Get and RemoveAt (index outside the array), SelectToken and ReadFrom, and JsonToken and JsonValue ReadFrom and SelectToken, with the return value used
//   Each failing call is made in five forms: as a statement, assigned (Ok := ...), in a condition (if not ... then),
//   returned (exit(...), also with the caller ignoring that result) and passed as an argument. Observed per form: the
//   return value, the last error text and code, and the JSON text afterwards.
// BC versions: 27, 28 and 29 by the corpus CI matrix

codeunit 56364 "JSON Array Used Return General"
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

    local procedure ArraySet_IndexOutside_Exit(var R: JsonArray): Boolean
    begin
        exit(R.Set(2, 9));
    end;

    [Test]
    procedure ArraySet_IndexOutside_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
        Ok: Boolean;
    begin
        R.Add(1);
        R.Add(2);
        ClearLastError();
        Ok := true;
        Ok := R.Set(2, 9);
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()));
        ClearLastError();
        if not R.Set(2, 9) then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ArraySet_IndexOutside_Exit(R)));
        ArraySet_IndexOutside_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.Set(2, 9)));
        Observer.Observe('format', Format(R.Set(2, 9)));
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
    procedure ArraySet_IndexOutside_Statement()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
    begin
        R.Add(1);
        R.Add(2);
        asserterror R.Set(2, 9);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()));
        Observer.Expect('statement|text', 'Index out of bounds.');
        Observer.Expect('statement|code', 'IndexOutOfBounds');
        Observer.Expect('state', '[1,2]');
        Observer.Verify();
    end;

    local procedure ArrayGet_IndexOutside_Exit(var R: JsonArray): Boolean
    var
        T: JsonToken;
    begin
        exit(R.Get(2, T));
    end;

    [Test]
    procedure ArrayGet_IndexOutside_UsedForms()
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
        Ok := R.Get(2, T);
        Observer.Observe('assign', Format(Ok));
        Observer.Observe('assign_last_text', GetLastErrorText());
        Observer.Observe('assign_last_code', GetLastErrorCode());
        Observer.Observe('assign_state', Txt(R.AsToken()) + ' / ' + Txt(T));
        ClearLastError();
        if not R.Get(2, T) then
            Observer.Observe('if_not', 'then branch')
        else
            Observer.Observe('if_not', 'else branch');
        Observer.Observe('exit', Format(ArrayGet_IndexOutside_Exit(R)));
        ArrayGet_IndexOutside_Exit(R);
        Observer.Observe('exit_result_ignored', 'no error');
        Observer.Observe('argument', TakeBoolean(R.Get(2, T)));
        Observer.Observe('format', Format(R.Get(2, T)));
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
    procedure ArrayGet_IndexOutside_Statement()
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
        asserterror R.Get(2, T);
        Observer.ObserveError('statement');
        Observer.Observe('state', Txt(R.AsToken()) + ' / ' + Txt(T));
        Observer.Expect('statement|text', 'Index out of bounds.');
        Observer.Expect('statement|code', 'IndexOutOfBounds');
        Observer.Expect('state', '[1,2] / "marker"');
        Observer.Verify();
    end;

    [Test]
    procedure Array_Success_UsedForms()
    var
        Observer: Codeunit "Probe Observer";
        R: JsonArray;
        Ok: Boolean;
    begin
        R.Add(1);
        R.Add(2);
        Ok := R.Insert(0, 9);
        Observer.Observe('insert_assign', Format(Ok));
        if R.Insert(3, 8) then
            Observer.Observe('insert_at_count_if', 'then branch')
        else
            Observer.Observe('insert_at_count_if', 'else branch');
        Observer.Observe('insert_argument', TakeBoolean(R.Insert(1, 7)));
        Ok := false;
        Ok := R.Set(0, 6);
        Observer.Observe('set_assign', Format(Ok));
        Observer.Observe('set_argument', TakeBoolean(R.Set(1, 5)));
        Ok := false;
        Ok := R.RemoveAt(4);
        Observer.Observe('removeat_assign', Format(Ok));
        Observer.Observe('removeat_argument', TakeBoolean(R.RemoveAt(0)));
        Observer.Observe('state', Txt(R.AsToken()));
        Observer.Expect('insert_assign', 'Yes');
        Observer.Expect('insert_at_count_if', 'then branch');
        Observer.Expect('insert_argument', 'true');
        Observer.Expect('set_assign', 'Yes');
        Observer.Expect('set_argument', 'true');
        Observer.Expect('removeat_assign', 'Yes');
        Observer.Expect('removeat_argument', 'true');
        Observer.Expect('state', '[5,1,2]');
        Observer.Verify();
    end;
}
