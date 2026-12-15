// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 85724 and helper codeunit 85726 of FailedInsertTargetNotLast.al; own test codeunits
//   85817 to 85819
// local object: cell M15 commits, and each cell needs a test codeunit of its own (see "One test" in FailedInsertTargetNotLast.al)
// Probe (AL Runner issue 10598): three more cells of FailedInsertTargetNotLast.al. There a buffer takes a source row, its key is moved to
//   a row that exists, its guarded Insert fails and it is modified without a Find. When the target was sent in one insert batch with a later
//   row, the Modify raises DB:RecordChanged, but not when the source row was read after a LockTable (cells M4, M10, M11 and M13). In those
//   cells the LockTable is before the read and before the Modify. Question: which of the two counts? Answer: the Modify.
// The steps, the readings and the run of a cell are those of FailedInsertTargetNotLast.al.
//
// Measured on BC 27.5, 28.5 and 29.0 by the CI of corpus pull request 2285 (run 49523987345): the same readings on all three, and every
//   test asserts all of them. The lock has to hold at the Modify, wherever the read is. StaleRuleMatrix.al has a LockTable after the
//   buffer got its version (cell lk_ki), without a failed Insert, and that Modify is written too.
//       sequence                                                                                            Modify
//   M14 S/10000 T/10000 T/20000 findset locktable insert(true) transfer modify(true)                    written
//   M15 S/10000 T/10000 T/20000 locktable findset commit insert(true) transfer modify(true)             raised, Sorry
//   M16 S/10000 T/10000 T/20000 findset insert(true) locktable transfer modify(true)                    written
//   M14 and M16 read the source row without the lock and are written; M15 reads it under the lock, which the Commit then ends, and raises.
// Not measured: what FailedInsertTargetNotLast.al lists.
// BC versions: 27, 28, 29 by CI
codeunit 85817 "REC FailIns M14"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M14_LockTableAfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset locktable insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85818 "REC FailIns M15"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M15_ReadUnderLock_Commit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 locktable findset commit insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85819 "REC FailIns M16"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M16_LockTableAfterFailedInsert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) locktable transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}
