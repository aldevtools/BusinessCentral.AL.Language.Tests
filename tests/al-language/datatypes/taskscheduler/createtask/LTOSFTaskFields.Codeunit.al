// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/taskscheduler/taskscheduler-createtask-method
// Scope: in-scope
// Fixtures used: shared Assert, ALT Fixture Cleanup, self-contained objects 79700-79701 and table 79702 (LTOSFTaskObjects.al)
// Probe: al-runner issue 10014. The fields of the "Scheduled Task" row that TaskScheduler.CreateTask writes, read in the same
//   transaction: two arguments; no failure codeunit and not ready; six arguments with a RecordId; seven arguments with a
//   Timeout; SetTaskReady(id, date time); a RecordId of a record that does not exist.
// Session values (language 1033, format 1033, time zone 'UTC', user app 'NAV'): the BC 27.5, 28.5 and 29.0 test
//   sessions gave the same values. They describe the test session, not CreateTask's arguments.
// Not asserted: "Tenant ID" (depends on the server instance) and "Last Error" (not measured).
// BC versions: 27, 28, 29

codeunit 79703 "LT OSF Task Fields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure CreateTask_TwoArguments_Fields()
    var
        Task: Record "Scheduled Task";
        TaskId: Guid;
    begin
        Cleanup.Initialize();
        TaskId := TaskScheduler.CreateTask(Codeunit::"LT OSF Task Worker", Codeunit::"LT OSF Task Failure");

        Assert.IsTrue(Task.Get(TaskId), 'the task row exists');
        AssertCommonFields(Task, TaskId);
        Assert.AreEqual(true, Task."Is Ready", 'Is Ready');
        Assert.AreEqual(0DT, Task."Not Before", 'Not Before');
        Assert.AreEqual(Codeunit::"LT OSF Task Failure", Task."Failure Codeunit", 'Failure Codeunit');
        Assert.AreEqual('', Format(Task."Record"), 'Record');
        AssertTimeout(Task, 43200000);
        TaskScheduler.CancelTask(TaskId);
    end;

    [Test]
    procedure CreateTask_NoFailureCodeunitNotReady_Fields()
    var
        Task: Record "Scheduled Task";
        TaskId: Guid;
    begin
        Cleanup.Initialize();
        TaskId := TaskScheduler.CreateTask(Codeunit::"LT OSF Task Worker", 0, false);

        Assert.IsTrue(Task.Get(TaskId), 'the task row exists');
        AssertCommonFields(Task, TaskId);
        Assert.AreEqual(false, Task."Is Ready", 'Is Ready');
        Assert.AreEqual(0DT, Task."Not Before", 'Not Before');
        Assert.AreEqual(0, Task."Failure Codeunit", 'Failure Codeunit');
        Assert.AreEqual('', Format(Task."Record"), 'Record');
        AssertTimeout(Task, 43200000);
        TaskScheduler.CancelTask(TaskId);
    end;

    [Test]
    procedure CreateTask_SixArguments_Fields()
    var
        Task: Record "Scheduled Task";
        Subject: Record "LT OSF Task Subject";
        TaskId: Guid;
        NotBefore: DateTime;
    begin
        Cleanup.Initialize();
        InsertSubject(Subject);
        NotBefore := FutureDateTime();

        TaskId := TaskScheduler.CreateTask(Codeunit::"LT OSF Task Worker", Codeunit::"LT OSF Task Failure", true, CompanyName(), NotBefore, Subject.RecordId());

        Assert.IsTrue(Task.Get(TaskId), 'the task row exists');
        AssertCommonFields(Task, TaskId);
        Assert.AreEqual(true, Task."Is Ready", 'Is Ready');
        Assert.AreEqual(NotBefore, Task."Not Before", 'Not Before');
        Assert.AreEqual(Codeunit::"LT OSF Task Failure", Task."Failure Codeunit", 'Failure Codeunit');
        Assert.AreEqual(Format(Subject.RecordId()), Format(Task."Record"), 'Record');
        AssertTimeout(Task, 43200000);
        TaskScheduler.CancelTask(TaskId);
    end;

    [Test]
    procedure CreateTask_SevenArguments_Timeout_Fields()
    var
        Task: Record "Scheduled Task";
        Subject: Record "LT OSF Task Subject";
        TaskId: Guid;
        NotBefore: DateTime;
        Timeout: Duration;
    begin
        Cleanup.Initialize();
        InsertSubject(Subject);
        NotBefore := FutureDateTime();
        Timeout := 5400000;

        TaskId := TaskScheduler.CreateTask(Codeunit::"LT OSF Task Worker", Codeunit::"LT OSF Task Failure", true, CompanyName(), NotBefore, Subject.RecordId(), Timeout);

        Assert.IsTrue(Task.Get(TaskId), 'the task row exists');
        AssertCommonFields(Task, TaskId);
        Assert.AreEqual(true, Task."Is Ready", 'Is Ready');
        Assert.AreEqual(NotBefore, Task."Not Before", 'Not Before');
        Assert.AreEqual(Codeunit::"LT OSF Task Failure", Task."Failure Codeunit", 'Failure Codeunit');
        Assert.AreEqual(Format(Subject.RecordId()), Format(Task."Record"), 'Record');
        AssertTimeout(Task, 5400000);
        TaskScheduler.CancelTask(TaskId);
    end;

    [Test]
    procedure SetTaskReady_DateTime_Fields()
    var
        Task: Record "Scheduled Task";
        TaskId: Guid;
        NotBefore: DateTime;
    begin
        Cleanup.Initialize();
        TaskId := TaskScheduler.CreateTask(Codeunit::"LT OSF Task Worker", Codeunit::"LT OSF Task Failure", false);
        NotBefore := FutureDateTime();

        Assert.IsTrue(TaskScheduler.SetTaskReady(TaskId, NotBefore), 'SetTaskReady');

        Assert.IsTrue(Task.Get(TaskId), 'the task row exists');
        AssertCommonFields(Task, TaskId);
        Assert.AreEqual(true, Task."Is Ready", 'Is Ready');
        Assert.AreEqual(NotBefore, Task."Not Before", 'Not Before');
        Assert.AreEqual(Codeunit::"LT OSF Task Failure", Task."Failure Codeunit", 'Failure Codeunit');
        Assert.AreEqual('', Format(Task."Record"), 'Record');
        AssertTimeout(Task, 43200000);
        TaskScheduler.CancelTask(TaskId);
    end;

    [Test]
    procedure CreateTask_RecordIdOfMissingRecord_Error()
    var
        Subject: Record "LT OSF Task Subject";
        TaskId: Guid;
        NotBefore: DateTime;
        Timeout: Duration;
    begin
        Cleanup.Initialize();
        Subject.DeleteAll();
        NotBefore := FutureDateTime();
        Timeout := 5400000;

        asserterror TaskId := TaskScheduler.CreateTask(Codeunit::"LT OSF Task Worker", Codeunit::"LT OSF Task Failure", true, CompanyName(), NotBefore, Subject.RecordId(), Timeout);

        Assert.AreEqual('The LT OSF Task Subject does not exist. Identification fields and values: Id=''0''', GetLastErrorText(), 'error text');
    end;

    local procedure InsertSubject(var Subject: Record "LT OSF Task Subject")
    begin
        Subject.DeleteAll();
        Subject.Id := 7;
        Subject.Insert();
    end;

    local procedure FutureDateTime(): DateTime
    begin
        exit(CreateDateTime(Today() + 30, 120000T));
    end;

    // The fields that had the same content in every call shape above.
    local procedure AssertCommonFields(Task: Record "Scheduled Task"; TaskId: Guid)
    begin
        Assert.AreEqual(TaskId, Task.ID, 'ID');
        Assert.AreEqual(UserSecurityId(), Task."User ID", 'User ID');
        Assert.AreEqual(UserId(), Task."User Name", 'User Name');
        Assert.AreEqual(1033, Task."User Language ID", 'User Language ID');
        Assert.AreEqual(1033, Task."User Format ID", 'User Format ID');
        Assert.AreEqual('UTC', Task."User Time Zone", 'User Time Zone');
        Assert.AreEqual('NAV', Task."User App ID", 'User App ID');
        Assert.AreEqual(CompanyName(), Task.Company, 'Company');
        Assert.AreEqual(Codeunit::"LT OSF Task Worker", Task."Run Codeunit", 'Run Codeunit');
        Assert.AreEqual('', Format(Task."Auth Delegation Related Record"), 'Auth Delegation Related Record');
        Assert.AreEqual('0', Format(Task."Auth Delegation Type", 0, 9), 'Auth Delegation Type');
    end;

    local procedure AssertTimeout(Task: Record "Scheduled Task"; Milliseconds: Integer)
    var
        Expected: Duration;
    begin
        Expected := Milliseconds;
        Assert.AreEqual(Expected, Task.Timeout, 'Timeout');
    end;
}
