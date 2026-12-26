// The plain CalcFields and foreach cells of "LT CTX Tests" (CtxCompanyOpenTxnTests.al, which explains the cells and their names).
// This is in a codeunit of its own, because the cells need a table that no earlier test used.
// The server's data cache decides these cells: the first of each read starts the transaction, the later ones do not. So all plain reads of
// "LT CTX Lock" through CalcFields and of "LT CTX None" are here, in the measured order, and no other codeunit reads these two tables that way.
// BC result: measured on BC 28.5, one Expect per cell.
// BC 28 and later only, for the reason given in CtxCompanyOpenTxnTests.al.
#if BC28PLUS
codeunit 99999 "LT CTX First Read Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Cell(Name: Text; AO: Text; BO: Text; AC: Text; BC: Text; Child: Text)
    var
        Cells: Codeunit "LT CTX Cell";
    begin
        Observer.Observe(Name, Cells.Measure(AO, BO, AC, BC, Child));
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
}
#endif
