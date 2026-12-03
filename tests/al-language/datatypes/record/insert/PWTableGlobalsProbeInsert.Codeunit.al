// Probe writer-c: table globals (ADR-021) open points. Observe-only: every test records values via "Probe Observer".
// Settles docs/probes-needed.md "Table globals (ADR-021)" rows: xRec in a plain procedure, Rename, records in arrays,
// SetTable target, Clear/Reset of record/collection globals, Page Insert/Modify without a validation.
// Fixtures: self-contained table 69700, 69701, page 69702, codeunit 69703.

codeunit 56501 "PW Table Globals Probe Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Row: Record "PW TG Row";
        LogRec: Record "PW TG Log";
    begin
        Row.DeleteAll(false);
        LogRec.DeleteAll(false);
    end;

    local procedure LogText(): Text
    var
        LogRec: Record "PW TG Log";
        Result: Text;
    begin
        if LogRec.FindSet() then
            repeat
                Result += LogRec.Line + ' ; ';
            until LogRec.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure PageInsert_DraftRowFromNewAndClose_NoValidation()
    var
        Row: Record "PW TG Row";
        Card: TestPage "PW TG Card";
    begin
        Initialize();
        Card.OpenNew();
        Card.Close();
        Observer.Observe('rows_after_close', Format(Row.Count()));
        Observer.Observe('log', LogText());
        Observer.Expect('rows_after_close', '0');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PageInsert_NewThenSetTxtThenClose_ValidationBeforeInsert()
    var
        Row: Record "PW TG Row";
        Card: TestPage "PW TG Card";
    begin
        Initialize();
        Card.OpenNew();
        Card.Txt.SetValue('typed');
        Card.Close();
        Observer.Observe('rows_after_close', Format(Row.Count()));
        Observer.Observe('log', LogText());
        Observer.Expect('rows_after_close', '1');
        Observer.Expect('log', 'OnInsert globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] ; OnModify globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] xRec.Txt= xRec.globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] ; ');
        Observer.Verify();
    end;
}
