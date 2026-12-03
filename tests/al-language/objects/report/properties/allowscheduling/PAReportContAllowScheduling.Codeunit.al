// Observe-only probes (writer A). Rows: AllowScheduling, trigger order of a run, report variable reuse,
// UseRequestPage getter/setter, RunRequestPage parameters text and OK/Cancel, writes inside a request page handler,
// DataItemLink filters after the run, Skip/Break/Quit, UseTemporary data items.
codeunit 56692 "PA Report Cont AllowScheduling"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HLog: Text;

    local procedure Start(var L: Codeunit "PA Rpt Log")
    var
        R: Record "PA Rpt Row";
    begin
        R.DeleteAll();
        L.Reset();
        HLog := '';
    end;

    local procedure Seed(Id: Integer; Grp: Integer)
    var
        R: Record "PA Rpt Row";
    begin
        R.Id := Id;
        R.Grp := Grp;
        R.Insert();
    end;

    [Test]
    procedure AllowScheduling_TrueAndFalse_Run()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Rpt Log";
    begin
        Start(L);
        Seed(1, 0);
        O.Observe('true_run', TryRun(69800));
        O.Observe('false_run', TryRun(69801));
        O.Observe('log', L.Text());
        O.Expect('true_run', 'ok');
        O.Expect('false_run', 'ok');
        O.Expect('log', 'scheduling-true OnPreReport ; scheduling-false OnPreReport ; ');
        O.Verify();
    end;

    local procedure TryRun(Id: Integer): Text
    begin
        if TryRunF(Id) then
            exit('ok');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryRunF(Id: Integer)
    begin
        Report.Run(Id);
    end;
}
