// Probe writer-c: table globals (ADR-021) open points. Observe-only: every test records values via "Probe Observer".
// Settles docs/probes-needed.md "Table globals (ADR-021)" rows: xRec in a plain procedure, Rename, records in arrays,
// SetTable target, Clear/Reset of record/collection globals, Page Insert/Modify without a validation.
// Fixtures: self-contained table 69700, 69701, page 69702, codeunit 69703.

codeunit 56500 "PW Table Globals Probe Rename"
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
    procedure Rename_OnRenameSeesTheVariablesGlobals()
    var
        Row: Record "PW TG Row";
    begin
        Initialize();
        Row.Id := 'A';
        Row.Txt := 'db';
        Row.Insert();
        Row.SetCounter(5);
        Row.Rename('B');
        Observer.Observe('log_after_rename_with_counter_5', LogText());
        Observer.Observe('describe_after_rename', Row.Describe());
        Observer.Expect('log_after_rename_with_counter_5', 'OnRename globals[C=5 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] xRec.Id=A xRec.globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] ; ');
        Observer.Expect('describe_after_rename', 'globals[C=5 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_AfterGet_GlobalsAfterwards()
    var
        Row: Record "PW TG Row";
    begin
        Initialize();
        Row.Id := 'A';
        Row.Insert();
        Row.SetAll();
        Row.Rename('C');
        Observer.Observe('describe_after_setall_and_rename', Row.Describe());
        Observer.Observe('log', LogText());
        Observer.Expect('describe_after_setall_and_rename', 'globals[C=7 T=tag F=Yes D=1.5 L=2 Dict=1 Inner=inner Opt=C]');
        Observer.Expect('log', 'OnRename globals[C=7 T=tag F=Yes D=1.5 L=2 Dict=1 Inner=inner Opt=C] xRec.Id=A xRec.globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A] ; ');
        Observer.Verify();
    end;
}
