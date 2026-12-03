// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/taskscheduler/taskscheduler-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own fixtures declared in this file (tables 92848 and 92850, codeunits 92849, 92851, 92852)
// Probe (writer Y43, gap cycle 4, G4-14): the Scheduled Task table and the TaskScheduler calls AFTER the transaction that created a task was
//   committed (Commit() inside the test): Get by the id and the columns Is Ready, Run Codeunit, Not Before; the Is Ready + User ID count a job
//   queue enqueue makes; an exist() FlowField over the table; TaskExists, SetTaskReady and CancelTask; a task with a NotBefore in the future;
//   and, in the next test of the same codeunit, whether the task of the earlier test is still in the table. Each test also observes
//   CanCreateTask() and ends with CancelTask of its tasks. Counts are observed as differences, because other tasks of the tenant are in the table.
//   Test isolation: no RequiredTestIsolation property (the runner's default).
// Probe: values recorded on the BC 29 SaaS sandbox; other BC versions are checked by the corpus CI matrix.

codeunit 56396 "LT Y43 TS After Commit General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // CancelTask is called directly, not in a TryFunction: on the Windows 28.5 container a CancelTask inside a TryFunction ends the test with
    // "Call to the function 'DELETE' is not allowed inside the call to '<test>' when it is used as a TryFunction." (the SaaS sandbox allows it).
    local procedure Cancel(Id: Guid): Text
    begin
        exit(Format(TaskScheduler.CancelTask(Id)));
    end;

    local procedure ReadTask(Id: Guid): Text
    var
        Task: Record "Scheduled Task";
    begin
        if not Task.Get(Id) then
            exit('No');
        exit('Yes ready=' + Format(Task."Is Ready") + ' cu=' + Format(Task."Run Codeunit") + ' notBeforeBlank=' + Format(Task."Not Before" = 0DT));
    end;

    local procedure Markers(): Integer
    var
        Marker: Record "LT Y43 TS Marker";
    begin
        exit(Marker.Count());
    end;

    local procedure Clean()
    var
        Marker: Record "LT Y43 TS Marker";
        Holder: Record "LT Y43 TS Holder";
    begin
        Marker.DeleteAll();
        Holder.DeleteAll();
        Commit();
    end;

    [Test]
    procedure Y43_G414_FlowField_AfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "LT Y43 TS Holder";
        Id: Guid;
    begin
        Clean();
        Observer.Observe('canCreateTask', Format(TaskScheduler.CanCreateTask()));
        Id := TaskScheduler.CreateTask(Codeunit::"LT Y43 TS Task", 0, false);
        Holder.Id := 1;
        Holder.TaskId := Id;
        Holder.Insert();
        Holder.Id := 2;
        Holder.TaskId := CreateGuid();
        Holder.Insert();
        Commit();
        Holder.Get(1);
        Holder.CalcFields(Scheduled);
        Observer.Observe('calcFields1', Format(Holder.Scheduled));
        Holder.Get(2);
        Holder.CalcFields(Scheduled);
        Observer.Observe('calcFields2', Format(Holder.Scheduled));
        Holder.Reset();
        Holder.SetAutoCalcFields(Scheduled);
        Holder.SetRange(Id, 1);
        Holder.FindFirst();
        Observer.Observe('autoCalc1', Format(Holder.Scheduled));
        Observer.Observe('cancel', Cancel(Id));
        Holder.FindFirst();
        Observer.Observe('autoCalc1AfterCancel', Format(Holder.Scheduled));
        Observer.Expect('canCreateTask', 'No');
        Observer.Expect('calcFields1', 'Yes');
        Observer.Expect('calcFields2', 'No');
        Observer.Expect('autoCalc1', 'Yes');
        Observer.Expect('cancel', 'Yes');
        Observer.Expect('autoCalc1AfterCancel', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Y43_G414_NotBefore_Future_AfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Task: Record "Scheduled Task";
        Id: Guid;
        NotBefore: DateTime;
    begin
        Clean();
        Observer.Observe('canCreateTask', Format(TaskScheduler.CanCreateTask()));
        NotBefore := CreateDateTime(Today() + 30, 0T);
        Id := TaskScheduler.CreateTask(Codeunit::"LT Y43 TS Task", 0, true, CompanyName(), NotBefore);
        Commit();
        Observer.Observe('afterCommit', ReadTask(Id));
        if Task.Get(Id) then
            Observer.Observe('notBeforeEqual', Format(Task."Not Before" = NotBefore));
        Sleep(2000);
        Observer.Observe('afterPause', ReadTask(Id));
        Observer.Observe('markersAfterPause', Format(Markers()));
        Observer.Observe('cancel', Cancel(Id));
        Observer.Expect('canCreateTask', 'No');
        Observer.Expect('afterCommit', 'Yes ready=Yes cu=92849 notBeforeBlank=No');
        Observer.Expect('notBeforeEqual', 'Yes');
        Observer.Expect('afterPause', 'Yes ready=Yes cu=92849 notBeforeBlank=No');
        Observer.Expect('markersAfterPause', '0');
        Observer.Expect('cancel', 'Yes');
        Observer.Verify();
    end;
}
