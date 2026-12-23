// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 64910 and 85054-85056 (InsertDupKeyUniqueObjects.al and this file).
// Probe (al-runner pull request 11106): which duplicate error an Insert reports on a table with a secondary unique key when the
//   primary key, the secondary unique value and the SystemId may each be taken. The SystemId is assigned by the caller
//   (Insert(true, true)) or in OnInsert. Rows K1/U1 and K2/U2 exist. Guarded cells use the return value of Insert.
//   Each test asserts the return, the last error, what the variable holds afterwards and the stored rows. Error texts are
//   shortened: SYSID = the text names the System ID; KEY and UNI end with the last 31 characters of the text.
//   The AssertError_ cells put an Insert(true) with a taken key or SystemId last in an asserterror: in both forms the
//   asserterror sees no error and raises its own.
//   Observed in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 85056 "LT DKU Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Setup: Integer; K: Code[10]; U: Code[10]; Id: Code[10]; Guarded: Boolean)
    var
        Row: Record "LT DKU Row";
        Mode: Codeunit "LT DKU Mode";
        Worker: Codeunit "LT DKU Worker";
        Line: Text;
        Msg: Text;
        Rows: Text;
        I: Integer;
    begin
        Row.DeleteAll(false);
        for I := 1 to 2 do begin
            Row.K := 'K' + Format(I);
            Row.U := 'U' + Format(I);
            Row.A := 'old';
            Row.Insert(false);
        end;
        I := 0;
        Mode.Arm(Setup, K, U, Id, Guarded);
        Commit(); // Codeunit.Run with a return value needs no open write transaction
        ClearLastError();
        Observer.Observe('run', Format(Worker.Run()));
        Observer.Observe('error code', GetLastErrorCode());
        Msg := GetLastErrorText();
        // the texts carry a SystemId or a long field list: the tests assert which of the three it is
        if Msg.Contains('System ID=') then
            Msg := 'SYSID'
        else
            if Msg.Contains('already exists') then
                Msg := 'KEY ' + CopyStr(Msg, StrLen(Msg) - 30)
            else
                if Msg.Contains('unique index') then
                    Msg := 'UNI ' + CopyStr(Msg, StrLen(Msg) - 30);
        Observer.Observe('error', CopyStr(Msg, 1, 70));
        foreach Line in Mode.Entries() do begin
            I += 1;
            Observer.Observe('log ' + Format(I), Line);
        end;
        Observer.Observe('log lines', Format(I));
        if Row.FindSet() then
            repeat
                Rows += Row.K + '/' + Row.U + '/' + Row.A + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueFree_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U9_IdK1
        Run(Observer, 30, 'K1', 'U9', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueFree_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U9_IdK1_G
        Run(Observer, 30, 'K1', 'U9', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueFree_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U9_IdK2
        Run(Observer, 30, 'K1', 'U9', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueFree_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U9_IdK2_G
        Run(Observer, 30, 'K1', 'U9', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueOfK1_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U1_IdK1
        Run(Observer, 30, 'K1', 'U1', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueOfK1_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U1_IdK1_G
        Run(Observer, 30, 'K1', 'U1', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueOfK1_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U1_IdK2
        Run(Observer, 30, 'K1', 'U1', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueOfK1_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U1_IdK2_G
        Run(Observer, 30, 'K1', 'U1', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueOfK2_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U2_IdK1
        Run(Observer, 30, 'K1', 'U2', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueOfK2_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U2_IdK1_G
        Run(Observer, 30, 'K1', 'U2', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueOfK2_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U2_IdK2
        Run(Observer, 30, 'K1', 'U2', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyTaken_UniqueOfK2_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K1_U2_IdK2_G
        Run(Observer, 30, 'K1', 'U2', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueFree_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U9_IdK1
        Run(Observer, 30, 'K9', 'U9', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'SYSID');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueFree_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U9_IdK1_G
        Run(Observer, 30, 'K9', 'U9', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueFree_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U9_IdK2
        Run(Observer, 30, 'K9', 'U9', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'SYSID');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueFree_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U9_IdK2_G
        Run(Observer, 30, 'K9', 'U9', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueOfK1_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U1_IdK1
        Run(Observer, 30, 'K9', 'U1', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'UNI or the following fields: U=''U1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueOfK1_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U1_IdK1_G
        Run(Observer, 30, 'K9', 'U1', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueOfK1_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U1_IdK2
        Run(Observer, 30, 'K9', 'U1', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'UNI or the following fields: U=''U1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueOfK1_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U1_IdK2_G
        Run(Observer, 30, 'K9', 'U1', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueOfK2_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U2_IdK1
        Run(Observer, 30, 'K9', 'U2', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'UNI or the following fields: U=''U2''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueOfK2_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U2_IdK1_G
        Run(Observer, 30, 'K9', 'U2', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueOfK2_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U2_IdK2
        Run(Observer, 30, 'K9', 'U2', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'UNI or the following fields: U=''U2''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdAssigned_KeyFree_UniqueOfK2_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Given_K9_U2_IdK2_G
        Run(Observer, 30, 'K9', 'U2', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueFree_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U9_IdK1
        Run(Observer, 31, 'K1', 'U9', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueFree_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U9_IdK1_G
        Run(Observer, 31, 'K1', 'U9', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueFree_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U9_IdK2
        Run(Observer, 31, 'K1', 'U9', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueFree_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U9_IdK2_G
        Run(Observer, 31, 'K1', 'U9', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueOfK1_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U1_IdK1
        Run(Observer, 31, 'K1', 'U1', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueOfK1_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U1_IdK1_G
        Run(Observer, 31, 'K1', 'U1', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueOfK1_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U1_IdK2
        Run(Observer, 31, 'K1', 'U1', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueOfK1_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U1_IdK2_G
        Run(Observer, 31, 'K1', 'U1', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueOfK2_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U2_IdK1
        Run(Observer, 31, 'K1', 'U2', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueOfK2_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U2_IdK1_G
        Run(Observer, 31, 'K1', 'U2', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueOfK2_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U2_IdK2
        Run(Observer, 31, 'K1', 'U2', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'KEY ation fields and values: K=''K1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyTaken_UniqueOfK2_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K1_U2_IdK2_G
        Run(Observer, 31, 'K1', 'U2', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueFree_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U9_IdK1
        Run(Observer, 31, 'K9', 'U9', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'SYSID');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueFree_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U9_IdK1_G
        Run(Observer, 31, 'K9', 'U9', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueFree_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U9_IdK2
        Run(Observer, 31, 'K9', 'U9', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'SYSID');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueFree_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U9_IdK2_G
        Run(Observer, 31, 'K9', 'U9', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueOfK1_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U1_IdK1
        Run(Observer, 31, 'K9', 'U1', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'UNI or the following fields: U=''U1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueOfK1_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U1_IdK1_G
        Run(Observer, 31, 'K9', 'U1', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueOfK1_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U1_IdK2
        Run(Observer, 31, 'K9', 'U1', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'UNI or the following fields: U=''U1''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueOfK1_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U1_IdK2_G
        Run(Observer, 31, 'K9', 'U1', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueOfK2_IdK1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U2_IdK1
        Run(Observer, 31, 'K9', 'U2', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'UNI or the following fields: U=''U2''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueOfK2_IdK1_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U2_IdK1_G
        Run(Observer, 31, 'K9', 'U2', 'K1', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueOfK2_IdK2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U2_IdK2
        Run(Observer, 31, 'K9', 'U2', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'UNI or the following fields: U=''U2''');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdFromOnInsert_KeyFree_UniqueOfK2_IdK2_Guarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell U_Trig_K9_U2_IdK2_G
        Run(Observer, 31, 'K9', 'U2', 'K2', true);
        Observer.Expect('run', 'Yes');
        Observer.Expect('error code', 'DB:RecordExists');
        Observer.Expect('error', 'Error code: 85132273');
        Observer.Expect('log 1', 'ins=No');
        Observer.Expect('log 2', 'same1=No');
        Observer.Expect('log 3', 'same2=No');
        Observer.Expect('log lines', '3');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure AssertError_Statement_KeyTaken()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell A_S_Key
        Run(Observer, 32, 'K1', 'U9', '', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'AssertError');
        Observer.Expect('error', 'An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure AssertError_Statement_SystemIdFromOnInsertTaken()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell A_S_Id_Set
        Run(Observer, 34, 'K9', 'U9', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'AssertError');
        Observer.Expect('error', 'An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure AssertError_Statement_KeyAndSystemIdFromOnInsertTaken()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell A_S_KeyId_Set
        Run(Observer, 34, 'K1', 'U9', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'AssertError');
        Observer.Expect('error', 'An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure AssertError_Statement_OnInsertMakesRecAStoredRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell A_S_KeyId_GetMod
        Run(Observer, 36, 'K9', 'U9', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'AssertError');
        Observer.Expect('error', 'An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure AssertError_AnswerUsed_KeyTaken()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell A_R_Key
        Run(Observer, 33, 'K1', 'U9', '', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'AssertError');
        Observer.Expect('error', 'An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure AssertError_AnswerUsed_SystemIdFromOnInsertTaken()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell A_R_Id_Set
        Run(Observer, 35, 'K9', 'U9', 'K2', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'AssertError');
        Observer.Expect('error', 'An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure AssertError_AnswerUsed_KeyAndSystemIdFromOnInsertTaken()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell A_R_KeyId_Set
        Run(Observer, 35, 'K1', 'U9', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'AssertError');
        Observer.Expect('error', 'An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;

    [Test]
    procedure AssertError_AnswerUsed_OnInsertMakesRecAStoredRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // cell A_R_KeyId_GetMod
        Run(Observer, 37, 'K9', 'U9', 'K1', false);
        Observer.Expect('run', 'No');
        Observer.Expect('error code', 'AssertError');
        Observer.Expect('error', 'An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('log lines', '0');
        Observer.Expect('rows', 'K1/U1/old;K2/U2/old;');
        Observer.Verify();
    end;
}
