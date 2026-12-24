// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 85090-85095 (XRecActsLateObjects.al and this file).
// Probe (al-runner pull request 11106): xRec.Modify(true) in the Insert(true) triggers and the late delete triggers of a table
//   extension, and Clear of xRec by a procedure of the table, during Insert(true) of a new row, Delete(true) of one row and
//   DeleteAll(true) of two rows; asserterror on an Insert(true) statement of a taken key, table with only a primary key.
//   Rows K1 to K4 exist, all with A = 'a1'. Each test asserts the return, the error (first 70 characters, table name shortened
//   to "X Row"), every trigger's xRec and Rec in firing order and the stored rows. Observed in a standalone app on BC 28.5.
// Version difference: in the three DeleteAll tests with the table procedure's Clear, BC 27.5 keeps the caller's filter and
//   stops after K2 (K3 and K4 stay); BC 28.5 also deletes K3 and K4. Measured in a standalone app on BC 27.5.
// Already pinned elsewhere, so not repeated here:
//   - the same acts in OnBeforeDelete of an extension and in OnDelete of the table: XRecActsRowTests.al.
// Not measured: Modify and Rename as the caller's operation; more than one extension; temporary records.
// BC versions: 27, 28, 29

codeunit 85095 "LT XEL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Prepare(Setup: Integer; Site: Text; Act: Integer)
    var
        T: Record "LT XEL Row";
        P: Record "LT XEL Pk";
        Mode: Codeunit "LT XEL Mode";
        I: Integer;
    begin
        T.DeleteAll(false);
        P.DeleteAll(false);
        for I := 1 to 4 do begin
            T.K := 'K' + Format(I);
            T.A := 'a1';
            T.B := 'b' + Format(I);
            T.Insert(false);
        end;
        P.K := 'K1';
        P.Insert(false);
        Mode.Arm(Setup, Site, Act);
        Commit(); // Codeunit.Run with a return value needs no open write transaction
        ClearLastError();
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Setup: Integer; Site: Text; Act: Integer)
    var
        T: Record "LT XEL Row";
        Mode: Codeunit "LT XEL Mode";
        Ok: Boolean;
        Log: Text;
        Part: Text;
        Rest: Text;
        Rows: Text;
        I: Integer;
        At: Integer;
    begin
        Prepare(Setup, Site, Act);
        if Setup = 2 then
            Ok := Rows()
        else
            Ok := Codeunit.Run(Codeunit::"LT XEL Worker");
        Observer.Observe('run', Format(Ok));
        Observer.Observe('error code', GetLastErrorCode());
        ObserveError(Observer);
        Log := Mode.All();
        while StrPos(Log, '[') > 0 do begin
            At := StrPos(Log, '[');
            Rest += CopyStr(Log, 1, At - 1);
            Log := CopyStr(Log, At + 1);
            At := StrPos(Log, ']');
            Part := CopyStr(Log, 1, At - 1);
            Log := CopyStr(Log, At + 1);
            I += 1;
            Observer.Observe('log ' + Format(I), Part);
        end;
        Observer.Observe('log lines', Format(I));
        Observer.Observe('log rest', Rest + Log);
        if T.FindSet() then
            repeat
                Rows += T.K + '/' + T.B + ';';
            until T.Next() = 0;
        Observer.Observe('rows', Rows);
    end;

    local procedure ObserveError(var Observer: Codeunit "Probe Observer")
    var
        Msg: Text;
    begin
        Msg := GetLastErrorText();
        Msg := Msg.Replace('LT XEL Row', 'X Row');
        Observer.Observe('error', CopyStr(Msg, 1, 70));
    end;

    local procedure Rows(): Boolean
    var
        R: Record "LT XEL Row";
        Mode: Codeunit "LT XEL Mode";
    begin
        R.SetRange(K, 'K1', 'K2');
        R.DeleteAll(true);
        Mode.Put(' f=' + R.GetFilters());
        exit(true);
    end;

    [Test]
    procedure Insert_ExtBeforeInsert_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S4_EBI_7
        Run(Observer, 4, 'E.BI', 7);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K9''');
        Observer.Expect('log 1', 'E.BM x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log 2', 'T.M x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log lines', '2');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExtBeforeInsert_GetXRec_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S4_EBI_14
        Run(Observer, 4, 'E.BI', 14);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K9''');
        Observer.Expect('log 1', 'E.BM x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log 2', 'T.M x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log lines', '2');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExtBeforeInsert_GetOtherRow_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S4_EBI_15
        Run(Observer, 4, 'E.BI', 15);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BM x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 2', 'T.M x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 3', 'E.BI x=K4/a1/M r=K9/a9/b9');
        Observer.Expect('log 4', 'E.I x=K4/a1/M r=K9/a9/b9');
        Observer.Expect('log 5', 'E.AI x=K4/a1/M r=K9/a9/b9');
        Observer.Expect('log lines', '5');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/M;K9/b9;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExtOnInsert_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S4_EI_7
        Run(Observer, 4, 'E.I', 7);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K9''');
        Observer.Expect('log 1', 'E.BI x=K9/a9/b9 r=K9/a9/b9');
        Observer.Expect('log 2', 'E.BM x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log 3', 'T.M x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log lines', '3');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExtOnInsert_GetXRec_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S4_EI_14
        Run(Observer, 4, 'E.I', 14);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K9''');
        Observer.Expect('log 1', 'E.BI x=K9/a9/b9 r=K9/a9/b9');
        Observer.Expect('log 2', 'E.BM x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log 3', 'T.M x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log lines', '3');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExtOnInsert_GetOtherRow_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S4_EI_15
        Run(Observer, 4, 'E.I', 15);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a9/b9 r=K9/a9/b9');
        Observer.Expect('log 2', 'E.BM x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 3', 'T.M x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 4', 'E.I x=K4/a1/M r=K9/a9/b9');
        Observer.Expect('log 5', 'E.AI x=K4/a1/M r=K9/a9/b9');
        Observer.Expect('log lines', '5');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/M;K9/b9;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExtAfterInsert_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S4_EAI_7
        Run(Observer, 4, 'E.AI', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a9/b9 r=K9/a9/b9');
        Observer.Expect('log 2', 'E.I x=K9/a9/b9 r=K9/a9/b9');
        Observer.Expect('log 3', 'E.BM x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log 4', 'T.M x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log 5', 'E.AI x=K9/a9/M r=K9/a9/b9');
        Observer.Expect('log lines', '5');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;K9/M;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExtAfterInsert_GetXRec_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S4_EAI_14
        Run(Observer, 4, 'E.AI', 14);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a9/b9 r=K9/a9/b9');
        Observer.Expect('log 2', 'E.I x=K9/a9/b9 r=K9/a9/b9');
        Observer.Expect('log 3', 'E.BM x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log 4', 'T.M x=K9/a9/M r=K9/a9/M');
        Observer.Expect('log 5', 'E.AI x=K9/a9/M r=K9/a9/b9');
        Observer.Expect('log lines', '5');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;K9/M;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExtAfterInsert_GetOtherRow_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S4_EAI_15
        Run(Observer, 4, 'E.AI', 15);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BI x=K9/a9/b9 r=K9/a9/b9');
        Observer.Expect('log 2', 'E.I x=K9/a9/b9 r=K9/a9/b9');
        Observer.Expect('log 3', 'E.BM x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 4', 'T.M x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 5', 'E.AI x=K4/a1/M r=K9/a9/b9');
        Observer.Expect('log lines', '5');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/M;K9/b9;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtOnDelete_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_ED_7
        Run(Observer, 1, 'E.D', 7);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 4', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtOnDelete_GetXRec_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_ED_14
        Run(Observer, 1, 'E.D', 14);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordChanged');
        Observer.Expect('error', 'The changes to the X Row record cannot be saved because some informati');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 4', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log lines', '4');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtOnDelete_GetOtherRow_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_ED_15
        Run(Observer, 1, 'E.D', 15);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 3', 'T.M x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 4', 'E.D x=K4/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.AD x=K4/a1/M r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K2/b2;K3/b3;K4/M;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtAfterDelete_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EAD_7
        Run(Observer, 1, 'E.AD', 7);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 4', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log lines', '4');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtAfterDelete_GetXRec_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EAD_14
        Run(Observer, 1, 'E.AD', 14);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordNotFound');
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 4', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log lines', '4');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtAfterDelete_GetOtherRow_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EAD_15
        Run(Observer, 1, 'E.AD', 15);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.BM x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 4', 'T.M x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 5', 'E.AD x=K4/a1/M r=K1/a1/b1');
        Observer.Expect('log lines', '5');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K2/b2;K3/b3;K4/M;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtOnDelete_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_ED_7
        Run(Observer, 2, 'E.D', 7);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 3', 'T.M x=K1/a1/M r=K1/a1/M');
        Observer.Expect('log 4', 'E.D x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.AD x=K1/a1/M r=K1/a1/b1');
        Observer.Expect('log 6', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log lines', '8');
        Observer.Expect('log rest', ' f=K: K1..K2');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtOnDelete_GetOtherRow_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_ED_15
        Run(Observer, 2, 'E.D', 15);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.BM x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 3', 'T.M x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 4', 'E.D x=K4/a1/M r=K1/a1/b1');
        Observer.Expect('log 5', 'E.AD x=K4/a1/M r=K1/a1/b1');
        Observer.Expect('log 6', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log lines', '8');
        Observer.Expect('log rest', ' f=K: K1..K2');
        Observer.Expect('rows', 'K3/b3;K4/M;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtAfterDelete_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EAD_7
        Prepare(2, 'E.AD', 7);
        asserterror Rows();
        ObserveError(Observer);
        Observer.Expect('error', 'The X Row does not exist. Identification fields and values: K=''K1''');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtAfterDelete_GetOtherRow_ModifyTrueXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EAD_15
        Run(Observer, 2, 'E.AD', 15);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.BM x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 4', 'T.M x=K4/a1/M r=K4/a1/M');
        Observer.Expect('log 5', 'E.AD x=K4/a1/M r=K1/a1/b1');
        Observer.Expect('log 6', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 7', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 8', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log lines', '8');
        Observer.Expect('log rest', ' f=K: K1..K2');
        Observer.Expect('rows', 'K3/b3;K4/M;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtAfterDelete_TableProcedureClearsXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S1_EAD_16
        Run(Observer, 1, 'E.AD', 16);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log lines', '3');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtBeforeDelete_TableProcedureClearsXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EBD_16
        Run(Observer, 2, 'E.BD', 16);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=// r=K1/a1/b1');
        Observer.Expect('log 2', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 5', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
#if BC28PLUS
        Observer.Expect('log 7', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 8', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 9', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 10', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 11', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 12', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log lines', '12');
        Observer.Expect('log rest', ' f=K: K1..K2');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log lines', '6');
        Observer.Expect('log rest', ' f=K: K1..K2');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtOnDelete_TableProcedureClearsXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_ED_16
        Run(Observer, 2, 'E.D', 16);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.D x=// r=K1/a1/b1');
        Observer.Expect('log 3', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 5', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
#if BC28PLUS
        Observer.Expect('log 7', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 8', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 9', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 10', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 11', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 12', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log lines', '12');
        Observer.Expect('log rest', ' f=K: K1..K2');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log lines', '6');
        Observer.Expect('log rest', ' f=K: K1..K2');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ExtAfterDelete_TableProcedureClearsXRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell N_S2_EAD_16
        Run(Observer, 2, 'E.AD', 16);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', '');
        Observer.Expect('error', '');
        Observer.Expect('log 1', 'E.BD x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 2', 'E.D x=K1/a1/b1 r=K1/a1/b1');
        Observer.Expect('log 3', 'E.AD x=// r=K1/a1/b1');
        Observer.Expect('log 4', 'E.BD x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 5', 'E.D x=K2/a1/b2 r=K2/a1/b2');
        Observer.Expect('log 6', 'E.AD x=K2/a1/b2 r=K2/a1/b2');
#if BC28PLUS
        Observer.Expect('log 7', 'E.BD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 8', 'E.D x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 9', 'E.AD x=K3/a1/b3 r=K3/a1/b3');
        Observer.Expect('log 10', 'E.BD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 11', 'E.D x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log 12', 'E.AD x=K4/a1/b4 r=K4/a1/b4');
        Observer.Expect('log lines', '12');
        Observer.Expect('log rest', ' f=K: K1..K2');
        Observer.Expect('rows', '');
#else
        Observer.Expect('log lines', '6');
        Observer.Expect('log rest', ' f=K: K1..K2');
        Observer.Expect('rows', 'K3/b3;K4/b4;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AssertErrorInsert_TakenKey_PrimaryKeyOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell PkAssert
        Run(Observer, 5, '', 0);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'AssertError');
        Observer.Expect('error', 'An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('log lines', '0');
        Observer.Expect('log rest', '');
        Observer.Expect('rows', 'K1/b1;K2/b2;K3/b3;K4/b4;');
        Observer.Verify();
    end;
}
