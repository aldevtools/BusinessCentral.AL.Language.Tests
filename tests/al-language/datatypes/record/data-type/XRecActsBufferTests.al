// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 85040-85047 (XRecActsBufferObjects.al and this file).
// Probe (al-runner pull request 11106): does what one record method or procedure leaves in xRec reach the later triggers of
//   the same call; DeleteAll(true) over one and three rows; a partially loaded record outside any trigger whose key or
//   SystemId changed before the read of a field not loaded. Rows K1 to K4 exist. The write runs in a codeunit run with its
//   return value. Each test asserts the return, the error, every trigger's xRec and Rec in firing order and the stored rows.
// Facts (the tests are the evidence; observed in a standalone app on BC 28.5):
//   1. The xRec of a call is one buffer: what a trigger leaves in it the later triggers read. SetLoadFields alone and a
//      by-value procedure leave it unchanged.
//   2. Every row of a DeleteAll(true) has its own xRec. From BC 28, Clear(xRec) there also lifts the caller's filter: DeleteAll
//      over one row goes on to the other rows. BC 27.5 stays within the caller's filter.
//   3. A partial record reads a field not loaded without InconsistentRead after only its key or SystemId changed; after its
//      own Insert under a new key the read comes from the inserted row.
// The cell names are those of the runner's assumption entry xrec-insert-delete-call.
// Not measured: Modify and Rename as the caller's operation; more than one extension; temporary records.
// BC versions: 27, 28, 29

codeunit 85047 "LT XAB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XAB Log";

    local procedure Initialize()
    var
        Row: Record "LT XAB Row";
        Plain: Record "LT XAB Plain";
        I: Integer;
    begin
        Row.DeleteAll(false);
        Plain.DeleteAll(false);
        for I := 1 to 4 do begin
            Row.K := 'K' + Format(I);
            Row.A := 'a' + Format(I);
            Row.B := 'b' + Format(I);
            Row.C := 'c' + Format(I);
            Row.Insert(false);
            Plain.TransferFields(Row);
            Plain.Insert(false);
        end;
        Log.Reset();
        ClearLastError();
        Commit(); // Codeunit.Run with a return value needs no open write transaction
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Setup: Integer; Site: Text; Act: Integer)
    var
        Row: Record "LT XAB Row";
        Plain: Record "LT XAB Plain";
        Mode: Codeunit "LT XAB Mode";
        Worker: Codeunit "LT XAB Worker";
        Lines: List of [Text];
        Line: Text;
        Rows: Text;
        PlainRows: Text;
        I: Integer;
    begin
        Mode.Arm(Setup, Site, Act);
        Observer.Observe('run', Format(Worker.Run()));
        Observer.Observe('error code', GetLastErrorCode());
        Observer.Observe('error', GetLastErrorText());
        Lines := Log.All().Split(';');
        foreach Line in Lines do
            if Line <> '' then begin
                I += 1;
                Observer.Observe('log ' + Format(I), Line);
            end;
        Observer.Observe('log lines', Format(I));
        if Row.FindSet() then
            repeat
                Rows += Row.K + '/' + Row.A + '/' + Row.B + '/' + Row.C + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        if Setup >= 40 then begin
            if Plain.FindSet() then
                repeat
                    PlainRows += Plain.K + '/' + Plain.A + '/' + Plain.B + ';';
                until Plain.Next() = 0;
            Observer.Observe('plain rows', PlainRows);
        end;
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_GetOtherRowIntoXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_3
        Initialize();
        Run(Observer, 1, 'E.BD', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_InitXRec_LaterSitesReadTheInitValues()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_4
        Initialize();
        Run(Observer, 1, 'E.BD', 4);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1// r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1// r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_ClearXRec_LaterSitesReadBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_5
        Initialize();
        Run(Observer, 1, 'E.BD', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=// r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_SetLoadFieldsOnXRec_XRecUnchanged()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_6
        Initialize();
        Run(Observer, 1, 'E.BD', 6);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_SetLoadFieldsAndGetOnXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_7
        Initialize();
        Run(Observer, 1, 'E.BD', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_TransferFieldsIntoXRec_LaterSitesReadThem()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_8
        Initialize();
        Run(Observer, 1, 'E.BD', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_ValidateOnXRec_LaterSitesReadTheValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_9
        Initialize();
        Run(Observer, 1, 'E.BD', 9);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/V r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/V r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/V r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/V r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_VarProcedureWritesXRec_LaterSitesReadTheWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_10
        Initialize();
        Run(Observer, 1, 'E.BD', 10);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/P r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/P r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/P r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/P r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_ValueProcedureWritesXRec_XRecUnchanged()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_11
        Initialize();
        Run(Observer, 1, 'E.BD', 11);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_TableProcedureWritesXRec_LaterSitesReadTheWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_12
        Initialize();
        Run(Observer, 1, 'E.BD', 12);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/T r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/T r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/T r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/T r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_ModifyXRecByVar_RaisesRecordChanged()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_13
        Initialize();
        Run(Observer, 1, 'E.BD', 13);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the LT XAB Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 2', 'T.D x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'E.D x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_ExtBeforeDelete_ModifyXRecByValue_RaisesRecordChanged()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_EBD_14
        Initialize();
        Run(Observer, 1, 'E.BD', 14);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the LT XAB Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 2', 'T.D x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log 3', 'E.D x=K1/a1/N r=K1/a1/N');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_GetOtherRowIntoXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_TD_3
        Initialize();
        Run(Observer, 1, 'T.D', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_ClearXRec_LaterSitesReadBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_TD_5
        Initialize();
        Run(Observer, 1, 'T.D', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_TableProcedureWritesXRec_LaterSitesReadTheWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_TD_12
        Initialize();
        Run(Observer, 1, 'T.D', 12);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/T r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/T r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/T r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_ModifyXRecByVar_RaisesRecordChanged()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_TD_13
        Initialize();
        Run(Observer, 1, 'T.D', 13);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the LT XAB Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDelete_TableOnDelete_ModifyXRecByValue_RaisesRecordChanged()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S1_TD_14
        Initialize();
        Run(Observer, 1, 'T.D', 14);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the LT XAB Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtBeforeInsert_GetOtherRowIntoXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S3_EBI_3
        Initialize();
        Run(Observer, 3, 'E.BI', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K4/a4/b4 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K4/a4/b4 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K4/a4/b4 r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K4/a4/b4 r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;K9/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtBeforeInsert_ClearXRec_LaterSitesReadBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S3_EBI_5
        Initialize();
        Run(Observer, 3, 'E.BI', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=// r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=// r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=// r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=// r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;K9/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtBeforeInsert_ValidateOnXRec_LaterSitesReadTheValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S3_EBI_9
        Initialize();
        Run(Observer, 3, 'E.BI', 9);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/V r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/V r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/V r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/V r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;K9/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtBeforeInsert_TableProcedureWritesXRec_LaterSitesReadTheWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S3_EBI_12
        Initialize();
        Run(Observer, 3, 'E.BI', 12);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/T r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/T r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/T r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/T r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;K9/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_ExtBeforeInsert_ModifyXRecByVar_RaisesRecordNotFound()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S3_EBI_13
        Initialize();
        Run(Observer, 3, 'E.BI', 13);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The LT XAB Row does not exist. Identification fields and values: K=''K9''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_TableOnInsert_GetOtherRowIntoXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S3_TI_3
        Initialize();
        Run(Observer, 3, 'T.I', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K4/a4/b4 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K4/a4/b4 r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K4/a4/b4 r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;K9/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialInsert_TableOnInsert_ClearXRec_LaterSitesReadBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S3_TI_5
        Initialize();
        Run(Observer, 3, 'T.I', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=// r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=// r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=// r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;K9/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtBeforeDelete_GetOtherRowIntoXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S2_EBD_3
        Initialize();
        Run(Observer, 2, 'E.BD', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure FullDelete_ExtBeforeDelete_ClearXRec_LaterSitesReadBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S2_EBD_5
        Initialize();
        Run(Observer, 2, 'E.BD', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=// r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllOneRow_ExtBeforeDelete_GetOtherRowIntoXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S5_EBD_3
        Initialize();
        Run(Observer, 5, 'E.BD', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=//');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllOneRow_ExtBeforeDelete_ClearXRec_DeleteAllGoesOnToTheOtherRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S5_EBD_5
        Initialize();
        Run(Observer, 5, 'E.BD', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=// r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
#if BC28PLUS
        Observer.Expect('log 5', 'E.BD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 6', 'T.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 7', 'E.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 9', 'E.BD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 10', 'T.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 11', 'E.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 13', 'E.BD x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 14', 'T.D x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 15', 'E.D x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 17', 'ret r=//');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 5', 'ret r=//');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllOneRow_ExtBeforeDelete_SetLoadFieldsAndGetOnXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S5_EBD_7
        Initialize();
        Run(Observer, 5, 'E.BD', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=//');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllOneRow_ExtBeforeDelete_TransferFieldsIntoXRec_LaterSitesReadThem()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S5_EBD_8
        Initialize();
        Run(Observer, 5, 'E.BD', 8);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=//');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllOneRow_TableOnDelete_GetOtherRowIntoXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S5_TD_3
        Initialize();
        Run(Observer, 5, 'T.D', 3);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'ret r=//');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllOneRow_TableOnDelete_ClearXRec_DeleteAllGoesOnToTheOtherRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S5_TD_5
        Initialize();
        Run(Observer, 5, 'T.D', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
#if BC28PLUS
        Observer.Expect('log 5', 'E.BD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 6', 'T.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 7', 'E.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 9', 'E.BD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 10', 'T.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 11', 'E.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 13', 'E.BD x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 14', 'T.D x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 15', 'E.D x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 17', 'ret r=//');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 5', 'ret r=//');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllThreeRows_NoAct_EveryRowRunsItsTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S6_none_0
        Initialize();
        Run(Observer, 6, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 6', 'T.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 7', 'E.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 9', 'E.BD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 10', 'T.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 11', 'E.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 13', 'ret r=//');
        Observer.Expect('log lines', '13');
        Observer.Expect('rows', 'K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllThreeRows_ExtBeforeDelete_WriteXRec_LaterSitesReadIt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S6_EBD_1
        Initialize();
        Run(Observer, 6, 'E.BD', 1);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 6', 'T.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 7', 'E.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 9', 'E.BD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 10', 'T.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 11', 'E.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 13', 'ret r=//');
        Observer.Expect('log lines', '13');
        Observer.Expect('rows', 'K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllThreeRows_ExtBeforeDelete_ClearXRec_LaterSitesReadBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S6_EBD_5
        Initialize();
        Run(Observer, 6, 'E.BD', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=// r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 6', 'T.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 7', 'E.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 9', 'E.BD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 10', 'T.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 11', 'E.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a3/b3 r=K3/a3/b3');
#if BC28PLUS
        Observer.Expect('log 13', 'E.BD x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 14', 'T.D x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 15', 'E.D x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 17', 'ret r=//');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 13', 'ret r=//');
        Observer.Expect('log lines', '13');
        Observer.Expect('rows', 'K4/a4/b4/c4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllThreeRows_ExtBeforeDelete_SetLoadFieldsAndGetOnXRec_LaterSitesReadThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S6_EBD_7
        Initialize();
        Run(Observer, 6, 'E.BD', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K4/a4/b4 r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 6', 'T.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 7', 'E.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 9', 'E.BD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 10', 'T.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 11', 'E.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 13', 'ret r=//');
        Observer.Expect('log lines', '13');
        Observer.Expect('rows', 'K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllThreeRows_TableOnDelete_WriteXRec_LaterSitesReadIt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S6_TD_1
        Initialize();
        Run(Observer, 6, 'T.D', 1);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=K1/a1/Z r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 6', 'T.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 7', 'E.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 9', 'E.BD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 10', 'T.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 11', 'E.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 13', 'ret r=//');
        Observer.Expect('log lines', '13');
        Observer.Expect('rows', 'K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PartialDeleteAllThreeRows_TableOnDelete_ClearXRec_LaterSitesReadBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S6_TD_5
        Initialize();
        Run(Observer, 6, 'T.D', 5);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'T.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 5', 'E.BD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 6', 'T.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 7', 'E.D x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a2/b2 r=K2/a2/b2');
        Observer.Expect('log 9', 'E.BD x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 10', 'T.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 11', 'E.D x=K3/a3/b3 r=K3/a3/b3');
        Observer.Expect('log 12', 'E.AD x=K3/a3/b3 r=K3/a3/b3');
#if BC28PLUS
        Observer.Expect('log 13', 'E.BD x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 14', 'T.D x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 15', 'E.D x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 16', 'E.AD x=K4/a4/b4 r=K4/a4/b4');
        Observer.Expect('log 17', 'ret r=//');
        Observer.Expect('log lines', '17');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log 13', 'ret r=//');
        Observer.Expect('log lines', '13');
        Observer.Expect('rows', 'K4/a4/b4/c4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecord_NewKeyAndSystemId_ReadsFetchedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S21_none_0
        Initialize();
        Run(Observer, 21, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '1');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecord_NewSystemId_ReadsFetchedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S22_none_0
        Initialize();
        Run(Observer, 22, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '1');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecord_ExistingKey_ReadsFetchedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S23_none_0
        Initialize();
        Run(Observer, 23, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'ret r=K4/a1/b1');
        Observer.Expect('log lines', '1');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecord_NewKeyThenOtherWrite_ReadsFetchedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S28_none_0
        Initialize();
        Run(Observer, 28, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'ret r=K9/a1/ob');
        Observer.Expect('log lines', '1');
        Observer.Expect('rows', 'K1/a1/ob/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecord_InsertThenOtherWrite_ReadsInsertedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S29_none_0
        Initialize();
        Run(Observer, 29, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 2', 'T.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 3', 'E.I x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 4', 'E.AI x=K9/a1/b1 r=K9/a1/b1');
        Observer.Expect('log 5', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('rows', 'K1/a1/ob/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;K9/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecord_InsertWithoutTriggersThenOtherWrite_ReadsInsertedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S30_none_0
        Initialize();
        Run(Observer, 30, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '1');
        Observer.Expect('rows', 'K1/a1/ob/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;K9/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecordNoTriggers_NewKeyAndSystemId_ReadsFetchedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S41_none_0
        Initialize();
        Run(Observer, 41, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '1');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Expect('plain rows', 'K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecordNoTriggers_NewSystemId_ReadsFetchedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S42_none_0
        Initialize();
        Run(Observer, 42, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'ret r=K1/a1/b1');
        Observer.Expect('log lines', '1');
        Observer.Expect('rows', 'K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Expect('plain rows', 'K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecordNoTriggers_InsertThenOtherWrite_ReadsInsertedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S49_none_0
        Initialize();
        Run(Observer, 49, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '1');
        Observer.Expect('rows', 'K1/a1/ob/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Expect('plain rows', 'K1/a1/ob;K2/a2/b2;K3/a3/b3;K4/a4/b4;K9/a1/b1;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainRecordNoTriggers_InsertWithoutTriggersThenOtherWrite_ReadsInsertedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell C_S50_none_0
        Initialize();
        Run(Observer, 50, '', 0);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'ret r=K9/a1/b1');
        Observer.Expect('log lines', '1');
        Observer.Expect('rows', 'K1/a1/ob/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;');
        Observer.Expect('plain rows', 'K1/a1/ob;K2/a2/b2;K3/a3/b3;K4/a4/b4;K9/a1/b1;');
        Observer.Verify();
    end;
}
