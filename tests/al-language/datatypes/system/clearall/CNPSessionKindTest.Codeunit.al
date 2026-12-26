// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Fixtures used: "CNP Session Cell", "CNP Session Worker", "CNP Session Card" (ClearSharedCodeunitSessionKinds.al),
// "CNC Reg Entry", "Probe Observer"
codeunit 84916 "CNP Session Kind Test"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure SameSession_Library()
    // CLAIM: the control: the test session runs the worker; the path through a library codeunit gives, when the owner writes (mode 1) and when the owner runs the register (mode 2), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InSameSession('plain'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure StartSession_Library()
    // CLAIM: a session StartSession started runs the worker; the path through a library codeunit gives, when the owner writes (mode 1) and when the owner runs the register (mode 2), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InStartedSession('plain'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure SameSession_TableExt()
    // CLAIM: the control: the test session runs the worker; the path through a table extension procedure gives, when the owner writes (mode 1) and when the owner runs the register (mode 2), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InSameSession('ext'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure StartSession_TableExt()
    // CLAIM: a session StartSession started runs the worker; the path through a table extension procedure gives, when the owner writes (mode 1) and when the owner runs the register (mode 2), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InStartedSession('ext'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure SameSession_ErrorInWorker()
    // CLAIM: the control: the test session runs the worker; the library path with an error after the holder gives, when the owner writes (mode 1) and when the owner runs the register (mode 2), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InSameSession('error'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure StartSession_ErrorInWorker()
    // CLAIM: a session StartSession started runs the worker; the library path with an error after the holder gives, when the owner writes (mode 1) and when the owner runs the register (mode 2), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InStartedSession('error'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure SameSession_LibraryNoCommit()
    // CLAIM: the control: the test session runs the worker; the path through a library codeunit without a Commit gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InSameSession('open'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure StartSession_LibraryNoCommit()
    // CLAIM: a session StartSession started runs the worker; the path through a library codeunit without a Commit gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InStartedSession('open'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure SameSession_TableExtNoCommit()
    // CLAIM: the control: the test session runs the worker; the table extension path to a library without a Commit gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InSameSession('openext'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure StartSession_TableExtNoCommit()
    // CLAIM: a session StartSession started runs the worker; the table extension path to a library without a Commit gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InStartedSession('openext'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure SameSession_ErrorInWorkerNoCommit()
    // CLAIM: the control: the test session runs the worker; the path through a library without a Commit, with an error after the holder, gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InSameSession('openerror'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure StartSession_ErrorInWorkerNoCommit()
    // CLAIM: a session StartSession started runs the worker; the path through a library without a Commit, with an error after the holder, gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InStartedSession('openerror'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure BackgroundTask_Library()
    // CLAIM: a page background task runs the worker; the path through a library codeunit gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InBackgroundTask('plain'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

    [Test]
    procedure BackgroundTask_TableExt()
    // CLAIM: a page background task runs the worker; the path through a table extension procedure gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InBackgroundTask('ext'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

    [Test]
    procedure BackgroundTask_ErrorInWorker()
    // CLAIM: a page background task runs the worker; the library path with an error after the holder gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InBackgroundTask('error'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

    [Test]
    procedure BackgroundTask_LibraryNoCommit()
    // CLAIM: a page background task runs the worker; the path through a library codeunit without a Commit gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InBackgroundTask('open'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

    [Test]
    procedure BackgroundTask_TableExtNoCommit()
    // CLAIM: a page background task runs the worker; the table extension path to a library without a Commit gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InBackgroundTask('openext'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

    [Test]
    procedure BackgroundTask_ErrorInWorkerNoCommit()
    // CLAIM: a page background task runs the worker; the path through a library without a Commit, with an error after the holder, gives, when the owner writes (mode 1, the only mode this cell runs), the values of the same-session call kind cells.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', InBackgroundTask('openerror'));
        Observer.Expect('result', 'OK');
        Observer.Verify();
    end;

    local procedure Prepare(Route: Text)
    var
        Cell: Record "CNP Session Cell";
        Entry: Record "CNC Reg Entry";
    begin
        Cell.DeleteAll();
        Cell."Key" := '1';
        Cell.Route := CopyStr(Route, 1, MaxStrLen(Cell.Route));
        Cell.Insert();
        Entry.DeleteAll();
        Commit();
    end;

    local procedure Answer(): Text
    var
        Cell: Record "CNP Session Cell";
    begin
        Cell.Get('1');
        exit(Cell.Result);
    end;

    local procedure InSameSession(Route: Text): Text
    begin
        Prepare(Route);
        Codeunit.Run(Codeunit::"CNP Session Worker");
        exit(Answer());
    end;

    local procedure InStartedSession(Route: Text): Text
    var
        SessionId: Integer;
        Tries: Integer;
    begin
        Prepare(Route);
        StartSession(SessionId, Codeunit::"CNP Session Worker");
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
        exit(Answer());
    end;

    local procedure InBackgroundTask(Route: Text): Text
    var
        Cell: Record "CNP Session Cell";
        Store: Codeunit "CNP Session Store";
        Card: TestPage "CNP Session Card";
    begin
        Prepare(Route);
        Store.Start(Route);
        Card.OpenView();
        Card.Go.Invoke();
        Card.Close();
        exit(Store.GetResult());
    end;
}
