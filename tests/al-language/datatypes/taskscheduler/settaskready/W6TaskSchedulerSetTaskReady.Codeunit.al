// Batch 6, md:364 [TaskScheduler] CanCreateTask, TaskExists, SetTaskReady, CancelTask, and whether a created task runs while a test is running.
// session/TestTaskSchedulerCloudBehavior.al pins only a non-empty id. Observe-only; every call that may raise stands alone in its own test
// (no asserterror: if BC raises, the failure text is the observation). CreateTask writes, so nothing here is a TryFunction.
// The tasks created here are rolled back with the test.

codeunit 56375 "W6 TaskScheduler SetTaskReady"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SetTaskReady_ForATaskCreatedNotReady()
    var
        TaskId: Guid;
        Observer: Codeunit "Probe Observer";
    begin
        TaskId := TaskScheduler.CreateTask(Codeunit::"W6 TS Task", 0, false);
        Observer.Observe('task_exists_not_ready', Format(TaskScheduler.TaskExists(TaskId)));
        TaskScheduler.SetTaskReady(TaskId);
        Observer.Observe('task_exists_after_set_ready', Format(TaskScheduler.TaskExists(TaskId)));
        Observer.Expect('task_exists_not_ready', 'Yes');
        Observer.Expect('task_exists_after_set_ready', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTaskReady_UnknownGuid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TaskScheduler.SetTaskReady(CreateGuid());
        Observer.Observe('set_task_ready_unknown_guid', 'returned');
        Observer.Expect('set_task_ready_unknown_guid', 'returned');
        Observer.Verify();
    end;
}
