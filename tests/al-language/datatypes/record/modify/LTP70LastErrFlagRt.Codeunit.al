// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 72065 (P70_01Table.al)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: GetLastErrorText(true/false/default) and GetLastErrorCode for runtime errors that carry a value (duplicate insert, modify missing, TestField, FieldError, Evaluate, overflow, Error with argument)
// BC versions: 29 (27 and 28 by CI)

codeunit 72067 "LT P70 LastErr Flag Rt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Forms(Name: Text; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe(Name + '|true', GetLastErrorText(true));
        Observer.Observe(Name + '|false', GetLastErrorText(false));
        Observer.Observe(Name + '|default', GetLastErrorText());
        Observer.Observe(Name + '|code', GetLastErrorCode());
        ClearLastError();
    end;

    local procedure DupInsert()
    var
        Row: Record "LT P70 Row";
    begin
        Row.Code := 'DUP';
        Row.Name := 'first';
        Row.Insert();
        Row.Insert();
    end;

    local procedure ModifyMissing()
    var
        Row: Record "LT P70 Row";
    begin
        Row.Code := 'NOPE';
        Row.Modify();
    end;

    local procedure DeleteMissing()
    var
        Row: Record "LT P70 Row";
    begin
        Row.Code := 'NOPE';
        Row.Delete(true);
    end;

    local procedure GetMissingText()
    var
        Row: Record "LT P70 Row";
    begin
        Row.Get('NOPE');
    end;

    [Test]
    procedure Flag_ModifyDeleteGetMissing()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P70 Row";
    begin
        Row.DeleteAll();
        asserterror ModifyMissing();
        Observer.ObserveError('modify');
        asserterror ModifyMissing();
        Forms('modify', Observer);
        asserterror DeleteMissing();
        Observer.ObserveError('delete');
        asserterror DeleteMissing();
        Forms('delete', Observer);
        asserterror GetMissingText();
        Observer.ObserveError('get');
        asserterror GetMissingText();
        Forms('get', Observer);
        Observer.Expect('modify|text', 'The LT P70 Row does not exist. Identification fields and values: Code=''NOPE''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('modify|true', 'The LT P70 Row does not exist. Identification fields and values: <redacted>');
        Observer.Expect('modify|false', 'The LT P70 Row does not exist. Identification fields and values: Code=''NOPE''');
        Observer.Expect('modify|default', 'The LT P70 Row does not exist. Identification fields and values: Code=''NOPE''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('delete|text', 'The LT P70 Row does not exist. Identification fields and values: Code=''NOPE''');
        Observer.Expect('delete|code', 'DB:RecordNotFound');
        Observer.Expect('delete|true', 'The LT P70 Row does not exist. Identification fields and values: <redacted>');
        Observer.Expect('delete|false', 'The LT P70 Row does not exist. Identification fields and values: Code=''NOPE''');
        Observer.Expect('delete|default', 'The LT P70 Row does not exist. Identification fields and values: Code=''NOPE''');
        Observer.Expect('delete|code', 'DB:RecordNotFound');
        Observer.Expect('get|text', 'The LT P70 Row does not exist. Identification fields and values: Code=''NOPE''');
        Observer.Expect('get|code', 'DB:RecordNotFound');
        Observer.Expect('get|true', 'The LT P70 Row does not exist. Identification fields and values: <redacted>');
        Observer.Expect('get|false', 'The LT P70 Row does not exist. Identification fields and values: Code=''NOPE''');
        Observer.Expect('get|default', 'The LT P70 Row does not exist. Identification fields and values: Code=''NOPE''');
        Observer.Expect('get|code', 'DB:RecordNotFound');
        Observer.Verify();
    end;
}
