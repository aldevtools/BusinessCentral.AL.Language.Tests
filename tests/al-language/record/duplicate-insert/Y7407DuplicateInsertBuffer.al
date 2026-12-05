// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-method
// Scope: in-scope
// local object: the insert counts and the keys are what is under test, so the probe needs its own tables
// Fixtures used: Probe Observer (codeunit 69160); own tables 99671 to 99673, 99675, test codeunit 99671, codeunit 99675
// Probe (al-runner issue 7407): when does a statement-form Insert of an existing key raise, and which row can it duplicate? The corpus pins
//   that a duplicate Insert into a table without a Blob field raises at the next access to the table, at Commit or at the end of the test
//   (errors/last-error/InsertDuplicateKeyExcludeFlag.al, record/TestRecordRuntimeTextsAndViews.al), for a few inserts in a row. It does not pin
//   what happens once more inserts went into the table in the same transaction (Microsoft Learn: BufferedInsertEnabled, "up to 5 rows will be
//   buffered in the table queue before they are inserted"). Cells: the duplicate as the 2nd to the 7th insert of one transaction (a row still
//   in the buffer, and a row already sent when the buffer filled), with and without a Commit before, an Enum key, a table with a Blob field as
//   the control, and the shape of the report: the same four inserts a second time.
// Readings per cell: whether the statement after the duplicate Insert is reached inside the asserterror (the Insert raised at once or not),
//   the error text and code, and the rows in the table after the asserterror.
// TransactionModel cells (al-runner issue 10317): a duplicate-key Insert into "LT DB Row" whose error is still deferred when an
//   AutoRollback test ends, when the test reads the table, and when it calls Commit (also a Commit ignored by
//   [CommitBehavior(CommitBehavior::Ignore)]); the same reads under an explicit AutoCommit and under None; the Blob table and an
//   AutoIncrement table as controls. Facts in plain words: an AutoRollback test that ends with the error still deferred passes, and the
//   next test finds no row; a read raises the deferred error under every model that can write; a Commit under AutoRollback raises
//   "Tests cannot call the Commit function ..." with code TestExplicitCommitNotAllowed and not the duplicate error, the same text and code
//   with nothing written, after a plain Insert, from a callee, from a [CommitBehavior(CommitBehavior::Error)] callee and with the error of a
//   year-1700 Date (outside the SQL datetime range) still deferred, in a TryFunction and in Codeunit.Run (both return false); an ignored Commit returns and the next read raises the
//   duplicate error; under None the first Insert already fails with "A transaction must be started ...". The default and AutoCommit
//   tests that END with the error still deferred fail, so they live in the isolation probe app (tests/al-language-isolation-probe,
//   "Isol Probe Fixture" T8, T10, T12-T17), run by the Windows nightly.
// BC versions: 27, 28, 29

enum 99671 "LT DB Kind"
{
    Extensible = true;
    value(0; Alpha) { }
    value(1; Beta) { }
    value(2; Gamma) { }
    value(3; Delta) { }
}

table 99671 "LT DB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Note; Text[30]) { }
        field(3; Day; Date) { }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

table 99672 "LT DB Kind Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Enum "LT DB Kind") { }
        field(2; Note; Text[30]) { }
    }

    keys { key(PK; Kind) { Clustered = true; } }
}

table 99673 "LT DB Blob Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Data; Blob) { }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

// Control for the TransactionModel cells: a table with an AutoIncrement field (not in the key) and no Blob field.
table 99675 "LT DB AutoInc Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Seq; Integer) { AutoIncrement = true; }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

codeunit 99671 "LT DB Duplicate Buffer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure InsertRows(Count: Integer)
    var
        Row: Record "LT DB Row";
        i: Integer;
    begin
        for i := 1 to Count do begin
            Row.Init();
            Row.Code := 'K' + Format(i);
            Row.Insert();
        end;
    end;

    // Inserts Rows rows, commits after CommitAfter of them (0: no Commit), then inserts the key DupOf again inside an asserterror
    // that reads the table afterwards.
    local procedure DuplicateAfter(var Observer: Codeunit "Probe Observer"; Rows: Integer; CommitAfter: Integer; DupOf: Code[10])
    var
        Row: Record "LT DB Row";
        Dup: Record "LT DB Row";
        i: Integer;
    begin
        Row.DeleteAll();
        Commit();
        for i := 1 to Rows do begin
            Row.Init();
            Row.Code := 'K' + Format(i);
            Row.Insert();
            if i = CommitAfter then
                Commit();
        end;
        asserterror
        begin
            Dup.Init();
            Dup.Code := DupOf;
            Dup.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
            Observer.Observe('count read', Format(Row.Count()));
        end;
        Observer.ObserveError('duplicate');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
    end;

    [Test]
    procedure Dup_2ndInsert_OfFirstRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 1, 0, 'K1');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_3rdInsert_OfFirstRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 2, 0, 'K1');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_4thInsert_OfFirstRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 3, 0, 'K1');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_5thInsert_OfFirstRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 4, 0, 'K1');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_6thInsert_OfFirstRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 5, 0, 'K1');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_7thInsert_OfFirstRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 6, 0, 'K1');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_6thInsert_OfLastRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 5, 0, 'K5');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K5''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_7thInsert_OfFourthRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 6, 0, 'K4');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K4''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_3rdInsert_OfCommittedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 2, 1, 'K1');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_6thInsert_OfCommittedRow_CommitAfter3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 5, 3, 'K1');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_6thInsert_OfRowAfterCommit_CommitAfter2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 5, 2, 'K4');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K4''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Dup_5thInsert_OfCommittedRow_CommitAfter4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DuplicateAfter(Observer, 4, 4, 'K1');
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '4');
        Observer.Verify();
    end;

    // The report: one call inserts four rows, the second call inserts the same four keys, no Commit, nothing reads the table in between.
    [Test]
    procedure Report_FourRowsTwice_NoRead()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        Row.DeleteAll();
        Commit();
        InsertRows(4);
        asserterror
        begin
            InsertRows(4);
            Observer.Observe('second call finished without an error', 'yes');
        end;
        Observer.ObserveError('second call');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('second call|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('second call|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FiveRowsTwice_NoRead()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        Row.DeleteAll();
        Commit();
        InsertRows(5);
        asserterror
        begin
            InsertRows(5);
            Observer.Observe('second call finished without an error', 'yes');
        end;
        Observer.ObserveError('second call');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('second call|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('second call|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FourRowsTwice_CommitBetween()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        Row.DeleteAll();
        Commit();
        InsertRows(4);
        Commit();
        InsertRows(4);
        Observer.Observe('second call finished without an error', 'yes');
        asserterror if Row.Count() = 0 then;
        Observer.ObserveError('first read after the second call');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('second call finished without an error', 'yes');
        Observer.Expect('first read after the second call|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''K1''');
        Observer.Expect('first read after the second call|code', 'DB:RecordExists');
        Observer.Expect('rows after', '4');
        Observer.Verify();
    end;

    // The same cells with an Enum primary key (the report's table).
    local procedure InsertKinds(Count: Integer)
    var
        Row: Record "LT DB Kind Row";
        i: Integer;
    begin
        for i := 0 to Count - 1 do begin
            Row.Init();
            Row.Kind := Enum::"LT DB Kind".FromInteger(i);
            Row.Insert();
        end;
    end;

    [Test]
    procedure EnumKey_FourRowsTwice_NoRead()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Kind Row";
    begin
        Row.DeleteAll();
        Commit();
        InsertKinds(4);
        asserterror
        begin
            InsertKinds(4);
            Observer.Observe('second call finished without an error', 'yes');
        end;
        Observer.ObserveError('second call');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('second call|text', 'The record in table LT DB Kind Row already exists. Identification fields and values: Kind=''Alpha''');
        Observer.Expect('second call|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure EnumKey_2ndInsert_Dup_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Kind Row";
    begin
        Row.DeleteAll();
        Commit();
        InsertKinds(1);
        asserterror
        begin
            InsertKinds(1);
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
            Observer.Observe('count read', Format(Row.Count()));
        end;
        Observer.ObserveError('duplicate');
        Row.DeleteAll();
        Commit();
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('duplicate|text', 'The record in table LT DB Kind Row already exists. Identification fields and values: Kind=''Alpha''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    // Control: a table with a Blob field raises at the Insert itself.
    [Test]
    procedure BlobTable_2ndInsert_Dup()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Blob Row";
    begin
        Row.DeleteAll();
        Commit();
        Row.Init();
        Row.Code := 'B1';
        Row.Insert();
        asserterror
        begin
            Row.Init();
            Row.Code := 'B1';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
        end;
        Observer.ObserveError('duplicate');
        Row.DeleteAll();
        Commit();
        Observer.Expect('duplicate|text', 'The record in table LT DB Blob Row already exists. Identification fields and values: Code=''B1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    // TransactionModel cells (al-runner issue 10317). Under AutoRollback the test's writes are rolled back when it ends, so these tests
    // neither clean up nor call a real Commit. Keys are their own (ARB, ACM, DEF, NON), so the tests above are not affected.
    // A test that ends with the duplicate's error still deferred passes under AutoRollback; the next test (default model) reads the table.
    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_DupAtEnd_TestPasses()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        Row.Init();
        Row.Code := 'ARB1';
        Row.Insert();
        Row.Init();
        Row.Code := 'ARB1';
        Row.Insert();
        Observer.Observe('second Insert returned', 'yes');
        Observer.Expect('second Insert returned', 'yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxAutoRollback_DupAtEnd_NextTestFindsNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        Observer.Observe('row ARB1 of the test before found', Format(Row.Get('ARB1')));
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('row ARB1 of the test before found', 'No');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_DupThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ARB3';
            Row.Insert();
            Row.Init();
            Row.Code := 'ARB3';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
            Observer.Observe('count read', Format(Row.Count()));
        end;
        Observer.ObserveError('read');
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('read|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''ARB3''');
        Observer.Expect('read|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_DupThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ARB4';
            Row.Insert();
            Row.Init();
            Row.Code := 'ARB4';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
            Commit();
            Observer.Observe('Commit returned', 'yes');
            Observer.Observe('count read', Format(Row.Count()));
        end;
        Observer.ObserveError('Commit');
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    // The same Commit without a deferred duplicate: the code of the AutoRollback refusal in the other states.
    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_NothingWrittenThenCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror
        begin
            Commit();
            Observer.Observe('Commit returned', 'yes');
        end;
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_PlainInsertThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ARC1';
            Row.Insert();
            Commit();
            Observer.Observe('Commit returned', 'yes');
        end;
        Observer.ObserveError('Commit');
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_PlainInsertThenCommitInCallee()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ARC2';
            Row.Insert();
            CommitInCallee();
            Observer.Observe('Commit returned', 'yes');
        end;
        Observer.ObserveError('Commit');
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_PlainInsertThenCommitUnderErrorBehavior()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ARC3';
            Row.Insert();
            CommitUnderErrorBehavior();
            Observer.Observe('Commit returned', 'yes');
        end;

    // A date the SQL column cannot hold, its error still deferred, then Commit.
    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_SqlRangeDateThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ARC4';
            Row.Day := DMY2Date(1, 1, 1700);
            Row.Insert();
            Observer.Observe('statement after the Insert reached', 'yes');
            Commit();
            Observer.Observe('Commit returned', 'yes');
        end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_CommitInTryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('TryFunction result', Format(TryCommit()));
        Observer.ObserveError('Commit');
        Observer.Expect('TryFunction result', 'false');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_CommitInCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Codeunit.Run result', Format(Codeunit.Run(Codeunit::"LT DB Committer")));
        Observer.ObserveError('Commit');
        Observer.Expect('Codeunit.Run result', 'false');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;
        Observer.ObserveError('Commit');
        Observer.Expect('statement after the Insert reached', 'yes');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;
        Observer.ObserveError('Commit');
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_DupThenIgnoredCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ARB5';
            Row.Insert();
            Row.Init();
            Row.Code := 'ARB5';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
            CommitIgnored();
            Observer.Observe('ignored Commit returned', 'yes');
            Observer.Observe('count read', Format(Row.Count()));
        end;
        Observer.ObserveError('read after ignored Commit');
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('ignored Commit returned', 'yes');
        Observer.Expect('read after ignored Commit|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''ARB5''');
        Observer.Expect('read after ignored Commit|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_DupThenIgnoredCommitAtEnd_TestPasses()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        Row.Init();
        Row.Code := 'ARB6';
        Row.Insert();
        Row.Init();
        Row.Code := 'ARB6';
        Row.Insert();
        CommitIgnored();
        Observer.Observe('ignored Commit returned', 'yes');
        Observer.Expect('ignored Commit returned', 'yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxAutoRollback_DupThenIgnoredCommitAtEnd_NextTestFindsNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        Observer.Observe('row ARB6 of the test before found', Format(Row.Get('ARB6')));
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('row ARB6 of the test before found', 'No');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_BlobTable_Dup()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Blob Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ARB8';
            Row.Insert();
            Row.Init();
            Row.Code := 'ARB8';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
        end;
        Observer.ObserveError('duplicate');
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('duplicate|text', 'The record in table LT DB Blob Row already exists. Identification fields and values: Code=''ARB8''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxAutoRollback_AutoIncTable_Dup()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB AutoInc Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ARB9';
            Row.Insert();
            Row.Init();
            Row.Code := 'ARB9';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
        end;
        Observer.ObserveError('duplicate');
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('duplicate|text', 'The record in table LT DB AutoInc Row already exists. Identification fields and values: Code=''ARB9''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    // The same reads under an explicit [TransactionModel(TransactionModel::AutoCommit)].
    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure TxAutoCommit_DupThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ACM1';
            Row.Insert();
            Row.Init();
            Row.Code := 'ACM1';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
            Observer.Observe('count read', Format(Row.Count()));
        end;
        Observer.ObserveError('read');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('read|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''ACM1''');
        Observer.Expect('read|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure TxAutoCommit_DupThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ACM2';
            Row.Insert();
            Row.Init();
            Row.Code := 'ACM2';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
            Commit();
            Observer.Observe('Commit returned', 'yes');
            Observer.Observe('count read', Format(Row.Count()));
        end;
        Observer.ObserveError('Commit');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('Commit|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''ACM2''');
        Observer.Expect('Commit|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure TxAutoCommit_DupThenIgnoredCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ACM3';
            Row.Insert();
            Row.Init();
            Row.Code := 'ACM3';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
            CommitIgnored();
            Observer.Observe('ignored Commit returned', 'yes');
            Observer.Observe('count read', Format(Row.Count()));
        end;
        Observer.ObserveError('read after ignored Commit');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('ignored Commit returned', 'yes');
        Observer.Expect('read after ignored Commit|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''ACM3''');
        Observer.Expect('read after ignored Commit|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure TxAutoCommit_BlobTable_Dup()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Blob Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ACM4';
            Row.Insert();
            Row.Init();
            Row.Code := 'ACM4';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
        end;
        Observer.ObserveError('duplicate');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('duplicate|text', 'The record in table LT DB Blob Row already exists. Identification fields and values: Code=''ACM4''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure TxAutoCommit_AutoIncTable_Dup()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB AutoInc Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'ACM5';
            Row.Insert();
            Row.Init();
            Row.Code := 'ACM5';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
        end;
        Observer.ObserveError('duplicate');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('duplicate|text', 'The record in table LT DB AutoInc Row already exists. Identification fields and values: Code=''ACM5''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    // The default model (no attribute): the read and the Commit are pinned in record/TestRecordRuntimeTextsAndViews.al; these add the
    // ignored Commit and the AutoIncrement control.
    [Test]
    procedure TxDefault_DupThenIgnoredCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'DEF1';
            Row.Insert();
            Row.Init();
            Row.Code := 'DEF1';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
            CommitIgnored();
            Observer.Observe('ignored Commit returned', 'yes');
            Observer.Observe('count read', Format(Row.Count()));
        end;
        Observer.ObserveError('read after ignored Commit');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('statement after the duplicate Insert reached', 'yes');
        Observer.Expect('ignored Commit returned', 'yes');
        Observer.Expect('read after ignored Commit|text', 'The record in table LT DB Row already exists. Identification fields and values: Code=''DEF1''');
        Observer.Expect('read after ignored Commit|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TxDefault_AutoIncTable_Dup()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB AutoInc Row";
    begin
        asserterror
        begin
            Row.Init();
            Row.Code := 'DEF2';
            Row.Insert();
            Row.Init();
            Row.Code := 'DEF2';
            Row.Insert();
            Observer.Observe('statement after the duplicate Insert reached', 'yes');
        end;
        Observer.ObserveError('duplicate');
        Observer.Observe('rows after', Format(Row.Count()));
        Row.DeleteAll();
        Commit();
        Observer.Expect('duplicate|text', 'The record in table LT DB AutoInc Row already exists. Identification fields and values: Code=''DEF2''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Expect('rows after', '0');
        Observer.Verify();
    end;

    // TransactionModel::None: no write transaction, so the first Insert already fails and nothing is deferred.
    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxNone_DupPair_BothInsertsRefused()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DB Row";
    begin
        Row.Init();
        Row.Code := 'NON1';
        asserterror Row.Insert();
        Observer.ObserveError('first Insert');
        asserterror Row.Insert();
        Observer.ObserveError('second Insert');
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('first Insert|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('first Insert|code', 'DB:BWTMissing');
        Observer.Expect('second Insert|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('second Insert|code', 'DB:BWTMissing');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure CommitIgnored()
    begin
        Commit();
    end;

    local procedure CommitInCallee()
    begin
        Commit();
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure CommitUnderErrorBehavior()
    begin
        Commit();
    end;

    [TryFunction]
    local procedure TryCommit()
    begin
        Commit();
    end;
}

codeunit 99675 "LT DB Committer"
{
    trigger OnRun()
    begin
        Commit();
    end;
}
