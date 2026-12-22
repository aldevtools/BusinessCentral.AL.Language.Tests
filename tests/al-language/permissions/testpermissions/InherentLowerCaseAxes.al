// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935) and "LT Y19 Row" (91900), record/Y19PermObjects.al; "LT IM Cell Helper"
//   (InherentLowerCaseMatrixHolder.al); Permissions Mock (131006) from the dependency; own objects in InherentLowerCaseAxesObjects.al.
// Probe (al-runner issue 8066, pull request 11117): which facts beside the measured base case (Integer key, Record variable in a codeunit,
//   one row, no trigger, no subscriber, no Commit) change a permission-set denial. No InherentPermissions letter is involved.
// Cell id: axis.operation.{m,n,x}.{run,norun}. m = a row matches, n = no row matches, run = RunTrigger true. A cell seeds every table
//   (the composite key gets a blank second part), assigns one set, runs one access inside asserterror that ends with the own error
//   'ok:<result>', and observes the access the error text names and the error code. The set "LT IX Deny Write" grants R on the tables,
//   "LT IX Deny Read" grants nothing on them.
// Axes that made no difference (the rows of the tests KeyShape to ThroughRecordRef): key Integer, Code or composite; one or three rows; a Commit before the
//   access; the caller (codeunit, report, page, trigger of another table); Record or RecordRef. In the measurement this held for reads and
//   writes, matching and not matching; only the cells that differ in a claim from earlier corpus tests are kept here.
// Axes that change the answer: an empty table; a declared modify or delete subscriber, or an OnModify/OnDelete trigger with RunTrigger, for
//   ModifyAll and DeleteAll over no matching row; a TryFunction around a write.
// Not kept as cells because another test holds the claim: denials of the base case (Y19PermWrites, NoMatchReads,
//   InherentLowerCaseMatrix*), the answers under a set that grants the access, and writes in a TryFunction without a denying set
//   (CuTryTests, LTR7143Writer).
// Not measured: RecordRef ModifyAll (no such method), a read inside a TryFunction, a global database trigger.
// Expected values: observed on BC 28.5 (standalone app); the corpus CI is the first run on 27.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 93376 "LT IX Axes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Cells: Codeunit "LT IM Cell Helper";
        Mock: Codeunit "Permissions Mock";

    // Claim: a Code key and a composite key give the answers of an Integer key: a filtered read, CalcSums, ModifyAll and DeleteAll that match no row are denied.
    [Test]
    procedure KeyShape()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('code.read.n', 'cu_code_read_01', 1, false, 'LT IX Deny Read', 'TableData 93370 LT IX Code Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('code.calcsums.n', 'cu_code_calcsums_01', 1, false, 'LT IX Deny Read', 'TableData 93370 LT IX Code IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('code.modifyall.n.run', 'cu_code_modifyall_01', 1, false, 'LT IX Deny Write', 'TableData 93370 LT IX Code Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('code.deleteall.n.run', 'cu_code_deleteall_01', 1, false, 'LT IX Deny Write', 'TableData 93370 LT IX Code Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('comp.read.n', 'cu_comp_read_01', 1, false, 'LT IX Deny Read', 'TableData 93371 LT IX Comp Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('comp.calcsums.n', 'cu_comp_calcsums_01', 1, false, 'LT IX Deny Read', 'TableData 93371 LT IX Comp IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('comp.modifyall.n.run', 'cu_comp_modifyall_01', 1, false, 'LT IX Deny Write', 'TableData 93371 LT IX Comp Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('comp.deleteall.n.run', 'cu_comp_deleteall_01', 1, false, 'LT IX Deny Write', 'TableData 93371 LT IX Comp Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the same no-match CalcSums, ModifyAll and DeleteAll are denied on a table with three rows.
    [Test]
    procedure ThreeRows()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('rows3.calcsums.n', 'cu_int_calcsums_01', 3, false, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('rows3.modifyall.n.run', 'cu_int_modifyall_01', 3, false, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('rows3.deleteall.n.run', 'cu_int_deleteall_01', 3, false, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: a Commit between the seeding and the access changes nothing.
    [Test]
    procedure CommitBefore()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('commit.read.n', 'cu_int_read_01', 1, true, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('commit.calcsums.n', 'cu_int_calcsums_01', 1, true, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('commit.modifyall.n.run', 'cu_int_modifyall_01', 1, true, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('commit.deleteall.n.run', 'cu_int_deleteall_01', 1, true, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the accesses are denied when a report procedure makes them.
    [Test]
    procedure FromReport()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('report.read.n', 'rep_int_read_01', 1, false, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('report.calcsums.n', 'rep_int_calcsums_01', 1, false, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('report.modifyall.n.run', 'rep_int_modifyall_01', 1, false, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('report.deleteall.n.run', 'rep_int_deleteall_01', 1, false, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the accesses are denied when a page procedure makes them.
    [Test]
    procedure FromPage()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('page.read.n', 'page_int_read_01', 1, false, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('page.calcsums.n', 'page_int_calcsums_01', 1, false, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('page.modifyall.n.run', 'page_int_modifyall_01', 1, false, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('page.deleteall.n.run', 'page_int_deleteall_01', 1, false, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the accesses are denied when the OnDelete trigger of another table makes them.
    [Test]
    procedure FromTableTrigger()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('intrig.read.n', 'trigger_int_read_01', 1, false, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('intrig.calcsums.n', 'trigger_int_calcsums_01', 1, false, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('intrig.modifyall.n.run', 'trigger_int_modifyall_01', 1, false, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('intrig.deleteall.n.run', 'trigger_int_deleteall_01', 1, false, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: FindSet, CalcSum and DeleteAll through a RecordRef are denied as through a Record variable.
    [Test]
    procedure ThroughRecordRef()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('ref.read.n', 'ref_int_read_01', 1, false, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('ref.calcsums.n', 'ref_int_calcsums_01', 1, false, 'LT IX Deny Read', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('ref.deleteall.n.run', 'ref_int_deleteall_01', 1, false, 'LT IX Deny Write', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: on an empty table FindSet returns No and ModifyAll and DeleteAll raise nothing.
    [Test]
    procedure EmptyTable()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('rows0.read.n', 'cu_int_read_01', 0, false, 'LT IX Deny Read', 'ok:No', 'Dialog');
        Run('rows0.modifyall.n.run', 'cu_int_modifyall_01', 0, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('rows0.deleteall.n.run', 'cu_int_deleteall_01', 0, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: a declared OnAfter modify and delete subscriber: ModifyAll and DeleteAll over no matching row raise nothing, with and without RunTrigger.
    [Test]
    procedure AfterSubscriber()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('after.modifyall.norun.norun', 'cu_after_modifyall_10', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('after.deleteall.norun.norun', 'cu_after_deleteall_10', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('after.modifyall.run.run', 'cu_after_modifyall_11', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('after.deleteall.run.run', 'cu_after_deleteall_11', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the same for a manual OnBefore subscriber that is never bound.
    [Test]
    procedure UnboundSubscriber()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('manual.modifyall.norun.norun', 'cu_manual_modifyall_10', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('manual.deleteall.norun.norun', 'cu_manual_deleteall_10', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('manual.modifyall.run.run', 'cu_manual_modifyall_11', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('manual.deleteall.run.run', 'cu_manual_deleteall_11', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: an OnInsert trigger alone changes nothing: the no-match ModifyAll and DeleteAll are denied.
    [Test]
    procedure InsertTriggerOnly()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('insonly.modifyall.norun.norun', 'cu_insonly_modifyall_10', 1, false, 'LT IX Deny Write', 'TableData 93376 LT IX Ins Only Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('insonly.deleteall.norun.norun', 'cu_insonly_deleteall_10', 1, false, 'LT IX Deny Write', 'TableData 93376 LT IX Ins Only Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('insonly.modifyall.run.run', 'cu_insonly_modifyall_11', 1, false, 'LT IX Deny Write', 'TableData 93376 LT IX Ins Only Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('insonly.deleteall.run.run', 'cu_insonly_deleteall_11', 1, false, 'LT IX Deny Write', 'TableData 93376 LT IX Ins Only Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: a declared OnBefore modify and delete subscriber: ModifyAll and DeleteAll over no matching row raise nothing, with and without RunTrigger.
    [Test]
    procedure BeforeSubscriber()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('subs.modifyall.n.run', 'cu_sub_modifyall_01', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('subs.deleteall.n.run', 'cu_sub_deleteall_01', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('subs.modifyall.n.norun', 'cu_sub_modifyall_00', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('subs.deleteall.n.norun', 'cu_sub_deleteall_00', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the subscriber does not remove the denial when a row matches, nor of a Modify or Delete of a missing row.
    [Test]
    procedure BeforeSubscriberRowMatters()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('subs.modifyall.m.run', 'cu_sub_modifyall_11', 1, false, 'LT IX Deny Write', 'TableData 93373 LT IX Sub Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('subs.deleteall.m.run', 'cu_sub_deleteall_11', 1, false, 'LT IX Deny Write', 'TableData 93373 LT IX Sub Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('subs.modify.n.run', 'cu_sub_modify_01', 1, false, 'LT IX Deny Write', 'TableData 93373 LT IX Sub Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('subs.delete.n.run', 'cu_sub_delete_01', 1, false, 'LT IX Deny Write', 'TableData 93373 LT IX Sub Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the subscriber does not remove the denial of a no-match read or CalcSums.
    [Test]
    procedure BeforeSubscriberReads()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('subs.read.n', 'cu_sub_read_01', 1, false, 'LT IX Deny Read', 'TableData 93373 LT IX Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('subs.calcsums.n', 'cu_sub_calcsums_01', 1, false, 'LT IX Deny Read', 'TableData 93373 LT IX Sub IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: OnModify and OnDelete of the table: the no-match ModifyAll and DeleteAll raise nothing with RunTrigger, and are denied without it.
    [Test]
    procedure TableTriggers()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('trig.modifyall.n.run', 'cu_trig_modifyall_01', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('trig.deleteall.n.run', 'cu_trig_deleteall_01', 1, false, 'LT IX Deny Write', 'ok:', 'Dialog');
        Run('trig.modifyall.n.norun', 'cu_trig_modifyall_00', 1, false, 'LT IX Deny Write', 'TableData 93372 LT IX Trig Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('trig.deleteall.n.norun', 'cu_trig_deleteall_00', 1, false, 'LT IX Deny Write', 'TableData 93372 LT IX Trig Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the triggers do not remove the denial when a row matches, nor of a Modify or Delete of a missing row.
    [Test]
    procedure TableTriggersRowMatters()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('trig.modifyall.m.run', 'cu_trig_modifyall_11', 1, false, 'LT IX Deny Write', 'TableData 93372 LT IX Trig Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('trig.deleteall.m.run', 'cu_trig_deleteall_11', 1, false, 'LT IX Deny Write', 'TableData 93372 LT IX Trig Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('trig.modify.n.run', 'cu_trig_modify_01', 1, false, 'LT IX Deny Write', 'TableData 93372 LT IX Trig Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('trig.delete.n.run', 'cu_trig_delete_01', 1, false, 'LT IX Deny Write', 'TableData 93372 LT IX Trig Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the triggers do not remove the denial of a no-match read or CalcSums.
    [Test]
    procedure TableTriggersReads()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('trig.read.n', 'cu_trig_read_01', 1, false, 'LT IX Deny Read', 'TableData 93372 LT IX Trig Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('trig.calcsums.n', 'cu_trig_calcsums_01', 1, false, 'LT IX Deny Read', 'TableData 93372 LT IX Trig IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: inside a TryFunction a write the set denies raises the try-function error, not the permission error; Truncate is trapped with its own text.
    [Test]
    procedure TryFunction()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('tryplain.insert.x.run', 'try_int_insert_11', 1, false, 'LT IX Deny Write', 'Call to the function ''INSERT'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Run('tryplain.insertdup.x.run', 'try_int_insertdup_11', 1, false, 'LT IX Deny Write', 'Call to the function ''INSERT'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Run('tryplain.modify.x.run', 'try_int_modify_11', 1, false, 'LT IX Deny Write', 'Call to the function ''MODIFY'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Run('tryplain.rename.x.norun', 'try_int_rename_10', 1, false, 'LT IX Deny Write', 'Call to the function ''RENAME'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Run('tryplain.deleteall.x.run', 'try_int_deleteall_11', 1, false, 'LT IX Deny Write', 'Call to the function ''DELETEALL'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Run('tryplain.modifyall.x.run', 'try_int_modifyall_01', 1, false, 'LT IX Deny Write', 'Call to the function ''MODIFYALL'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Run('tryplain.truncate.x.norun', 'try_int_truncate_10', 1, false, 'LT IX Deny Write', 'ok:trapped Truncate is not supported in try functions.', 'Dialog');
        Run('try.modify.n.norun', 'try_int_modify_00', 1, false, 'LT IX Deny Write', 'Call to the function ''MODIFY'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Run('try.delete.m.norun', 'try_int_delete_10', 1, false, 'LT IX Deny Write', 'Call to the function ''DELETE'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Run('try.delete.n.norun', 'try_int_delete_00', 1, false, 'LT IX Deny Write', 'Call to the function ''DELETE'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the same for a no-match ModifyAll with RunTrigger on a table with triggers, which raises nothing outside a TryFunction.
    [Test]
    procedure TryFunctionWithTriggers()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('trytrig.modifyall.x.run', 'try_trig_modifyall_01', 1, false, 'LT IX Deny Write', 'Call to the function ''MODIFYALL'' is not allowed inside the call to ''<scope>'' when it is used as a TryFunction.', 'TryFunctionWrite');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    local procedure Initialize() WasStarted: Boolean
    begin
        WasStarted := Helper.StartMock(Mock);
        Mock.ClearAssignments();
    end;

    local procedure Seed(CallName: Text; Rows: Integer)
    var
        Parent: Record "LT IX Parent";
        Rowcode: Record "LT IX Code";
        Rowcomp: Record "LT IX Comp";
        Rowtrig: Record "LT IX Trig";
        Rowsub: Record "LT IX Sub";
        Rowafter: Record "LT IX After";
        Rowmanual: Record "LT IX Manual";
        Rowinsonly: Record "LT IX Ins Only";
        Rowint: Record "LT Y19 Row";
        i: Integer;
    begin
        Rowcode.DeleteAll();
        for i := 1 to Rows do begin
            Rowcode.Id := Format(i);
            Rowcode.Value := 10;
            Rowcode.Insert();
        end;
        Rowcomp.DeleteAll();
        for i := 1 to Rows do begin
            Rowcomp.Id := i;
            Rowcomp.Value := 10;
            Rowcomp.Insert();
        end;
        Rowtrig.DeleteAll();
        for i := 1 to Rows do begin
            Rowtrig.Id := i;
            Rowtrig.Value := 10;
            Rowtrig.Insert();
        end;
        Rowsub.DeleteAll();
        for i := 1 to Rows do begin
            Rowsub.Id := i;
            Rowsub.Value := 10;
            Rowsub.Insert();
        end;
        Rowafter.DeleteAll();
        for i := 1 to Rows do begin
            Rowafter.Id := i;
            Rowafter.Value := 10;
            Rowafter.Insert();
        end;
        Rowmanual.DeleteAll();
        for i := 1 to Rows do begin
            Rowmanual.Id := i;
            Rowmanual.Value := 10;
            Rowmanual.Insert();
        end;
        Rowinsonly.DeleteAll();
        for i := 1 to Rows do begin
            Rowinsonly.Id := i;
            Rowinsonly.Value := 10;
            Rowinsonly.Insert();
        end;
        Rowint.DeleteAll();
        for i := 1 to Rows do begin
            Rowint.Id := i;
            Rowint.Value := 10;
            Rowint.Insert();
        end;
        Parent.DeleteAll();
        Parent.Id := 1;
        Parent.Op := CopyStr(CallName, 1, MaxStrLen(Parent.Op));
        Parent.Insert();
    end;

    local procedure Run(Cell: Text; CallName: Text; Rows: Integer; CommitFirst: Boolean; SetName: Text; What: Text; Code: Text)
    var
        Seen: Text;
    begin
        Mock.ClearAssignments();
        Seed(CallName, Rows);
        if CommitFirst then
            Commit();
        Mock.Set(SetName);
        asserterror Access(CallName);
        Seen := Cells.ErrorAccess('');
        Observer.Expect(Cell + '|what', What);
        Observer.Expect(Cell + '|code', Code);
        Observer.Observe(Cell + '|what', MaskScope(Seen));
        Observer.Observe(Cell + '|code', GetLastErrorCode());
        ClearLastError();
        Mock.ClearAssignments();
    end;

    // The try-function error names the running method. It is replaced, so that the rows do not depend on it.
    local procedure MaskScope(Seen: Text): Text
    var
        Before: Text;
        After: Text;
        At: Integer;
    begin
        At := StrPos(Seen, 'inside the call to ''');
        if At = 0 then
            exit(Seen);
        Before := CopyStr(Seen, 1, At + StrLen('inside the call to ''') - 1);
        After := CopyStr(Seen, StrLen(Before) + 1);
        exit(Before + '<scope>' + CopyStr(After, StrPos(After, '''')));
    end;

    // One branch per call: the access, ending with the own error 'ok:<result>' when it was allowed.
    local procedure Access(CallName: Text)
    var
        Parent: Record "LT IX Parent";
        Wcu: Codeunit "LT IX Ops";
        Wref: Codeunit "LT IX Ref";
        Wtry: Codeunit "LT IX Try";
        Wrep: Report "LT IX Report";
        Wpage: Page "LT IX Page";
    begin
        case CallName of
            'cu_code_read_01':
                Error('ok:%1', Wcu.cu_code_read_01());
            'cu_code_calcsums_01':
                Error('ok:%1', Wcu.cu_code_calcsums_01());
            'cu_code_modifyall_01':
                Error('ok:%1', Wcu.cu_code_modifyall_01());
            'cu_code_deleteall_01':
                Error('ok:%1', Wcu.cu_code_deleteall_01());
            'cu_comp_read_01':
                Error('ok:%1', Wcu.cu_comp_read_01());
            'cu_comp_calcsums_01':
                Error('ok:%1', Wcu.cu_comp_calcsums_01());
            'cu_comp_modifyall_01':
                Error('ok:%1', Wcu.cu_comp_modifyall_01());
            'cu_comp_deleteall_01':
                Error('ok:%1', Wcu.cu_comp_deleteall_01());
            'cu_int_calcsums_01':
                Error('ok:%1', Wcu.cu_int_calcsums_01());
            'cu_int_modifyall_01':
                Error('ok:%1', Wcu.cu_int_modifyall_01());
            'cu_int_deleteall_01':
                Error('ok:%1', Wcu.cu_int_deleteall_01());
            'cu_int_read_01':
                Error('ok:%1', Wcu.cu_int_read_01());
            'rep_int_read_01':
                Error('ok:%1', Wrep.rep_int_read_01());
            'rep_int_calcsums_01':
                Error('ok:%1', Wrep.rep_int_calcsums_01());
            'rep_int_modifyall_01':
                Error('ok:%1', Wrep.rep_int_modifyall_01());
            'rep_int_deleteall_01':
                Error('ok:%1', Wrep.rep_int_deleteall_01());
            'page_int_read_01':
                Error('ok:%1', Wpage.page_int_read_01());
            'page_int_calcsums_01':
                Error('ok:%1', Wpage.page_int_calcsums_01());
            'page_int_modifyall_01':
                Error('ok:%1', Wpage.page_int_modifyall_01());
            'page_int_deleteall_01':
                Error('ok:%1', Wpage.page_int_deleteall_01());
            'trigger_int_read_01':
                begin
                    Parent.Get(1);
                    Parent.Delete(true);
                end;
            'trigger_int_calcsums_01':
                begin
                    Parent.Get(1);
                    Parent.Delete(true);
                end;
            'trigger_int_modifyall_01':
                begin
                    Parent.Get(1);
                    Parent.Delete(true);
                end;
            'trigger_int_deleteall_01':
                begin
                    Parent.Get(1);
                    Parent.Delete(true);
                end;
            'ref_int_read_01':
                Error('ok:%1', Wref.ref_int_read_01());
            'ref_int_calcsums_01':
                Error('ok:%1', Wref.ref_int_calcsums_01());
            'ref_int_deleteall_01':
                Error('ok:%1', Wref.ref_int_deleteall_01());
            'cu_after_modifyall_10':
                Error('ok:%1', Wcu.cu_after_modifyall_10());
            'cu_after_deleteall_10':
                Error('ok:%1', Wcu.cu_after_deleteall_10());
            'cu_after_modifyall_11':
                Error('ok:%1', Wcu.cu_after_modifyall_11());
            'cu_after_deleteall_11':
                Error('ok:%1', Wcu.cu_after_deleteall_11());
            'cu_manual_modifyall_10':
                Error('ok:%1', Wcu.cu_manual_modifyall_10());
            'cu_manual_deleteall_10':
                Error('ok:%1', Wcu.cu_manual_deleteall_10());
            'cu_manual_modifyall_11':
                Error('ok:%1', Wcu.cu_manual_modifyall_11());
            'cu_manual_deleteall_11':
                Error('ok:%1', Wcu.cu_manual_deleteall_11());
            'cu_insonly_modifyall_10':
                Error('ok:%1', Wcu.cu_insonly_modifyall_10());
            'cu_insonly_deleteall_10':
                Error('ok:%1', Wcu.cu_insonly_deleteall_10());
            'cu_insonly_modifyall_11':
                Error('ok:%1', Wcu.cu_insonly_modifyall_11());
            'cu_insonly_deleteall_11':
                Error('ok:%1', Wcu.cu_insonly_deleteall_11());
            'cu_sub_modifyall_01':
                Error('ok:%1', Wcu.cu_sub_modifyall_01());
            'cu_sub_deleteall_01':
                Error('ok:%1', Wcu.cu_sub_deleteall_01());
            'cu_sub_modifyall_00':
                Error('ok:%1', Wcu.cu_sub_modifyall_00());
            'cu_sub_deleteall_00':
                Error('ok:%1', Wcu.cu_sub_deleteall_00());
            'cu_sub_modifyall_11':
                Error('ok:%1', Wcu.cu_sub_modifyall_11());
            'cu_sub_deleteall_11':
                Error('ok:%1', Wcu.cu_sub_deleteall_11());
            'cu_sub_modify_01':
                Error('ok:%1', Wcu.cu_sub_modify_01());
            'cu_sub_delete_01':
                Error('ok:%1', Wcu.cu_sub_delete_01());
            'cu_sub_read_01':
                Error('ok:%1', Wcu.cu_sub_read_01());
            'cu_sub_calcsums_01':
                Error('ok:%1', Wcu.cu_sub_calcsums_01());
            'cu_trig_modifyall_01':
                Error('ok:%1', Wcu.cu_trig_modifyall_01());
            'cu_trig_deleteall_01':
                Error('ok:%1', Wcu.cu_trig_deleteall_01());
            'cu_trig_modifyall_00':
                Error('ok:%1', Wcu.cu_trig_modifyall_00());
            'cu_trig_deleteall_00':
                Error('ok:%1', Wcu.cu_trig_deleteall_00());
            'cu_trig_modifyall_11':
                Error('ok:%1', Wcu.cu_trig_modifyall_11());
            'cu_trig_deleteall_11':
                Error('ok:%1', Wcu.cu_trig_deleteall_11());
            'cu_trig_modify_01':
                Error('ok:%1', Wcu.cu_trig_modify_01());
            'cu_trig_delete_01':
                Error('ok:%1', Wcu.cu_trig_delete_01());
            'cu_trig_read_01':
                Error('ok:%1', Wcu.cu_trig_read_01());
            'cu_trig_calcsums_01':
                Error('ok:%1', Wcu.cu_trig_calcsums_01());
            'try_int_insert_11':
                if Wtry.try_int_insert_11() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_int_insertdup_11':
                if Wtry.try_int_insertdup_11() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_int_modify_11':
                if Wtry.try_int_modify_11() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_int_rename_10':
                if Wtry.try_int_rename_10() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_int_deleteall_11':
                if Wtry.try_int_deleteall_11() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_int_modifyall_01':
                if Wtry.try_int_modifyall_01() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_int_truncate_10':
                if Wtry.try_int_truncate_10() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_int_modify_00':
                if Wtry.try_int_modify_00() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_int_delete_10':
                if Wtry.try_int_delete_10() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_int_delete_00':
                if Wtry.try_int_delete_00() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            'try_trig_modifyall_01':
                if Wtry.try_trig_modifyall_01() then
                    Error('ok:true')
                else
                    Error('ok:trapped %1', GetLastErrorText());
            else
                Error('unknown call %1', CallName);
        end;
    end;
}
