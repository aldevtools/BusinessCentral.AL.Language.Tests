// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the LT STO tables and codeunits of StoFixtures.al.
// Probe: al-runner issue 12843. The four overloads of StartSession with a Timeout, when the session ends before its Timeout.
//   Each test names what the call answered ("call": the TryFunction around it, then the value of the function form), whether
//   the SessionId variable names a new session ("id"), whether that session ended ("ended"), the rows left ("rows", each
//   with whether the session ran in the same company) and the starter's last error ("code", "text", preset to "earlier
//   error"). The call stack behind the text is not asserted.
// BC result (measured on BC 28.5):
//   1. All four overloads run the session as the call without a Timeout does, in the company of the caller.
//   2. An error of OnCompanyOpen: the function form returns false and keeps the earlier last error, the statement form
//      raises "While opening company ...".
//   3. An error of the session's codeunit: both forms succeed, the session's row is rolled back, the last error stays.
//   4. The Timeout may be a Duration, an Integer or a BigInteger.
//   5. A Timeout of 0 or of -1000 does not stop a session that ends at once.
// Not measured: BC 27.5 and 29.0; a session that still runs at its Timeout (see Y30_StartSession_Timeout).
// BC 28 and later only: StartSession needs TestIsolation = Disabled, which BC 27 has no runner for.
#if BC28PLUS
codeunit 98813 "LT STO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Arm(OpenFails: Boolean; RunFails: Boolean; var Handed: Record "LT STO Row")
    var
        Setup: Record "LT STO Setup";
        R: Record "LT STO Row";
    begin
        Setup.DeleteAll();
        R.DeleteAll();
        Setup.PK := 'A';
        Setup."Open Fails" := OpenFails;
        Setup."Run Fails" := RunFails;
        Setup."Test Session" := SessionId();
        Setup.Deadline := CurrentDateTime() + 60000;
        Setup.Insert();
        Commit();
        Handed.PK := 'HANDED';
        asserterror Error('earlier error');
    end;

    // Waits for the session's end, observes what the call left, then takes the setup and the rows away again.
    local procedure Show(Call: Text; Id: Integer)
    var
        Setup: Record "LT STO Setup";
        R: Record "LT STO Row";
        Rows: Text;
        LastText: Text;
        LastCode: Text;
        Waited: Integer;
    begin
        LastText := GetLastErrorText().Replace(CompanyName(), '<company>');
        if StrPos(LastText, 'AL stack trace') > 0 then
            LastText := CopyStr(LastText, 1, StrPos(LastText, 'AL stack trace') - 1);
        LastCode := GetLastErrorCode();
        if Id > 0 then
            while Session.IsSessionActive(Id) and (Waited < 20000) do begin
                Sleep(250);
                Waited += 250;
            end;
        SelectLatestVersion();
        if R.FindSet() then
            repeat
                Rows += R.PK + '/' + Format(R.Info = CompanyName()) + ' ';
            until R.Next() = 0;
        Setup.DeleteAll();
        R.DeleteAll();
        Commit();
        Observer.Observe('call', Call);
        Observer.Observe('id', Format((Id > 0) and (Id <> SessionId())));
        Observer.Observe('ended', Format(Waited < 20000));
        Observer.Observe('rows', Rows);
        Observer.Observe('code', LastCode);
        Observer.Observe('text', LastText);
    end;

    local procedure Expect(Call: Text; Rows: Text; LastCode: Text; LastText: Text)
    begin
        Observer.Expect('call', Call);
        Observer.Expect('id', 'Yes');
        Observer.Expect('ended', 'Yes');
        Observer.Expect('rows', Rows);
        Observer.Expect('code', LastCode);
        Observer.Expect('text', LastText);
        Observer.Verify();
    end;

    // Starts the session with the given overload, as a function whose value is used.
    local procedure Call(Form: Integer; Timeout: Duration; var Id: Integer; var R: Record "LT STO Row"): Boolean
    begin
        case Form of
            1:
                exit(StartSession(Id, Codeunit::"LT STO Ran", Timeout));
            2:
                exit(StartSession(Id, Codeunit::"LT STO Ran", Timeout, CompanyName()));
            3:
                exit(StartSession(Id, Codeunit::"LT STO Ran Rec", Timeout, CompanyName(), R));
            4:
                exit(StartSession(Id, Codeunit::"LT STO Ran Rec", CompanyName(), R, Timeout));
        end;
    end;

    // The same four calls as statements, with a number literal.
    local procedure Statement(Form: Integer; var Id: Integer; var R: Record "LT STO Row")
    begin
        case Form of
            1:
                StartSession(Id, Codeunit::"LT STO Ran", 60000);
            2:
                StartSession(Id, Codeunit::"LT STO Ran", 60000, CompanyName());
            3:
                StartSession(Id, Codeunit::"LT STO Ran Rec", 60000, CompanyName(), R);
            4:
                StartSession(Id, Codeunit::"LT STO Ran Rec", CompanyName(), R, 60000);
        end;
    end;

    [TryFunction]
    local procedure TryStatement(Form: Integer; var Id: Integer; var R: Record "LT STO Row")
    begin
        Statement(Form, Id, R);
    end;

    [TryFunction]
    local procedure TryCall(Form: Integer; Timeout: Duration; var Id: Integer; var R: Record "LT STO Row"; var Ok: Boolean)
    begin
        Ok := Call(Form, Timeout, Id, R);
    end;

    local procedure Function(Form: Integer; Timeout: Duration; OpenFails: Boolean; RunFails: Boolean)
    var
        R: Record "LT STO Row";
        Id: Integer;
        Ok: Boolean;
        Returned: Boolean;
    begin
        Arm(OpenFails, RunFails, R);
        Returned := TryCall(Form, Timeout, Id, R, Ok);
        Show(Format(Returned) + ' ' + Format(Ok), Id);
    end;

    local procedure Stmt(Form: Integer; OpenFails: Boolean; RunFails: Boolean)
    var
        R: Record "LT STO Row";
        Id: Integer;
        Returned: Boolean;
    begin
        Arm(OpenFails, RunFails, R);
        Returned := TryStatement(Form, Id, R);
        Show(Format(Returned), Id);
    end;

    local procedure ExpectOpenError()
    begin
        Expect('No', '', 'DB:Ok', 'While opening company ''<company>'', the following error occurred: ''plain subscriber error''\\');
    end;

    [Test]
    procedure Function_Timeout_SessionRuns()
    begin
        Function(1, 60000, false, false);
        Expect('Yes Yes', 'RUN/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_TimeoutCompany_SessionRuns()
    begin
        Function(2, 60000, false, false);
        Expect('Yes Yes', 'RUN/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_TimeoutCompanyRecord_SessionRuns()
    begin
        Function(3, 60000, false, false);
        Expect('Yes Yes', 'RUN HANDED/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_CompanyRecordTimeout_SessionRuns()
    begin
        Function(4, 60000, false, false);
        Expect('Yes Yes', 'RUN HANDED/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Statement_Timeout_SessionRuns()
    begin
        Stmt(1, false, false);
        Expect('Yes', 'RUN/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Statement_TimeoutCompany_SessionRuns()
    begin
        Stmt(2, false, false);
        Expect('Yes', 'RUN/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Statement_TimeoutCompanyRecord_SessionRuns()
    begin
        Stmt(3, false, false);
        Expect('Yes', 'RUN HANDED/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Statement_CompanyRecordTimeout_SessionRuns()
    begin
        Stmt(4, false, false);
        Expect('Yes', 'RUN HANDED/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_Timeout_OpenFails()
    begin
        Function(1, 60000, true, false);
        Expect('Yes No', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_TimeoutCompany_OpenFails()
    begin
        Function(2, 60000, true, false);
        Expect('Yes No', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_TimeoutCompanyRecord_OpenFails()
    begin
        Function(3, 60000, true, false);
        Expect('Yes No', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_CompanyRecordTimeout_OpenFails()
    begin
        Function(4, 60000, true, false);
        Expect('Yes No', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Statement_Timeout_OpenFails()
    begin
        Stmt(1, true, false);
        ExpectOpenError();
    end;

    [Test]
    procedure Statement_TimeoutCompany_OpenFails()
    begin
        Stmt(2, true, false);
        ExpectOpenError();
    end;

    [Test]
    procedure Statement_TimeoutCompanyRecord_OpenFails()
    begin
        Stmt(3, true, false);
        ExpectOpenError();
    end;

    [Test]
    procedure Statement_CompanyRecordTimeout_OpenFails()
    begin
        Stmt(4, true, false);
        ExpectOpenError();
    end;

    [Test]
    procedure Function_Timeout_RunFails()
    begin
        Function(1, 60000, false, true);
        Expect('Yes Yes', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_TimeoutCompany_RunFails()
    begin
        Function(2, 60000, false, true);
        Expect('Yes Yes', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_TimeoutCompanyRecord_RunFails()
    begin
        Function(3, 60000, false, true);
        Expect('Yes Yes', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_CompanyRecordTimeout_RunFails()
    begin
        Function(4, 60000, false, true);
        Expect('Yes Yes', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Statement_Timeout_RunFails()
    begin
        Stmt(1, false, true);
        Expect('Yes', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Statement_CompanyRecordTimeout_RunFails()
    begin
        Stmt(4, false, true);
        Expect('Yes', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_IntegerVariable_SessionRuns()
    var
        R: Record "LT STO Row";
        Id: Integer;
        T: Integer;
        Ok: Boolean;
    begin
        Arm(false, false, R);
        T := 60000;
        Ok := StartSession(Id, Codeunit::"LT STO Ran", T);
        Show(Format(Ok), Id);
        Expect('Yes', 'RUN/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_BigIntegerVariable_SessionRuns()
    var
        R: Record "LT STO Row";
        Id: Integer;
        T: BigInteger;
        Ok: Boolean;
    begin
        Arm(false, false, R);
        T := 60000;
        Ok := StartSession(Id, Codeunit::"LT STO Ran", T);
        Show(Format(Ok), Id);
        Expect('Yes', 'RUN/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_IntegerLiteral_CompanyRecordTimeout_SessionRuns()
    var
        R: Record "LT STO Row";
        Id: Integer;
        Ok: Boolean;
    begin
        Arm(false, false, R);
        Ok := StartSession(Id, Codeunit::"LT STO Ran Rec", CompanyName(), R, 60000);
        Show(Format(Ok), Id);
        Expect('Yes', 'RUN HANDED/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_ZeroTimeout()
    begin
        Function(1, 0, false, false);
        Expect('Yes Yes', 'RUN/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_ZeroTimeoutAfterRecord()
    begin
        Function(4, 0, false, false);
        Expect('Yes Yes', 'RUN HANDED/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_NegativeTimeout()
    begin
        Function(1, -1000, false, false);
        Expect('Yes Yes', 'RUN/Yes ', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure Function_NegativeTimeoutAfterRecord()
    begin
        Function(4, -1000, false, false);
        Expect('Yes Yes', 'RUN HANDED/Yes ', 'Dialog', 'earlier error');
    end;
}
#endif
