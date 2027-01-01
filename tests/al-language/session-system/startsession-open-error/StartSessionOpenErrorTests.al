// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the LT SOE tables and codeunits of SoeFixtures.al.
// Probe: al-runner issue 12200. The test's own StartSession in statement form, when a subscriber of the new session's company
//   open raises: which errors it raises, and who can catch them. Each test names the call ("call"), whether the SessionId
//   variable names a new session ("id"), the rows left ("rows") and the starter's last error ("code", "text", preset to
//   "earlier error"). The call stack behind the text is not asserted.
// BC result (measured on BC 28.5):
//   1. In a TryFunction every error of OnCompanyOpen or OnAfterInitialization makes it return false with DB:Ok and "While
//      opening company ...": Error, division by zero, Get, TestField, a backslash, ErrorInfo, Error(''), after an Insert
//      and after a Commit (only the committed row stays). The same with a company name, a record or a timeout.
//   2. asserterror on the statement, or on a block holding it, keeps the earlier last error.
//   3. asserterror on a procedure that holds the statement, and Codeunit.Run whose OnRun holds it, set the wrapped text.
//   A plain Error() in a TryFunction and under asserterror is also pinned by "LT SIE Tests"
//   (OnCompanyOpen_Error_StatementInTry, OnAfterInitialization_Error_StatementInTry, OnCompanyOpen_Error_AssertError).
// Not measured: BC 27.5 and 29.0. A call that nothing catches fails the test, so it has no test here.
// BC 28 and later only: StartSession needs TestIsolation = Disabled, which BC 27 has no runner for.
#if BC28PLUS
codeunit 99865 "LT SOE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Arm(Ev: Code[10]; How: Code[10])
    var
        Setup: Record "LT SOE Setup";
        R: Record "LT SOE Row";
    begin
        Setup.DeleteAll();
        R.DeleteAll();
        Setup.PK := 'A';
        Setup.Ev := Ev;
        Setup.How := How;
        Setup."Test Session" := SessionId();
        Setup.Deadline := CurrentDateTime() + 60000;
        Setup.Insert();
        Commit();
        asserterror Error('earlier error');
    end;

    // Observes what the call left, then takes the setup and the rows away again.
    local procedure Show(Call: Text; Id: Integer)
    var
        Setup: Record "LT SOE Setup";
        R: Record "LT SOE Row";
        Rows: Text;
        LastText: Text;
        LastCode: Text;
    begin
        LastText := GetLastErrorText().Replace(CompanyName(), '<company>');
        if StrPos(LastText, 'AL stack trace') > 0 then
            LastText := CopyStr(LastText, 1, StrPos(LastText, 'AL stack trace') - 1);
        LastCode := GetLastErrorCode();
        Sleep(1500);
        SelectLatestVersion();
        if R.FindSet() then
            repeat
                Rows += R.PK + ' ';
            until R.Next() = 0;
        Setup.DeleteAll();
        R.DeleteAll();
        Commit();
        Observer.Observe('call', Call);
        Observer.Observe('id', Format((Id > 0) and (Id <> SessionId())));
        Observer.Observe('rows', Rows);
        Observer.Observe('code', LastCode);
        Observer.Observe('text', LastText);
    end;

    local procedure Expect(Call: Text; Id: Text; Rows: Text; LastCode: Text; LastText: Text)
    begin
        Observer.Expect('call', Call);
        Observer.Expect('id', Id);
        Observer.Expect('rows', Rows);
        Observer.Expect('code', LastCode);
        Observer.Expect('text', LastText);
        Observer.Verify();
    end;

    local procedure Wrapped(Inner: Text): Text
    begin
        exit('While opening company ''<company>'', the following error occurred: ''' + Inner + '''\\');
    end;

    [TryFunction]
    local procedure TryPlain(var Id: Integer)
    begin
        StartSession(Id, Codeunit::"LT SOE Ran");
    end;

    [TryFunction]
    local procedure TryCompany(var Id: Integer)
    begin
        StartSession(Id, Codeunit::"LT SOE Ran", CompanyName());
    end;

    [TryFunction]
    local procedure TryRecord(var Id: Integer)
    var
        R: Record "LT SOE Row";
    begin
        StartSession(Id, Codeunit::"LT SOE Ran Rec", CompanyName(), R);
    end;

    [TryFunction]
    local procedure TryTimeout(var Id: Integer)
    begin
        StartSession(Id, Codeunit::"LT SOE Ran", 60000);
    end;

    local procedure Plain(var Id: Integer)
    begin
        StartSession(Id, Codeunit::"LT SOE Ran");
    end;

    local procedure Try(Ev: Code[10]; How: Code[10])
    var
        Id: Integer;
        Ok: Boolean;
    begin
        Arm(Ev, How);
        Ok := TryPlain(Id);
        Show('try ' + Format(Ok), Id);
    end;

    local procedure Lone(Ev: Code[10]; How: Code[10])
    var
        Id: Integer;
    begin
        Arm(Ev, How);
        asserterror StartSession(Id, Codeunit::"LT SOE Ran");
        Show('raised', Id);
    end;

    [Test]
    procedure StartSession_StatementInTry_OnCompanyOpenDivisionByZero_ReturnsWrappedError()
    begin
        Try('OPEN', 'DIV');
        Expect('try No', 'Yes', '', 'DB:Ok', Wrapped('Attempted to divide by zero.'));
    end;

    [Test]
    procedure StartSession_StatementInTry_OnAfterInitializationDivisionByZero_ReturnsWrappedError()
    begin
        Try('INIT', 'DIV');
        Expect('try No', 'Yes', '', 'DB:Ok', Wrapped('Attempted to divide by zero.'));
    end;

    [Test]
    procedure StartSession_StatementInTry_OnCompanyOpenFailedGet_ReturnsWrappedError()
    begin
        Try('OPEN', 'GET');
        Expect('try No', 'Yes', '', 'DB:Ok', Wrapped('The LT SOE Row does not exist. Identification fields and values: PK=''NOPE'''));
    end;

    [Test]
    procedure StartSession_StatementInTry_OnCompanyOpenTestField_ReturnsWrappedError()
    begin
        Try('OPEN', 'TESTF');
        Expect('try No', 'Yes', '', 'DB:Ok', Wrapped('Must must have a value in LT SOE Setup: PK=A. It cannot be zero or empty.'));
    end;

    [Test]
    procedure StartSession_StatementInTry_OnCompanyOpenBackslashText_ReturnsWrappedError()
    begin
        Try('OPEN', 'NL');
        Expect('try No', 'Yes', '', 'DB:Ok', Wrapped('first\second'));
    end;

    [Test]
    procedure StartSession_StatementInTry_OnCompanyOpenEmptyError_ReturnsWrappedDialogException()
    begin
        Try('OPEN', 'EMPTY');
        Expect('try No', 'Yes', '', 'DB:Ok',
            Wrapped('Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.'));
    end;

    [Test]
    procedure StartSession_StatementInTry_OnCompanyOpenErrorInfo_ReturnsWrappedMessage()
    begin
        Try('OPEN', 'INFO');
        Expect('try No', 'Yes', '', 'DB:Ok', Wrapped('info message'));
    end;

    [Test]
    procedure StartSession_StatementInTry_OnCompanyOpenErrorAfterInsert_LeavesNoRow()
    begin
        Try('OPEN', 'INS');
        Expect('try No', 'Yes', '', 'DB:Ok', Wrapped('plain subscriber error'));
    end;

    [Test]
    procedure StartSession_StatementInTry_OnCompanyOpenErrorAfterCommit_KeepsTheRow()
    begin
        Try('OPEN', 'COM');
        Expect('try No', 'Yes', 'W ', 'DB:Ok', Wrapped('plain subscriber error'));
    end;

    [Test]
    procedure StartSession_StatementInTry_OnAfterInitializationErrorAfterCommit_KeepsTheRow()
    begin
        Try('INIT', 'COM');
        Expect('try No', 'Yes', 'W ', 'DB:Ok', Wrapped('plain subscriber error'));
    end;

    [Test]
    procedure StartSession_AssertErrorOnStatement_DivisionByZero_KeepsEarlierError()
    begin
        Lone('OPEN', 'DIV');
        Expect('raised', 'Yes', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure StartSession_AssertErrorOnStatement_EmptyError_KeepsEarlierError()
    begin
        Lone('OPEN', 'EMPTY');
        Expect('raised', 'Yes', '', 'Dialog', 'earlier error');
    end;

    [Test]
    procedure StartSession_StatementInTry_WithCompanyName_ReturnsWrappedError()
    var
        Id: Integer;
        Ok: Boolean;
    begin
        Arm('OPEN', 'ERR');
        Ok := TryCompany(Id);
        Show('company try ' + Format(Ok), Id);
        Expect('company try No', 'Yes', '', 'DB:Ok', Wrapped('plain subscriber error'));
    end;

    [Test]
    procedure StartSession_StatementInTry_WithRecord_ReturnsWrappedError()
    var
        Id: Integer;
        Ok: Boolean;
    begin
        Arm('OPEN', 'ERR');
        Ok := TryRecord(Id);
        Show('record try ' + Format(Ok), Id);
        Expect('record try No', 'Yes', '', 'DB:Ok', Wrapped('plain subscriber error'));
    end;

    [Test]
    procedure StartSession_StatementInTry_WithTimeout_ReturnsWrappedError()
    var
        Id: Integer;
        Ok: Boolean;
    begin
        Arm('OPEN', 'ERR');
        Ok := TryTimeout(Id);
        Show('timeout try ' + Format(Ok), Id);
        Expect('timeout try No', 'Yes', '', 'DB:Ok', Wrapped('plain subscriber error'));
    end;

    [Test]
    procedure StartSession_AssertErrorOnProcedureWithStatement_SetsWrappedError()
    var
        Id: Integer;
    begin
        Arm('OPEN', 'ERR');
        asserterror Plain(Id);
        Show('assert procedure', Id);
        Expect('assert procedure', 'Yes', '', 'DB:Ok', Wrapped('plain subscriber error'));
    end;

    [Test]
    procedure StartSession_StatementInCodeunitRun_SetsWrappedError()
    var
        Ok: Boolean;
    begin
        Arm('OPEN', 'ERR');
        Ok := Codeunit.Run(Codeunit::"LT SOE Starts");
        // the SessionId variable is local to the codeunit that ran
        Show('run ' + Format(Ok), 0);
        Expect('run No', 'No', '', 'DB:Ok', Wrapped('plain subscriber error'));
    end;

    [Test]
    procedure StartSession_AssertErrorOnBlockWithStatement_KeepsEarlierError()
    var
        Id: Integer;
    begin
        Arm('OPEN', 'ERR');
        asserterror begin
            Id := 0;
            StartSession(Id, Codeunit::"LT SOE Ran");
        end;
        Show('assert two statements', Id);
        Expect('assert two statements', 'Yes', '', 'Dialog', 'earlier error');
    end;
}
#endif
