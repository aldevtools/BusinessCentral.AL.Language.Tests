// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testrunner-codeunits
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 96880 - 96890 in TriInstallFixtures.al
// Probe: al-runner issues 6924 and 9793 (a suite whose install code runs a test runner codeunit, as Microsoft's 130452 "Test Runner - Get Methods").
//   Each test reads the row one install cell wrote: the trace of the triggers, methods and handlers that ran (in order), the result of the
//   outer guard, the last error, and the rows of "LT TRI Effect" the cell left right after it ran. A second read shows the effect rows now.
// Facts (observed on BC 27.5, 28.5 and 29.0, the same on all three; b:<method> = written in OnBeforeTestRun, m:<name> = written by the method):
//   - Commit() in an install trigger leaves Database.IsInWriteTransaction() = Yes (C0).
//   - Codeunit.Run(<TestRunner codeunit>) from OnInstallAppPerCompany and OnInstallAppPerDatabase does not raise (C1, C3). Order:
//     runner OnRun; OnBeforeTestRun(''); OnBeforeTestRun('OnRun'); subject OnRun (GetExecutionContext = Install); OnAfterTestRun('OnRun');
//     per [Test] method: OnBeforeTestRun, method, OnAfterTestRun; OnAfterTestRun(''); rest of the runner OnRun.
//   - OnBeforeTestRun false for '' runs nothing else and no OnAfterTestRun (C2). False for 'OnRun' only: OnAfterTestRun('') with Success No
//     and an empty last error, no methods (C2B). False for the methods only: the methods and their OnAfterTestRun do not run (C2C).
//   - A failing method: OnAfterTestRun Success No for the method and for '', GetLastErrorText = the method error, the install goes on;
//     the method's own writes are rolled back, the runner trigger writes stay (C4, C7W).
//   - Codeunit.Run(<Test codeunit>) without a runner in install code: OnRun and every [Test] method run, the failing method does not
//     raise out, last error = the method error; the failing method's write is rolled back, the passing method's write stays (C5, C5W).
//   - `if Codeunit.Run(<TestRunner>)` in install code raises 'An error occurred and the transaction is stopped. ...' (code DB:Ok), after
//     an Insert and after a Commit(); the outer TryFunction returns false, the runner does not start, the earlier insert stays (C6, C6B).
//   - In the runner OnRun, `Ok := Codeunit.Run(<Test codeunit>)` with a failing method gives Ok = No and the method error, no raise (C7, C7W).
//   - The MessageHandler of the method runs in install code (C8).
//   - TestIsolation = Codeunit on the runner: every method write is rolled back, passing or failing; OnBeforeTestRun writes stay (C10, C10F).
// Not measured: Microsoft's "Test Runner - Get Methods" (130452) itself, since no corpus app depends on the Test Runner app.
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
        Observer.Expect('trace', 'in write transaction after Commit=Yes;install after run;');
        Observer.Expect('outer run ok', 'not run');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('effects after the cell', '');
        Observer.Expect('effects now', '');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerBeforeTrue_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C1');
        Observer.Expect('trace', 'runner OnRun;before 96884 LT TRI Subject [] -> Yes;before 96884 LT TRI Subject [OnRun] -> Yes;subject OnRun ctx=Install;after 96884 [OnRun] Yes;before 96884 LT TRI Subject [TriSubject_Passes_NoError] -> Yes;method Passes;after 96884 [TriSubject_Passes_NoError] Yes;before 96884 LT TRI Subject [TriSubject_FailsWhenAsked_NoErrorOtherwise] -> Yes;method Fails;after 96884 [TriSubject_FailsWhenAsked_NoErrorOtherwise] Yes;after 96884 [] Yes;runner OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('effects after the cell', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;m:Fails;m:Passes;');
        Observer.Expect('effects now', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;m:Fails;m:Passes;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerBeforeFalse_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C2');
        Observer.Expect('trace', 'runner OnRun;before 96884 LT TRI Subject [] -> No;runner OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('effects after the cell', 'b:;');
        Observer.Expect('effects now', 'b:;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerBeforeTrueOnlyCodeunit_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C2B');
        Observer.Expect('trace', 'runner OnRun;before 96884 LT TRI Subject [] -> Yes;before 96884 LT TRI Subject [OnRun] -> No;after 96884 [] No err=;runner OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('effects after the cell', 'b:;b:OnRun;');
        Observer.Expect('effects now', 'b:;b:OnRun;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerBeforeFalseForMethods_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C2C');
        Observer.Expect('trace', 'runner OnRun;before 96884 LT TRI Subject [] -> Yes;before 96884 LT TRI Subject [OnRun] -> Yes;subject OnRun ctx=Install;after 96884 [OnRun] Yes;before 96884 LT TRI Subject [TriSubject_Passes_NoError] -> No;before 96884 LT TRI Subject [TriSubject_FailsWhenAsked_NoErrorOtherwise] -> No;after 96884 [] Yes;runner OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('effects after the cell', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;');
        Observer.Expect('effects now', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerDatabase_RunnerBeforeTrue_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '#DB', 'C3');
        Observer.Expect('trace', 'runner OnRun;before 96884 LT TRI Subject [] -> Yes;before 96884 LT TRI Subject [OnRun] -> Yes;subject OnRun ctx=Install;after 96884 [OnRun] Yes;before 96884 LT TRI Subject [TriSubject_Passes_NoError] -> Yes;method Passes;after 96884 [TriSubject_Passes_NoError] Yes;before 96884 LT TRI Subject [TriSubject_FailsWhenAsked_NoErrorOtherwise] -> Yes;method Fails;after 96884 [TriSubject_FailsWhenAsked_NoErrorOtherwise] Yes;after 96884 [] Yes;runner OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('effects after the cell', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;m:Fails;m:Passes;');
        Observer.Expect('effects now', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;m:Fails;m:Passes;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerMethodFails_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C4');
        Observer.Expect('trace', 'runner OnRun;before 96884 LT TRI Subject [] -> Yes;before 96884 LT TRI Subject [OnRun] -> Yes;subject OnRun ctx=Install;after 96884 [OnRun] Yes;before 96884 LT TRI Subject [TriSubject_Passes_NoError] -> Yes;method Passes;after 96884 [TriSubject_Passes_NoError] Yes;before 96884 LT TRI Subject [TriSubject_FailsWhenAsked_NoErrorOtherwise] -> Yes;method Fails;after 96884 [TriSubject_FailsWhenAsked_NoErrorOtherwise] No err=LT TRI method failed on purpose;after 96884 [] No err=LT TRI method failed on purpose;runner OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', 'LT TRI method failed on purpose');
        Observer.Expect('last error code', 'Dialog');
        Observer.Expect('effects after the cell', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;m:Passes;');
        Observer.Expect('effects now', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;m:Passes;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_TestCodeunitWithoutRunner_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C5');
        Observer.Expect('trace', 'subject OnRun ctx=Install;method Passes;no write m:Passes;method Fails;no write m:Fails;install after run;');
        Observer.Expect('outer run ok', 'Yes');
        Observer.Expect('last error text', 'LT TRI method failed on purpose');
        Observer.Expect('last error code', 'Dialog');
        Observer.Expect('effects after the cell', '');
        Observer.Expect('effects now', '');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_TestCodeunitWithoutRunnerUnguarded_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C5W');
        Observer.Expect('trace', 'subject OnRun ctx=Install;method Passes;method Fails;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', 'LT TRI method failed on purpose');
        Observer.Expect('last error code', 'Dialog');
        Observer.Expect('effects after the cell', 'm:Passes;');
        Observer.Expect('effects now', 'm:Passes;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_GuardedRunnerAfterInsert_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C6');
        Observer.Expect('trace', 'install after run;');
        Observer.Expect('outer run ok', 'No');
        Observer.Expect('last error text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('last error code', 'DB:Ok');
        Observer.Expect('effects after the cell', 'pre-insert;');
        Observer.Expect('effects now', 'pre-insert;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_GuardedRunnerAfterCommit_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C6B');
        Observer.Expect('trace', 'install after run;');
        Observer.Expect('outer run ok', 'No');
        Observer.Expect('last error text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('last error code', 'DB:Ok');
        Observer.Expect('effects after the cell', '');
        Observer.Expect('effects now', '');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerGuardedSubjectFails_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C7');
        Observer.Expect('trace', 'runner OnRun;before 96884 LT TRI Subject [] -> Yes;no write b:;before 96884 LT TRI Subject [OnRun] -> Yes;no write b:OnRun;subject OnRun ctx=Install;after 96884 [OnRun] Yes;before 96884 LT TRI Subject [TriSubject_Passes_NoError] -> Yes;no write b:TriSubject_Passes_NoError;method Passes;no write m:Passes;after 96884 [TriSubject_Passes_NoError] Yes;before 96884 LT TRI Subject [TriSubject_FailsWhenAsked_NoErrorOtherwise] -> Yes;no write b:TriSubject_FailsWhenAsked_NoErrorOtherwise;method Fails;no write m:Fails;after 96884 [TriSubject_FailsWhenAsked_NoErrorOtherwise] No err=LT TRI method failed on purpose;after 96884 [] No err=LT TRI method failed on purpose;guarded ok=No err=LT TRI method failed on purpose;runner OnRun end;install after run;');
        Observer.Expect('outer run ok', 'Yes');
        Observer.Expect('last error text', 'LT TRI method failed on purpose');
        Observer.Expect('last error code', 'Dialog');
        Observer.Expect('effects after the cell', '');
        Observer.Expect('effects now', '');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerGuardedSubjectFailsUnguarded_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C7W');
        Observer.Expect('trace', 'runner OnRun;before 96884 LT TRI Subject [] -> Yes;before 96884 LT TRI Subject [OnRun] -> Yes;subject OnRun ctx=Install;after 96884 [OnRun] Yes;before 96884 LT TRI Subject [TriSubject_Passes_NoError] -> Yes;method Passes;after 96884 [TriSubject_Passes_NoError] Yes;before 96884 LT TRI Subject [TriSubject_FailsWhenAsked_NoErrorOtherwise] -> Yes;method Fails;after 96884 [TriSubject_FailsWhenAsked_NoErrorOtherwise] No err=LT TRI method failed on purpose;after 96884 [] No err=LT TRI method failed on purpose;guarded ok=No err=LT TRI method failed on purpose;runner OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', 'LT TRI method failed on purpose');
        Observer.Expect('last error code', 'Dialog');
        Observer.Expect('effects after the cell', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;m:Passes;');
        Observer.Expect('effects now', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;m:Passes;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerMessageHandler_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C8');
        Observer.Expect('trace', 'runner OnRun;before 96885 LT TRI Subject Msg [] -> Yes;before 96885 LT TRI Subject Msg [OnRun] -> Yes;subject msg OnRun ctx=Install;after 96885 [OnRun] Yes;before 96885 LT TRI Subject Msg [TriSubjectMsg_Message_Handled] -> Yes;method Message;handler LT TRI message;after message;after 96885 [TriSubjectMsg_Message_Handled] Yes;after 96885 [] Yes;runner OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('effects after the cell', 'b:;b:OnRun;b:TriSubjectMsg_Message_Handled;m:Message;');
        Observer.Expect('effects now', 'b:;b:OnRun;b:TriSubjectMsg_Message_Handled;m:Message;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerIsolationCodeunit_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C10');
        Observer.Expect('trace', 'runner isol OnRun;before 96884 LT TRI Subject [] -> Yes;before 96884 LT TRI Subject [OnRun] -> Yes;subject OnRun ctx=Install;after 96884 [OnRun] Yes;before 96884 LT TRI Subject [TriSubject_Passes_NoError] -> Yes;method Passes;after 96884 [TriSubject_Passes_NoError] Yes;before 96884 LT TRI Subject [TriSubject_FailsWhenAsked_NoErrorOtherwise] -> Yes;method Fails;after 96884 [TriSubject_FailsWhenAsked_NoErrorOtherwise] Yes;after 96884 [] Yes;runner isol OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('effects after the cell', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;');
        Observer.Expect('effects now', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_RunnerIsolationCodeunitMethodFails_Trace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, ThisCompany(), 'C10F');
        Observer.Expect('trace', 'runner isol OnRun;before 96884 LT TRI Subject [] -> Yes;before 96884 LT TRI Subject [OnRun] -> Yes;subject OnRun ctx=Install;after 96884 [OnRun] Yes;before 96884 LT TRI Subject [TriSubject_Passes_NoError] -> Yes;method Passes;after 96884 [TriSubject_Passes_NoError] Yes;before 96884 LT TRI Subject [TriSubject_FailsWhenAsked_NoErrorOtherwise] -> Yes;method Fails;after 96884 [TriSubject_FailsWhenAsked_NoErrorOtherwise] No err=LT TRI method failed on purpose;after 96884 [] No err=LT TRI method failed on purpose;runner isol OnRun end;install after run;');
        Observer.Expect('outer run ok', 'unguarded');
        Observer.Expect('last error text', 'LT TRI method failed on purpose');
        Observer.Expect('last error code', 'Dialog');
        Observer.Expect('effects after the cell', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;');
        Observer.Expect('effects now', 'b:;b:OnRun;b:TriSubject_FailsWhenAsked_NoErrorOtherwise;b:TriSubject_Passes_NoError;');
        Observer.Verify();
    end;
}
