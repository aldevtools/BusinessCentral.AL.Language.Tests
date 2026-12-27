// The first CalcFields of "LT CTX Lock" and the first FindSet of "LT CTX None", both followed by a set of Update in another subscriber.
// No test writes these two tables, so the answer depends on what was read earlier on the server: these cells hold only while no earlier codeunit
// did the same read. That is why they are apart from "LT CTX First Read Tests" (99999), whose cells depend only on their own codeunit.
// The id is below 99999 on purpose: these reads come first.
// BC result: measured on BC 28.5, one Expect per cell.
// BC 28 and later only, for the reason given in CtxCompanyOpenTxnTests.al.
#if BC28PLUS
codeunit 99505 "LT CTX First Read Kept Tests"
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
    procedure Read_FEFINDSET_U()
    begin
        Cell('Read_FEFINDSET_U', 'FE:FINDSET,W', 'W,TXU,T', '', '', '');
        Observer.Expect('Read_FEFINDSET_U', 'A.OPEN: FE:FINDSET=false W=false; B.OPEN: W=false TXU=E:DB:CannotChangeTransactionType T=UpdateNoLocks; RUN: T=UpdateNoLocks W=false || rows=0');
        Observer.Verify();
    end;
}
#endif
