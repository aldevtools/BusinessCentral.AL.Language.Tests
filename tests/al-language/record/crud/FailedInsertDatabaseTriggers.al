// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/optimize-sql-bulk-inserts
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); GlobalTriggerManagement (Base Application); own tables 59262 and 59275, codeunits 59275 and 59276
// local object: the cells need a table that nothing else reads or writes, because any access may send waiting rows, and database triggers that write
// Probe (AL Runner issue 10598): a database trigger that writes around a failed Insert. It was a part of FailedInsertEdgeShapes.al (corpus pull request 2325),
//   which has the same cells for a table extension trigger and a subscriber of the table. The subscribers of GlobalTriggerManagement can run in any test.
// A buffer takes the source row S/10000 with :=, its key is moved to the row T/10000, which exists, its guarded Insert(true) fails, and it is modified with
//   Modify(true) without a Find. When T/10000 was sent in one insert batch with the later row T/20000 and was not modified since, the Modify raises
//   DB:RecordChanged; otherwise it writes (the cells and the reading are in FailedInsertTargetNotLast.al).
// Cells. The database triggers of GlobalTriggerManagement are on for the table (OnAfterGetDatabaseTableTriggerSetup). The subscriber of
//   OnAfterOnDatabaseInsert (insert) or OnAfterOnDatabaseModify (modify) inserts into another table (side), modifies T/20000 (row) or T/10000 (target):
//   D0   nothing writes (control)   raised
//   D1   db insert side             raised
//   D2   db insert row              raised
//   D3   db insert target           written
//   D4   db modify side             raised
//   D5   db modify row              raised
//   D6   db modify target           written
// Readings: insert, side rows (after the Insert), modify|text and modify|code ('none' when it returned), stored (the Body of T/10000), read inside the
//   asserterror when the Modify returned and after its rollback when it raised. Each cell empties the tables and commits before its first step and at its end.
//   That is why there is no Initialize(): ObserveCell does its work first, on purpose.
// MEASURED, the same on 27.5, 28.5 and 29.0 (run 49855188104): every cell as listed above. D1 (its side row is there) and D3 show that the database trigger for Insert runs before the
//   Insert fails, and D6 that a Modify whose own trigger changes the target writes.
// Not measured: a database trigger that commits; one for Delete or Rename; one beside another trigger of the table.
// BC versions: 27, 28, 29 by CI

table 59262 "REC FailDb Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Body; Text[30]) { }
        field(4; Act; Text[30]) { }
    }

    keys
    {
        key(PK; Grp, "Line No.") { Clustered = true; }
    }
}

table 59275 "REC FailDb Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Body; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// Writes what Act of the row says. The rows T/20000 and T/10000 have no Act.
codeunit 59275 "REC FailDb Writes"
{
    local procedure WriteFor(Place: Text; Act: Text)
    var
        Other: Record "REC FailDb Row";
        Side: Record "REC FailDb Side";
    begin
        if not Act.StartsWith(Place) then
            exit;
        if Act.EndsWith('side') then begin
            Side.Insert();
            exit;
        end;
        if Act.EndsWith('target') then
            Other.Get('T', 10000)
        else
            Other.Get('T', 20000);
        Other.Body := 'changed by trigger';
        Other.Modify();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"REC FailDb Row" then begin
            OnDatabaseInsert := true;
            OnDatabaseModify := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseInsert', '', false, false)]
    local procedure AfterDatabaseInsert(RecRef: RecordRef)
    begin
        if RecRef.Number() = Database::"REC FailDb Row" then
            WriteFor('db insert', Format(RecRef.Field(4).Value()));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseModify', '', false, false)]
    local procedure AfterDatabaseModify(RecRef: RecordRef)
    begin
        if RecRef.Number() = Database::"REC FailDb Row" then
            WriteFor('db modify', Format(RecRef.Field(4).Value()));
    end;
}

codeunit 59276 "REC FailDb Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        NoErrorTxt: Label 'REC_FAILED_NO_ERROR', Locked = true;

    [Test]
    procedure FailedInsert_D0_Control()
    // CLAIM: D0, no database trigger writes (control): the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_D1_DbInsertSide()
    // CLAIM: D1, the database trigger for Insert inserts into another table: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'db insert side');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '1');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_D2_DbInsertRow()
    // CLAIM: D2, the database trigger for Insert modifies T/20000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'db insert row');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_D3_DbInsertTarget()
    // CLAIM: D3, the database trigger for Insert modifies the target T/10000: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'db insert target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_D4_DbModifySide()
    // CLAIM: D4, the database trigger for Modify inserts into another table: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'db modify side');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_D5_DbModifyRow()
    // CLAIM: D5, the database trigger for Modify modifies T/20000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'db modify row');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_D6_DbModifyTarget()
    // CLAIM: D6, the database trigger for Modify modifies the target T/10000: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'db modify target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Verify();
    end;

    // Inserts S/10000, T/10000 and T/20000, takes S/10000 with :=, and runs Insert(true), its result used, and Modify(true).
    local procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Act: Text)
    var
        Inserted: Record "REC FailDb Row";
        Row: Record "REC FailDb Row";
        NewRow: Record "REC FailDb Row";
        Side: Record "REC FailDb Side";
        RowKey: Text;
        Stored: Text;
        Failed: Text;
    begin
        EmptyTables();
        foreach RowKey in 'S/10000 T/10000 T/20000'.Split(' ') do begin
            Inserted.Grp := CopyStr(RowKey, 1, 1);
            Evaluate(Inserted."Line No.", CopyStr(RowKey, 3));
            Inserted.Body := CopyStr(RowKey, 1, MaxStrLen(Inserted.Body));
            Inserted.Insert();
        end;
        Row.SetRange(Grp, 'S');
        Row.FindSet();
        NewRow := Row;
        NewRow.Grp := 'T';
        NewRow.Act := CopyStr(Act, 1, MaxStrLen(NewRow.Act));
        Failed := 'done';
        if not NewRow.Insert(true) then
            Failed := 'failed';
        Observer.Observe('insert', Failed);
        Observer.Observe('side rows', Format(Side.Count(), 0, 9));
        asserterror begin
            NewRow.Modify(true);
            Stored := StoredTarget();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() = NoErrorTxt then begin
            Observer.Observe('modify|text', 'none');
            Observer.Observe('modify|code', 'none');
        end else begin
            Observer.ObserveError('modify');
            Stored := StoredTarget();
        end;
        ClearLastError();
        Observer.Observe('stored', Stored);
        EmptyTables();
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailDb Row";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    // Empties the tables and ends the transaction.
    local procedure EmptyTables()
    var
        Row: Record "REC FailDb Row";
        Side: Record "REC FailDb Side";
    begin
        Row.DeleteAll();
        Side.DeleteAll();
        Commit();
    end;
}
