// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testrunner-codeunits
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 76550 - 76560 in TriInstallFixtures.al
// Probe: al-runner issues 6924 and 9793 (a suite whose install code runs a test runner codeunit, as Microsoft's 130452 "Test Runner - Get Methods").
//   Each test reads the row one install cell wrote: the trace of the triggers, methods and handlers that ran (in order), the result of the
//   outer guard, the last error, and the rows of "LT TRI Effect" the cell left right after it ran. A second read shows the effect rows now.
// BC versions: 27 - 29

codeunit 76561 "LT TRI Install Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Company: Text[30]; Cell: Code[10])
    var
        Trace: Record "LT TRI Trace";
        Effect: Record "LT TRI Effect";
        Effects: Text;
    begin
        if not Trace.Get(Company, Cell) then begin
            Observer.Observe('row', 'missing');
            exit;
        end;
        Observer.Observe('trace', Trace.Trace);
        Observer.Observe('outer run ok', Trace."Run Ok");
        Observer.Observe('last error text', Trace."Error Text");
        Observer.Observe('last error code', Trace."Error Code");
        Observer.Observe('effects after the cell', Trace.Effects);
        Effect.SetRange(Company, Company);
        Effect.SetRange(Cell, Cell);
        if Effect.FindSet() then
            repeat
                Effects += Effect.Name + ';';
            until Effect.Next() = 0;
        Observer.Observe('effects now', Effects);
    end;

    local procedure ThisCompany(): Text[30]
    begin
        exit(CopyStr(CompanyName(), 1, 30));
    end;

    [Test]
    procedure InstallPerCompany_CommitThenWriteTransaction_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C0');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerBeforeTrue_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C1');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerBeforeFalse_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C2');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerBeforeTrueOnlyCodeunit_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C2B');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerBeforeFalseForMethods_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C2C');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerDatabase_RunnerBeforeTrue_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '#DB', 'C3');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerMethodFails_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C4');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_TestCodeunitWithoutRunner_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C5');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_TestCodeunitWithoutRunnerUnguarded_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C5W');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_GuardedRunnerAfterInsert_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C6');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_GuardedRunnerAfterCommit_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C6B');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerGuardedSubjectFails_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C7');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerGuardedSubjectFailsUnguarded_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C7W');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerMessageHandler_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C8');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerIsolationCodeunit_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C10');
        Observer.Finish();
    end;

    [Test]
    procedure InstallPerCompany_RunnerIsolationCodeunitMethodFails_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C10F');
        Observer.Finish();
    end;
}
