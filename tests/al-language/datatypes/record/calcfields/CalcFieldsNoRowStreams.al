// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer; table "REC CalcFields Blob Row" and codeunit "REC CalcFields Blob Run" of LTBACFLib.Codeunit.al
// BC versions: 27.5+
//
// Area: a stream opened on the unsaved Blob of a record that has no row, used after a step that may give the record a new Blob
//   (al-runner issue 11730). Cells: 5 states of the record (never inserted with and without a key, its row deleted before and after
//   the value came, or by another variable) x 11 steps x temporary record or record of a database table, each for a value assigned
//   from another record and for one written through an OutStream.
// Facts: a Codeunit.Run that fails, a Rename that fails and a RecordRef.GetTable with SetTable always give the record a new Blob with
//   the same value: a stream opened before stays with the old one. A Codeunit.Run that succeeds does not. Another key and back (by :=,
//   Validate, Evaluate or SetPosition) and an Insert that fails do it only for a temporary record whose row was deleted, not for one
//   that was never inserted and not for a record of a database table.
//   CalcFields empties the Blob, because no row is there. After the failed Insert there is a row with an empty Blob, which another
//   variable inserted: a record of a database table keeps its value there, a temporary record loses it also there.
//   Assigned and written values behave alike.
//   CreateOutStream empties the content at once, so a record that gets its new Blob after it reads '' and stores an empty Blob.
// Skipped: a temporary record that has its row (TestRecordCalcFieldsWriters.al, CalcFields_StreamAcrossSplit_*, corpus pull request 2900).
codeunit 96318 "REC CalcFields No Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        CleanUp: Codeunit ALTFixtureCleanup;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_NoStep_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_KeyChanged_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'key');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_KeyValidated_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_KeyEvaluated_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_PositionSet_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'position');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_FailedInsert_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_FailedRun_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_SuccessfulRun_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_FailedRename_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_RecordRefRoundTrip_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_OtherKeyValidatedByFieldRef_Temporary()
    // Temporary record, never inserted, no key set. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'fresh', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_NoStep_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_KeyChanged_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'key');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_KeyValidated_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_KeyEvaluated_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_PositionSet_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'position');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_FailedInsert_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_FailedRun_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_SuccessfulRun_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_FailedRename_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_RecordRefRoundTrip_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_OtherKeyValidatedByFieldRef_Temporary()
    // Temporary record, never inserted. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'never', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_NoStep_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_KeyChanged_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'key');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_KeyValidated_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_KeyEvaluated_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_PositionSet_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'position');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_FailedInsert_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_FailedRun_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_SuccessfulRun_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_FailedRename_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_RecordRefRoundTrip_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_OtherKeyValidatedByFieldRef_Temporary()
    // Temporary record, its row deleted after the value came. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted after', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_NoStep_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_KeyChanged_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'key');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_KeyValidated_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_KeyEvaluated_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_PositionSet_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'position');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_FailedInsert_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_FailedRun_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_SuccessfulRun_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_FailedRename_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_RecordRefRoundTrip_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_OtherKeyValidatedByFieldRef_Temporary()
    // Temporary record, its row deleted before the value came. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted before', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_NoStep_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_KeyChanged_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'key');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_KeyValidated_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_KeyEvaluated_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_PositionSet_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'position');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_FailedInsert_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', '');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', '');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_FailedRun_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_SuccessfulRun_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', '-');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', '-');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_FailedRename_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_RecordRefRoundTrip_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_OtherKeyValidatedByFieldRef_Temporary()
    // Temporary record, its row deleted by another variable after the value came. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'deleted by other', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_NoStep()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_KeyChanged()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'key');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_KeyValidated()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_KeyEvaluated()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_PositionSet()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'position');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_FailedInsert()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', 'late');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', 'late');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_FailedRun()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_SuccessfulRun()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_FailedRename()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_RecordRefRoundTrip()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInsertedNoKey_OtherKeyValidatedByFieldRef()
    // Record of a database table, never inserted, no key set. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'fresh', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_NoStep()
    // Record of a database table, never inserted. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_KeyChanged()
    // Record of a database table, never inserted. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'key');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_KeyValidated()
    // Record of a database table, never inserted. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_KeyEvaluated()
    // Record of a database table, never inserted. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_PositionSet()
    // Record of a database table, never inserted. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'position');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_FailedInsert()
    // Record of a database table, never inserted. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', 'late');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', 'late');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_FailedRun()
    // Record of a database table, never inserted. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_SuccessfulRun()
    // Record of a database table, never inserted. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_FailedRename()
    // Record of a database table, never inserted. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_RecordRefRoundTrip()
    // Record of a database table, never inserted. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_NeverInserted_OtherKeyValidatedByFieldRef()
    // Record of a database table, never inserted. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'never', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_NoStep()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_KeyChanged()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'key');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_KeyValidated()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_KeyEvaluated()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_PositionSet()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'position');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_FailedInsert()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', 'late');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', 'late');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_FailedRun()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_SuccessfulRun()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_FailedRename()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_RecordRefRoundTrip()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedAfterValue_OtherKeyValidatedByFieldRef()
    // Record of a database table, its row deleted after the value came. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted after', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_NoStep()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_KeyChanged()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'key');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_KeyValidated()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_KeyEvaluated()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_PositionSet()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'position');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_FailedInsert()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', 'late');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', 'late');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_FailedRun()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_SuccessfulRun()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_FailedRename()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_RecordRefRoundTrip()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedBeforeValue_OtherKeyValidatedByFieldRef()
    // Record of a database table, its row deleted before the value came. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted before', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_NoStep()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', '');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_KeyChanged()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'key');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_KeyValidated()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'validate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_KeyEvaluated()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'evaluate');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_PositionSet()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'position');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_FailedInsert()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: an Insert that fails, because another variable inserted a row with the key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'failed insert');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', 'late');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', 'late');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_FailedRun()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'failed run');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_SuccessfulRun()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: a Codeunit.Run with the record that succeeds and changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'successful run');
        Observer.Expect('assigned, OutStream opened before, value', 'late');
        Observer.Expect('assigned, OutStream opened before, stored', 'late');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'late');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'late');
        Observer.Expect('written, OutStream opened before, stored', 'late');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'late');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_FailedRename()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: a Rename that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'failed rename');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_RecordRefRoundTrip()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'recordref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRowStream_DeletedByOther_OtherKeyValidatedByFieldRef()
    // Record of a database table, its row deleted by another variable after the value came. Between opening the stream and its use: another key value and back by FieldRef.Validate of a RecordRef, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'deleted by other', 'fieldref');
        Observer.Expect('assigned, OutStream opened before, value', 'new');
        Observer.Expect('assigned, OutStream opened before, stored', 'new');
        Observer.Expect('assigned, InStream opened before', 'new');
        Observer.Expect('assigned, InStream opened before, record written after', 'new');
        Observer.Expect('assigned, CalcFields', '-');
        Observer.Expect('written, OutStream opened before, value', 'new');
        Observer.Expect('written, OutStream opened before, stored', 'new');
        Observer.Expect('written, InStream opened before', 'new');
        Observer.Expect('written, InStream opened before, record written after', 'new');
        Observer.Expect('written, CalcFields', '-');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "REC CalcFields Blob Row";
    begin
        CleanUp.Initialize();
        Row.DeleteAll();
    end;

    local procedure TemporaryCells(var Observer: Codeunit "Probe Observer"; State: Text; Step: Text)
    var
        Row: Record "REC CalcFields Blob Row" temporary;
    begin
        Cells(Observer, Row, State, Step, 'assigned');
        Cells(Observer, Row, State, Step, 'written');
    end;

    local procedure StoredCells(var Observer: Codeunit "Probe Observer"; State: Text; Step: Text)
    var
        Row: Record "REC CalcFields Blob Row";
    begin
        Cells(Observer, Row, State, Step, 'assigned');
        Cells(Observer, Row, State, Step, 'written');
    end;

    // Fill: how the value 'new' came into the Blob, 'assigned' from another record's Blob or 'written' through an OutStream.
    // '-' is a Blob without a value.
    local procedure Cells(var Observer: Codeunit "Probe Observer"; var Row: Record "REC CalcFields Blob Row"; State: Text; Step: Text; Fill: Text)
    var
        OS: OutStream;
        IS: InStream;
        Part: Text;
    begin
        Prepare(Row, State, Fill);
        Row.Content.CreateOutStream(OS);
        DoStep(Row, Step);
        OS.WriteText('late');
        Observer.Observe(Fill + ', OutStream opened before, value', ValueOf(Row));
        Row.Key1 := 3;
        Row.Insert();
        Row.Get(3);
        Row.CalcFields(Content);
        Observer.Observe(Fill + ', OutStream opened before, stored', ValueOf(Row));

        Prepare(Row, State, Fill);
        Row.Content.CreateInStream(IS);
        DoStep(Row, Step);
        IS.ReadText(Part);
        Observer.Observe(Fill + ', InStream opened before', Part);

        Prepare(Row, State, Fill);
        Row.Content.CreateInStream(IS);
        DoStep(Row, Step);
        WriteInto(Row, 'late');
        Clear(Part);
        IS.ReadText(Part);
        Observer.Observe(Fill + ', InStream opened before, record written after', Part);
        Row.CalcFields(Content);
        Observer.Observe(Fill + ', CalcFields', ValueOf(Row));
    end;

    local procedure Prepare(var Row: Record "REC CalcFields Blob Row"; State: Text; Fill: Text)
    var
        Source: Record "REC CalcFields Blob Row" temporary;
    begin
        Row.Reset();
        Row.DeleteAll();
        Clear(Row);
        if State <> 'fresh' then
            Row.Key1 := 1;
        if State.StartsWith('deleted') then
            Row.Insert();
        if State = 'deleted before' then
            Row.Delete();
        if Fill = 'assigned' then begin
            WriteInto(Source, 'new');
            Row.Content := Source.Content;
        end else
            WriteInto(Row, 'new');
        case State of
            'deleted after':
                Row.Delete();
            'deleted by other':
                DeleteByOther(Row);
        end;
    end;

    local procedure DeleteByOther(var Row: Record "REC CalcFields Blob Row")
    var
        Other: Record "REC CalcFields Blob Row";
        OtherTemporary: Record "REC CalcFields Blob Row" temporary;
    begin
        if Row.IsTemporary() then begin
            OtherTemporary.Copy(Row, true);
            OtherTemporary.Delete();
            exit;
        end;
        Other.Get(Row.Key1);
        Other.Delete();
    end;

    local procedure DoStep(var Row: Record "REC CalcFields Blob Row"; Step: Text)
    var
        Other: Record "REC CalcFields Blob Row";
        OtherTemporary: Record "REC CalcFields Blob Row" temporary;
        Ref: RecordRef;
        KeyField: FieldRef;
        Position: Text;
    begin
        case Step of
            'key':
                begin
                    Row.Key1 := 2;
                    Row.Key1 := 1;
                end;
            'validate':
                begin
                    Row.Validate(Key1, 2);
                    Row.Validate(Key1, 1);
                end;
            'evaluate':
                begin
                    Evaluate(Row.Key1, '2');
                    Evaluate(Row.Key1, '1');
                end;
            'position':
                begin
                    Position := Row.GetPosition(false);
                    Other.Key1 := 2;
                    Row.SetPosition(Other.GetPosition(false));
                    Row.SetPosition(Position);
                end;
            'failed insert':
                begin
                    if Row.IsTemporary() then begin
                        OtherTemporary.Copy(Row, true);
                        Clear(OtherTemporary.Content);
                        OtherTemporary.Insert();
                    end else begin
                        Other.Key1 := Row.Key1;
                        Other.Insert();
                    end;
                    if Row.Insert() then
                        Error('Insert must fail');
                end;
            'failed run':
                begin
                    Row.Info := 'failed run';
                    Commit();
                    if Codeunit.Run(Codeunit::"REC CalcFields Blob Run", Row) then
                        Error('Codeunit.Run must fail');
                end;
            'successful run':
                begin
                    Row.Info := 'successful run';
                    Commit();
                    if not Codeunit.Run(Codeunit::"REC CalcFields Blob Run", Row) then
                        Error('Codeunit.Run must succeed');
                end;
            'failed rename':
                begin
                    Commit();
                    asserterror Row.Rename(2);
                end;
            'recordref':
                begin
                    Ref.GetTable(Row);
                    Ref.SetTable(Row);
                end;
            'fieldref':
                begin
                    Ref.GetTable(Row);
                    KeyField := Ref.Field(1);
                    KeyField.Validate(2);
                    KeyField.Validate(1);
                    Ref.SetTable(Row);
                end;
        end;
    end;

    local procedure WriteInto(var Row: Record "REC CalcFields Blob Row"; Value: Text)
    var
        OS: OutStream;
    begin
        Row.Content.CreateOutStream(OS);
        OS.WriteText(Value);
    end;

    local procedure ValueOf(var Row: Record "REC CalcFields Blob Row") Value: Text
    var
        IS: InStream;
    begin
        if not Row.Content.HasValue() then
            exit('-');
        Row.Content.CreateInStream(IS);
        IS.ReadText(Value);
    end;
}
