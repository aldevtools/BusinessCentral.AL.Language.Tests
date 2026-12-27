// The first plain reads of a table through FindFirst, FindLast, Count, IsEmpty and Get, as a record and through a RecordRef.
// "LT CTX Tests" (CtxCompanyOpenTxnTests.al, which explains the cells and their names) reads "LT CTX Read" in the order Count, FindFirst,
// FindLast. Here each sequence has a table of its own ("LT CTX First 1" to "8" in XApp A), which takes its first row in the first test of
// this codeunit and which no other codeunit reads. So the first cell of a sequence is the first read of that table on the server.
// _AFTER_X names the read that came first on the same table. F in front of a read: through a RecordRef.
// The server's data cache decides these cells, so they are in the measured order.
// BC result: measured on BC 28.5 and 29.0, one Expect per cell.
// BC 28 and later only, for the reason given in CtxCompanyOpenTxnTests.al.
#if BC28PLUS
codeunit 99998 "LT CTX First Find Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Seeded: Boolean;

    local procedure Cell(Name: Text; AO: Text; BO: Text)
    var
        Cells: Codeunit "LT CTX Cell";
    begin
        Seed();
        Observer.Observe(Name, Cells.Measure(AO, BO, '', '', ''));
    end;

    local procedure Seed()
    var
        T1: Record "LT CTX First 1";
        T2: Record "LT CTX First 2";
        T3: Record "LT CTX First 3";
        T4: Record "LT CTX First 4";
        T5: Record "LT CTX First 5";
        T6: Record "LT CTX First 6";
        T7: Record "LT CTX First 7";
        T8: Record "LT CTX First 8";
    begin
        if Seeded then
            exit;
        T1.PK := 1;
        if T1.Insert() then;
        T2.PK := 1;
        if T2.Insert() then;
        T3.PK := 1;
        if T3.Insert() then;
        T4.PK := 1;
        if T4.Insert() then;
        T5.PK := 1;
        if T5.Insert() then;
        T6.PK := 1;
        if T6.Insert() then;
        T7.PK := 1;
        if T7.Insert() then;
        T8.PK := 1;
        if T8.Insert() then;
        Seeded := true;
    end;

    [Test]
    procedure Read_FINDFIRST_U()
    begin
        Cell('Read_FINDFIRST_U', 'X1:FINDFIRST,W', 'W,TXU,T');
        Observer.Expect('Read_FINDFIRST_U', 'A.OPEN: X1:FINDFIRST=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDFIRST_B()
    begin
        Cell('Read_FINDFIRST_B', 'X1:FINDFIRST,W', 'W,TXB,T');
        Observer.Expect('Read_FINDFIRST_B', 'A.OPEN: X1:FINDFIRST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FINDFIRST_U()
    begin
        Cell('ReadSame_FINDFIRST_U', '', 'X1:FINDFIRST,W,TXU,T');
        Observer.Expect('ReadSame_FINDFIRST_U', 'B.OPEN: X1:FINDFIRST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDLAST_AFTER_FINDFIRST_U()
    begin
        Cell('Read_FINDLAST_AFTER_FINDFIRST_U', 'X1:FINDLAST,W', 'W,TXU,T');
        Observer.Expect('Read_FINDLAST_AFTER_FINDFIRST_U', 'A.OPEN: X1:FINDLAST=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDLAST_AFTER_FINDFIRST_B()
    begin
        Cell('Read_FINDLAST_AFTER_FINDFIRST_B', 'X1:FINDLAST,W', 'W,TXB,T');
        Observer.Expect('Read_FINDLAST_AFTER_FINDFIRST_B', 'A.OPEN: X1:FINDLAST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FINDLAST_AFTER_FINDFIRST_U()
    begin
        Cell('ReadSame_FINDLAST_AFTER_FINDFIRST_U', '', 'X1:FINDLAST,W,TXU,T');
        Observer.Expect('ReadSame_FINDLAST_AFTER_FINDFIRST_U', 'B.OPEN: X1:FINDLAST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDLAST_U()
    begin
        Cell('Read_FINDLAST_U', 'X2:FINDLAST,W', 'W,TXU,T');
        Observer.Expect('Read_FINDLAST_U', 'A.OPEN: X2:FINDLAST=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDLAST_B()
    begin
        Cell('Read_FINDLAST_B', 'X2:FINDLAST,W', 'W,TXB,T');
        Observer.Expect('Read_FINDLAST_B', 'A.OPEN: X2:FINDLAST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FINDLAST_U()
    begin
        Cell('ReadSame_FINDLAST_U', '', 'X2:FINDLAST,W,TXU,T');
        Observer.Expect('ReadSame_FINDLAST_U', 'B.OPEN: X2:FINDLAST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDFIRST_AFTER_FINDLAST_U()
    begin
        Cell('Read_FINDFIRST_AFTER_FINDLAST_U', 'X2:FINDFIRST,W', 'W,TXU,T');
        Observer.Expect('Read_FINDFIRST_AFTER_FINDLAST_U', 'A.OPEN: X2:FINDFIRST=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FINDFIRST_AFTER_FINDLAST_B()
    begin
        Cell('Read_FINDFIRST_AFTER_FINDLAST_B', 'X2:FINDFIRST,W', 'W,TXB,T');
        Observer.Expect('Read_FINDFIRST_AFTER_FINDLAST_B', 'A.OPEN: X2:FINDFIRST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FINDFIRST_AFTER_FINDLAST_U()
    begin
        Cell('ReadSame_FINDFIRST_AFTER_FINDLAST_U', '', 'X2:FINDFIRST,W,TXU,T');
        Observer.Expect('ReadSame_FINDFIRST_AFTER_FINDLAST_U', 'B.OPEN: X2:FINDFIRST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FCOUNT_U()
    begin
        Cell('Read_FCOUNT_U', 'Q3:COUNT,W', 'W,TXU,T');
        Observer.Expect('Read_FCOUNT_U', 'A.OPEN: Q3:COUNT=1 W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FCOUNT_B()
    begin
        Cell('Read_FCOUNT_B', 'Q3:COUNT,W', 'W,TXB,T');
        Observer.Expect('Read_FCOUNT_B', 'A.OPEN: Q3:COUNT=1 W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FCOUNT_U()
    begin
        Cell('ReadSame_FCOUNT_U', '', 'Q3:COUNT,W,TXU,T');
        Observer.Expect('ReadSame_FCOUNT_U', 'B.OPEN: Q3:COUNT=1 W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDFIRST_AFTER_FCOUNT_U()
    begin
        Cell('Read_FFINDFIRST_AFTER_FCOUNT_U', 'Q3:FINDFIRST,W', 'W,TXU,T');
        Observer.Expect('Read_FFINDFIRST_AFTER_FCOUNT_U', 'A.OPEN: Q3:FINDFIRST=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDFIRST_AFTER_FCOUNT_B()
    begin
        Cell('Read_FFINDFIRST_AFTER_FCOUNT_B', 'Q3:FINDFIRST,W', 'W,TXB,T');
        Observer.Expect('Read_FFINDFIRST_AFTER_FCOUNT_B', 'A.OPEN: Q3:FINDFIRST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FFINDFIRST_AFTER_FCOUNT_U()
    begin
        Cell('ReadSame_FFINDFIRST_AFTER_FCOUNT_U', '', 'Q3:FINDFIRST,W,TXU,T');
        Observer.Expect('ReadSame_FFINDFIRST_AFTER_FCOUNT_U', 'B.OPEN: Q3:FINDFIRST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDFIRST_U()
    begin
        Cell('Read_FFINDFIRST_U', 'Q4:FINDFIRST,W', 'W,TXU,T');
        Observer.Expect('Read_FFINDFIRST_U', 'A.OPEN: Q4:FINDFIRST=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDFIRST_B()
    begin
        Cell('Read_FFINDFIRST_B', 'Q4:FINDFIRST,W', 'W,TXB,T');
        Observer.Expect('Read_FFINDFIRST_B', 'A.OPEN: Q4:FINDFIRST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FFINDFIRST_U()
    begin
        Cell('ReadSame_FFINDFIRST_U', '', 'Q4:FINDFIRST,W,TXU,T');
        Observer.Expect('ReadSame_FFINDFIRST_U', 'B.OPEN: Q4:FINDFIRST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDLAST_U()
    begin
        Cell('Read_FFINDLAST_U', 'Q5:FINDLAST,W', 'W,TXU,T');
        Observer.Expect('Read_FFINDLAST_U', 'A.OPEN: Q5:FINDLAST=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FFINDLAST_B()
    begin
        Cell('Read_FFINDLAST_B', 'Q5:FINDLAST,W', 'W,TXB,T');
        Observer.Expect('Read_FFINDLAST_B', 'A.OPEN: Q5:FINDLAST=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_FFINDLAST_U()
    begin
        Cell('ReadSame_FFINDLAST_U', '', 'Q5:FINDLAST,W,TXU,T');
        Observer.Expect('ReadSame_FFINDLAST_U', 'B.OPEN: Q5:FINDLAST=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_COUNT_U()
    begin
        Cell('Read_COUNT_U', 'X6:COUNT,W', 'W,TXU,T');
        Observer.Expect('Read_COUNT_U', 'A.OPEN: X6:COUNT=1 W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_COUNT_B()
    begin
        Cell('Read_COUNT_B', 'X6:COUNT,W', 'W,TXB,T');
        Observer.Expect('Read_COUNT_B', 'A.OPEN: X6:COUNT=1 W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_COUNT_U()
    begin
        Cell('ReadSame_COUNT_U', '', 'X6:COUNT,W,TXU,T');
        Observer.Expect('ReadSame_COUNT_U', 'B.OPEN: X6:COUNT=1 W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_ISEMPTY_U()
    begin
        Cell('Read_ISEMPTY_U', 'X7:ISEMPTY,W', 'W,TXU,T');
        Observer.Expect('Read_ISEMPTY_U', 'A.OPEN: X7:ISEMPTY=false W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_ISEMPTY_B()
    begin
        Cell('Read_ISEMPTY_B', 'X7:ISEMPTY,W', 'W,TXB,T');
        Observer.Expect('Read_ISEMPTY_B', 'A.OPEN: X7:ISEMPTY=false W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_ISEMPTY_U()
    begin
        Cell('ReadSame_ISEMPTY_U', '', 'X7:ISEMPTY,W,TXU,T');
        Observer.Expect('ReadSame_ISEMPTY_U', 'B.OPEN: X7:ISEMPTY=false W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_GET_U()
    begin
        Cell('Read_GET_U', 'X8:GET,W', 'W,TXU,T');
        Observer.Expect('Read_GET_U', 'A.OPEN: X8:GET=true W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Read_GET_B()
    begin
        Cell('Read_GET_B', 'X8:GET,W', 'W,TXB,T');
        Observer.Expect('Read_GET_B', 'A.OPEN: X8:GET=true W=false; B.OPEN: W=false TXB=ok T=Browse; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSame_GET_U()
    begin
        Cell('ReadSame_GET_U', '', 'X8:GET,W,TXU,T');
        Observer.Expect('ReadSame_GET_U', 'B.OPEN: X8:GET=true W=false TXU=ok T=Update; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;
}
#endif
