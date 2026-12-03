// Probe writer-c: table globals (ADR-021) open points. Observe-only: every test records values via "Probe Observer".
// Settles docs/probes-needed.md "Table globals (ADR-021)" rows: xRec in a plain procedure, Rename, records in arrays,
// SetTable target, Clear/Reset of record/collection globals, Page Insert/Modify without a validation.
// Fixtures: self-contained table 69700, 69701, page 69702, codeunit 69703.

codeunit 56499 "PW Table Globals Probe Modify"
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

    local procedure ClearLog()
    var
        LogRec: Record "PW TG Log";
    begin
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
    procedure XRecPlainProc_AfterModify()
    var
        Row: Record "PW TG Row";
    begin
        Initialize();
        Row.Id := 'A';
        Row.Txt := 'db';
        Row.Insert();
        Row.SetCounter(3);
        Row.Txt := 'second';
        Row.Modify(true);
        Observer.Observe('xrec_after_modify', Row.XRecInfo());
        Observer.Observe('log', LogText());
        Observer.Expect('xrec_after_modify', 'xRec.Id= xRec.Txt= xRec.globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Expect('log', 'OnModify globals[C=3 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] xRec.Txt=second xRec.globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure PageModify_AfterActionChangedRec_NoValidation()
    var
        Row: Record "PW TG Row";
        Card: TestPage "PW TG Card";
    begin
        Initialize();
        Row.Id := 'E1';
        Row.Txt := 'orig';
        Row.Insert();
        ClearLog();
        Card.OpenEdit();
        Card.GoToKey('E1');
        Card.ChangeInRec.Invoke();
        Card.Close();
        Row.Get('E1');
        Observer.Observe('txt_after_close', Row.Txt);
        Observer.Observe('log', LogText());
        Observer.Expect('txt_after_close', 'by action');
        Observer.Expect('log', 'OnModify globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] xRec.Txt=orig xRec.globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] ; ');
        Observer.Verify();
    end;
}
