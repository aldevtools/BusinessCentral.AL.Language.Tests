// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer; table "REC CalcFields Blob Row" and codeunit "REC CalcFields Blob Run" of LTBACFLib.Codeunit.al
// BC versions: 27.5+
//
// Area: who still holds the Blob of the row after a temporary record was inserted with an empty Blob and got the value 'abc'
//   (al-runner issue 11730). Four families: a copy of the record by 7 routes, TransferFields into the record from 6 sources, another
//   variable on the same temporary rows that changed the row in 6 ways before or after the value came, and 10 ways to open or write an
//   OutStream after the record left the row. Cells give the Blob in hand as text[Length], then the rows with key 1 and key 2 after Get
//   and CalcFields; '-' is a Blob without a value, 'none' no row.
// Facts: a copy never held the row's Blob: another key or a failed Insert leaves its value as it is. TransferFields that changes the key
//   and does not bring the Blob field parts the record from the row as `:=` on the key does: Length 3, no text, not stored by an Insert.
//   What another variable did to the row makes no difference for that. After it, opening an OutStream changes nothing, and the first
//   write, also one of an empty text, takes the place of the whole content.
// Skipped: RecordRef.Insert of a temporary RecordRef; a procedure of a table and a TryFunction (measured, as a codeunit's procedure).
codeunit 96328 "REC Blob Left Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        CleanUp: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Blob_CopiedRecord_PlainProcedure_InsertedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob, value written; the copy by a procedure of a codeunit.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'written', 'plain');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PlainProcedure_InsertedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob, value assigned; the copy by a procedure of a codeunit.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'assigned', 'plain');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PlainProcedure_DeletedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value written; the copy by a procedure of a codeunit.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'written', 'plain');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PlainProcedure_DeletedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value assigned; the copy by a procedure of a codeunit.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'assigned', 'plain');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_AttributeProcedure_InsertedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob, value written; the copy by a procedure with the attribute NonDebuggable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'written', 'attribute');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_AttributeProcedure_InsertedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob, value assigned; the copy by a procedure with the attribute NonDebuggable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'assigned', 'attribute');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_AttributeProcedure_DeletedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value written; the copy by a procedure with the attribute NonDebuggable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'written', 'attribute');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_AttributeProcedure_DeletedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value assigned; the copy by a procedure with the attribute NonDebuggable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'assigned', 'attribute');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PageProcedure_InsertedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob, value written; the copy by a procedure of a page.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'written', 'page');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PageProcedure_InsertedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob, value assigned; the copy by a procedure of a page.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'assigned', 'page');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PageProcedure_DeletedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value written; the copy by a procedure of a page.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'written', 'page');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PageProcedure_DeletedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value assigned; the copy by a procedure of a page.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'assigned', 'page');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_ReportProcedure_InsertedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob, value written; the copy by a procedure of a report.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'written', 'report');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_ReportProcedure_InsertedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob, value assigned; the copy by a procedure of a report.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'assigned', 'report');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_ReportProcedure_DeletedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value written; the copy by a procedure of a report.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'written', 'report');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_ReportProcedure_DeletedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value assigned; the copy by a procedure of a report.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'assigned', 'report');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PageSetRecord_InsertedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob, value written; the copy by Page.SetRecord and Page.GetRecord.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'written', 'page record');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PageSetRecord_InsertedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob, value assigned; the copy by Page.SetRecord and Page.GetRecord.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'assigned', 'page record');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PageSetRecord_DeletedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value written; the copy by Page.SetRecord and Page.GetRecord.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'written', 'page record');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_PageSetRecord_DeletedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value assigned; the copy by Page.SetRecord and Page.GetRecord.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'assigned', 'page record');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_RecordRefDuplicate_InsertedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob, value written; the copy by RecordRef.GetTable, Duplicate and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'written', 'duplicate');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_RecordRefDuplicate_InsertedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob, value assigned; the copy by RecordRef.GetTable, Duplicate and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'assigned', 'duplicate');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_RecordRefDuplicate_DeletedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value written; the copy by RecordRef.GetTable, Duplicate and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'written', 'duplicate');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_RecordRefDuplicate_DeletedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value assigned; the copy by RecordRef.GetTable, Duplicate and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'assigned', 'duplicate');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_RecordAssigned_InsertedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob, value written; the copy by an assignment of the record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'written', 'assigned');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_RecordAssigned_InsertedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob, value assigned; the copy by an assignment of the record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'inserted', 'assigned', 'assigned');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_RecordAssigned_DeletedWritten_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value written; the copy by an assignment of the record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'written', 'assigned');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CopiedRecord_RecordAssigned_DeletedAssigned_CopyKeepsValue()
    // Record inserted with an empty Blob and deleted, value assigned; the copy by an assignment of the record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CopyCells(Observer, 'deleted', 'assigned', 'assigned');
        Observer.Expect('nothing', 'abc[3] | none | none');
        Observer.Expect('another key', 'abc[3] | none | abc[3]');
        Observer.Expect('failed insert', 'abc[3] | abc[3] | none');
        Observer.Expect('failed run', 'abc[3] | none | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_OtherTable_Written()
    // Value written; TransferFields from a table without the Blob field, another key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'written', 'other table');
        Observer.Expect('inserted', '[3] inserted | abc[3] | -');
        Observer.Expect('deleted', '[3] inserted | none | -');
        Observer.Expect('never inserted', 'abc[3] inserted | none | abc[3]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_OtherTable_Assigned()
    // Value assigned; TransferFields from a table without the Blob field, another key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'assigned', 'other table');
        Observer.Expect('inserted', '[3] inserted | abc[3] | -');
        Observer.Expect('deleted', '[3] inserted | none | -');
        Observer.Expect('never inserted', 'abc[3] inserted | none | abc[3]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_OtherTableSameKey_Written()
    // Value written; TransferFields from a table without the Blob field, the same key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'written', 'other table, same key');
        Observer.Expect('inserted', 'abc[3] | abc[3] | none');
        Observer.Expect('deleted', 'abc[3] inserted | - | none');
        Observer.Expect('never inserted', 'abc[3] inserted | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_OtherTableSameKey_Assigned()
    // Value assigned; TransferFields from a table without the Blob field, the same key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'assigned', 'other table, same key');
        Observer.Expect('inserted', 'abc[3] | abc[3] | none');
        Observer.Expect('deleted', 'abc[3] inserted | - | none');
        Observer.Expect('never inserted', 'abc[3] inserted | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_OtherTableKeepKey_Written()
    // Value written; TransferFields from a table without the Blob field, InitPrimaryKeyFields false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'written', 'other table, keep key');
        Observer.Expect('inserted', 'abc[3] | abc[3] | none');
        Observer.Expect('deleted', 'abc[3] inserted | - | none');
        Observer.Expect('never inserted', 'abc[3] inserted | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_OtherTableKeepKey_Assigned()
    // Value assigned; TransferFields from a table without the Blob field, InitPrimaryKeyFields false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'assigned', 'other table, keep key');
        Observer.Expect('inserted', 'abc[3] | abc[3] | none');
        Observer.Expect('deleted', 'abc[3] inserted | - | none');
        Observer.Expect('never inserted', 'abc[3] inserted | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_SameTable_Written()
    // Value written; TransferFields from a record of the same table with an empty Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'written', 'same table');
        Observer.Expect('inserted', '- inserted | abc[3] | -');
        Observer.Expect('deleted', '- inserted | none | -');
        Observer.Expect('never inserted', '- inserted | none | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_SameTable_Assigned()
    // Value assigned; TransferFields from a record of the same table with an empty Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'assigned', 'same table');
        Observer.Expect('inserted', '- inserted | abc[3] | -');
        Observer.Expect('deleted', '- inserted | none | -');
        Observer.Expect('never inserted', '- inserted | none | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_SameTableValue_Written()
    // Value written; TransferFields from a record of the same table with a value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'written', 'same table, value');
        Observer.Expect('inserted', 'zz[2] inserted | abc[3] | zz[2]');
        Observer.Expect('deleted', 'zz[2] inserted | none | zz[2]');
        Observer.Expect('never inserted', 'zz[2] inserted | none | zz[2]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_SameTableValue_Assigned()
    // Value assigned; TransferFields from a record of the same table with a value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'assigned', 'same table, value');
        Observer.Expect('inserted', 'zz[2] inserted | abc[3] | zz[2]');
        Observer.Expect('deleted', 'zz[2] inserted | none | zz[2]');
        Observer.Expect('never inserted', 'zz[2] inserted | none | zz[2]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_SameTableKeepKey_Written()
    // Value written; TransferFields from a record of the same table with a value, InitPrimaryKeyFields false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'written', 'same table, keep key');
        Observer.Expect('inserted', 'zz[2] | abc[3] | none');
        Observer.Expect('deleted', 'zz[2] inserted | zz[2] | none');
        Observer.Expect('never inserted', 'zz[2] inserted | zz[2] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_TransferFields_SameTableKeepKey_Assigned()
    // Value assigned; TransferFields from a record of the same table with a value, InitPrimaryKeyFields false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TransferCells(Observer, 'assigned', 'same table, keep key');
        Observer.Expect('inserted', 'zz[2] | abc[3] | none');
        Observer.Expect('deleted', 'zz[2] inserted | zz[2] | none');
        Observer.Expect('never inserted', 'zz[2] inserted | zz[2] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_Modify_AfterWrittenValue()
    // Another variable on the same temporary rows modified the row with a written value, after the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'modify', true);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_Modify_AfterAssignedValue()
    // Another variable on the same temporary rows modified the row with a written value, after the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'modify', true);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_Modify_BeforeWrittenValue()
    // Another variable on the same temporary rows modified the row with a written value, before the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'modify', false);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_Modify_BeforeAssignedValue()
    // Another variable on the same temporary rows modified the row with a written value, before the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'modify', false);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyAssigned_AfterWrittenValue()
    // Another variable on the same temporary rows modified the row with an assigned value, after the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'modify assigned', true);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyAssigned_AfterAssignedValue()
    // Another variable on the same temporary rows modified the row with an assigned value, after the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'modify assigned', true);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyAssigned_BeforeWrittenValue()
    // Another variable on the same temporary rows modified the row with an assigned value, before the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'modify assigned', false);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyAssigned_BeforeAssignedValue()
    // Another variable on the same temporary rows modified the row with an assigned value, before the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'modify assigned', false);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyInfo_AfterWrittenValue()
    // Another variable on the same temporary rows modified another field of the row, after the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'modify info', true);
        Observer.Expect('another key', '[3] | abc[3] | -');
        Observer.Expect('failed insert', '[3] | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyInfo_AfterAssignedValue()
    // Another variable on the same temporary rows modified another field of the row, after the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'modify info', true);
        Observer.Expect('another key', '[3] | abc[3] | -');
        Observer.Expect('failed insert', '[3] | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyInfo_BeforeWrittenValue()
    // Another variable on the same temporary rows modified another field of the row, before the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'modify info', false);
        Observer.Expect('another key', '[3] | abc[3] | -');
        Observer.Expect('failed insert', '[3] | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyInfo_BeforeAssignedValue()
    // Another variable on the same temporary rows modified another field of the row, before the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'modify info', false);
        Observer.Expect('another key', '[3] | abc[3] | -');
        Observer.Expect('failed insert', '[3] | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_DeleteInsert_AfterWrittenValue()
    // Another variable on the same temporary rows deleted the row and inserted it with a value, after the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'delete, insert', true);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_DeleteInsert_AfterAssignedValue()
    // Another variable on the same temporary rows deleted the row and inserted it with a value, after the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'delete, insert', true);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_DeleteInsert_BeforeWrittenValue()
    // Another variable on the same temporary rows deleted the row and inserted it with a value, before the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'delete, insert', false);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_DeleteInsert_BeforeAssignedValue()
    // Another variable on the same temporary rows deleted the row and inserted it with a value, before the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'delete, insert', false);
        Observer.Expect('another key', '[3] | other[5] | -');
        Observer.Expect('failed insert', '[3] | other[5] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_DeleteInsertEmpty_AfterWrittenValue()
    // Another variable on the same temporary rows deleted the row and inserted it with an empty Blob, after the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'delete, insert empty', true);
        Observer.Expect('another key', '[3] | - | -');
        Observer.Expect('failed insert', '[3] | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_DeleteInsertEmpty_AfterAssignedValue()
    // Another variable on the same temporary rows deleted the row and inserted it with an empty Blob, after the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'delete, insert empty', true);
        Observer.Expect('another key', '[3] | - | -');
        Observer.Expect('failed insert', '[3] | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_DeleteInsertEmpty_BeforeWrittenValue()
    // Another variable on the same temporary rows deleted the row and inserted it with an empty Blob, before the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'delete, insert empty', false);
        Observer.Expect('another key', '[3] | - | -');
        Observer.Expect('failed insert', '[3] | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_DeleteInsertEmpty_BeforeAssignedValue()
    // Another variable on the same temporary rows deleted the row and inserted it with an empty Blob, before the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'delete, insert empty', false);
        Observer.Expect('another key', '[3] | - | -');
        Observer.Expect('failed insert', '[3] | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyCleared_AfterWrittenValue()
    // Another variable on the same temporary rows modified the row with a cleared Blob, after the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'modify cleared', true);
        Observer.Expect('another key', '[3] | - | -');
        Observer.Expect('failed insert', '[3] | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyCleared_AfterAssignedValue()
    // Another variable on the same temporary rows modified the row with a cleared Blob, after the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'modify cleared', true);
        Observer.Expect('another key', '[3] | - | -');
        Observer.Expect('failed insert', '[3] | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyCleared_BeforeWrittenValue()
    // Another variable on the same temporary rows modified the row with a cleared Blob, before the value was written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'written', 'modify cleared', false);
        Observer.Expect('another key', '[3] | abc[3] | -');
        Observer.Expect('failed insert', '[3] | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_RowChangedByOther_ModifyCleared_BeforeAssignedValue()
    // Another variable on the same temporary rows modified the row with a cleared Blob, before the value was assigned.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        OtherCells(Observer, 'assigned', 'modify cleared', false);
        Observer.Expect('another key', '[3] | abc[3] | -');
        Observer.Expect('failed insert', '[3] | abc[3] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_EmptyText_Written()
    // Value written; after the record left the row: WriteText('').
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'empty text');
        Observer.Expect('inserted, another key', '- | -');
        Observer.Expect('inserted, failed insert', '- | -');
        Observer.Expect('deleted, another key', '- | -');
        Observer.Expect('deleted, failed insert', '- | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_EmptyText_Assigned()
    // Value assigned; after the record left the row: WriteText('').
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'empty text');
        Observer.Expect('inserted, another key', '- | -');
        Observer.Expect('inserted, failed insert', '- | -');
        Observer.Expect('deleted, another key', '- | -');
        Observer.Expect('deleted, failed insert', '- | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_ShorterText_Written()
    // Value written; after the record left the row: a shorter text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'shorter text');
        Observer.Expect('inserted, another key', 'Z[1] | Z[1]');
        Observer.Expect('inserted, failed insert', 'Z[1] | Z[1]');
        Observer.Expect('deleted, another key', 'Z[1] | Z[1]');
        Observer.Expect('deleted, failed insert', 'Z[1] | Z[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_ShorterText_Assigned()
    // Value assigned; after the record left the row: a shorter text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'shorter text');
        Observer.Expect('inserted, another key', 'Z[1] | Z[1]');
        Observer.Expect('inserted, failed insert', 'Z[1] | Z[1]');
        Observer.Expect('deleted, another key', 'Z[1] | Z[1]');
        Observer.Expect('deleted, failed insert', 'Z[1] | Z[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_LongerText_Written()
    // Value written; after the record left the row: a longer text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'longer text');
        Observer.Expect('inserted, another key', '0123456[7] | 0123456[7]');
        Observer.Expect('inserted, failed insert', '0123456[7] | 0123456[7]');
        Observer.Expect('deleted, another key', '0123456[7] | 0123456[7]');
        Observer.Expect('deleted, failed insert', '0123456[7] | 0123456[7]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_LongerText_Assigned()
    // Value assigned; after the record left the row: a longer text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'longer text');
        Observer.Expect('inserted, another key', '0123456[7] | 0123456[7]');
        Observer.Expect('inserted, failed insert', '0123456[7] | 0123456[7]');
        Observer.Expect('deleted, another key', '0123456[7] | 0123456[7]');
        Observer.Expect('deleted, failed insert', '0123456[7] | 0123456[7]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_LineEnd_Written()
    // Value written; after the record left the row: WriteText().
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'line end');
        Observer.Expect('inserted, another key', '[2] | [2]');
        Observer.Expect('inserted, failed insert', '[2] | [2]');
        Observer.Expect('deleted, another key', '[2] | [2]');
        Observer.Expect('deleted, failed insert', '[2] | [2]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_LineEnd_Assigned()
    // Value assigned; after the record left the row: WriteText().
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'line end');
        Observer.Expect('inserted, another key', '[2] | [2]');
        Observer.Expect('inserted, failed insert', '[2] | [2]');
        Observer.Expect('deleted, another key', '[2] | [2]');
        Observer.Expect('deleted, failed insert', '[2] | [2]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_WriteEmpty_Written()
    // Value written; after the record left the row: Write('').
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'write empty');
        Observer.Expect('inserted, another key', '[1] | [1]');
        Observer.Expect('inserted, failed insert', '[1] | [1]');
        Observer.Expect('deleted, another key', '[1] | [1]');
        Observer.Expect('deleted, failed insert', '[1] | [1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_WriteEmpty_Assigned()
    // Value assigned; after the record left the row: Write('').
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'write empty');
        Observer.Expect('inserted, another key', '[1] | [1]');
        Observer.Expect('inserted, failed insert', '[1] | [1]');
        Observer.Expect('deleted, another key', '[1] | [1]');
        Observer.Expect('deleted, failed insert', '[1] | [1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_CopyEmpty_Written()
    // Value written; after the record left the row: CopyStream of an empty Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'copy empty');
        Observer.Expect('inserted, another key', '- | -');
        Observer.Expect('inserted, failed insert', '- | -');
        Observer.Expect('deleted, another key', '- | -');
        Observer.Expect('deleted, failed insert', '- | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_CopyEmpty_Assigned()
    // Value assigned; after the record left the row: CopyStream of an empty Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'copy empty');
        Observer.Expect('inserted, another key', '- | -');
        Observer.Expect('inserted, failed insert', '- | -');
        Observer.Expect('deleted, another key', '- | -');
        Observer.Expect('deleted, failed insert', '- | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_OpenOnly_Written()
    // Value written; after the record left the row: no write.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'open only');
        Observer.Expect('inserted, another key', '[3] | -');
        Observer.Expect('inserted, failed insert', '[3] | -');
        Observer.Expect('deleted, another key', '[3] | -');
        Observer.Expect('deleted, failed insert', '[3] | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_OpenOnly_Assigned()
    // Value assigned; after the record left the row: no write.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'open only');
        Observer.Expect('inserted, another key', '[3] | -');
        Observer.Expect('inserted, failed insert', '[3] | -');
        Observer.Expect('deleted, another key', '[3] | -');
        Observer.Expect('deleted, failed insert', '[3] | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_OpenTwice_Written()
    // Value written; after the record left the row: no write, a second OutStream opened.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'open twice');
        Observer.Expect('inserted, another key', '[3] | -');
        Observer.Expect('inserted, failed insert', '[3] | -');
        Observer.Expect('deleted, another key', '[3] | -');
        Observer.Expect('deleted, failed insert', '[3] | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_OpenTwice_Assigned()
    // Value assigned; after the record left the row: no write, a second OutStream opened.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'open twice');
        Observer.Expect('inserted, another key', '[3] | -');
        Observer.Expect('inserted, failed insert', '[3] | -');
        Observer.Expect('deleted, another key', '[3] | -');
        Observer.Expect('deleted, failed insert', '[3] | -');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_EmptyThenText_Written()
    // Value written; after the record left the row: WriteText('') and then a text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'empty, then text');
        Observer.Expect('inserted, another key', 'Z[1] | Z[1]');
        Observer.Expect('inserted, failed insert', 'Z[1] | Z[1]');
        Observer.Expect('deleted, another key', 'Z[1] | Z[1]');
        Observer.Expect('deleted, failed insert', 'Z[1] | Z[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_EmptyThenText_Assigned()
    // Value assigned; after the record left the row: WriteText('') and then a text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'empty, then text');
        Observer.Expect('inserted, another key', 'Z[1] | Z[1]');
        Observer.Expect('inserted, failed insert', 'Z[1] | Z[1]');
        Observer.Expect('deleted, another key', 'Z[1] | Z[1]');
        Observer.Expect('deleted, failed insert', 'Z[1] | Z[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_SecondStream_Written()
    // Value written; after the record left the row: a write through a second OutStream.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'written', 'second stream');
        Observer.Expect('inserted, another key', 'Z[1] | Z[1]');
        Observer.Expect('inserted, failed insert', 'Z[1] | Z[1]');
        Observer.Expect('deleted, another key', 'Z[1] | Z[1]');
        Observer.Expect('deleted, failed insert', 'Z[1] | Z[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LeftRow_Write_SecondStream_Assigned()
    // Value assigned; after the record left the row: a write through a second OutStream.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        WriteCells(Observer, 'assigned', 'second stream');
        Observer.Expect('inserted, another key', 'Z[1] | Z[1]');
        Observer.Expect('inserted, failed insert', 'Z[1] | Z[1]');
        Observer.Expect('deleted, another key', 'Z[1] | Z[1]');
        Observer.Expect('deleted, failed insert', 'Z[1] | Z[1]');
        Observer.Verify();
    end;

    local procedure CopyCells(var Observer: Codeunit "Probe Observer"; State: Text; Fill: Text; Route: Text)
    var
        Step: Text;
    begin
        foreach Step in Split('nothing|another key|failed insert|failed run') do
            Observer.Observe(Step, CopyCell(State, Fill, Route, Step));
    end;

    local procedure CopyCell(State: Text; Fill: Text; Route: Text; Step: Text) Result: Text
    var
        Row: Record "REC CalcFields Blob Row" temporary;
        Copied: Record "REC CalcFields Blob Row" temporary;
        ProcedurePage: Page "REC Blob Left Row Page";
        ProcedureReport: Report "REC Blob Left Row Report";
        FromRow: RecordRef;
        Duplicate: RecordRef;
    begin
        Prepare(Row, State);
        FillBlob(Row, Fill, 'abc');
        case Route of
            'plain':
                ByValue(Row, Step, Result);
            'attribute':
                ByValueWithAttribute(Row, Step, Result);
            'page':
                ProcedurePage.ByValue(Row, Step, Result);
            'report':
                ProcedureReport.ByValue(Row, Step, Result);
            'page record':
                begin
                    ProcedurePage.SetRecord(Row);
                    ProcedurePage.GetRecord(Copied);
                    DoStep(Copied, Step, Result);
                end;
            'duplicate':
                begin
                    FromRow.GetTable(Row);
                    Duplicate := FromRow.Duplicate();
                    Duplicate.SetTable(Copied);
                    DoStep(Copied, Step, Result);
                end;
            'assigned':
                begin
                    Copied := Row;
                    DoStep(Copied, Step, Result);
                end;
        end;
    end;

    local procedure ByValue(Row: Record "REC CalcFields Blob Row" temporary; Step: Text; var Result: Text)
    begin
        DoStep(Row, Step, Result);
    end;

    [NonDebuggable]
    local procedure ByValueWithAttribute(Row: Record "REC CalcFields Blob Row" temporary; Step: Text; var Result: Text)
    begin
        DoStep(Row, Step, Result);
    end;

    internal procedure DoStep(var Row: Record "REC CalcFields Blob Row" temporary; Step: Text; var Result: Text)
    begin
        case Step of
            'another key':
                Row.Key1 := 2;
            'failed insert':
                begin
                    if Row.Insert() then;
                    if Row.Insert() then
                        Result := 'inserted twice ';
                end;
            'failed run':
                begin
                    // A Codeunit.Run whose result is used needs a closed write transaction: Initialize deleted rows.
                    Commit();
                    if Codeunit.Run(Codeunit::"REC CalcFields Blob Run", Row) then
                        Result := 'run ';
                end;
        end;
        Result += ValueOf(Row);
        if Step = 'another key' then
            Row.Insert();
        Result += ' | ' + RowValue(Row, 1) + ' | ' + RowValue(Row, 2);
    end;

    local procedure TransferCells(var Observer: Codeunit "Probe Observer"; Fill: Text; Source: Text)
    var
        State: Text;
    begin
        foreach State in Split('inserted|deleted|never inserted') do
            Observer.Observe(State, TransferCell(State, Fill, Source));
    end;

    local procedure TransferCell(State: Text; Fill: Text; Source: Text) Result: Text
    var
        Row: Record "REC CalcFields Blob Row" temporary;
        SameTable: Record "REC CalcFields Blob Row" temporary;
        OtherTable: Record "REC Blob Left Row Source" temporary;
    begin
        Prepare(Row, State);
        FillBlob(Row, Fill, 'abc');
        OtherTable.Key1 := 2;
        SameTable.Key1 := 2;
        if Source in ['same table, value', 'same table, keep key'] then
            FillBlob(SameTable, 'written', 'zz');
        case Source of
            'other table':
                Row.TransferFields(OtherTable);
            'other table, same key':
                begin
                    OtherTable.Key1 := 1;
                    Row.TransferFields(OtherTable);
                end;
            'other table, keep key':
                Row.TransferFields(OtherTable, false);
            'same table', 'same table, value':
                Row.TransferFields(SameTable);
            'same table, keep key':
                Row.TransferFields(SameTable, false);
        end;
        Result := ValueOf(Row);
        if Row.Insert() then
            Result += ' inserted';
        Result += ' | ' + RowValue(Row, 1) + ' | ' + RowValue(Row, 2);
    end;

    local procedure OtherCells(var Observer: Codeunit "Probe Observer"; Fill: Text; Change: Text; AfterValue: Boolean)
    var
        Step: Text;
    begin
        foreach Step in Split('another key|failed insert') do
            Observer.Observe(Step, OtherCell(Fill, Change, AfterValue, Step));
    end;

    local procedure OtherCell(Fill: Text; Change: Text; AfterValue: Boolean; Step: Text) Result: Text
    var
        Row: Record "REC CalcFields Blob Row" temporary;
        Other: Record "REC CalcFields Blob Row" temporary;
    begin
        Prepare(Row, 'inserted');
        if AfterValue then
            FillBlob(Row, Fill, 'abc');
        Other.Copy(Row, true);
        Other.Get(1);
        case Change of
            'modify':
                begin
                    FillBlob(Other, 'written', 'other');
                    Other.Modify();
                end;
            'modify assigned':
                begin
                    FillBlob(Other, 'assigned', 'other');
                    Other.Modify();
                end;
            'modify info':
                begin
                    Other.Info := 'changed';
                    Other.Modify();
                end;
            'modify cleared':
                begin
                    Clear(Other.Content);
                    Other.Modify();
                end;
            'delete, insert', 'delete, insert empty':
                begin
                    Other.Delete();
                    Clear(Other.Content);
                    if Change = 'delete, insert' then
                        FillBlob(Other, 'written', 'other');
                    Other.Insert();
                end;
        end;
        if not AfterValue then
            FillBlob(Row, Fill, 'abc');
        DoStep(Row, Step, Result);
    end;

    local procedure WriteCells(var Observer: Codeunit "Probe Observer"; Fill: Text; Write: Text)
    begin
        Observer.Observe('inserted, another key', WriteCell('inserted', Fill, Write, false));
        Observer.Observe('inserted, failed insert', WriteCell('inserted', Fill, Write, true));
        Observer.Observe('deleted, another key', WriteCell('deleted', Fill, Write, false));
        Observer.Observe('deleted, failed insert', WriteCell('deleted', Fill, Write, true));
    end;

    local procedure WriteCell(State: Text; Fill: Text; Write: Text; FailedInsert: Boolean) Result: Text
    var
        Row: Record "REC CalcFields Blob Row" temporary;
        Other: Record "REC CalcFields Blob Row" temporary;
        Empty: Record "REC CalcFields Blob Row" temporary;
        OS: OutStream;
        SecondOS: OutStream;
        IS: InStream;
    begin
        Prepare(Row, State);
        FillBlob(Row, Fill, 'abc');
        if FailedInsert then begin
            Other.Copy(Row, true);
            if Other.Insert() then;
            if Row.Insert() then
                Result := 'inserted ';
        end;
        Row.Key1 := 2;
        Row.Content.CreateOutStream(OS);
        case Write of
            'empty text':
                OS.WriteText('');
            'shorter text':
                OS.WriteText('Z');
            'longer text':
                OS.WriteText('0123456');
            'line end':
                OS.WriteText();
            'write empty':
                OS.Write('');
            'copy empty':
                begin
                    Empty.Content.CreateInStream(IS);
                    CopyStream(OS, IS);
                end;
            'open twice':
                Row.Content.CreateOutStream(SecondOS);
            'empty, then text':
                begin
                    OS.WriteText('');
                    OS.WriteText('Z');
                end;
            'second stream':
                begin
                    Row.Content.CreateOutStream(SecondOS);
                    SecondOS.WriteText('Z');
                end;
        end;
        Result += ValueOf(Row);
        Row.Insert();
        Result += ' | ' + RowValue(Row, 2);
    end;

    local procedure Prepare(var Row: Record "REC CalcFields Blob Row" temporary; State: Text)
    begin
        Row.Key1 := 1;
        Row.Info := 'failed run';
        if State = 'never inserted' then
            exit;
        Row.Insert();
        if State = 'deleted' then
            Row.Delete();
    end;

    local procedure FillBlob(var Row: Record "REC CalcFields Blob Row" temporary; Fill: Text; Value: Text)
    var
        Source: Record "REC CalcFields Blob Row" temporary;
        OS: OutStream;
    begin
        if Fill = 'written' then begin
            Row.Content.CreateOutStream(OS);
            OS.WriteText(Value);
            exit;
        end;
        Source.Content.CreateOutStream(OS);
        OS.WriteText(Value);
        Row.Content := Source.Content;
    end;

    local procedure RowValue(var Row: Record "REC CalcFields Blob Row" temporary; KeyValue: Integer): Text
    begin
        if not Row.Get(KeyValue) then
            exit('none');
        Row.CalcFields(Content);
        exit(ValueOf(Row));
    end;

    local procedure ValueOf(var Row: Record "REC CalcFields Blob Row" temporary): Text
    var
        IS: InStream;
        Value: Text;
    begin
        if not Row.Content.HasValue() then
            exit('-');
        Row.Content.CreateInStream(IS);
        IS.ReadText(Value);
        exit(StrSubstNo('%1[%2]', Value, Row.Content.Length()));
    end;

    local procedure Split(Names: Text): List of [Text]
    begin
        exit(Names.Split('|'));
    end;
}

// local object: TransferFields from a table without the Blob field is under test
table 96329 "REC Blob Left Row Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Integer) { }
        field(3; Info; Text[30]) { }
    }
    keys
    {
        key(PK; Key1) { Clustered = true; }
    }
}

// local object: a record passed by value to a procedure of a page, and Page.SetRecord, are under test
page 96330 "REC Blob Left Row Page"
{
    SourceTable = "REC CalcFields Blob Row";
    SourceTableTemporary = true;

    internal procedure ByValue(Row: Record "REC CalcFields Blob Row" temporary; Step: Text; var Result: Text)
    var
        Tests: Codeunit "REC Blob Left Row Tests";
    begin
        Tests.DoStep(Row, Step, Result);
    end;
}

// local object: a record passed by value to a procedure of a report is under test
report 96331 "REC Blob Left Row Report"
{
    ProcessingOnly = true;

    internal procedure ByValue(Row: Record "REC CalcFields Blob Row" temporary; Step: Text; var Result: Text)
    var
        Tests: Codeunit "REC Blob Left Row Tests";
    begin
        Tests.DoStep(Row, Step, Result);
    end;
}
