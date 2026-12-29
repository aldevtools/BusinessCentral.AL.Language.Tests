// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 85048-85053 (XRecActsRowObjects.al and this file).
// Probe (al-runner pull request 11106): a record method on xRec that reaches the database (Delete, Find, Modify(true)) or
//   replaces xRec (Get, Clear) in OnBeforeDelete of an extension and in OnDelete of the table, during Delete(true) of one row
//   and DeleteAll(true) of two rows; a partially loaded record with an assigned SystemId whose row was replaced. Rows K1 to K4
//   exist, all with A = 'a1'. The Find cells start at row K2, so that FindFirst has another row to go to. Each test asserts the
//   return, the error (first 70 characters, table name shortened to "X Row"), every trigger's xRec and Rec in firing order and
//   the stored rows. Observed in a standalone app on BC 28.5.
// Already pinned elsewhere, so not repeated here:
//   - Clear(xRec) in OnBeforeDelete of a full record: XRecActsBufferTests.al FullDelete_ExtBeforeDelete_ClearXRec_LaterSitesReadBlank.
//   - a replaced row without an assigned SystemId: LTPGJitLoadGone.Codeunit.al PG_RowDeletedAndInsertedAgainWithSameKey.
//   - an assigned SystemId without a replaced row: XRecActsBufferTests.al (setup 22).
// Not measured: Modify and Rename as the caller's operation; more than one extension; temporary records.
//   During DeleteAll, BC 28 and later lift the caller's filter after Clear(xRec) and go on to K3 and K4; BC 27.5 does not.
// BC versions: 27, 28, 29

codeunit 85053 "LT XEA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Setup: Integer; Site: Text; Act: Integer)
    var
        Row: Record "LT XEA Row";
        Mode: Codeunit "LT XEA Mode";
        Worker: Codeunit "LT XEA Worker";
        Line: Text;
        Msg: Text;
        Rows: Text;
        I: Integer;
    begin
        Row.DeleteAll(false);
        for I := 1 to 4 do begin
            Row.K := 'K' + Format(I);
            Row.A := 'a1';
            Row.B := 'b' + Format(I);
            Row.Insert(false);
        end;
        I := 0;
        Mode.Arm(Setup, Site, Act);
        Commit(); // Codeunit.Run with a return value needs no open write transaction
        ClearLastError();
        Observer.Observe('run', Format(Worker.Run()));
        Observer.Observe('error code', GetLastErrorCode());
        Msg := GetLastErrorText();
        Msg := Msg.Replace('LT XEA Row', 'X Row');
        Observer.Observe('error', CopyStr(Msg, 1, 70));
        foreach Line in Mode.Entries() do begin
            I += 1;
            Observer.Observe('log ' + Format(I), Line);
        end;
        Observer.Observe('log lines', Format(I));
        if Row.FindSet() then
            repeat
                Rows += Row.K + '/' + Row.B + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_DeleteXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_1
        Run(Observer, 1, 'E.BD', 1);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_DeleteTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_2
        Run(Observer, 1, 'E.BD', 2);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '7');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_GetK4IntoXRecAndDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_3
        Run(Observer, 1, 'E.BD', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K2/b2;K3/b3;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_GetK4IntoXRecAndDeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_4
        Run(Observer, 1, 'E.BD', 4);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 2', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 3', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 4', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 5', 'E.BD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 6', 'T.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log lines', '8');
        Observer.Expect('rows', 'K2/b2;K3/b3;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteRowK2_ExtBeforeDelete_FindFirstXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell W_S1_EBD_5
        Run(Observer, 3, 'E.BD', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K1/b1;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteRowK2_ExtBeforeDelete_FindSetXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell W_S1_EBD_6
        Run(Observer, 3, 'E.BD', 6);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K1/b1;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_7
        Run(Observer, 1, 'E.BD', 7);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 2', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'E.BD x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 4', 'T.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_ModifyTrueXRecByValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_8
        Run(Observer, 1, 'E.BD', 8);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'E.BM x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 2', 'T.M x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 3', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_ModifyTrueXRecByVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_9
        Run(Observer, 1, 'E.BD', 9);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 2', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'E.BD x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 4', 'T.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_ClearXRecThenWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_11
        Run(Observer, 1, 'E.BD', 11);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=//c r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=//c r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=//c r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=//c r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_ClearXRecThenSetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_12
        Run(Observer, 1, 'E.BD', 12);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=// r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtBeforeDelete_NestedInsertThenModifyXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EBD_13
        Run(Observer, 1, 'E.BD', 13);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'T.I r=K7');
        Observer.Expect('log 2', 'E.BD x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 3', 'T.D x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 4', 'E.D x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_DeleteXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_1
        Run(Observer, 1, 'T.D', 1);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_DeleteTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_2
        Run(Observer, 1, 'T.D', 2);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '7');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_GetK4IntoXRecAndDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_3
        Run(Observer, 1, 'T.D', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K2/b2;K3/b3;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_GetK4IntoXRecAndDeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_4
        Run(Observer, 1, 'T.D', 4);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 3', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 4', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 5', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 6', 'T.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log lines', '8');
        Observer.Expect('rows', 'K2/b2;K3/b3;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteRowK2_TableOnDelete_FindFirstXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell W_S1_TD_5
        Run(Observer, 3, 'T.D', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K1/b1;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteRowK2_TableOnDelete_FindSetXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell W_S1_TD_6
        Run(Observer, 3, 'T.D', 6);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K2/a1/b2');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K1/b1;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_7
        Run(Observer, 1, 'T.D', 7);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 4', 'T.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_ModifyTrueXRecByValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_8
        Run(Observer, 1, 'T.D', 8);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 3', 'T.M x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 4', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_ModifyTrueXRecByVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_9
        Run(Observer, 1, 'T.D', 9);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 4', 'T.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_ClearXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_10
        Run(Observer, 1, 'T.D', 10);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_ClearXRecThenWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_11
        Run(Observer, 1, 'T.D', 11);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=//c r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=//c r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=//c r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_ClearXRecThenSetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_12
        Run(Observer, 1, 'T.D', 12);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TableOnDelete_NestedInsertThenModifyXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_TD_13
        Run(Observer, 1, 'T.D', 13);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.I r=K7');
        Observer.Expect('log 3', 'T.D x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 4', 'E.D x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_DeleteXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_1
        Run(Observer, 2, 'E.BD', 1);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_DeleteTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_2
        Run(Observer, 2, 'E.BD', 2);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '7');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_GetK4IntoXRecAndDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_3
        Run(Observer, 2, 'E.BD', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'filters K: K1..K2');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K3/b3;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_GetK4IntoXRecAndDeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_4
        Run(Observer, 2, 'E.BD', 4);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 2', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 3', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 4', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 5', 'E.BD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 6', 'T.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 9', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 11', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 12', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 13', 'filters K: K1..K2');
        Observer.Expect('log lines', '13');
        Observer.Expect('rows', 'K3/b3;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllRowsK2K3_ExtBeforeDelete_FindFirstXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell W_S2_EBD_5
        Run(Observer, 4, 'E.BD', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 2', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 3', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 4', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 5', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 6', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 7', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 8', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 9', 'filters K: K2..K3');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K1/b1;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllRowsK2K3_ExtBeforeDelete_FindSetXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell W_S2_EBD_6
        Run(Observer, 4, 'E.BD', 6);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 2', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 3', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 4', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 5', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 6', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 7', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 8', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 9', 'filters K: K2..K3');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K1/b1;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_7
        Run(Observer, 2, 'E.BD', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 2', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'E.BD x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 4', 'T.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 6', 'E.AD x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 7', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 11', 'filters K: K1..K2');
        Observer.Expect('log lines', '11');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_ModifyTrueXRecByValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_8
        Run(Observer, 2, 'E.BD', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BM x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 2', 'T.M x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 3', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 6', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 11', 'filters K: K1..K2');
        Observer.Expect('log lines', '11');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_ModifyTrueXRecByVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_9
        Run(Observer, 2, 'E.BD', 9);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 2', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'E.BD x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 4', 'T.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 6', 'E.AD x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 7', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 11', 'filters K: K1..K2');
        Observer.Expect('log lines', '11');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_ClearXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_10
        Run(Observer, 2, 'E.BD', 10);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=// r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
#if BC28PLUS
        Observer.Expect('log 9', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 10', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 11', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 13', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 14', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 15', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 17', 'filters K: K1..K2');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 9', 'filters K: K1..K2');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_ClearXRecThenWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_11
        Run(Observer, 2, 'E.BD', 11);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=//c r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=//c r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=//c r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=//c r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
#if BC28PLUS
        Observer.Expect('log 9', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 10', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 11', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 13', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 14', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 15', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 17', 'filters K: K1..K2');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 9', 'filters K: K1..K2');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_ClearXRecThenSetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_12
        Run(Observer, 2, 'E.BD', 12);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=// r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
#if BC28PLUS
        Observer.Expect('log 9', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 10', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 11', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 13', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 14', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 15', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 17', 'filters K: K1..K2');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 9', 'filters K: K1..K2');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_NestedInsertThenModifyXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_13
        Run(Observer, 2, 'E.BD', 13);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'T.I r=K7');
        Observer.Expect('log 2', 'E.BD x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 3', 'T.D x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 4', 'E.D x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 5', 'E.AD x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 6', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'filters K: K1..K2');
        Observer.Expect('log lines', '10');
        Observer.Expect('rows', 'K3/b3;K4/b4;K7/;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_DeleteXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_1
        Run(Observer, 2, 'T.D', 1);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_DeleteTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_2
        Run(Observer, 2, 'T.D', 2);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 6', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '7');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_GetK4IntoXRecAndDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_3
        Run(Observer, 2, 'T.D', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'filters K: K1..K2');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K3/b3;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_GetK4IntoXRecAndDeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_4
        Run(Observer, 2, 'T.D', 4);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 3', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 4', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 5', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 6', 'T.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.D x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 8', 'E.AD x=K4/a1/b4 r=K1/a1/b1');
        Observer.Expect('log 9', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 11', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 12', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 13', 'filters K: K1..K2');
        Observer.Expect('log lines', '13');
        Observer.Expect('rows', 'K3/b3;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllRowsK2K3_TableOnDelete_FindFirstXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell W_S2_TD_5
        Run(Observer, 4, 'T.D', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 2', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 3', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 4', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 5', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 6', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 7', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 8', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 9', 'filters K: K2..K3');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K1/b1;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllRowsK2K3_TableOnDelete_FindSetXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell W_S2_TD_6
        Run(Observer, 4, 'T.D', 6);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 2', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 3', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 4', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 5', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 6', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 7', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 8', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 9', 'filters K: K2..K3');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K1/b1;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_7
        Run(Observer, 2, 'T.D', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 4', 'T.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 6', 'E.AD x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 7', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 11', 'filters K: K1..K2');
        Observer.Expect('log lines', '11');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_ModifyTrueXRecByValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_8
        Run(Observer, 2, 'T.D', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 3', 'T.M x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 4', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 6', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 7', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 11', 'filters K: K1..K2');
        Observer.Expect('log lines', '11');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_ModifyTrueXRecByVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_9
        Run(Observer, 2, 'T.D', 9);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 4', 'T.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 6', 'E.AD x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 7', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 11', 'filters K: K1..K2');
        Observer.Expect('log lines', '11');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_ClearXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_10
        Run(Observer, 2, 'T.D', 10);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
#if BC28PLUS
        Observer.Expect('log 9', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 10', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 11', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 13', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 14', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 15', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 17', 'filters K: K1..K2');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 9', 'filters K: K1..K2');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_ClearXRecThenWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_11
        Run(Observer, 2, 'T.D', 11);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=//c r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=//c r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=//c r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
#if BC28PLUS
        Observer.Expect('log 9', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 10', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 11', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 13', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 14', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 15', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 17', 'filters K: K1..K2');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 9', 'filters K: K1..K2');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_ClearXRecThenSetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_12
        Run(Observer, 2, 'T.D', 12);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
#if BC28PLUS
        Observer.Expect('log 9', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 10', 'T.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 11', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 13', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 14', 'T.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 15', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 17', 'filters K: K1..K2');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 9', 'filters K: K1..K2');
        Observer.Expect('log lines', '9');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableOnDelete_NestedInsertThenModifyXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_TD_13
        Run(Observer, 2, 'T.D', 13);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.I r=K7');
        Observer.Expect('log 3', 'T.D x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 4', 'E.D x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 5', 'E.AD x=K1/a1/N r=K1/a1/b1');
        Observer.Expect('log 6', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'T.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 9', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 10', 'filters K: K1..K2');
        Observer.Expect('log lines', '10');
        Observer.Expect('rows', 'K3/b3;K4/b4;K7/;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialRecord_RowReplacedWithAssignedSystemId_ReadRaises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell J_AssignReplaceSameId
        Run(Observer, 22, '', 0);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'InconsistentRead');
        Observer.Expect('error', 'The field ''$systemId'' on table ''X Row'' has changed in the database bet');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialRecord_RowReplacedWithOtherSystemId_ReadRaises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell J_AssignReplaceOtherId
        Run(Observer, 23, '', 0);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'InconsistentRead');
        Observer.Expect('error', 'The field ''$systemId'' on table ''X Row'' has changed in the database bet');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;
}
