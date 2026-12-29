// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 85030-85034 (XRecActsObjects.al and this file).
// Probe (al-runner issue 10948): what one act on xRec or Rec in an insert or delete trigger leaves for the later triggers, the
//   caller and the stored rows, when the caller's record is partially loaded (SetLoadFields(A) and Get), fully read (Get), copied
//   (Copy of a fully read record) or fresh. Rows K1 and K2 exist; Insert(true) uses the new key K9. The write runs in a codeunit
//   run with its return value, so an error is observed. Each test asserts the return, the error, every trigger's xRec and Rec in
//   firing order (field B is the one a partial record did not load) and the stored rows.
// Test names: <Record><Operation>_<site of the act>_<act>_<outcome>. Full, Copied and Fresh cells are the controls of Partial.
// Facts (the tests are the evidence; observed in a standalone app on BC 28.5):
//   1. A write to xRec.B, with or without a read first, is read by every later trigger. Rec and the stored row keep their value.
//   2. xRec := Rec gives xRec the current values of Rec, also a value written in the same trigger.
//   3. A Rename of Rec in a delete trigger raises no error. The rename triggers and the later delete triggers read the old key in
//      xRec and the new key in Rec, with every field, and the renamed row is deleted.
//   4. A nested Insert(false) of the trigger record's key returns inside the trigger, all insert triggers still run, and the
//      caller's Insert(true) then fails with DB:RecordExists. No row is added.
//   5. A nested Delete(false) of another row passes. A nested Delete(false) of the trigger record fails the caller's Delete(true)
//      with DB:RecordNotFound after OnDelete; OnAfterDelete does not run.
// Already pinned elsewhere, so not repeated here:
//   - no act, partial record: XRecLoadFieldsTests.Codeunit.al Del_LoadA_Get; full record: Del_None_Get, Ins_None_Get.
//   - no act, fresh record: XRecInsDelTests.al Insert_AfterAssigns_ExtAndTableTriggers.
//   - a write and xRec := Rec on a full record in Delete, and on a fresh record in Insert:
//     XRecOwnWritesTests.al Delete_EBD_C, Delete_TD_C, Delete_ED_C, Delete_EBD_Assign, Delete_TD_Assign, Delete_ED_Assign,
//     Insert_EBI_C, Insert_TI_C, Insert_EI_C, Insert_EBI_Assign, Insert_TI_Assign, Insert_EI_Assign.
// Not measured: Modify and Rename as the caller's operation; more than one extension; temporary records; acts in OnAfter triggers
//   and event subscribers.
// BC versions: 27, 28, 29

codeunit 85034 "LT XAC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XAC Log";

    local procedure Initialize()
    var
        Row: Record "LT XAC Row";
    begin
        Row.DeleteAll(false);
        Seed('K1', 'a1', 'b1');
        Seed('K2', 'a2', 'b2');
        Log.Reset();
        ClearLastError();
        Commit(); // Codeunit.Run with a return value needs no open write transaction
    end;

    local procedure Seed(Key1: Code[10]; NewA: Text[10]; NewB: Text[10])
    var
        Row: Record "LT XAC Row";
    begin
        Row.K := Key1;
        Row.A := NewA;
        Row.B := NewB;
        Row.Insert(false);
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Setup: Integer; Ins: Boolean; Site: Text; Act: Integer)
    var
        Row: Record "LT XAC Row";
        Mode: Codeunit "LT XAC Mode";
        Worker: Codeunit "LT XAC Worker";
        Rows: Text;
        i: Integer;
    begin
        Mode.Arm(Setup, Ins, Site, Act);
        Observer.Observe('run', Format(Worker.Run()));
        Observer.Observe('error code', GetLastErrorCode());
        Observer.Observe('error', GetLastErrorText());
        for i := 1 to Log.Count() do
            Observer.Observe('log ' + Format(i), Log.Line(i));
        Observer.Observe('log lines', Format(Log.Count()));
        if Row.FindSet() then
            repeat
                Rows += Row.K + '/' + Row.A + '/' + Row.B + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
    end;

    [Test]
    procedure PartialInsert_NoAct_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_ReadThenWriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.BD', 1);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_WriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.BD', 2);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.BD', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_ReadRecThenAssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.BD', 4);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_WriteRecThenAssignXRec_LaterSitesReadWrittenValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.BD', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/W r=K1/a1/W');
        Observer.Expect('log 2', 'T.D x=K1/a1/W r=K1/a1/W');
        Observer.Expect('log 3', 'E.D x=K1/a1/W r=K1/a1/W');
        Observer.Expect('log 4', 'E.AD x=K1/a1/W r=K1/a1/W');
        Observer.Expect('log 5', 'ret r=K1/a1/W');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_ReadXRecThenAssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.BD', 6);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_ReadThenWriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'T.D', 1);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_WriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'T.D', 2);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'T.D', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_ReadRecThenAssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'T.D', 4);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_WriteRecThenAssignXRec_LaterSitesReadWrittenValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'T.D', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/W r=K1/a1/W');
        Observer.Expect('log 3', 'E.D x=K1/a1/W r=K1/a1/W');
        Observer.Expect('log 4', 'E.AD x=K1/a1/W r=K1/a1/W');
        Observer.Expect('log 5', 'ret r=K1/a1/W');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_ReadXRecThenAssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'T.D', 6);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtBeforeInsert_ReadThenWriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'E.BI', 1);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtBeforeInsert_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'E.BI', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtBeforeInsert_ReadXRecThenAssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'E.BI', 6);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_TableOnInsert_ReadThenWriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'T.I', 1);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_TableOnInsert_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'T.I', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_TableOnInsert_ReadXRecThenAssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'T.I', 6);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_RenameRecByVar_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.BD', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 2', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 3', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_RenameRec_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.BD', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 2', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 3', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_RenameRecByVar_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'T.D', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 3', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_RenameRec_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'T.D', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 3', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtOnDelete_RenameRecByVar_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.D', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtOnDelete_RenameRec_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.D', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtBeforeDelete_RenameRecByVar_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'E.BD', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 2', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 3', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtBeforeDelete_RenameRec_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'E.BD', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 2', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 3', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_TableOnDelete_RenameRecByVar_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'T.D', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 3', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_TableOnDelete_RenameRec_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'T.D', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 3', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtOnDelete_RenameRecByVar_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'E.D', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtOnDelete_RenameRec_XRecKeepsOldKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'E.D', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.BR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 4', 'T.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 5', 'E.R x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 6', 'E.AR x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K1/a1/b1 r=KN/a1/b1');
        Observer.Expect('log 9', 'ret r=KN/a1/b1');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInsert_ExtOnInsert_InsertRecByVar_RecordExists()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 4, true, 'E.I', 9);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'The record in table LT XAC Row already exists. Identification fields and values: K=''K9''');
        Observer.Expect('log 1', 'E.BI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 2', 'T.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 5', 'E.AI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 6', 'ret r=K9/a9/');
        Observer.Expect('log lines', '6');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInsert_ExtOnInsert_InsertLocalCopy_RecordExists()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 4, true, 'E.I', 10);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'The record in table LT XAC Row already exists. Identification fields and values: K=''K9''');
        Observer.Expect('log 1', 'E.BI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 2', 'T.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 5', 'E.AI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 6', 'ret r=K9/a9/');
        Observer.Expect('log lines', '6');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInsert_ExtOnInsert_InsertPartialUnderSameKey_RecordExists()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 4, true, 'E.I', 13);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'The record in table LT XAC Row already exists. Identification fields and values: K=''K9''');
        Observer.Expect('log 1', 'E.BI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 2', 'T.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 5', 'E.AI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 6', 'ret r=K9/a9/');
        Observer.Expect('log lines', '6');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtOnInsert_InsertRecByVar_RecordExists()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'E.I', 9);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'The record in table LT XAC Row already exists. Identification fields and values: K=''K9''');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 5', 'E.AI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 6', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '6');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure CopiedInsert_ExtOnInsert_InsertRecByVar_RecordExists()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 3, true, 'E.I', 9);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'The record in table LT XAC Row already exists. Identification fields and values: K=''K9''');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 5', 'E.AI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 6', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '6');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtOnDelete_DeleteOtherCopied_BothRowsDeleted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'E.D', 11);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 6', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '6');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtOnDelete_DeleteOtherPartial_BothRowsDeleted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'E.D', 12);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 6', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '6');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtOnDelete_DeleteRecByVar_RecordNotFound()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'E.D', 14);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The LT XAC Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtOnDelete_DeleteRecByVar_RecordNotFound()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.D', 14);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The LT XAC Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure CopiedDelete_ExtOnDelete_DeleteRecByVar_RecordNotFound()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 3, false, 'E.D', 14);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The LT XAC Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'N ok');
        Observer.Expect('log 4', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtOnDelete_ReadThenWriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.D', 1);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtOnDelete_WriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.D', 2);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtOnDelete_WriteRecThenAssignXRec_LaterSitesReadWrittenValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, false, 'E.D', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/W r=K1/a1/W');
        Observer.Expect('log 4', 'E.AD x=K1/a1/W r=K1/a1/W');
        Observer.Expect('log 5', 'ret r=K1/a1/W');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtBeforeInsert_WriteRecThenAssignXRec_LaterSitesReadWrittenValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'E.BI', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 2', 'T.I x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 3', 'E.I x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 4', 'E.AI x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 5', 'ret r=K9/a1/W');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/W;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtOnInsert_ReadThenWriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'E.I', 1);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtOnInsert_WriteRecThenAssignXRec_LaterSitesReadWrittenValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'E.I', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 4', 'E.AI x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 5', 'ret r=K9/a1/W');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/W;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_TableOnInsert_WriteRecThenAssignXRec_LaterSitesReadWrittenValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 1, true, 'T.I', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 3', 'E.I x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 4', 'E.AI x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 5', 'ret r=K9/a1/W');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/W;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtBeforeDelete_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'E.BD', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtOnDelete_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'E.D', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_TableOnDelete_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, false, 'T.D', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FullInsert_ExtBeforeInsert_WriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, true, 'E.BI', 2);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure FullInsert_ExtBeforeInsert_WriteRecThenAssignXRec_LaterSitesReadWrittenValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, true, 'E.BI', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 2', 'T.I x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 3', 'E.I x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 4', 'E.AI x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 5', 'ret r=K9/a1/W');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/W;');
        Observer.Verify();
    end;

    [Test]
    procedure FullInsert_TableOnInsert_WriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, true, 'T.I', 2);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/Z r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure FullInsert_TableOnInsert_WriteRecThenAssignXRec_LaterSitesReadWrittenValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 2, true, 'T.I', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 3', 'E.I x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 4', 'E.AI x=K9/a1/W r=K9/a1/W');
        Observer.Expect('log 5', 'ret r=K9/a1/W');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a1/W;');
        Observer.Verify();
    end;

    [Test]
    procedure CopiedDelete_ExtBeforeDelete_WriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 3, false, 'E.BD', 2);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure CopiedDelete_TableOnDelete_WriteXRec_LaterSitesReadWrittenXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 3, false, 'T.D', 2);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2;');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInsert_ExtBeforeInsert_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 4, true, 'E.BI', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 2', 'T.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 3', 'E.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 4', 'E.AI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 5', 'ret r=K9/a9/');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a9/;');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInsert_ExtOnInsert_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 4, true, 'E.I', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 2', 'T.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 3', 'E.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 4', 'E.AI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 5', 'ret r=K9/a9/');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a9/;');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInsert_TableOnInsert_AssignXRec_XRecEqualsRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run(Observer, 4, true, 'T.I', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 2', 'T.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 3', 'E.I x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 4', 'E.AI x=K9/a9/ r=K9/a9/');
        Observer.Expect('log 5', 'ret r=K9/a9/');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1;K2/a2/b2;K9/a9/;');
        Observer.Verify();
    end;
}
