// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-locktable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 76130 and 76131, helper codeunit 76131
// local object: the cells need two tables that nothing else writes or locks
// No Initialize(): ObserveWrite empties both tables and commits before and after each cell.
// Probe (AL Runner issue 10598): the lock states of StaleWriteFilteredRefLock.al and StaleWriteLockHeldState.al, combined, repeated and in chains
//   with another company: does a lock through a RecordRef still read as the same lock through a Record?
// It does: a lock of the table in the buffer's company lets the write through; other locks do not.
// Measured by CI run 52940506195 on BC 27.5, 28.5 and 29.0: every cell reads as expected, alike on each version.
// Every cell: rows 1 (Kind A), 2 (B) and 3 (C); one variable inserts row 1, another variable modifies it (Body 'other'), Commit, the lock steps,
//   then the write through the first variable (Body 'stale'). The value: 'written' or the error code, then Body of the stored row, or 'no row'.
// Lock steps, separated by ';': <rec or ref> <row: the table, side: another table> <here: the company of the session, other: another company>: <locks>.
//   Each step has a variable of its own; '+' separates the locks through that variable: <filter> <position> <arguments>.
//   filter: none; key, key2, key3 (Id 1, 2, 3); g0, g2, gm1 (filter group 0, 2, -1) with filters on Id and Kind: both (row 1 meets both), one
//   (row 1 meets the first, row 2 the second), neither (row 2 meets both); same (as it is), clear (Reset). position: fresh, or find (FindFirst, which
//   finds no row for g0one and g2one). arguments: plain, true, truefalse. get: Record.Get of row 1.
// Cells: 562 in 78 tests.
//   <Write>_<Filter>_<Position>   one lock of the table: filter, position and arguments, every combination.
//   <Write>_Repeated_*   one, two, three and five locks through one variable, the filter kept, changed, set or cleared; two variables.
//   Company_F1 to F6     the chains of FailedInsertEdgeShapes.al with each lock state; F6 every pair. Company_OtherCompanyBuffer: a buffer of another company.
// Not measured: a FindFirst before a lock in the company chains; Delete there; LockTable(false) and RecordRef.LockTable(true, true), which raise.
// BC versions: 27, 28, 29 by CI

table 76130 "REC RefLx Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Code[10]) { }
        field(3; Body; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76131 "REC RefLx Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Code[10]) { }
        field(3; Body; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 76130 "REC RefLx Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // CLAIM: A lock through a variable with no filter, that read no row, as LockTable(), LockTable(true) and LockTable(true,
    //   false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_NoFilter_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: none fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with no filter, after FindFirst, as LockTable(), LockTable(true) and LockTable(true,
    //   false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_NoFilter_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: none find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: none find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: none find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: none find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: none find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: none find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with a filter on the key, that read no row, as LockTable(), LockTable(true) and
    //   LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_KeyFilter_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: key fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: key fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with a filter on the key, after FindFirst, as LockTable(), LockTable(true) and
    //   LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_KeyFilter_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: key find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: key find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: key find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: key find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: key find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: key find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 1 meets both, that read
    //   no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_GroupZeroBoth_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0both fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0both fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0both fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0both fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0both fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0both fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 1 meets both, after
    //   FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_GroupZeroBoth_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0both find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0both find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0both find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0both find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0both find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0both find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure ModifyFalse_GroupZeroOne_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0one fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0one fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0one fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0one fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure ModifyFalse_GroupZeroOne_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0one find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0one find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0one find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0one find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0one find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0one find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 2 meets both and row 1
    //   none, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure ModifyFalse_GroupZeroNeither_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0neither fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0neither fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0neither fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0neither fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0neither fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0neither fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 2 meets both and row 1
    //   none, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure ModifyFalse_GroupZeroNeither_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0neither find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0neither find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0neither find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0neither find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0neither find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0neither find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 1 meets both, that read
    //   no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_GroupTwoBoth_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2both fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2both fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2both fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2both fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2both fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2both fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 1 meets both, after
    //   FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_GroupTwoBoth_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2both find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2both find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2both find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2both find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2both find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2both find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure ModifyFalse_GroupTwoOne_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2one fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2one fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2one fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2one fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure ModifyFalse_GroupTwoOne_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2one find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2one find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2one find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2one find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2one find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2one find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 2 meets both and row 1
    //   none, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure ModifyFalse_GroupTwoNeither_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2neither fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2neither fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2neither fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2neither fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2neither fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2neither fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 2 meets both and row 1
    //   none, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure ModifyFalse_GroupTwoNeither_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2neither find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2neither find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2neither find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2neither find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2neither find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2neither find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 1 meets both, that read
    //   no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_GroupMinusOneBoth_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1both fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1both fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1both fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1both fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1both fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1both fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 1 meets both, after
    //   FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure ModifyFalse_GroupMinusOneBoth_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1both find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1both find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1both find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1both find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1both find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1both find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure ModifyFalse_GroupMinusOneOne_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1one fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1one fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1one fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1one fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure ModifyFalse_GroupMinusOneOne_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1one find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1one find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1one find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1one find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1one find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1one find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 2 meets both and row 1
    //   none, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure ModifyFalse_GroupMinusOneNeither_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1neither fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1neither fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1neither fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1neither fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1neither fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1neither fresh truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 2 meets both and row 1
    //   none, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure ModifyFalse_GroupMinusOneNeither_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1neither find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1neither find true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1neither find truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1neither find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1neither find true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1neither find truefalse', 'modify');
        Observer.Expect('rec|plain', 'written, stale');
        Observer.Expect('rec|true', 'written, stale');
        Observer.Expect('rec|truefalse', 'written, stale');
        Observer.Expect('ref|plain', 'written, stale');
        Observer.Expect('ref|true', 'written, stale');
        Observer.Expect('ref|truefalse', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with no filter, that read no row, as LockTable(), LockTable(true) and LockTable(true,
    //   false): the write goes through, as with a Record.
    [Test]
    procedure Delete_NoFilter_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: none fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: none fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: none fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: none fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: none fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: none fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with no filter, after FindFirst, as LockTable(), LockTable(true) and LockTable(true,
    //   false): the write goes through, as with a Record.
    [Test]
    procedure Delete_NoFilter_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: none find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: none find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: none find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: none find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: none find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: none find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with a filter on the key, that read no row, as LockTable(), LockTable(true) and
    //   LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure Delete_KeyFilter_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: key fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: key fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: key fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: key fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with a filter on the key, after FindFirst, as LockTable(), LockTable(true) and
    //   LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure Delete_KeyFilter_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: key find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: key find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: key find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: key find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: key find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: key find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 1 meets both, that read
    //   no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure Delete_GroupZeroBoth_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0both fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0both fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0both fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0both fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0both fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0both fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 1 meets both, after
    //   FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure Delete_GroupZeroBoth_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0both find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0both find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0both find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0both find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0both find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0both find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure Delete_GroupZeroOne_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0one fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0one fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0one fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0one fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0one fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0one fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure Delete_GroupZeroOne_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0one find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0one find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0one find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0one find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0one find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0one find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 2 meets both and row 1
    //   none, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure Delete_GroupZeroNeither_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0neither fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0neither fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0neither fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0neither fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0neither fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0neither fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 0, on Id and Kind, of which row 2 meets both and row 1
    //   none, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure Delete_GroupZeroNeither_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g0neither find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g0neither find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g0neither find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g0neither find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g0neither find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g0neither find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 1 meets both, that read
    //   no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure Delete_GroupTwoBoth_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2both fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2both fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2both fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2both fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2both fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2both fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 1 meets both, after
    //   FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure Delete_GroupTwoBoth_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2both find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2both find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2both find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2both find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2both find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2both find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure Delete_GroupTwoOne_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2one fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2one fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2one fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2one fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2one fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2one fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure Delete_GroupTwoOne_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2one find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2one find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2one find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2one find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2one find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2one find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 2 meets both and row 1
    //   none, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure Delete_GroupTwoNeither_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2neither fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2neither fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2neither fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2neither fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2neither fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2neither fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group 2, on Id and Kind, of which row 2 meets both and row 1
    //   none, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure Delete_GroupTwoNeither_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: g2neither find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: g2neither find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: g2neither find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: g2neither find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: g2neither find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: g2neither find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 1 meets both, that read
    //   no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure Delete_GroupMinusOneBoth_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1both fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1both fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1both fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1both fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1both fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1both fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 1 meets both, after
    //   FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a Record.
    [Test]
    procedure Delete_GroupMinusOneBoth_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1both find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1both find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1both find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1both find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1both find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1both find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure Delete_GroupMinusOneOne_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1one fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1one fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1one fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1one fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1one fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1one fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 1 meets the first and
    //   row 2 the second, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through,
    //   as with a Record.
    [Test]
    procedure Delete_GroupMinusOneOne_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1one find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1one find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1one find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1one find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1one find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1one find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 2 meets both and row 1
    //   none, that read no row, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure Delete_GroupMinusOneNeither_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1neither fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1neither fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1neither fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1neither fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1neither fresh true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1neither fresh truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: A lock through a variable with two filters in filter group -1, on Id and Kind, of which row 2 meets both and row 1
    //   none, after FindFirst, as LockTable(), LockTable(true) and LockTable(true, false): the write goes through, as with a
    //   Record.
    [Test]
    procedure Delete_GroupMinusOneNeither_Found()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row here: gm1neither find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row here: gm1neither find true', 'delete');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row here: gm1neither find truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row here: gm1neither find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row here: gm1neither find true', 'delete');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row here: gm1neither find truefalse', 'delete');
        Observer.Expect('rec|plain', 'written, no row');
        Observer.Expect('rec|true', 'written, no row');
        Observer.Expect('rec|truefalse', 'written, no row');
        Observer.Expect('ref|plain', 'written, no row');
        Observer.Expect('ref|true', 'written, no row');
        Observer.Expect('ref|truefalse', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: One lock with a filter on the key, of the table alone, before and after the same locks of another table: the write
    //   goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure ModifyFalse_Repeated_One()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain; rec row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain; rec side here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain; ref row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain; ref side here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain', 'modify');
        Observer.Expect('rec|alone', 'written, stale');
        Observer.Expect('rec|sidebefore', 'written, stale');
        Observer.Expect('rec|sideafter', 'written, stale');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, stale');
        Observer.Expect('ref|sidebefore', 'written, stale');
        Observer.Expect('ref|sideafter', 'written, stale');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, the filter kept, of the table alone, before and after the same locks of another table: the write goes
    //   through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure ModifyFalse_Repeated_TwoKept()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + same fresh plain; rec row here: key fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + same fresh plain; rec side here: key fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + same fresh plain; ref row here: key fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + same fresh plain; ref side here: key fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + same fresh plain', 'modify');
        Observer.Expect('rec|alone', 'written, stale');
        Observer.Expect('rec|sidebefore', 'written, stale');
        Observer.Expect('rec|sideafter', 'written, stale');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, stale');
        Observer.Expect('ref|sidebefore', 'written, stale');
        Observer.Expect('ref|sideafter', 'written, stale');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Five locks, the filter kept, of the table alone, before and after the same locks of another table: the write goes
    //   through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure ModifyFalse_Repeated_FiveKept()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain; rec row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain; rec side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain; ref row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain; ref side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'modify');
        Observer.Expect('rec|alone', 'written, stale');
        Observer.Expect('rec|sidebefore', 'written, stale');
        Observer.Expect('rec|sideafter', 'written, stale');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, stale');
        Observer.Expect('ref|sidebefore', 'written, stale');
        Observer.Expect('ref|sideafter', 'written, stale');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, the filter changed between them, of the table alone, before and after the same locks of another table:
    //   the write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure ModifyFalse_Repeated_TwoChanged()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + key2 fresh plain; rec row here: key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + key2 fresh plain; rec side here: key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + key2 fresh plain; ref row here: key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + key2 fresh plain; ref side here: key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + key2 fresh plain', 'modify');
        Observer.Expect('rec|alone', 'written, stale');
        Observer.Expect('rec|sidebefore', 'written, stale');
        Observer.Expect('rec|sideafter', 'written, stale');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, stale');
        Observer.Expect('ref|sidebefore', 'written, stale');
        Observer.Expect('ref|sideafter', 'written, stale');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Five locks, the filter changed before each, of the table alone, before and after the same locks of another table:
    //   the write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure ModifyFalse_Repeated_FiveChanged()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain; rec row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain; rec side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain; ref row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain; ref side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'modify');
        Observer.Expect('rec|alone', 'written, stale');
        Observer.Expect('rec|sidebefore', 'written, stale');
        Observer.Expect('rec|sideafter', 'written, stale');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, stale');
        Observer.Expect('ref|sidebefore', 'written, stale');
        Observer.Expect('ref|sideafter', 'written, stale');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, the filter cleared between them, of the table alone, before and after the same locks of another table:
    //   the write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure ModifyFalse_Repeated_TwoCleared()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + clear fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + clear fresh plain; rec row here: key fresh plain + clear fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + clear fresh plain; rec side here: key fresh plain + clear fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + clear fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + clear fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + clear fresh plain; ref row here: key fresh plain + clear fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + clear fresh plain; ref side here: key fresh plain + clear fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + clear fresh plain', 'modify');
        Observer.Expect('rec|alone', 'written, stale');
        Observer.Expect('rec|sidebefore', 'written, stale');
        Observer.Expect('rec|sideafter', 'written, stale');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, stale');
        Observer.Expect('ref|sidebefore', 'written, stale');
        Observer.Expect('ref|sideafter', 'written, stale');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, the filter set between them, of the table alone, before and after the same locks of another table: the
    //   write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure ModifyFalse_Repeated_TwoAdded()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: none fresh plain + key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: none fresh plain + key fresh plain; rec row here: none fresh plain + key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: none fresh plain + key fresh plain; rec side here: none fresh plain + key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: none fresh plain + key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: none fresh plain + key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: none fresh plain + key fresh plain; ref row here: none fresh plain + key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: none fresh plain + key fresh plain; ref side here: none fresh plain + key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: none fresh plain + key fresh plain', 'modify');
        Observer.Expect('rec|alone', 'written, stale');
        Observer.Expect('rec|sidebefore', 'written, stale');
        Observer.Expect('rec|sideafter', 'written, stale');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, stale');
        Observer.Expect('ref|sidebefore', 'written, stale');
        Observer.Expect('ref|sideafter', 'written, stale');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Three locks with a filter, as LockTable(), LockTable(true) and LockTable(true, false), of the table alone, before
    //   and after the same locks of another table: the write goes through; the locks of the other table alone: it raises
    //   DB:RecordChanged. As with a Record.
    [Test]
    procedure ModifyFalse_Repeated_ThreeArguments()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + same fresh true + same fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + same fresh true + same fresh truefalse; rec row here: key fresh plain + same fresh true + same fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + same fresh true + same fresh truefalse; rec side here: key fresh plain + same fresh true + same fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + same fresh true + same fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + same fresh true + same fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + same fresh true + same fresh truefalse; ref row here: key fresh plain + same fresh true + same fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + same fresh true + same fresh truefalse; ref side here: key fresh plain + same fresh true + same fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + same fresh true + same fresh truefalse', 'modify');
        Observer.Expect('rec|alone', 'written, stale');
        Observer.Expect('rec|sidebefore', 'written, stale');
        Observer.Expect('rec|sideafter', 'written, stale');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, stale');
        Observer.Expect('ref|sidebefore', 'written, stale');
        Observer.Expect('ref|sideafter', 'written, stale');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, each after FindFirst with another filter, of the table alone, before and after the same locks of another
    //   table: the write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure ModifyFalse_Repeated_TwoFound()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key find plain + key2 find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key find plain + key2 find plain; rec row here: key find plain + key2 find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key find plain + key2 find plain; rec side here: key find plain + key2 find plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key find plain + key2 find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key find plain + key2 find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key find plain + key2 find plain; ref row here: key find plain + key2 find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key find plain + key2 find plain; ref side here: key find plain + key2 find plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key find plain + key2 find plain', 'modify');
        Observer.Expect('rec|alone', 'written, stale');
        Observer.Expect('rec|sidebefore', 'written, stale');
        Observer.Expect('rec|sideafter', 'written, stale');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, stale');
        Observer.Expect('ref|sidebefore', 'written, stale');
        Observer.Expect('ref|sideafter', 'written, stale');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two variables lock the table, each with a filter on the key, the same or another: the write goes through, as with a
    //   Record.
    [Test]
    procedure ModifyFalse_Repeated_TwoVariables()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|samefilter', 'here', 'rec row here: key fresh plain; rec row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|otherfilter', 'here', 'rec row here: key fresh plain; rec row here: key2 fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|samefilter', 'here', 'ref row here: key fresh plain; ref row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|otherfilter', 'here', 'ref row here: key fresh plain; ref row here: key2 fresh plain', 'modify');
        Observer.Expect('rec|samefilter', 'written, stale');
        Observer.Expect('rec|otherfilter', 'written, stale');
        Observer.Expect('ref|samefilter', 'written, stale');
        Observer.Expect('ref|otherfilter', 'written, stale');
        Observer.Verify();
    end;

    // CLAIM: One lock with a filter on the key, of the table alone, before and after the same locks of another table: the write
    //   goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure Delete_Repeated_One()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain; rec row here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain; rec side here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain; ref row here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain; ref side here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain', 'delete');
        Observer.Expect('rec|alone', 'written, no row');
        Observer.Expect('rec|sidebefore', 'written, no row');
        Observer.Expect('rec|sideafter', 'written, no row');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, no row');
        Observer.Expect('ref|sidebefore', 'written, no row');
        Observer.Expect('ref|sideafter', 'written, no row');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, the filter kept, of the table alone, before and after the same locks of another table: the write goes
    //   through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure Delete_Repeated_TwoKept()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + same fresh plain; rec row here: key fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + same fresh plain; rec side here: key fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + same fresh plain; ref row here: key fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + same fresh plain; ref side here: key fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + same fresh plain', 'delete');
        Observer.Expect('rec|alone', 'written, no row');
        Observer.Expect('rec|sidebefore', 'written, no row');
        Observer.Expect('rec|sideafter', 'written, no row');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, no row');
        Observer.Expect('ref|sidebefore', 'written, no row');
        Observer.Expect('ref|sideafter', 'written, no row');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Five locks, the filter kept, of the table alone, before and after the same locks of another table: the write goes
    //   through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure Delete_Repeated_FiveKept()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain; rec row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain; rec side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain; ref row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain; ref side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + same fresh plain + same fresh plain + same fresh plain + same fresh plain', 'delete');
        Observer.Expect('rec|alone', 'written, no row');
        Observer.Expect('rec|sidebefore', 'written, no row');
        Observer.Expect('rec|sideafter', 'written, no row');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, no row');
        Observer.Expect('ref|sidebefore', 'written, no row');
        Observer.Expect('ref|sideafter', 'written, no row');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, the filter changed between them, of the table alone, before and after the same locks of another table:
    //   the write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure Delete_Repeated_TwoChanged()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + key2 fresh plain; rec row here: key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + key2 fresh plain; rec side here: key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + key2 fresh plain; ref row here: key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + key2 fresh plain; ref side here: key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + key2 fresh plain', 'delete');
        Observer.Expect('rec|alone', 'written, no row');
        Observer.Expect('rec|sidebefore', 'written, no row');
        Observer.Expect('rec|sideafter', 'written, no row');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, no row');
        Observer.Expect('ref|sidebefore', 'written, no row');
        Observer.Expect('ref|sideafter', 'written, no row');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Five locks, the filter changed before each, of the table alone, before and after the same locks of another table:
    //   the write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure Delete_Repeated_FiveChanged()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain; rec row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain; rec side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain; ref row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain; ref side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + key2 fresh plain + key3 fresh plain + key fresh plain + key2 fresh plain', 'delete');
        Observer.Expect('rec|alone', 'written, no row');
        Observer.Expect('rec|sidebefore', 'written, no row');
        Observer.Expect('rec|sideafter', 'written, no row');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, no row');
        Observer.Expect('ref|sidebefore', 'written, no row');
        Observer.Expect('ref|sideafter', 'written, no row');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, the filter cleared between them, of the table alone, before and after the same locks of another table:
    //   the write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure Delete_Repeated_TwoCleared()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + clear fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + clear fresh plain; rec row here: key fresh plain + clear fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + clear fresh plain; rec side here: key fresh plain + clear fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + clear fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + clear fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + clear fresh plain; ref row here: key fresh plain + clear fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + clear fresh plain; ref side here: key fresh plain + clear fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + clear fresh plain', 'delete');
        Observer.Expect('rec|alone', 'written, no row');
        Observer.Expect('rec|sidebefore', 'written, no row');
        Observer.Expect('rec|sideafter', 'written, no row');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, no row');
        Observer.Expect('ref|sidebefore', 'written, no row');
        Observer.Expect('ref|sideafter', 'written, no row');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, the filter set between them, of the table alone, before and after the same locks of another table: the
    //   write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure Delete_Repeated_TwoAdded()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: none fresh plain + key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: none fresh plain + key fresh plain; rec row here: none fresh plain + key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: none fresh plain + key fresh plain; rec side here: none fresh plain + key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: none fresh plain + key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: none fresh plain + key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: none fresh plain + key fresh plain; ref row here: none fresh plain + key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: none fresh plain + key fresh plain; ref side here: none fresh plain + key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: none fresh plain + key fresh plain', 'delete');
        Observer.Expect('rec|alone', 'written, no row');
        Observer.Expect('rec|sidebefore', 'written, no row');
        Observer.Expect('rec|sideafter', 'written, no row');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, no row');
        Observer.Expect('ref|sidebefore', 'written, no row');
        Observer.Expect('ref|sideafter', 'written, no row');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Three locks with a filter, as LockTable(), LockTable(true) and LockTable(true, false), of the table alone, before
    //   and after the same locks of another table: the write goes through; the locks of the other table alone: it raises
    //   DB:RecordChanged. As with a Record.
    [Test]
    procedure Delete_Repeated_ThreeArguments()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key fresh plain + same fresh true + same fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key fresh plain + same fresh true + same fresh truefalse; rec row here: key fresh plain + same fresh true + same fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key fresh plain + same fresh true + same fresh truefalse; rec side here: key fresh plain + same fresh true + same fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key fresh plain + same fresh true + same fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key fresh plain + same fresh true + same fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key fresh plain + same fresh true + same fresh truefalse; ref row here: key fresh plain + same fresh true + same fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key fresh plain + same fresh true + same fresh truefalse; ref side here: key fresh plain + same fresh true + same fresh truefalse', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key fresh plain + same fresh true + same fresh truefalse', 'delete');
        Observer.Expect('rec|alone', 'written, no row');
        Observer.Expect('rec|sidebefore', 'written, no row');
        Observer.Expect('rec|sideafter', 'written, no row');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, no row');
        Observer.Expect('ref|sidebefore', 'written, no row');
        Observer.Expect('ref|sideafter', 'written, no row');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two locks, each after FindFirst with another filter, of the table alone, before and after the same locks of another
    //   table: the write goes through; the locks of the other table alone: it raises DB:RecordChanged. As with a Record.
    [Test]
    procedure Delete_Repeated_TwoFound()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|alone', 'here', 'rec row here: key find plain + key2 find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sidebefore', 'here', 'rec side here: key find plain + key2 find plain; rec row here: key find plain + key2 find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideafter', 'here', 'rec row here: key find plain + key2 find plain; rec side here: key find plain + key2 find plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|sideonly', 'here', 'rec side here: key find plain + key2 find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|alone', 'here', 'ref row here: key find plain + key2 find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sidebefore', 'here', 'ref side here: key find plain + key2 find plain; ref row here: key find plain + key2 find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideafter', 'here', 'ref row here: key find plain + key2 find plain; ref side here: key find plain + key2 find plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|sideonly', 'here', 'ref side here: key find plain + key2 find plain', 'delete');
        Observer.Expect('rec|alone', 'written, no row');
        Observer.Expect('rec|sidebefore', 'written, no row');
        Observer.Expect('rec|sideafter', 'written, no row');
        Observer.Expect('rec|sideonly', 'DB:RecordChanged, other');
        Observer.Expect('ref|alone', 'written, no row');
        Observer.Expect('ref|sidebefore', 'written, no row');
        Observer.Expect('ref|sideafter', 'written, no row');
        Observer.Expect('ref|sideonly', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: Two variables lock the table, each with a filter on the key, the same or another: the write goes through, as with a
    //   Record.
    [Test]
    procedure Delete_Repeated_TwoVariables()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|samefilter', 'here', 'rec row here: key fresh plain; rec row here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'rec|otherfilter', 'here', 'rec row here: key fresh plain; rec row here: key2 fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|samefilter', 'here', 'ref row here: key fresh plain; ref row here: key fresh plain', 'delete');
        Cells.ObserveWrite(Observer, 'ref|otherfilter', 'here', 'ref row here: key fresh plain; ref row here: key2 fresh plain', 'delete');
        Observer.Expect('rec|samefilter', 'written, no row');
        Observer.Expect('rec|otherfilter', 'written, no row');
        Observer.Expect('ref|samefilter', 'written, no row');
        Observer.Expect('ref|otherfilter', 'written, no row');
        Observer.Verify();
    end;

    // CLAIM: F1, the table in another company alone. The lock through a RecordRef without a filter, with a filter on the key, as
    //   LockTable(true), LockTable(true, false), LockTable(true) with a filter, and with filters in filter group -1:
    //   Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F1()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec row other: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'ref row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'ref row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'ref row other: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F2, a Record lock of another table, then the table in another company. The lock through a RecordRef without a
    //   filter, with a filter on the key, as LockTable(true), LockTable(true, false), LockTable(true) with a filter, and with
    //   filters in filter group -1: Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F2()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec side here: none fresh plain; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec side here: none fresh plain; rec row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec side here: none fresh plain; rec row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec side here: none fresh plain; rec row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec side here: none fresh plain; rec row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec side here: none fresh plain; rec row other: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'rec side here: none fresh plain; ref row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'rec side here: none fresh plain; ref row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'rec side here: none fresh plain; ref row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'rec side here: none fresh plain; ref row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'rec side here: none fresh plain; ref row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'rec side here: none fresh plain; ref row other: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F3, the table in another company, then a Record.Get of the row. The lock through a RecordRef without a filter, with
    //   a filter on the key, as LockTable(true), LockTable(true, false), LockTable(true) with a filter, and with filters in
    //   filter group -1: Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F3()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row other: none fresh plain; get', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec row other: key fresh plain; get', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row other: none fresh true; get', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row other: none fresh truefalse; get', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec row other: key fresh true; get', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec row other: gm1one fresh plain; get', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref row other: none fresh plain; get', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'ref row other: key fresh plain; get', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref row other: none fresh true; get', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref row other: none fresh truefalse; get', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'ref row other: key fresh true; get', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'ref row other: gm1one fresh plain; get', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F4, a Record lock of the table in another company, then another table. The lock through a RecordRef without a
    //   filter, with a filter on the key, as LockTable(true), LockTable(true, false), LockTable(true) with a filter, and with
    //   filters in filter group -1: Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F4()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec row other: none fresh plain; rec side here: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec row other: none fresh plain; rec side here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec row other: none fresh plain; rec side here: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec row other: none fresh plain; rec side here: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec row other: none fresh plain; rec side here: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec row other: none fresh plain; rec side here: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'rec row other: none fresh plain; ref side here: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'rec row other: none fresh plain; ref side here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'rec row other: none fresh plain; ref side here: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'rec row other: none fresh plain; ref side here: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'rec row other: none fresh plain; ref side here: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'rec row other: none fresh plain; ref side here: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F5, another table, then a Record lock of the table in another company. The lock through a RecordRef without a
    //   filter, with a filter on the key, as LockTable(true), LockTable(true, false), LockTable(true) with a filter, and with
    //   filters in filter group -1: Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F5()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec side here: none fresh plain; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec side here: key fresh plain; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec side here: none fresh true; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec side here: none fresh truefalse; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec side here: key fresh true; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec side here: gm1one fresh plain; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref side here: none fresh plain; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'ref side here: key fresh plain; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref side here: none fresh true; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref side here: none fresh truefalse; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'ref side here: key fresh true; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'ref side here: gm1one fresh plain; rec row other: none fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F6, another table (the lock: plain), then the table in another company, the second lock in each of the six forms:
    //   Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F6_SidePlain()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec side here: none fresh plain; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec side here: none fresh plain; rec row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec side here: none fresh plain; rec row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec side here: none fresh plain; rec row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec side here: none fresh plain; rec row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec side here: none fresh plain; rec row other: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref side here: none fresh plain; ref row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'ref side here: none fresh plain; ref row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref side here: none fresh plain; ref row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref side here: none fresh plain; ref row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'ref side here: none fresh plain; ref row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'ref side here: none fresh plain; ref row other: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F6, another table (the lock: filter), then the table in another company, the second lock in each of the six forms:
    //   Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F6_SideFilter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec side here: key fresh plain; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec side here: key fresh plain; rec row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec side here: key fresh plain; rec row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec side here: key fresh plain; rec row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec side here: key fresh plain; rec row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec side here: key fresh plain; rec row other: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref side here: key fresh plain; ref row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'ref side here: key fresh plain; ref row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref side here: key fresh plain; ref row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref side here: key fresh plain; ref row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'ref side here: key fresh plain; ref row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'ref side here: key fresh plain; ref row other: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F6, another table (the lock: true), then the table in another company, the second lock in each of the six forms:
    //   Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F6_SideTrue()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec side here: none fresh true; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec side here: none fresh true; rec row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec side here: none fresh true; rec row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec side here: none fresh true; rec row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec side here: none fresh true; rec row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec side here: none fresh true; rec row other: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref side here: none fresh true; ref row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'ref side here: none fresh true; ref row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref side here: none fresh true; ref row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref side here: none fresh true; ref row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'ref side here: none fresh true; ref row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'ref side here: none fresh true; ref row other: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F6, another table (the lock: truefalse), then the table in another company, the second lock in each of the six
    //   forms: Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F6_SideTruefalse()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec side here: none fresh truefalse; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec side here: none fresh truefalse; rec row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec side here: none fresh truefalse; rec row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec side here: none fresh truefalse; rec row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec side here: none fresh truefalse; rec row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec side here: none fresh truefalse; rec row other: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref side here: none fresh truefalse; ref row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'ref side here: none fresh truefalse; ref row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref side here: none fresh truefalse; ref row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref side here: none fresh truefalse; ref row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'ref side here: none fresh truefalse; ref row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'ref side here: none fresh truefalse; ref row other: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F6, another table (the lock: filtertrue), then the table in another company, the second lock in each of the six
    //   forms: Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F6_SideFiltertrue()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec side here: key fresh true; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec side here: key fresh true; rec row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec side here: key fresh true; rec row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec side here: key fresh true; rec row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec side here: key fresh true; rec row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec side here: key fresh true; rec row other: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref side here: key fresh true; ref row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'ref side here: key fresh true; ref row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref side here: key fresh true; ref row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref side here: key fresh true; ref row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'ref side here: key fresh true; ref row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'ref side here: key fresh true; ref row other: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: F6, another table (the lock: orfilter), then the table in another company, the second lock in each of the six
    //   forms: Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_F6_SideOrfilter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'here', 'rec side here: gm1one fresh plain; rec row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'here', 'rec side here: gm1one fresh plain; rec row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'here', 'rec side here: gm1one fresh plain; rec row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'here', 'rec side here: gm1one fresh plain; rec row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'here', 'rec side here: gm1one fresh plain; rec row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'here', 'rec side here: gm1one fresh plain; rec row other: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'here', 'ref side here: gm1one fresh plain; ref row other: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'here', 'ref side here: gm1one fresh plain; ref row other: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'here', 'ref side here: gm1one fresh plain; ref row other: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'here', 'ref side here: gm1one fresh plain; ref row other: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'here', 'ref side here: gm1one fresh plain; ref row other: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'here', 'ref side here: gm1one fresh plain; ref row other: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: The buffer is of another company, the lock of the table in the company of the session alone. The lock through a
    //   RecordRef without a filter, with a filter on the key, as LockTable(true), LockTable(true, false), LockTable(true) with a
    //   filter, and with filters in filter group -1: Modify(false) raises DB:RecordChanged. rec: the same steps with Records.
    [Test]
    procedure Company_OtherCompanyBuffer()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec|plain', 'other', 'rec row here: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filter', 'other', 'rec row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'rec|true', 'other', 'rec row here: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|truefalse', 'other', 'rec row here: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'rec|filtertrue', 'other', 'rec row here: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'rec|orfilter', 'other', 'rec row here: gm1one fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|plain', 'other', 'ref row here: none fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filter', 'other', 'ref row here: key fresh plain', 'modify');
        Cells.ObserveWrite(Observer, 'ref|true', 'other', 'ref row here: none fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|truefalse', 'other', 'ref row here: none fresh truefalse', 'modify');
        Cells.ObserveWrite(Observer, 'ref|filtertrue', 'other', 'ref row here: key fresh true', 'modify');
        Cells.ObserveWrite(Observer, 'ref|orfilter', 'other', 'ref row here: gm1one fresh plain', 'modify');
        Observer.Expect('rec|plain', 'DB:RecordChanged, other');
        Observer.Expect('rec|filter', 'DB:RecordChanged, other');
        Observer.Expect('rec|true', 'DB:RecordChanged, other');
        Observer.Expect('rec|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('rec|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('rec|orfilter', 'DB:RecordChanged, other');
        Observer.Expect('ref|plain', 'DB:RecordChanged, other');
        Observer.Expect('ref|filter', 'DB:RecordChanged, other');
        Observer.Expect('ref|true', 'DB:RecordChanged, other');
        Observer.Expect('ref|truefalse', 'DB:RecordChanged, other');
        Observer.Expect('ref|filtertrue', 'DB:RecordChanged, other');
        Observer.Expect('ref|orfilter', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: No lock: the write raises DB:RecordChanged (the control beside these cells; the pin is
    //   StaleInsertBuffer_S0_NothingBetween for Modify(false), InsertBuffer_Delete_NoLock for Delete(false)).
    [Test]
    procedure ModifyFalse_NoLock()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'nolock', 'here', '', 'modify');
        Observer.Expect('nolock', 'DB:RecordChanged, other');
        Observer.Verify();
    end;

    // CLAIM: No lock: the write raises DB:RecordChanged (the control beside these cells; the pin is
    //   StaleInsertBuffer_S0_NothingBetween for Modify(false), InsertBuffer_Delete_NoLock for Delete(false)).
    [Test]
    procedure Delete_NoLock()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLx Cells";
    begin
        Cells.ObserveWrite(Observer, 'nolock', 'here', '', 'delete');
        Observer.Expect('nolock', 'DB:RecordChanged, other');
        Observer.Verify();
    end;
}

codeunit 76131 "REC RefLx Cells"
{
    var
        NoErrorTxt: Label 'REC_REFLX_NO_ERROR', Locked = true;

    /// <summary>One cell: the Insert buffer of Row, the other variable's committed Modify, the lock steps, then the write through Row.</summary>
    procedure ObserveWrite(var Observer: Codeunit "Probe Observer"; Cell: Text; BufferCompany: Text; LockSteps: Text; Write: Text)
    var
        Row: Record "REC RefLx Row";
        InCompany: Text[30];
        Outcome: Text;
    begin
        InCompany := CompanyOf(BufferCompany);
        DeleteRows(InCompany);
        InsertOtherRows(InCompany);
        Commit();
        if InCompany <> '' then
            Row.ChangeCompany(InCompany);
        Row.Id := 1;
        Row.Kind := 'A';
        Row.Body := 'start';
        Row.Insert(false);
        ModifyRowOne(InCompany);
        Commit();
        RunSteps(LockSteps);
        Row.Body := 'stale';
        asserterror begin
            if Write = 'delete' then
                Row.Delete(false)
            else
                Row.Modify(false);
            Outcome := 'written, ' + StoredBody(InCompany);
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() <> NoErrorTxt then
            Outcome := GetLastErrorCode() + ', ' + StoredBody(InCompany);
        ClearLastError();
        Observer.Observe(Cell, Outcome);
        DeleteRows(InCompany);
        Commit();
    end;

    local procedure InsertOtherRows(InCompany: Text[30])
    var
        Row: Record "REC RefLx Row";
        Side: Record "REC RefLx Side";
        i: Integer;
    begin
        if InCompany <> '' then
            Row.ChangeCompany(InCompany);
        for i := 1 to 3 do begin
            Side.Id := i;
            Side.Kind := KindOf(i);
            Side.Insert(false);
            if i > 1 then begin
                Row.Id := i;
                Row.Kind := KindOf(i);
                Row.Insert(false);
            end;
        end;
    end;

    local procedure KindOf(i: Integer): Code[10]
    begin
        exit(CopyStr('ABC', i, 1));
    end;

    local procedure ModifyRowOne(InCompany: Text[30])
    var
        Row: Record "REC RefLx Row";
    begin
        if InCompany <> '' then
            Row.ChangeCompany(InCompany);
        Row.Get(1);
        Row.Body := 'other';
        Row.Modify(false);
    end;

    local procedure DeleteRows(InCompany: Text[30])
    var
        Row: Record "REC RefLx Row";
        Side: Record "REC RefLx Side";
    begin
        if InCompany <> '' then
            Row.ChangeCompany(InCompany);
        Row.DeleteAll();
        Side.DeleteAll();
    end;

    local procedure RunSteps(LockSteps: Text)
    var
        LockStep: Text;
    begin
        if LockSteps = '' then
            exit;
        foreach LockStep in LockSteps.Split('; ') do
            if LockStep = 'get' then
                GetRowOne()
            else
                RunStep(LockStep.Split(': ').Get(1), LockStep.Split(': ').Get(2));
    end;

    local procedure GetRowOne()
    var
        Row: Record "REC RefLx Row";
    begin
        Row.Get(1);
    end;

    /// <summary>The locks of one step, all through one variable of this call.</summary>
    local procedure RunStep(Target: Text; Locks: Text)
    var
        Row: Record "REC RefLx Row";
        Side: Record "REC RefLx Side";
        Ref: RecordRef;
        InCompany: Text[30];
        OneLock: Text;
        Words: List of [Text];
        TableNo: Integer;
    begin
        Words := Target.Split(' ');
        InCompany := CompanyOf(Words.Get(3));
        if Words.Get(2) = 'row' then
            TableNo := Database::"REC RefLx Row"
        else
            TableNo := Database::"REC RefLx Side";
        if Words.Get(1) = 'ref' then
            if InCompany <> '' then
                Ref.Open(TableNo, false, InCompany)
            else
                Ref.Open(TableNo)
        else
            if InCompany <> '' then
                Row.ChangeCompany(InCompany);
        foreach OneLock in Locks.Split(' + ') do begin
            Words := OneLock.Split(' ');
            case Target.Split(' ').Get(1) + Target.Split(' ').Get(2) of
                'refrow', 'refside':
                    LockRef(Ref, Words.Get(1), Words.Get(2), Words.Get(3));
                'recrow':
                    LockRow(Row, Words.Get(1), Words.Get(2), Words.Get(3));
                'recside':
                    LockSide(Side, Words.Get(1), Words.Get(2), Words.Get(3));
                else
                    Error('Unknown step %1.', Target);
            end;
        end;
    end;

    local procedure LockRow(var Row: Record "REC RefLx Row"; Filter: Text; Position: Text; Arguments: Text)
    begin
        case Filter of
            'none', 'same':
                ;
            'clear':
                Row.Reset();
            'key':
                Row.SetRange(Id, 1);
            'key2':
                Row.SetRange(Id, 2);
            'key3':
                Row.SetRange(Id, 3);
            'g0both':
                begin
                    Row.FilterGroup(0);
                    Row.SetRange(Id, 1);
                    Row.SetRange(Kind, 'A');
                    Row.FilterGroup(0);
                end;
            'g0one':
                begin
                    Row.FilterGroup(0);
                    Row.SetRange(Id, 1);
                    Row.SetRange(Kind, 'B');
                    Row.FilterGroup(0);
                end;
            'g0neither':
                begin
                    Row.FilterGroup(0);
                    Row.SetRange(Id, 2);
                    Row.SetRange(Kind, 'B');
                    Row.FilterGroup(0);
                end;
            'g2both':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Id, 1);
                    Row.SetRange(Kind, 'A');
                    Row.FilterGroup(0);
                end;
            'g2one':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Id, 1);
                    Row.SetRange(Kind, 'B');
                    Row.FilterGroup(0);
                end;
            'g2neither':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Id, 2);
                    Row.SetRange(Kind, 'B');
                    Row.FilterGroup(0);
                end;
            'gm1both':
                begin
                    Row.FilterGroup(-1);
                    Row.SetRange(Id, 1);
                    Row.SetRange(Kind, 'A');
                    Row.FilterGroup(0);
                end;
            'gm1one':
                begin
                    Row.FilterGroup(-1);
                    Row.SetRange(Id, 1);
                    Row.SetRange(Kind, 'B');
                    Row.FilterGroup(0);
                end;
            'gm1neither':
                begin
                    Row.FilterGroup(-1);
                    Row.SetRange(Id, 2);
                    Row.SetRange(Kind, 'B');
                    Row.FilterGroup(0);
                end;
            else
                Error('Unknown filter %1.', Filter);
        end;
        if Position = 'find' then
            if Row.FindFirst() then;
        case Arguments of
            'plain':
                Row.LockTable();
            'true':
                Row.LockTable(true);
            'truefalse':
                Row.LockTable(true, false);
            else
                Error('Unknown arguments %1.', Arguments);
        end;
    end;

    local procedure LockSide(var Side: Record "REC RefLx Side"; Filter: Text; Position: Text; Arguments: Text)
    begin
        case Filter of
            'none', 'same':
                ;
            'clear':
                Side.Reset();
            'key':
                Side.SetRange(Id, 1);
            'key2':
                Side.SetRange(Id, 2);
            'key3':
                Side.SetRange(Id, 3);
            'g0both':
                begin
                    Side.FilterGroup(0);
                    Side.SetRange(Id, 1);
                    Side.SetRange(Kind, 'A');
                    Side.FilterGroup(0);
                end;
            'g0one':
                begin
                    Side.FilterGroup(0);
                    Side.SetRange(Id, 1);
                    Side.SetRange(Kind, 'B');
                    Side.FilterGroup(0);
                end;
            'g0neither':
                begin
                    Side.FilterGroup(0);
                    Side.SetRange(Id, 2);
                    Side.SetRange(Kind, 'B');
                    Side.FilterGroup(0);
                end;
            'g2both':
                begin
                    Side.FilterGroup(2);
                    Side.SetRange(Id, 1);
                    Side.SetRange(Kind, 'A');
                    Side.FilterGroup(0);
                end;
            'g2one':
                begin
                    Side.FilterGroup(2);
                    Side.SetRange(Id, 1);
                    Side.SetRange(Kind, 'B');
                    Side.FilterGroup(0);
                end;
            'g2neither':
                begin
                    Side.FilterGroup(2);
                    Side.SetRange(Id, 2);
                    Side.SetRange(Kind, 'B');
                    Side.FilterGroup(0);
                end;
            'gm1both':
                begin
                    Side.FilterGroup(-1);
                    Side.SetRange(Id, 1);
                    Side.SetRange(Kind, 'A');
                    Side.FilterGroup(0);
                end;
            'gm1one':
                begin
                    Side.FilterGroup(-1);
                    Side.SetRange(Id, 1);
                    Side.SetRange(Kind, 'B');
                    Side.FilterGroup(0);
                end;
            'gm1neither':
                begin
                    Side.FilterGroup(-1);
                    Side.SetRange(Id, 2);
                    Side.SetRange(Kind, 'B');
                    Side.FilterGroup(0);
                end;
            else
                Error('Unknown filter %1.', Filter);
        end;
        if Position = 'find' then
            if Side.FindFirst() then;
        case Arguments of
            'plain':
                Side.LockTable();
            'true':
                Side.LockTable(true);
            'truefalse':
                Side.LockTable(true, false);
            else
                Error('Unknown arguments %1.', Arguments);
        end;
    end;

    local procedure LockRef(var Ref: RecordRef; Filter: Text; Position: Text; Arguments: Text)
    begin
        case Filter of
            'none', 'same':
                ;
            'clear':
                Ref.Reset();
            'key':
                Ref.Field(1).SetRange(1);
            'key2':
                Ref.Field(1).SetRange(2);
            'key3':
                Ref.Field(1).SetRange(3);
            'g0both':
                begin
                    Ref.FilterGroup(0);
                    Ref.Field(1).SetRange(1);
                    Ref.Field(2).SetRange('A');
                    Ref.FilterGroup(0);
                end;
            'g0one':
                begin
                    Ref.FilterGroup(0);
                    Ref.Field(1).SetRange(1);
                    Ref.Field(2).SetRange('B');
                    Ref.FilterGroup(0);
                end;
            'g0neither':
                begin
                    Ref.FilterGroup(0);
                    Ref.Field(1).SetRange(2);
                    Ref.Field(2).SetRange('B');
                    Ref.FilterGroup(0);
                end;
            'g2both':
                begin
                    Ref.FilterGroup(2);
                    Ref.Field(1).SetRange(1);
                    Ref.Field(2).SetRange('A');
                    Ref.FilterGroup(0);
                end;
            'g2one':
                begin
                    Ref.FilterGroup(2);
                    Ref.Field(1).SetRange(1);
                    Ref.Field(2).SetRange('B');
                    Ref.FilterGroup(0);
                end;
            'g2neither':
                begin
                    Ref.FilterGroup(2);
                    Ref.Field(1).SetRange(2);
                    Ref.Field(2).SetRange('B');
                    Ref.FilterGroup(0);
                end;
            'gm1both':
                begin
                    Ref.FilterGroup(-1);
                    Ref.Field(1).SetRange(1);
                    Ref.Field(2).SetRange('A');
                    Ref.FilterGroup(0);
                end;
            'gm1one':
                begin
                    Ref.FilterGroup(-1);
                    Ref.Field(1).SetRange(1);
                    Ref.Field(2).SetRange('B');
                    Ref.FilterGroup(0);
                end;
            'gm1neither':
                begin
                    Ref.FilterGroup(-1);
                    Ref.Field(1).SetRange(2);
                    Ref.Field(2).SetRange('B');
                    Ref.FilterGroup(0);
                end;
            else
                Error('Unknown filter %1.', Filter);
        end;
        if Position = 'find' then
            if Ref.FindFirst() then;
        case Arguments of
            'plain':
                Ref.LockTable();
            'true':
                Ref.LockTable(true);
            'truefalse':
                Ref.LockTable(true, false);
            else
                Error('Unknown arguments %1.', Arguments);
        end;
    end;

    /// <summary>Blank for the company of the session; the Company table is read only for another one.</summary>
    local procedure CompanyOf(Name: Text): Text[30]
    var
        Company: Record Company;
    begin
        if Name = 'here' then
            exit('');
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(Company.Name);
    end;

    local procedure StoredBody(InCompany: Text[30]): Text
    var
        Stored: Record "REC RefLx Row";
    begin
        if InCompany <> '' then
            Stored.ChangeCompany(InCompany);
        if not Stored.Get(1) then
            exit('no row');
        exit(Stored.Body);
    end;
}
