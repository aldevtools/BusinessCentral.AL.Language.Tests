// Batch 6, md:364 [TaskScheduler] CanCreateTask, TaskExists, SetTaskReady, CancelTask, and whether a created task runs while a test is running.
// session/TestTaskSchedulerCloudBehavior.al pins only a non-empty id. Observe-only; every call that may raise stands alone in its own test
// (no asserterror: if BC raises, the failure text is the observation). CreateTask writes, so nothing here is a TryFunction.
// The tasks created here are rolled back with the test.

codeunit 56374 "W6 TaskScheduler Pr TaskExists"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TaskExists_AfterCreate()
    var
        TaskId: Guid;
        Observer: Codeunit "Probe Observer";
    begin
        TaskId := TaskScheduler.CreateTask(Codeunit::"W6 TS Task", 0);
        Observer.Observe('task_exists_after_create', Format(TaskScheduler.TaskExists(TaskId)));
        Observer.Expect('task_exists_after_create', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TaskExists_UnknownGuid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('task_exists_unknown_guid', Format(TaskScheduler.TaskExists(CreateGuid())));
        Observer.Expect('task_exists_unknown_guid', 'No');
        Observer.Verify();
    end;
}
