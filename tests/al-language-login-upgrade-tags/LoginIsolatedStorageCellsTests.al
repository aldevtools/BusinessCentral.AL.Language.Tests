// Chapter: the isolated storage a dependency app's OnAfterLogin subscriber writes is ordinary committed state for the tests (al-runner
//   issue 12677, cells asked for by the review of al-runner PR 12721).
// Fixtures used: Probe Observer (codeunit 69160), tests/al-language-login-upgrade-fixture (LoginIsolatedStorageCells.al and codeunit
//   "LUT Iso Api").
// BC behaviour under test: reads, Set and Delete by a test of keys the login wrote, in all four DataScopes; values that a later login
//   subscriber (of the writing app and of the test app) copied to a row, a SingleInstance global or another key; a page background task
//   that reads a key an earlier test of the codeunit wrote (lock timeout, also when it wrote the same value) with
//   RequiredTestIsolation Codeunit, Function and Disabled; what the login of a background session does to committed keys.
// Not asserted: the value of the login counter and of the key only the first login wrote. Both depend on how many sessions logged in
//   before the tests, which depends on the companies and on the way the apps were published.
// Not measured: a Company Triggers subscriber that copies the value; a copying subscriber that runs before the writing one; a session
//   of another user or company.
// The test runner of the 27 series ignores RequiredTestIsolation, so every codeunit runs with Codeunit isolation. BC 27.5 answers
//   (CI job 164441905910): the page background task of the Function and Disabled codeunits fails with the lock timeout, and StartSession
//   refuses ("Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled."). Those tests
//   run from the 28 series.
// BC 27.5 also answers with the SessionId of another session for the key each login writes (over=123, CI job 164441905910). In a local
//   run of the same objects on 27.5, Api sessions logged in while the test session was running. On the 27 series the values written by
//   the last login are asserted as "a login", whichever session it was.
// BC versions: 27 - 29

// Its id is above the writing subscriber's (98190), as in the measured app pair.
codeunit 98195 "LUT Iso Cells Test Copier"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", OnAfterLogin, '', false, false)]
    local procedure OnLogin()
    var
        Row: Record "LUT Iso Row";
        Api: Codeunit "LUT Iso Api";
        Mark: Codeunit "LUT Iso Cells Mark";
        Value: Text;
    begin
        Value := Api.Show(Api.Read(1, 'c-copy'));
        Row."Code" := CopyStr('t' + Format(SessionId()), 1, MaxStrLen(Row."Code"));
        Row.Dump := CopyStr(Value, 1, MaxStrLen(Row.Dump));
        if not Row.Insert() then
            Row.Modify();
        Mark.Keep('test', Value);
        IsolatedStorage.Set('c-testCopy', Value, DataScope::Module);
    end;
}

codeunit 98180 "LUT Iso Cells Read"
{
    Subtype = Test;
    RequiredTestIsolation = Codeunit;
    TestPermissions = Disabled;

    // A value that holds the SessionId of the last login. From the 28 series that is the reading session.
    local procedure LastLogin(): Text
    begin
#if BC28PLUS
        exit('sid');
#else
        exit('a login');
#endif
    end;

    local procedure ByLastLogin(Value: Text): Text
    var
        Api: Codeunit "LUT Iso Api";
#if not BC28PLUS
        SessionNo: Integer;
#endif
    begin
#if not BC28PLUS
        if (Api.Show(Value) = 'sid') or Evaluate(SessionNo, Value) then
            exit('a login');
#endif
        exit(Api.Show(Value));
    end;

    local procedure Keys(Scope: Integer): Text
    var
        Api: Codeunit "LUT Iso Api";
    begin
        exit(StrSubstNo('over=%1 same=%2 del=%3 web=%4 once written=%5', ByLastLogin(Api.Read(Scope, 'c-over')),
            Api.Read(Scope, 'c-same'), Api.Read(Scope, 'c-del'), Api.Read(Scope, 'c-web'), Api.Read(Scope, 'c-once') <> '-'));
    end;

    local procedure Copies(): Text
    var
        Row: Record "LUT Iso Row";
        Api: Codeunit "LUT Iso Api";
        Mark: Codeunit "LUT Iso Cells Mark";
        OwnRow: Text;
        TestRow: Text;
        TestKey: Text;
    begin
        OwnRow := '-';
        if Row.Get(CopyStr('own' + Format(SessionId()), 1, MaxStrLen(Row."Code"))) then
            OwnRow := Api.Show(Row.Dump);
        TestRow := '-';
        if Row.Get(CopyStr('t' + Format(SessionId()), 1, MaxStrLen(Row."Code"))) then
            TestRow := Row.Dump;
        if not IsolatedStorage.Get('c-testCopy', DataScope::Module, TestKey) then
            TestKey := '-';
        exit(StrSubstNo('stored=%1 own row=%2 own global=%3 own key=%4 test row=%5 test global=%6 test key=%7',
            ByLastLogin(Api.Read(1, 'c-copy')), OwnRow, Api.Show(Mark.Get('own')), ByLastLogin(Api.Read(1, 'c-ownCopy')), TestRow,
            Mark.Get('test'), TestKey));
    end;

    local procedure ExpectAllScopes(var Observer: Codeunit "Probe Observer"; Step: Text; Expected: Text)
    var
        Scope: Integer;
    begin
        for Scope := 1 to 4 do begin
            Observer.Observe(Step + ' scope ' + Format(Scope), Keys(Scope));
            Observer.Expect(Step + ' scope ' + Format(Scope), Expected);
        end;
    end;

    local procedure ExpectCopies(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('copies', Copies());
        Observer.Expect('copies', StrSubstNo(
            'stored=%1 own row=sid own global=sid own key=%1 test row=sid test global=sid test key=sid', LastLogin()));
    end;

    [Test]
    procedure Isolated_LoginCells_T1_FirstTestReadsValuesAndCopies()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExpectAllScopes(Observer, 'first test', 'over=' + LastLogin() + ' same=same del=- web=web once written=Yes');
        ExpectCopies(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_LoginCells_T2_LaterTestReadsTheSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExpectAllScopes(Observer, 'later test', 'over=' + LastLogin() + ' same=same del=- web=web once written=Yes');
        ExpectCopies(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_LoginCells_T3_DeleteAndSetInEveryScope()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Scope: Integer;
    begin
        for Scope := 1 to 4 do begin
            Observer.Observe('deleted scope ' + Format(Scope), StrSubstNo('%1 %2 %3', Api.Remove(Scope, 'c-over'),
                Api.Remove(Scope, 'c-once'), Api.Remove(Scope, 'c-del')));
            Observer.Expect('deleted scope ' + Format(Scope), 'Yes Yes No');
            Api.Write(Scope, 'c-same', 'test');
            Api.Write(Scope, 'c-web', 'test');
        end;
        ExpectAllScopes(Observer, 'changed', 'over=- same=test del=- web=test once written=No');
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_LoginCells_T4_ChangesStayInTheCodeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExpectAllScopes(Observer, 'next test', 'over=- same=test del=- web=test once written=No');
        Observer.Verify();
    end;
}

// The keys an earlier test of the codeunit wrote are locked for a page background task. A key no test wrote is not.
codeunit 98181 "LUT Iso Cells Task Lock"
{
    Subtype = Test;
    RequiredTestIsolation = Codeunit;
    TestPermissions = Disabled;

    local procedure Task(KeyName: Text): Text
    var
        Host: TestPage "LUT Iso Host";
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
    begin
        Parameters.Add('key', KeyName);
        Parameters.Add('scope', '1');
        Host.OpenView();
        Results := Host.RunPageBackgroundTask(Codeunit::"LUT Iso Worker", Parameters, false);
        exit(Results.Get('value'));
    end;

    local procedure ExpectLocked(KeyName: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Task(KeyName);
        Observer.Observe('lock timeout', Format(StrPos(GetLastErrorText(),
            'a record in table ''Isolated Storage'' is being updated in a transaction done by another session') > 0));
        Observer.Expect('lock timeout', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_LoginCells_A_WriteTheKeys()
    var
        Api: Codeunit "LUT Iso Api";
    begin
        Api.Write(1, 'c-pbtSame', 'v');
        Api.Write(1, 'c-pbtOther', 'w');
        Api.Write(1, 'c-mine', 'm');
    end;

    [Test]
    procedure Isolated_LoginCells_B_TaskReadsAKeyWrittenWithTheSameValue()
    begin
        ExpectLocked('c-pbtSame');
    end;

    [Test]
    procedure Isolated_LoginCells_C_TaskReadsAKeyWrittenWithAnotherValue()
    begin
        ExpectLocked('c-pbtOther');
    end;

    [Test]
    procedure Isolated_LoginCells_D_TaskReadsAKeyOnlyATestWrote()
    begin
        ExpectLocked('c-mine');
    end;

    [Test]
    procedure Isolated_LoginCells_E_TaskReadsAKeyNoTestWrote()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('value', Task('c-pbtFree'));
        Observer.Expect('value', 'v');
        Observer.Verify();
    end;
}

codeunit 98182 "LUT Iso Cells Task Function"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = Disabled;

    local procedure Task(KeyName: Text): Text
    var
        Host: TestPage "LUT Iso Host";
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
    begin
        Parameters.Add('key', KeyName);
        Parameters.Add('scope', '1');
        Host.OpenView();
        Results := Host.RunPageBackgroundTask(Codeunit::"LUT Iso Worker", Parameters, false);
        exit(Results.Get('value'));
    end;

    [Test]
    procedure Isolated_LoginCells_A_WriteTheKeys()
    var
        Api: Codeunit "LUT Iso Api";
    begin
        Api.Write(1, 'c-pbtSame', 'v');
        Api.Write(1, 'c-pbtOther', 'w');
        Api.Write(1, 'c-mine', 'm');
    end;

#if BC28PLUS
    [Test]
    procedure Isolated_LoginCells_B_TaskReadsTheLoginValues()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('values', StrSubstNo('%1 %2 %3', Task('c-pbtSame'), Task('c-pbtOther'), Task('c-mine')));
        Observer.Expect('values', 'v v -');
        Observer.Verify();
    end;
#endif
}

codeunit 98183 "LUT Iso Cells Task Disabled"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;
    TestPermissions = Disabled;

    local procedure Task(KeyName: Text): Text
    var
        Host: TestPage "LUT Iso Host";
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
    begin
        Parameters.Add('key', KeyName);
        Parameters.Add('scope', '1');
        Host.OpenView();
        Results := Host.RunPageBackgroundTask(Codeunit::"LUT Iso Worker", Parameters, false);
        exit(Results.Get('value'));
    end;

    [Test]
    procedure Isolated_LoginCells_A_WriteTheKeys()
    var
        Api: Codeunit "LUT Iso Api";
    begin
        Api.Write(1, 'c-pbtSame', 'v');
        Api.Write(1, 'c-pbtOther', 'w');
        Api.Write(1, 'c-mine', 'm');
    end;

#if BC28PLUS
    [Test]
    procedure Isolated_LoginCells_B_TaskReadsTheTestValues()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('values', StrSubstNo('%1 %2 %3', Task('c-pbtSame'), Task('c-pbtOther'), Task('c-mine')));
        Observer.Expect('values', 'v w m');
        Observer.Verify();
    end;
#endif
}

// After the other codeunits of this file: what it commits stays. 98185 and 98186 (LoginIsolatedStorageTests.al) run after it and read
// none of these keys.
#if BC28PLUS
codeunit 98184 "LUT Iso Cells Session"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;
    TestPermissions = Disabled;

    [Test]
    procedure Isolated_LoginCells_BackgroundSessionLoginWritesOverCommittedKeys()
    var
        Row: Record "LUT Iso Row";
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Before: array[4] of Integer;
        After: Integer;
        SessionNo: Integer;
        Scope: Integer;
        Waited: Integer;
        Over: Text;
    begin
        if Row.Get('BG') then
            Row.Delete();
        for Scope := 1 to 4 do begin
            Api.Write(Scope, 'c-over', 'pre');
            Api.Write(Scope, 'c-same', 'same');
            Api.Write(Scope, 'c-del', 'pre');
            Api.Write(Scope, 'c-once', 'pre');
            Api.Write(Scope, 'c-web', 'pre');
            Evaluate(Before[Scope], Api.Read(Scope, 'c-cnt'));
        end;
        Commit();
        Observer.Observe('started', Format(StartSession(SessionNo, Codeunit::"LUT Iso Api")));
        Observer.Expect('started', 'Yes');
        while (Waited < 300) and not Row.Get('BG') do begin
            Sleep(100);
            Waited += 1;
            SelectLatestVersion();
        end;
        for Scope := 1 to 4 do begin
            Over := Api.Read(Scope, 'c-over');
            Evaluate(After, Api.Read(Scope, 'c-cnt'));
            Observer.Observe('scope ' + Format(Scope), StrSubstNo('over replaced=%1 same=%2 del=%3 once=%4 web=%5 counted=%6',
                not (Over in ['pre', '-', Format(SessionId())]), Api.Read(Scope, 'c-same'), Api.Read(Scope, 'c-del'),
                Api.Read(Scope, 'c-once'), Api.Read(Scope, 'c-web'), After - Before[Scope]));
            Observer.Expect('scope ' + Format(Scope), 'over replaced=Yes same=same del=- once=pre web=pre counted=1');
        end;
        Observer.Verify();
    end;
}
#endif
