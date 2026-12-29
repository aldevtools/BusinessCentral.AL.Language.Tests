// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/CtxXaCompanyOpenTxn.al (tables 86690 - 86695, codeunits 86690 - 86693).
// Probe: al-runner pull request 11055. One cell is one new session. Its company-open subscribers run a program of calls: XApp A's subscriber first,
//   then this app's, on OnCompanyOpen and OnCompanyOpenCompleted of "Company Triggers". The observation is the log of every call with its result
//   (T = CurrentTransactionType, W = IsInWriteTransaction, TXx = set a transaction type), the log of a session the program started (CHILD) and the
//   rows left in "LT CTX Insert". The operations are the cases of TryOp in CtxXaCompanyOpenTxn.al.
// Cell names: Set_ type sets in sequence; Later_/Compl_ a set in XApp A or an earlier event, seen by a later subscriber; Same_ in one subscriber;
//   Lock_ which calls lock; Read_ which plain reads count; Session_ StartSession from a subscriber. _U and _B name the type set last.
// How the subscribers stay silent for all other tests: see CtxXaCompanyOpenTxn.al. The test disarms after each session.
// Data cache: whether a plain Count, FindFirst, FindLast, CalcFields or foreach reaches SQL depends on the server's data cache, so the Read_ cells
//   of these calls depend on the order of the tests in this codeunit. They were measured in this order on a freshly started server.
// BC result: measured on BC 28.5, one Expect per cell.
// BC 28 and later only: every cell starts a session, which needs TestIsolation = Disabled. BC 27 has no TestRunnerHub, so its legs run every codeunit
//   under "Test Runner - Isol. Codeunit" (130450), which refuses StartSession (TestStartSessionNotAllowed, pinned by RQ_D03's #else branch in
//   testing/requiredtestisolation/RqIsolationModes.al; al-language run in the CI of pull request 2510 raised it in all 222 cells on 27.5).
#if BC28PLUS
codeunit 70244 "LT CTX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Cell(Name: Text; AO: Text; BO: Text; AC: Text; BC: Text; Child: Text)
    var
        Cfg: Record "LT CTX Arm";
        R: Record "LT CTX Result";
        Ins: Record "LT CTX Insert";
        Rd: Record "LT CTX Read";
        Id: Integer;
        I: Integer;
        Val: Text;
    begin
        Cfg.DeleteAll();
        R.DeleteAll();
        Ins.DeleteAll();
        if Rd.IsEmpty() then begin
            Rd.PK := 1;
            Rd.Insert();
        end;
        Cfg.AO := CopyStr(AO, 1, 250);
        Cfg.BO := CopyStr(BO, 1, 250);
        Cfg.AC := CopyStr(AC, 1, 250);
        Cfg.BC := CopyStr(BC, 1, 250);
        Cfg.Child := CopyStr(Child, 1, 250);
        Cfg.Insert();
        Commit();
        ClearLastError();
        if not StartSession(Id, Codeunit::"LT CTX XA Ran") then begin
            if Cfg.Get() then begin
                Cfg.Delete();
                Commit();
            end;
            Observer.Observe(Name, 'StartSession false ' + GetLastErrorText());
            exit;
        end;
        while Session.IsSessionActive(Id) and (I < 150) do begin
            Sleep(200);
            I += 1;
        end;
        if Cfg.Get() then begin
            Cfg.Delete();
            Commit();
        end;
        SelectLatestVersion();
        I := 0;
        if Child <> '' then
            while (not R.Get('CHILD')) and (I < 100) do begin
                Sleep(200);
                SelectLatestVersion();
                I += 1;
            end;
        if R.Get('RES') then
            Val := R.Val
        else
            Val := 'no result';
        if R.Get('CHILD') then
            Val += ' || ' + R.Val;
        Observer.Observe(Name, Val + ' || rows=' + Format(Ins.Count()));
    end;

    [Test]
    procedure Set_BNU()
    begin
        Cell('Set_BNU', '', 'TXB,T,TXN,T,TXU,T', '', '', '');
        Observer.Expect('Set_BNU', 'B.OPEN: TXB=ok T=Browse TXN=ok T=UpdateNoLocks TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Set_BSRN()
    begin
        Cell('Set_BSRN', '', 'TXB,TXS,T,TXR,T,TXN,T', '', '', '');
        Observer.Expect('Set_BSRN', 'B.OPEN: TXB=ok TXS=ok T=Snapshot TXR=ok T=Report TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Set_UNB()
    begin
        Cell('Set_UNB', '', 'TXU,T,TXN,T,TXB,T', '', '', '');
        Observer.Expect('Set_UNB', 'B.OPEN: TXU=ok T=Update TXN=ok T=UpdateNoLocks TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Set_SN()
    begin
        Cell('Set_SN', '', 'TXS,T,TXN,T', '', '', '');
        Observer.Expect('Set_SN', 'B.OPEN: TXS=ok T=Snapshot TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Set_RU()
    begin
        Cell('Set_RU', '', 'TXR,T,TXU,T', '', '', '');
        Observer.Expect('Set_RU', 'B.OPEN: TXR=ok T=Report TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Set_Read_BNU()
    begin
        Cell('Set_Read_BNU', 'FINDSET', 'TXB,T,TXN,T,TXU,T', '', '', '');
        Observer.Expect('Set_Read_BNU', 'A.OPEN: FINDSET=true; B.OPEN: TXB=ok T=UpdateNoLocks TXN=ok T=UpdateNoLocks TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Set_Read_BS()
    begin
        Cell('Set_Read_BS', 'FINDSET', 'TXB,T,TXS,T', '', '', '');
        Observer.Expect('Set_Read_BS', 'A.OPEN: FINDSET=true; B.OPEN: TXB=ok T=UpdateNoLocks TXS=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Set_Read_UN()
    begin
        Cell('Set_Read_UN', 'FINDSET', 'TXU,T,TXN,T', '', '', '');
        Observer.Expect('Set_Read_UN', 'A.OPEN: FINDSET=true; B.OPEN: TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Set_Read_SN()
    begin
        Cell('Set_Read_SN', 'FINDSET', 'TXS,T,TXN,T', '', '', '');
        Observer.Expect('Set_Read_SN', 'A.OPEN: FINDSET=true; B.OPEN: TXS=E:DB:CannotChangeTransactionType T=UpdateNoLocks TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Set_Read_RN()
    begin
        Cell('Set_Read_RN', 'FINDSET', 'TXR,T,TXN,T', '', '', '');
        Observer.Expect('Set_Read_RN', 'A.OPEN: FINDSET=true; B.OPEN: TXR=ok T=UpdateNoLocks TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_B_NU()
    begin
        Cell('Later_B_NU', 'TXB', 'T,TXN,T,TXU,T', '', '', '');
        Observer.Expect('Later_B_NU', 'A.OPEN: TXB=ok; B.OPEN: T=Browse TXN=ok T=UpdateNoLocks TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_BRead_N()
    begin
        Cell('Later_BRead_N', 'TXB,FINDSET,W', 'T,W,TXN,T', '', '', '');
        Observer.Expect('Later_BRead_N', 'A.OPEN: TXB=ok FINDSET=true W=false; B.OPEN: T=Browse W=false TXN=E:DB:CannotChangeTransactionType T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_BRead_U()
    begin
        Cell('Later_BRead_U', 'TXB,FINDSET', 'T,TXU,T', '', '', '');
        Observer.Expect('Later_BRead_U', 'A.OPEN: TXB=ok FINDSET=true; B.OPEN: T=Browse TXU=E:DB:CannotChangeTransactionType T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_BRead_N()
    begin
        Cell('Same_BRead_N', '', 'TXB,FINDSET,T,W,TXN,T', '', '', '');
        Observer.Expect('Same_BRead_N', 'B.OPEN: TXB=ok FINDSET=true T=Browse W=false TXN=E:DB:CannotChangeTransactionType T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_BRead_U()
    begin
        Cell('Same_BRead_U', '', 'TXB,FINDSET,TXU,T', '', '', '');
        Observer.Expect('Same_BRead_U', 'B.OPEN: TXB=ok FINDSET=true TXU=E:DB:CannotChangeTransactionType T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_BGet_N()
    begin
        Cell('Same_BGet_N', '', 'TXB,GET,T,W,TXN,T', '', '', '');
        Observer.Expect('Same_BGet_N', 'B.OPEN: TXB=ok GET=true T=Browse W=false TXN=E:DB:CannotChangeTransactionType T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Compl_B_NU()
    begin
        Cell('Compl_B_NU', 'TXB', '', '', 'T,TXN,T,TXU,T', '');
        Observer.Expect('Compl_B_NU', 'A.OPEN: TXB=ok; B.COMPL: T=UpdateNoLocks TXN=ok T=UpdateNoLocks TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Compl_BRead_N()
    begin
        Cell('Compl_BRead_N', 'TXB,FINDSET', '', '', 'T,W,TXN,T', '');
        Observer.Expect('Compl_BRead_N', 'A.OPEN: TXB=ok FINDSET=true; B.COMPL: T=UpdateNoLocks W=false TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplSame_BRead_NU()
    begin
        Cell('ComplSame_BRead_NU', '', '', '', 'TXB,FINDSET,T,W,TXN,T,TXU,T', '');
        Observer.Expect('ComplSame_BRead_NU', 'B.COMPL: TXB=ok FINDSET=true T=Browse W=false TXN=E:DB:CannotChangeTransactionType T=Browse TXU=E:DB:CannotChangeTransactionType T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplLater_BRead_N()
    begin
        Cell('ComplLater_BRead_N', '', '', 'TXB,FINDSET', 'T,W,TXN,T', '');
        Observer.Expect('ComplLater_BRead_N', 'A.COMPL: TXB=ok FINDSET=true; B.COMPL: T=UpdateNoLocks W=false TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_U_NB()
    begin
        Cell('Later_U_NB', 'TXU', 'T,TXN,T,TXB,T', '', '', '');
        Observer.Expect('Later_U_NB', 'A.OPEN: TXU=ok; B.OPEN: T=Update TXN=ok T=UpdateNoLocks TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_URead_N()
    begin
        Cell('Later_URead_N', 'TXU,FINDSET,W', 'T,W,TXN,T', '', '', '');
        Observer.Expect('Later_URead_N', 'A.OPEN: TXU=ok FINDSET=true W=false; B.OPEN: T=Update W=false TXN=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_URead_B()
    begin
        Cell('Later_URead_B', 'TXU,FINDSET', 'T,TXB,T', '', '', '');
        Observer.Expect('Later_URead_B', 'A.OPEN: TXU=ok FINDSET=true; B.OPEN: T=Update TXB=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_URead_N()
    begin
        Cell('Same_URead_N', '', 'TXU,FINDSET,T,W,TXN,T', '', '', '');
        Observer.Expect('Same_URead_N', 'B.OPEN: TXU=ok FINDSET=true T=Update W=false TXN=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_URead_B()
    begin
        Cell('Same_URead_B', '', 'TXU,FINDSET,TXB,T', '', '', '');
        Observer.Expect('Same_URead_B', 'B.OPEN: TXU=ok FINDSET=true TXB=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_UGet_N()
    begin
        Cell('Same_UGet_N', '', 'TXU,GET,T,W,TXN,T', '', '', '');
        Observer.Expect('Same_UGet_N', 'B.OPEN: TXU=ok GET=true T=Update W=false TXN=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Compl_U_NB()
    begin
        Cell('Compl_U_NB', 'TXU', '', '', 'T,TXN,T,TXB,T', '');
        Observer.Expect('Compl_U_NB', 'A.OPEN: TXU=ok; B.COMPL: T=UpdateNoLocks TXN=ok T=UpdateNoLocks TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Compl_URead_N()
    begin
        Cell('Compl_URead_N', 'TXU,FINDSET', '', '', 'T,W,TXN,T', '');
        Observer.Expect('Compl_URead_N', 'A.OPEN: TXU=ok FINDSET=true; B.COMPL: T=UpdateNoLocks W=false TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplSame_URead_NB()
    begin
        Cell('ComplSame_URead_NB', '', '', '', 'TXU,FINDSET,T,W,TXN,T,TXB,T', '');
        Observer.Expect('ComplSame_URead_NB', 'B.COMPL: TXU=ok FINDSET=true T=Update W=false TXN=ok T=Update TXB=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplLater_URead_N()
    begin
        Cell('ComplLater_URead_N', '', '', 'TXU,FINDSET', 'T,W,TXN,T', '');
        Observer.Expect('ComplLater_URead_N', 'A.COMPL: TXU=ok FINDSET=true; B.COMPL: T=UpdateNoLocks W=false TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_S_NU()
    begin
        Cell('Later_S_NU', 'TXS', 'T,TXN,T,TXU,T', '', '', '');
        Observer.Expect('Later_S_NU', 'A.OPEN: TXS=ok; B.OPEN: T=Snapshot TXN=ok T=UpdateNoLocks TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_SRead_N()
    begin
        Cell('Later_SRead_N', 'TXS,FINDSET,W', 'T,W,TXN,T', '', '', '');
        Observer.Expect('Later_SRead_N', 'A.OPEN: TXS=ok FINDSET=true W=false; B.OPEN: T=Snapshot W=false TXN=E:DB:CannotChangeTransactionType T=Snapshot; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_SRead_U()
    begin
        Cell('Later_SRead_U', 'TXS,FINDSET', 'T,TXU,T', '', '', '');
        Observer.Expect('Later_SRead_U', 'A.OPEN: TXS=ok FINDSET=true; B.OPEN: T=Snapshot TXU=E:DB:CannotChangeTransactionType T=Snapshot; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_SRead_N()
    begin
        Cell('Same_SRead_N', '', 'TXS,FINDSET,T,W,TXN,T', '', '', '');
        Observer.Expect('Same_SRead_N', 'B.OPEN: TXS=ok FINDSET=true T=Snapshot W=false TXN=E:DB:CannotChangeTransactionType T=Snapshot; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_SRead_U()
    begin
        Cell('Same_SRead_U', '', 'TXS,FINDSET,TXU,T', '', '', '');
        Observer.Expect('Same_SRead_U', 'B.OPEN: TXS=ok FINDSET=true TXU=E:DB:CannotChangeTransactionType T=Snapshot; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_SGet_N()
    begin
        Cell('Same_SGet_N', '', 'TXS,GET,T,W,TXN,T', '', '', '');
        Observer.Expect('Same_SGet_N', 'B.OPEN: TXS=ok GET=true T=Snapshot W=false TXN=E:DB:CannotChangeTransactionType T=Snapshot; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Compl_S_NU()
    begin
        Cell('Compl_S_NU', 'TXS', '', '', 'T,TXN,T,TXU,T', '');
        Observer.Expect('Compl_S_NU', 'A.OPEN: TXS=ok; B.COMPL: T=UpdateNoLocks TXN=ok T=UpdateNoLocks TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Compl_SRead_N()
    begin
        Cell('Compl_SRead_N', 'TXS,FINDSET', '', '', 'T,W,TXN,T', '');
        Observer.Expect('Compl_SRead_N', 'A.OPEN: TXS=ok FINDSET=true; B.COMPL: T=UpdateNoLocks W=false TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplSame_SRead_NU()
    begin
        Cell('ComplSame_SRead_NU', '', '', '', 'TXS,FINDSET,T,W,TXN,T,TXU,T', '');
        Observer.Expect('ComplSame_SRead_NU', 'B.COMPL: TXS=ok FINDSET=true T=Snapshot W=false TXN=E:DB:CannotChangeTransactionType T=Snapshot TXU=E:DB:CannotChangeTransactionType T=Snapshot; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplLater_SRead_N()
    begin
        Cell('ComplLater_SRead_N', '', '', 'TXS,FINDSET', 'T,W,TXN,T', '');
        Observer.Expect('ComplLater_SRead_N', 'A.COMPL: TXS=ok FINDSET=true; B.COMPL: T=UpdateNoLocks W=false TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_R_NU()
    begin
        Cell('Later_R_NU', 'TXR', 'T,TXN,T,TXU,T', '', '', '');
        Observer.Expect('Later_R_NU', 'A.OPEN: TXR=ok; B.OPEN: T=Report TXN=ok T=UpdateNoLocks TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_RRead_N()
    begin
        Cell('Later_RRead_N', 'TXR,FINDSET,W', 'T,W,TXN,T', '', '', '');
        Observer.Expect('Later_RRead_N', 'A.OPEN: TXR=ok FINDSET=true W=false; B.OPEN: T=Report W=false TXN=E:DB:CannotChangeTransactionType T=Report; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_RRead_U()
    begin
        Cell('Later_RRead_U', 'TXR,FINDSET', 'T,TXU,T', '', '', '');
        Observer.Expect('Later_RRead_U', 'A.OPEN: TXR=ok FINDSET=true; B.OPEN: T=Report TXU=E:DB:CannotChangeTransactionType T=Report; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_RRead_N()
    begin
        Cell('Same_RRead_N', '', 'TXR,FINDSET,T,W,TXN,T', '', '', '');
        Observer.Expect('Same_RRead_N', 'B.OPEN: TXR=ok FINDSET=true T=Report W=false TXN=E:DB:CannotChangeTransactionType T=Report; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_RRead_U()
    begin
        Cell('Same_RRead_U', '', 'TXR,FINDSET,TXU,T', '', '', '');
        Observer.Expect('Same_RRead_U', 'B.OPEN: TXR=ok FINDSET=true TXU=E:DB:CannotChangeTransactionType T=Report; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_RGet_N()
    begin
        Cell('Same_RGet_N', '', 'TXR,GET,T,W,TXN,T', '', '', '');
        Observer.Expect('Same_RGet_N', 'B.OPEN: TXR=ok GET=true T=Report W=false TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Compl_R_NU()
    begin
        Cell('Compl_R_NU', 'TXR', '', '', 'T,TXN,T,TXU,T', '');
        Observer.Expect('Compl_R_NU', 'A.OPEN: TXR=ok; B.COMPL: T=UpdateNoLocks TXN=ok T=UpdateNoLocks TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Compl_RRead_N()
    begin
        Cell('Compl_RRead_N', 'TXR,FINDSET', '', '', 'T,W,TXN,T', '');
        Observer.Expect('Compl_RRead_N', 'A.OPEN: TXR=ok FINDSET=true; B.COMPL: T=UpdateNoLocks W=false TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplSame_RRead_NU()
    begin
        Cell('ComplSame_RRead_NU', '', '', '', 'TXR,FINDSET,T,W,TXN,T,TXU,T', '');
        Observer.Expect('ComplSame_RRead_NU', 'B.COMPL: TXR=ok FINDSET=true T=Report W=false TXN=E:DB:CannotChangeTransactionType T=Report TXU=E:DB:CannotChangeTransactionType T=Report; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplLater_RRead_N()
    begin
        Cell('ComplLater_RRead_N', '', '', 'TXR,FINDSET', 'T,W,TXN,T', '');
        Observer.Expect('ComplLater_RRead_N', 'A.COMPL: TXR=ok FINDSET=true; B.COMPL: T=UpdateNoLocks W=false TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Later_ReadB_N()
    begin
        Cell('Later_ReadB_N', 'FINDSET,TXB', 'T,TXN,T', '', '', '');
        Observer.Expect('Later_ReadB_N', 'A.OPEN: FINDSET=true TXB=ok; B.OPEN: T=UpdateNoLocks TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Compl_ReadThenB_N()
    begin
        Cell('Compl_ReadThenB_N', 'FINDSET', 'TXB', 'T', 'T,TXN,T', '');
        Observer.Expect('Compl_ReadThenB_N', 'A.OPEN: FINDSET=true; B.OPEN: TXB=ok; A.COMPL: T=UpdateNoLocks; B.COMPL: T=UpdateNoLocks TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplSame_BNU()
    begin
        Cell('ComplSame_BNU', '', '', '', 'TXB,T,TXN,T,TXU,T', '');
        Observer.Expect('ComplSame_BNU', 'B.COMPL: TXB=ok T=Browse TXN=ok T=UpdateNoLocks TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplSame_ReadBNU()
    begin
        Cell('ComplSame_ReadBNU', '', '', '', 'FINDSET,TXB,T,TXN,T,TXU,T', '');
        Observer.Expect('ComplSame_ReadBNU', 'B.COMPL: FINDSET=true TXB=ok T=UpdateNoLocks TXN=ok T=UpdateNoLocks TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ComplLater_Read_BN()
    begin
        Cell('ComplLater_Read_BN', '', '', 'FINDSET', 'TXB,T,TXN,T', '');
        Observer.Expect('ComplLater_Read_BN', 'A.COMPL: FINDSET=true; B.COMPL: TXB=ok T=Browse TXN=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Same_U_Insert_NB()
    begin
        Cell('Same_U_Insert_NB', '', 'TXU,INSERT,W,TXN,T,TXB,T', '', '', '');
        Observer.Expect('Same_U_Insert_NB', 'B.OPEN: TXU=ok INSERT=done W=true TXN=ok T=Update TXB=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=1');
        Observer.Verify();
    end;

    [Test]
    procedure Same_Insert_NUB()
    begin
        Cell('Same_Insert_NUB', '', 'INSERT,W,TXN,T,TXU,T,TXB,T', '', '', '');
        Observer.Expect('Same_Insert_NUB', 'B.OPEN: INSERT=done W=true TXN=ok T=UpdateNoLocks TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=1');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULFINDFIRST_U()
    begin
        Cell('Lock_ULFINDFIRST_U', 'UL.FINDFIRST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_ULFINDFIRST_U', 'A.OPEN: UL.FINDFIRST=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULFINDFIRST_B()
    begin
        Cell('Lock_ULFINDFIRST_B', 'UL.FINDFIRST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_ULFINDFIRST_B', 'A.OPEN: UL.FINDFIRST=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULFINDLAST_U()
    begin
        Cell('Lock_ULFINDLAST_U', 'UL.FINDLAST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_ULFINDLAST_U', 'A.OPEN: UL.FINDLAST=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULFINDLAST_B()
    begin
        Cell('Lock_ULFINDLAST_B', 'UL.FINDLAST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_ULFINDLAST_B', 'A.OPEN: UL.FINDLAST=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULFIND_U()
    begin
        Cell('Lock_ULFIND_U', 'UL.FIND,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_ULFIND_U', 'A.OPEN: UL.FIND=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULFIND_B()
    begin
        Cell('Lock_ULFIND_B', 'UL.FIND,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_ULFIND_B', 'A.OPEN: UL.FIND=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULGET_U()
    begin
        Cell('Lock_ULGET_U', 'UL.GET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_ULGET_U', 'A.OPEN: UL.GET=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULGET_B()
    begin
        Cell('Lock_ULGET_B', 'UL.GET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_ULGET_B', 'A.OPEN: UL.GET=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULFINDSET_U()
    begin
        Cell('Lock_ULFINDSET_U', 'UL.FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_ULFINDSET_U', 'A.OPEN: UL.FINDSET=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULFINDSET_B()
    begin
        Cell('Lock_ULFINDSET_B', 'UL.FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_ULFINDSET_B', 'A.OPEN: UL.FINDSET=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULISEMPTY_U()
    begin
        Cell('Lock_ULISEMPTY_U', 'UL.ISEMPTY,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_ULISEMPTY_U', 'A.OPEN: UL.ISEMPTY=false W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULISEMPTY_B()
    begin
        Cell('Lock_ULISEMPTY_B', 'UL.ISEMPTY,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_ULISEMPTY_B', 'A.OPEN: UL.ISEMPTY=false W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULCOUNT_U()
    begin
        Cell('Lock_ULCOUNT_U', 'UL.COUNT,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_ULCOUNT_U', 'A.OPEN: UL.COUNT=1 W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULCOUNT_B()
    begin
        Cell('Lock_ULCOUNT_B', 'UL.COUNT,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_ULCOUNT_B', 'A.OPEN: UL.COUNT=1 W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULCALC_U()
    begin
        Cell('Lock_ULCALC_U', 'UL.CALC,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_ULCALC_U', 'A.OPEN: UL.CALC=0 W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULCALC_B()
    begin
        Cell('Lock_ULCALC_B', 'UL.CALC,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_ULCALC_B', 'A.OPEN: UL.CALC=0 W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULNONE_U()
    begin
        Cell('Lock_ULNONE_U', 'UL.NONE,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_ULNONE_U', 'A.OPEN: UL.NONE=set W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_ULNONE_B()
    begin
        Cell('Lock_ULNONE_B', 'UL.NONE,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_ULNONE_B', 'A.OPEN: UL.NONE=set W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULFINDFIRST_U()
    begin
        Cell('Lock_FULFINDFIRST_U', 'F:UL.FINDFIRST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FULFINDFIRST_U', 'A.OPEN: F:UL.FINDFIRST=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULFINDFIRST_B()
    begin
        Cell('Lock_FULFINDFIRST_B', 'F:UL.FINDFIRST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FULFINDFIRST_B', 'A.OPEN: F:UL.FINDFIRST=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULFINDLAST_U()
    begin
        Cell('Lock_FULFINDLAST_U', 'F:UL.FINDLAST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FULFINDLAST_U', 'A.OPEN: F:UL.FINDLAST=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULFINDLAST_B()
    begin
        Cell('Lock_FULFINDLAST_B', 'F:UL.FINDLAST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FULFINDLAST_B', 'A.OPEN: F:UL.FINDLAST=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULFIND_U()
    begin
        Cell('Lock_FULFIND_U', 'F:UL.FIND,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FULFIND_U', 'A.OPEN: F:UL.FIND=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULFIND_B()
    begin
        Cell('Lock_FULFIND_B', 'F:UL.FIND,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FULFIND_B', 'A.OPEN: F:UL.FIND=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULGET_U()
    begin
        Cell('Lock_FULGET_U', 'F:UL.GET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FULGET_U', 'A.OPEN: F:UL.GET=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULGET_B()
    begin
        Cell('Lock_FULGET_B', 'F:UL.GET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FULGET_B', 'A.OPEN: F:UL.GET=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULFINDSET_U()
    begin
        Cell('Lock_FULFINDSET_U', 'F:UL.FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FULFINDSET_U', 'A.OPEN: F:UL.FINDSET=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULFINDSET_B()
    begin
        Cell('Lock_FULFINDSET_B', 'F:UL.FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FULFINDSET_B', 'A.OPEN: F:UL.FINDSET=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULISEMPTY_U()
    begin
        Cell('Lock_FULISEMPTY_U', 'F:UL.ISEMPTY,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FULISEMPTY_U', 'A.OPEN: F:UL.ISEMPTY=false W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULISEMPTY_B()
    begin
        Cell('Lock_FULISEMPTY_B', 'F:UL.ISEMPTY,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FULISEMPTY_B', 'A.OPEN: F:UL.ISEMPTY=false W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULCOUNT_U()
    begin
        Cell('Lock_FULCOUNT_U', 'F:UL.COUNT,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FULCOUNT_U', 'A.OPEN: F:UL.COUNT=1 W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULCOUNT_B()
    begin
        Cell('Lock_FULCOUNT_B', 'F:UL.COUNT,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FULCOUNT_B', 'A.OPEN: F:UL.COUNT=1 W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULNONE_U()
    begin
        Cell('Lock_FULNONE_U', 'F:UL.NONE,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FULNONE_U', 'A.OPEN: F:UL.NONE=set W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FULNONE_B()
    begin
        Cell('Lock_FULNONE_B', 'F:UL.NONE,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FULNONE_B', 'A.OPEN: F:UL.NONE=set W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_MULFINDSET_U()
    begin
        Cell('Lock_MULFINDSET_U', 'M:UL.FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_MULFINDSET_U', 'A.OPEN: M:UL.FINDSET=false W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_MULFINDSET_B()
    begin
        Cell('Lock_MULFINDSET_B', 'M:UL.FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_MULFINDSET_B', 'A.OPEN: M:UL.FINDSET=false W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_MULNONE_U()
    begin
        Cell('Lock_MULNONE_U', 'M:UL.NONE,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_MULNONE_U', 'A.OPEN: M:UL.NONE=set W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_MULNONE_B()
    begin
        Cell('Lock_MULNONE_B', 'M:UL.NONE,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_MULNONE_B', 'A.OPEN: M:UL.NONE=set W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FEULFINDSET_U()
    begin
        Cell('Lock_FEULFINDSET_U', 'FE:UL.FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FEULFINDSET_U', 'A.OPEN: FE:UL.FINDSET=false W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FEULFINDSET_B()
    begin
        Cell('Lock_FEULFINDSET_B', 'FE:UL.FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FEULFINDSET_B', 'A.OPEN: FE:UL.FINDSET=false W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FEULISEMPTY_U()
    begin
        Cell('Lock_FEULISEMPTY_U', 'FE:UL.ISEMPTY,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FEULISEMPTY_U', 'A.OPEN: FE:UL.ISEMPTY=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FEULISEMPTY_B()
    begin
        Cell('Lock_FEULISEMPTY_B', 'FE:UL.ISEMPTY,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FEULISEMPTY_B', 'A.OPEN: FE:UL.ISEMPTY=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRFINDFIRST_U()
    begin
        Cell('Lock_RRFINDFIRST_U', 'RR.FINDFIRST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_RRFINDFIRST_U', 'A.OPEN: RR.FINDFIRST=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRFINDFIRST_B()
    begin
        Cell('Lock_RRFINDFIRST_B', 'RR.FINDFIRST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_RRFINDFIRST_B', 'A.OPEN: RR.FINDFIRST=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRFINDLAST_U()
    begin
        Cell('Lock_RRFINDLAST_U', 'RR.FINDLAST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_RRFINDLAST_U', 'A.OPEN: RR.FINDLAST=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRFINDLAST_B()
    begin
        Cell('Lock_RRFINDLAST_B', 'RR.FINDLAST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_RRFINDLAST_B', 'A.OPEN: RR.FINDLAST=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRFIND_U()
    begin
        Cell('Lock_RRFIND_U', 'RR.FIND,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_RRFIND_U', 'A.OPEN: RR.FIND=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRFIND_B()
    begin
        Cell('Lock_RRFIND_B', 'RR.FIND,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_RRFIND_B', 'A.OPEN: RR.FIND=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRGET_U()
    begin
        Cell('Lock_RRGET_U', 'RR.GET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_RRGET_U', 'A.OPEN: RR.GET=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRGET_B()
    begin
        Cell('Lock_RRGET_B', 'RR.GET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_RRGET_B', 'A.OPEN: RR.GET=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRFINDSET_U()
    begin
        Cell('Lock_RRFINDSET_U', 'RR.FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_RRFINDSET_U', 'A.OPEN: RR.FINDSET=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRFINDSET_B()
    begin
        Cell('Lock_RRFINDSET_B', 'RR.FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_RRFINDSET_B', 'A.OPEN: RR.FINDSET=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRISEMPTY_U()
    begin
        Cell('Lock_RRISEMPTY_U', 'RR.ISEMPTY,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_RRISEMPTY_U', 'A.OPEN: RR.ISEMPTY=false W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRISEMPTY_B()
    begin
        Cell('Lock_RRISEMPTY_B', 'RR.ISEMPTY,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_RRISEMPTY_B', 'A.OPEN: RR.ISEMPTY=false W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRCOUNT_U()
    begin
        Cell('Lock_RRCOUNT_U', 'RR.COUNT,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_RRCOUNT_U', 'A.OPEN: RR.COUNT=1 W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRCOUNT_B()
    begin
        Cell('Lock_RRCOUNT_B', 'RR.COUNT,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_RRCOUNT_B', 'A.OPEN: RR.COUNT=1 W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRCALC_U()
    begin
        Cell('Lock_RRCALC_U', 'RR.CALC,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_RRCALC_U', 'A.OPEN: RR.CALC=0 W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRCALC_B()
    begin
        Cell('Lock_RRCALC_B', 'RR.CALC,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_RRCALC_B', 'A.OPEN: RR.CALC=0 W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRNONE_U()
    begin
        Cell('Lock_RRNONE_U', 'RR.NONE,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_RRNONE_U', 'A.OPEN: RR.NONE=set W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_RRNONE_B()
    begin
        Cell('Lock_RRNONE_B', 'RR.NONE,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_RRNONE_B', 'A.OPEN: RR.NONE=set W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRFINDFIRST_U()
    begin
        Cell('Lock_FRRFINDFIRST_U', 'F:RR.FINDFIRST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FRRFINDFIRST_U', 'A.OPEN: F:RR.FINDFIRST=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRFINDFIRST_B()
    begin
        Cell('Lock_FRRFINDFIRST_B', 'F:RR.FINDFIRST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FRRFINDFIRST_B', 'A.OPEN: F:RR.FINDFIRST=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRFINDLAST_U()
    begin
        Cell('Lock_FRRFINDLAST_U', 'F:RR.FINDLAST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FRRFINDLAST_U', 'A.OPEN: F:RR.FINDLAST=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRFINDLAST_B()
    begin
        Cell('Lock_FRRFINDLAST_B', 'F:RR.FINDLAST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FRRFINDLAST_B', 'A.OPEN: F:RR.FINDLAST=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRFIND_U()
    begin
        Cell('Lock_FRRFIND_U', 'F:RR.FIND,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FRRFIND_U', 'A.OPEN: F:RR.FIND=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRFIND_B()
    begin
        Cell('Lock_FRRFIND_B', 'F:RR.FIND,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FRRFIND_B', 'A.OPEN: F:RR.FIND=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRGET_U()
    begin
        Cell('Lock_FRRGET_U', 'F:RR.GET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FRRGET_U', 'A.OPEN: F:RR.GET=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRGET_B()
    begin
        Cell('Lock_FRRGET_B', 'F:RR.GET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FRRGET_B', 'A.OPEN: F:RR.GET=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRFINDSET_U()
    begin
        Cell('Lock_FRRFINDSET_U', 'F:RR.FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FRRFINDSET_U', 'A.OPEN: F:RR.FINDSET=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRFINDSET_B()
    begin
        Cell('Lock_FRRFINDSET_B', 'F:RR.FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FRRFINDSET_B', 'A.OPEN: F:RR.FINDSET=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRISEMPTY_U()
    begin
        Cell('Lock_FRRISEMPTY_U', 'F:RR.ISEMPTY,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FRRISEMPTY_U', 'A.OPEN: F:RR.ISEMPTY=false W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRISEMPTY_B()
    begin
        Cell('Lock_FRRISEMPTY_B', 'F:RR.ISEMPTY,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FRRISEMPTY_B', 'A.OPEN: F:RR.ISEMPTY=false W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRCOUNT_U()
    begin
        Cell('Lock_FRRCOUNT_U', 'F:RR.COUNT,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FRRCOUNT_U', 'A.OPEN: F:RR.COUNT=1 W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRCOUNT_B()
    begin
        Cell('Lock_FRRCOUNT_B', 'F:RR.COUNT,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FRRCOUNT_B', 'A.OPEN: F:RR.COUNT=1 W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRNONE_U()
    begin
        Cell('Lock_FRRNONE_U', 'F:RR.NONE,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FRRNONE_U', 'A.OPEN: F:RR.NONE=set W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FRRNONE_B()
    begin
        Cell('Lock_FRRNONE_B', 'F:RR.NONE,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FRRNONE_B', 'A.OPEN: F:RR.NONE=set W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_MRRFINDSET_U()
    begin
        Cell('Lock_MRRFINDSET_U', 'M:RR.FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_MRRFINDSET_U', 'A.OPEN: M:RR.FINDSET=false W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_MRRFINDSET_B()
    begin
        Cell('Lock_MRRFINDSET_B', 'M:RR.FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_MRRFINDSET_B', 'A.OPEN: M:RR.FINDSET=false W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_MRRNONE_U()
    begin
        Cell('Lock_MRRNONE_U', 'M:RR.NONE,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_MRRNONE_U', 'A.OPEN: M:RR.NONE=set W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_MRRNONE_B()
    begin
        Cell('Lock_MRRNONE_B', 'M:RR.NONE,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_MRRNONE_B', 'A.OPEN: M:RR.NONE=set W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FERRFINDSET_U()
    begin
        Cell('Lock_FERRFINDSET_U', 'FE:RR.FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FERRFINDSET_U', 'A.OPEN: FE:RR.FINDSET=false W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FERRFINDSET_B()
    begin
        Cell('Lock_FERRFINDSET_B', 'FE:RR.FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FERRFINDSET_B', 'A.OPEN: FE:RR.FINDSET=false W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FERRISEMPTY_U()
    begin
        Cell('Lock_FERRISEMPTY_U', 'FE:RR.ISEMPTY,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_FERRISEMPTY_U', 'A.OPEN: FE:RR.ISEMPTY=true W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_FERRISEMPTY_B()
    begin
        Cell('Lock_FERRISEMPTY_B', 'FE:RR.ISEMPTY,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_FERRISEMPTY_B', 'A.OPEN: FE:RR.ISEMPTY=true W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_INSERT_U()
    begin
        Cell('Lock_INSERT_U', 'INSERT,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Lock_INSERT_U', 'A.OPEN: INSERT=done W=true; B.OPEN: W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=1');
        Observer.Verify();
    end;

    [Test]
    procedure Lock_INSERT_B()
    begin
        Cell('Lock_INSERT_B', 'INSERT,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Lock_INSERT_B', 'A.OPEN: INSERT=done W=true; B.OPEN: W=true TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=1');
        Observer.Verify();
    end;

    [Test]
    procedure LockSame_ULFINDFIRST_U()
    begin
        Cell('LockSame_ULFINDFIRST_U', '', 'UL.FINDFIRST,W,TXU,T', '', '', '');
        Observer.Expect('LockSame_ULFINDFIRST_U', 'B.OPEN: UL.FINDFIRST=true W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockSame_RRGET_U()
    begin
        Cell('LockSame_RRGET_U', '', 'RR.GET,W,TXU,T', '', '', '');
        Observer.Expect('LockSame_RRGET_U', 'B.OPEN: RR.GET=true W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockSame_ULNONE_U()
    begin
        Cell('LockSame_ULNONE_U', '', 'UL.NONE,W,TXU,T', '', '', '');
        Observer.Expect('LockSame_ULNONE_U', 'B.OPEN: UL.NONE=set W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockSame_FULNONE_U()
    begin
        Cell('LockSame_FULNONE_U', '', 'F:UL.NONE,W,TXU,T', '', '', '');
        Observer.Expect('LockSame_FULNONE_U', 'B.OPEN: F:UL.NONE=set W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockSame_FULFINDSET_U()
    begin
        Cell('LockSame_FULFINDSET_U', '', 'F:UL.FINDSET,W,TXU,T', '', '', '');
        Observer.Expect('LockSame_FULFINDSET_U', 'B.OPEN: F:UL.FINDSET=true W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockSame_MULFINDSET_U()
    begin
        Cell('LockSame_MULFINDSET_U', '', 'M:UL.FINDSET,W,TXU,T', '', '', '');
        Observer.Expect('LockSame_MULFINDSET_U', 'B.OPEN: M:UL.FINDSET=false W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockSame_RRISEMPTY_U()
    begin
        Cell('LockSame_RRISEMPTY_U', '', 'RR.ISEMPTY,W,TXU,T', '', '', '');
        Observer.Expect('LockSame_RRISEMPTY_U', 'B.OPEN: RR.ISEMPTY=false W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockCompl_ULFINDFIRST_U()
    begin
        Cell('LockCompl_ULFINDFIRST_U', 'UL.FINDFIRST,W', '', '', 'W,TXU,T', '');
        Observer.Expect('LockCompl_ULFINDFIRST_U', 'A.OPEN: UL.FINDFIRST=true W=true; B.COMPL: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockCompl_RRGET_U()
    begin
        Cell('LockCompl_RRGET_U', 'RR.GET,W', '', '', 'W,TXU,T', '');
        Observer.Expect('LockCompl_RRGET_U', 'A.OPEN: RR.GET=true W=true; B.COMPL: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockCompl_ULNONE_U()
    begin
        Cell('LockCompl_ULNONE_U', 'UL.NONE,W', '', '', 'W,TXU,T', '');
        Observer.Expect('LockCompl_ULNONE_U', 'A.OPEN: UL.NONE=set W=true; B.COMPL: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockCompl_FULNONE_U()
    begin
        Cell('LockCompl_FULNONE_U', 'F:UL.NONE,W', '', '', 'W,TXU,T', '');
        Observer.Expect('LockCompl_FULNONE_U', 'A.OPEN: F:UL.NONE=set W=true; B.COMPL: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure LockUnderU_ULFINDSET()
    begin
        Cell('LockUnderU_ULFINDSET', '', 'TXU,UL.FINDSET,W,T,TXN,T', '', '', '');
        Observer.Expect('LockUnderU_ULFINDSET', 'B.OPEN: TXU=ok UL.FINDSET=true W=true T=Update TXN=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_GET_U()
    begin
        Cell('Read_GET_U', 'GET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_GET_U', 'A.OPEN: GET=true W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_GET_B()
    begin
        Cell('Read_GET_B', 'GET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_GET_B', 'A.OPEN: GET=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_GET_U()
    begin
        Cell('ReadSame_GET_U', '', 'GET,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_GET_U', 'B.OPEN: GET=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_ISEMPTY_U()
    begin
        Cell('Read_ISEMPTY_U', 'ISEMPTY,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_ISEMPTY_U', 'A.OPEN: ISEMPTY=false W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_ISEMPTY_B()
    begin
        Cell('Read_ISEMPTY_B', 'ISEMPTY,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_ISEMPTY_B', 'A.OPEN: ISEMPTY=false W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_ISEMPTY_U()
    begin
        Cell('ReadSame_ISEMPTY_U', '', 'ISEMPTY,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_ISEMPTY_U', 'B.OPEN: ISEMPTY=false W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_COUNT_U()
    begin
        Cell('Read_COUNT_U', 'COUNT,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_COUNT_U', 'A.OPEN: COUNT=1 W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_COUNT_B()
    begin
        Cell('Read_COUNT_B', 'COUNT,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_COUNT_B', 'A.OPEN: COUNT=1 W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_COUNT_U()
    begin
        Cell('ReadSame_COUNT_U', '', 'COUNT,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_COUNT_U', 'B.OPEN: COUNT=1 W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDFIRST_U()
    begin
        Cell('Read_FINDFIRST_U', 'FINDFIRST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FINDFIRST_U', 'A.OPEN: FINDFIRST=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDFIRST_B()
    begin
        Cell('Read_FINDFIRST_B', 'FINDFIRST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FINDFIRST_B', 'A.OPEN: FINDFIRST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FINDFIRST_U()
    begin
        Cell('ReadSame_FINDFIRST_U', '', 'FINDFIRST,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FINDFIRST_U', 'B.OPEN: FINDFIRST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDLAST_U()
    begin
        Cell('Read_FINDLAST_U', 'FINDLAST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FINDLAST_U', 'A.OPEN: FINDLAST=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDLAST_B()
    begin
        Cell('Read_FINDLAST_B', 'FINDLAST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FINDLAST_B', 'A.OPEN: FINDLAST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FINDLAST_U()
    begin
        Cell('ReadSame_FINDLAST_U', '', 'FINDLAST,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FINDLAST_U', 'B.OPEN: FINDLAST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FIND_U()
    begin
        Cell('Read_FIND_U', 'FIND,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FIND_U', 'A.OPEN: FIND=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FIND_B()
    begin
        Cell('Read_FIND_B', 'FIND,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FIND_B', 'A.OPEN: FIND=true W=false; B.OPEN: W=false TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FIND_U()
    begin
        Cell('ReadSame_FIND_U', '', 'FIND,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FIND_U', 'B.OPEN: FIND=true W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDSET_U()
    begin
        Cell('Read_FINDSET_U', 'FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FINDSET_U', 'A.OPEN: FINDSET=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDSET_B()
    begin
        Cell('Read_FINDSET_B', 'FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FINDSET_B', 'A.OPEN: FINDSET=true W=false; B.OPEN: W=false TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FINDSET_U()
    begin
        Cell('ReadSame_FINDSET_U', '', 'FINDSET,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FINDSET_U', 'B.OPEN: FINDSET=true W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_CALC_U()
    begin
        Cell('Read_CALC_U', 'CALC,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_CALC_U', 'A.OPEN: CALC=0 W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_CALC_B()
    begin
        Cell('Read_CALC_B', 'CALC,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_CALC_B', 'A.OPEN: CALC=0 W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_CALC_U()
    begin
        Cell('ReadSame_CALC_U', '', 'CALC,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_CALC_U', 'B.OPEN: CALC=0 W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FGET_U()
    begin
        Cell('Read_FGET_U', 'F:GET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FGET_U', 'A.OPEN: F:GET=true W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FGET_B()
    begin
        Cell('Read_FGET_B', 'F:GET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FGET_B', 'A.OPEN: F:GET=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FGET_U()
    begin
        Cell('ReadSame_FGET_U', '', 'F:GET,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FGET_U', 'B.OPEN: F:GET=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FISEMPTY_U()
    begin
        Cell('Read_FISEMPTY_U', 'F:ISEMPTY,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FISEMPTY_U', 'A.OPEN: F:ISEMPTY=false W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FISEMPTY_B()
    begin
        Cell('Read_FISEMPTY_B', 'F:ISEMPTY,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FISEMPTY_B', 'A.OPEN: F:ISEMPTY=false W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FISEMPTY_U()
    begin
        Cell('ReadSame_FISEMPTY_U', '', 'F:ISEMPTY,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FISEMPTY_U', 'B.OPEN: F:ISEMPTY=false W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FCOUNT_U()
    begin
        Cell('Read_FCOUNT_U', 'F:COUNT,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FCOUNT_U', 'A.OPEN: F:COUNT=1 W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FCOUNT_B()
    begin
        Cell('Read_FCOUNT_B', 'F:COUNT,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FCOUNT_B', 'A.OPEN: F:COUNT=1 W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FCOUNT_U()
    begin
        Cell('ReadSame_FCOUNT_U', '', 'F:COUNT,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FCOUNT_U', 'B.OPEN: F:COUNT=1 W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDFIRST_U()
    begin
        Cell('Read_FFINDFIRST_U', 'F:FINDFIRST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FFINDFIRST_U', 'A.OPEN: F:FINDFIRST=true W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDFIRST_B()
    begin
        Cell('Read_FFINDFIRST_B', 'F:FINDFIRST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FFINDFIRST_B', 'A.OPEN: F:FINDFIRST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FFINDFIRST_U()
    begin
        Cell('ReadSame_FFINDFIRST_U', '', 'F:FINDFIRST,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FFINDFIRST_U', 'B.OPEN: F:FINDFIRST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDLAST_U()
    begin
        Cell('Read_FFINDLAST_U', 'F:FINDLAST,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FFINDLAST_U', 'A.OPEN: F:FINDLAST=true W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDLAST_B()
    begin
        Cell('Read_FFINDLAST_B', 'F:FINDLAST,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FFINDLAST_B', 'A.OPEN: F:FINDLAST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FFINDLAST_U()
    begin
        Cell('ReadSame_FFINDLAST_U', '', 'F:FINDLAST,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FFINDLAST_U', 'B.OPEN: F:FINDLAST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFIND_U()
    begin
        Cell('Read_FFIND_U', 'F:FIND,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FFIND_U', 'A.OPEN: F:FIND=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFIND_B()
    begin
        Cell('Read_FFIND_B', 'F:FIND,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FFIND_B', 'A.OPEN: F:FIND=true W=false; B.OPEN: W=false TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FFIND_U()
    begin
        Cell('ReadSame_FFIND_U', '', 'F:FIND,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FFIND_U', 'B.OPEN: F:FIND=true W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDSET_U()
    begin
        Cell('Read_FFINDSET_U', 'F:FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FFINDSET_U', 'A.OPEN: F:FINDSET=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDSET_B()
    begin
        Cell('Read_FFINDSET_B', 'F:FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FFINDSET_B', 'A.OPEN: F:FINDSET=true W=false; B.OPEN: W=false TXB=ok T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FFINDSET_U()
    begin
        Cell('ReadSame_FFINDSET_U', '', 'F:FINDSET,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FFINDSET_U', 'B.OPEN: F:FINDSET=true W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FEFINDSET_U()
    begin
        Cell('Read_FEFINDSET_U', 'FE:FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FEFINDSET_U', 'A.OPEN: FE:FINDSET=false W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FEFINDSET_B()
    begin
        Cell('Read_FEFINDSET_B', 'FE:FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FEFINDSET_B', 'A.OPEN: FE:FINDSET=false W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FEFINDSET_U()
    begin
        Cell('ReadSame_FEFINDSET_U', '', 'FE:FINDSET,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FEFINDSET_U', 'B.OPEN: FE:FINDSET=false W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FEISEMPTY_U()
    begin
        Cell('Read_FEISEMPTY_U', 'FE:ISEMPTY,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FEISEMPTY_U', 'A.OPEN: FE:ISEMPTY=true W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FEISEMPTY_B()
    begin
        Cell('Read_FEISEMPTY_B', 'FE:ISEMPTY,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FEISEMPTY_B', 'A.OPEN: FE:ISEMPTY=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FEISEMPTY_U()
    begin
        Cell('ReadSame_FEISEMPTY_U', '', 'FE:ISEMPTY,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FEISEMPTY_U', 'B.OPEN: FE:ISEMPTY=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FECOUNT_U()
    begin
        Cell('Read_FECOUNT_U', 'FE:COUNT,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FECOUNT_U', 'A.OPEN: FE:COUNT=0 W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FECOUNT_B()
    begin
        Cell('Read_FECOUNT_B', 'FE:COUNT,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_FECOUNT_B', 'A.OPEN: FE:COUNT=0 W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FECOUNT_U()
    begin
        Cell('ReadSame_FECOUNT_U', '', 'FE:COUNT,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_FECOUNT_U', 'B.OPEN: FE:COUNT=0 W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_MFINDSET_U()
    begin
        Cell('Read_MFINDSET_U', 'M:FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_MFINDSET_U', 'A.OPEN: M:FINDSET=false W=false; B.OPEN: W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_MFINDSET_B()
    begin
        Cell('Read_MFINDSET_B', 'M:FINDSET,W', 'W,TXB,T', '', '', '');
        Observer.Expect('Read_MFINDSET_B', 'A.OPEN: M:FINDSET=false W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_MFINDSET_U()
    begin
        Cell('ReadSame_MFINDSET_U', '', 'M:FINDSET,W,TXU,T', '', '', '');
        Observer.Expect('ReadSame_MFINDSET_U', 'B.OPEN: M:FINDSET=false W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Session_None_ReadSet()
    begin
        Cell('Session_None_ReadSet', '', 'SESSION,SLEEP,CHILDDONE,W', '', '', 'W,T,ICOUNT,FINDSET,W,TXU,T');
        Observer.Expect('Session_None_ReadSet', 'B.OPEN: SESSION=true SLEEP= CHILDDONE=true W=false; RUN: T=UpdateNoLocks W=false || CHILD: W=false T=UpdateNoLocks ICOUNT=0 FINDSET=true W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Session_None_LockSet()
    begin
        Cell('Session_None_LockSet', '', 'SESSION,SLEEP,CHILDDONE,W', '', '', 'UL.FINDSET,W,TXU,T');
        Observer.Expect('Session_None_LockSet', 'B.OPEN: SESSION=true SLEEP= CHILDDONE=true W=false; RUN: T=UpdateNoLocks W=false || CHILD: UL.FINDSET=true W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Read_ReadSet()
    begin
        Cell('Session_Read_ReadSet', 'FINDSET', 'SESSION,SLEEP,CHILDDONE,W', '', '', 'W,T,ICOUNT,FINDSET,W,TXU,T');
        Observer.Expect('Session_Read_ReadSet', 'A.OPEN: FINDSET=true; B.OPEN: SESSION=true SLEEP= CHILDDONE=true W=false; RUN: T=UpdateNoLocks W=false || CHILD: W=false T=UpdateNoLocks ICOUNT=0 FINDSET=true W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Read_LockSet()
    begin
        Cell('Session_Read_LockSet', 'FINDSET', 'SESSION,SLEEP,CHILDDONE,W', '', '', 'UL.FINDSET,W,TXU,T');
        Observer.Expect('Session_Read_LockSet', 'A.OPEN: FINDSET=true; B.OPEN: SESSION=true SLEEP= CHILDDONE=true W=false; RUN: T=UpdateNoLocks W=false || CHILD: UL.FINDSET=true W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Session_IsoLock_ReadSet()
    begin
        Cell('Session_IsoLock_ReadSet', 'UL.FINDSET', 'SESSION,SLEEP,CHILDDONE,W', '', '', 'W,T,ICOUNT,FINDSET,W,TXU,T');
        Observer.Expect('Session_IsoLock_ReadSet', 'A.OPEN: UL.FINDSET=true; B.OPEN: SESSION=true SLEEP= CHILDDONE=true W=true; RUN: T=UpdateNoLocks W=false || CHILD: W=false T=UpdateNoLocks ICOUNT=0 FINDSET=true W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Session_IsoLock_LockSet()
    begin
        Cell('Session_IsoLock_LockSet', 'UL.FINDSET', 'SESSION,SLEEP,CHILDDONE,W', '', '', 'UL.FINDSET,W,TXU,T');
        Observer.Expect('Session_IsoLock_LockSet', 'A.OPEN: UL.FINDSET=true; B.OPEN: SESSION=true SLEEP= CHILDDONE=false W=true; RUN: T=UpdateNoLocks W=false || CHILD: UL.FINDSET=true W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Insert_ReadSet()
    begin
        Cell('Session_Insert_ReadSet', 'INSERT', 'SESSION,SLEEP,CHILDDONE,W', '', '', 'W,T,ICOUNT,FINDSET,W,TXU,T');
        Observer.Expect('Session_Insert_ReadSet', 'A.OPEN: INSERT=done; B.OPEN: SESSION=true SLEEP= CHILDDONE=true W=true; RUN: T=UpdateNoLocks W=false || CHILD: W=false T=UpdateNoLocks ICOUNT=0 FINDSET=true W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=1');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Insert_LockSet()
    begin
        Cell('Session_Insert_LockSet', 'INSERT', 'SESSION,SLEEP,CHILDDONE,W', '', '', 'UL.FINDSET,W,TXU,T');
        Observer.Expect('Session_Insert_LockSet', 'A.OPEN: INSERT=done; B.OPEN: SESSION=true SLEEP= CHILDDONE=true W=true; RUN: T=UpdateNoLocks W=false || CHILD: UL.FINDSET=true W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=1');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Compl_ReadSet()
    begin
        Cell('Session_Compl_ReadSet', '', '', 'INSERT', 'SESSION,SLEEP,CHILDDONE,W', 'W,T,ICOUNT,FINDSET,W,TXU,T');
        Observer.Expect('Session_Compl_ReadSet', 'A.COMPL: INSERT=done; B.COMPL: SESSION=true SLEEP= CHILDDONE=true W=false; RUN: T=UpdateNoLocks W=false || CHILD: W=false T=UpdateNoLocks ICOUNT=1 FINDSET=true W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=1');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Compl_LockSet()
    begin
        Cell('Session_Compl_LockSet', '', '', 'UL.FINDSET', 'SESSION,SLEEP,CHILDDONE,W', 'UL.FINDSET,W,TXU,T');
        Observer.Expect('Session_Compl_LockSet', 'A.COMPL: UL.FINDSET=true; B.COMPL: SESSION=true SLEEP= CHILDDONE=true W=false; RUN: T=UpdateNoLocks W=false || CHILD: UL.FINDSET=true W=true TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks;  || rows=0');
        Observer.Verify();
    end;
}
#endif
