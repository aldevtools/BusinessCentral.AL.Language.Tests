// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 76606 and 76607
// Probe: the SystemRowVersion a re-read of a row gives after the open transaction inserted the row and something later sent it to the
// database, for the shapes next to the one RowVersionWrites.al pins (a Get re-read after a Get of another table). Each test inserts row 1
// of "RVR Row" into an emptied, committed table and keeps Before := the SystemRowVersion of the Insert buffer. Then one send step
// (another table's Insert and Modify as in AL Runner issue 8993, the same with only an Insert or with a Commit after it, a Commit alone,
// a Modify of another committed row of the same table, or nothing), then one re-read (Get, FindFirst, FindSet, Find('-'), Next,
// RecordRef.Open + FindFirst + Field(0).Value as in the issue, Get then RecordRef.GetTable + Field(0).Value, an assignment copy and a Copy
// of a Get buffer). Only one re-read per test: a read of the table sends a pending Insert itself. The OwnBuffer tests read the record's
// own buffer after its Insert and Modify, and copies of an Insert buffer, with no re-read.
// Only relations are asserted (same, greater, less): row version numbers differ per database.
// Observation names: before/0 is Before against 0, read/0 and read/before the re-read (or buffer) value against 0 and against Before.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three): the Insert buffer already holds a SystemRowVersion above 0, and every
// re-read in every send shape (and with no send) gives that same value: the send does not change it. Copies (:= and Copy) keep it.
// The record's own Modify gives its buffer a greater value, for an unsent Insert as well as after a Commit.
// The NoBuffer/Buffer tests (procedure Unbuffered) insert row 1, then row 1 of "RVR Other Row" plus its Modify or a Get, then re-read
// row 1, then Get the other row (read/other) and insert and Get row 2 (read/later). Measured on BC 27.5, 28.5 and 29.0 (the same on all
// three): when the test never reads the Insert buffer's SystemRowVersion (NoBuffer, the shape of AL Runner issue 8993), the re-read
// gives a value above 0 that is greater than the other table's row, inserted after it, and less than row 2. When the test reads the
// Insert buffer first (Buffer), the re-read gives that buffer value, and it is less than the other table's row and row 2.
// BC versions: 27+

codeunit 56797 "RVR ReRead Shapes Get"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReRead_OtherInsertModify_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Run(Observer, 'other', 'get');
        Observer.Expect('before/0', 'greater');
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/before', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure ReRead_SameTableModify_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Run(Observer, 'same', 'get');
        Observer.Expect('before/0', 'greater');
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/before', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure ReRead_NoSend_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Run(Observer, 'none', 'get');
        Observer.Expect('before/0', 'greater');
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/before', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure ReRead_OtherInsertOnly_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Run(Observer, 'otherinsert', 'get');
        Observer.Expect('before/0', 'greater');
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/before', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure ReRead_OtherInsertModifyCommit_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Run(Observer, 'othercommit', 'get');
        Observer.Expect('before/0', 'greater');
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/before', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure NoBuffer_OtherInsertModify_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Unbuffered(Observer, 'modify', 'get', false);
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/other', 'greater');
        Observer.Expect('read/later', 'less');
        Observer.Verify();
    end;

    [Test]
    procedure Buffer_OtherInsertGet_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Unbuffered(Observer, 'get', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('read/before', 'same');
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/other', 'less');
        Observer.Expect('read/later', 'less');
        Observer.Verify();
    end;

    [Test]
    procedure NoBuffer_OtherInsertGet_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Unbuffered(Observer, 'get', 'get', false);
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/other', 'greater');
        Observer.Expect('read/later', 'less');
        Observer.Verify();
    end;
}
