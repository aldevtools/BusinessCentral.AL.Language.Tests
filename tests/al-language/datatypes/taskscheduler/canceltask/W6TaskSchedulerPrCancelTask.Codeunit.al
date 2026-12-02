// Batch 6, md:364 [TaskScheduler] CanCreateTask, TaskExists, SetTaskReady, CancelTask, and whether a created task runs while a test is running.
// session/TestTaskSchedulerCloudBehavior.al pins only a non-empty id. Observe-only; every call that may raise stands alone in its own test
// (no asserterror: if BC raises, the failure text is the observation). CreateTask writes, so nothing here is a TryFunction.
// The tasks created here are rolled back with the test.

codeunit 56376 "W6 TaskScheduler Pr CancelTask"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CancelTask_AfterCreate()
    var
        TaskId: Guid;
        Cancelled: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        TaskId := TaskScheduler.CreateTask(Codeunit::"W6 TS Task", 0);
        Cancelled := TaskScheduler.CancelTask(TaskId);
        Observer.Observe('cancel_task_result', Format(Cancelled));
        Observer.Observe('task_exists_after_cancel', Format(TaskScheduler.TaskExists(TaskId)));
        Observer.Expect('cancel_task_result', 'Yes');
        Observer.Expect('task_exists_after_cancel', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CancelTask_UnknownGuid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cancel_task_unknown_guid_result', Format(TaskScheduler.CancelTask(CreateGuid())));
        Observer.Expect('cancel_task_unknown_guid_result', 'No');
        Observer.Verify();
    end;
}
