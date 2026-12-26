// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 64380 and 64381
// local object: the cells need a table that nothing else writes or locks, and one with no triggers
// Probe (AL Runner issue 10598): a variable inserts a row, another variable modifies it, Commit, then the first variable modifies or deletes it.
//   Nothing in between refuses it, and a LockTable and Get by another variable let it through (RU_Stale_InsertBuffer_* of
//   TestRecordStaleBufferWrite.al). Corpus pull request 2293 (FailedInsertTargetNotLastKeys.al, "REC Stale Lock Company") asks about a LockTable
//   of the same table in ANOTHER company, alone. This file asks about such a lock beside another operation, and before another write.
//
// Cells. Every cell commits after the other variable's Modify, then does the steps, then the write through the first variable.
//   C1  no step; Modify(false)                                                            control
//   C2  LockTable in the record's own company; Modify(false)                              control
//   Q2  LockTable in the other company; Modify(false)                                     control, as in pull request 2293
//   Q3  LockTable in the other company, then a Get of the row in the own company; Modify(false)
//   Q4  LockTable in the other company, then an Insert into another table; Modify(false)
//   Q5  LockTable in the other company, then a LockTable of another table; Modify(false)
//   Q6  LockTable in the other company; Modify(true)
//   Q7  LockTable in the other company; Delete(false)
//   Q8  the steps of Q3, Q4 and Q5 together; Modify(false)
// MEASURED in run 49723358255 (head 1fe69d36) on BC 27.5, 28.5 and 29.0, identical on all three; every value was predicted before the run. The LockTable
//   in the other company counts as none: Q2 to Q8 raise DB:RecordChanged and the row keeps the value of the other variable. C1 raises too, and C2 writes
//   the row.
// Not measured: another read than the Get of the row beside the lock, Delete(true), a Rename, a lock through a RecordRef, a locking ReadIsolation in the other company, a write of the table in the other company.
// Object ids 64380-64382.
// No Initialize(): each test cleans through its helper on purpose. ObserveStaleWrite empties both tables (CleanUp) before the cell's rows
//   are written and again at its end, so every cell starts from empty tables; the cell's steps are the test's whole body.
// Names: StaleInsertBuffer_<cell>_<steps>. Each test's CLAIM line states the outcome (raises or writes), so the names stay those of the
//   cited run.
// Needs a second company: OtherCompany() takes the first company with another name, and every cell expects 'other company' = Yes, so a
//   database with one company fails on that line first, with a clear message.
// BC versions: 27, 28, 29 by CI
table 64380 "REC StaleLk Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Body; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// The other table of Q4, Q5 and Q8.
table 64381 "REC StaleLk Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Body; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 64382 "REC Stale Lock Company Beside"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        NoErrorTxt: Label 'REC_STALELK_NO_ERROR', Locked = true;

    [Test]
    procedure StaleInsertBuffer_C1_NothingBetween()
    // CLAIM: with no step between the commit and the write, Modify(false) of the stale buffer raises DB:RecordChanged and the row keeps the other variable's value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleWrite(Observer, '', 'modify');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_C2_LockTableInOwnCompany()
    // CLAIM: a LockTable of the table in the record's own company lets Modify(false) of the stale buffer write its value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleWrite(Observer, 'lock', 'modify');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_Q2_LockTableInOtherCompany()
    // CLAIM: a LockTable of the table in another company does not let Modify(false) of the stale buffer through: DB:RecordChanged, the row is unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleWrite(Observer, 'lockother', 'modify');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_Q3_LockTableInOtherCompany_Get()
    // CLAIM: a LockTable in another company followed by a Get of the row in the own company does not let Modify(false) through: DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleWrite(Observer, 'lockother get', 'modify');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_Q4_LockTableInOtherCompany_WriteOfOtherTable()
    // CLAIM: a LockTable in another company followed by an Insert into another table does not let Modify(false) through: DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleWrite(Observer, 'lockother side', 'modify');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_Q5_LockTableInOtherCompany_LockTableOfOtherTable()
    // CLAIM: a LockTable in another company followed by a LockTable of another table does not let Modify(false) through: DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleWrite(Observer, 'lockother lockside', 'modify');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_Q6_LockTableInOtherCompany_ModifyTrue()
    // CLAIM: after a LockTable in another company, Modify(true) of the stale buffer raises DB:RecordChanged and the row is unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleWrite(Observer, 'lockother', 'modifytrue');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_Q7_LockTableInOtherCompany_Delete()
    // CLAIM: after a LockTable in another company, Delete(false) of the stale buffer raises DB:RecordChanged and the row stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleWrite(Observer, 'lockother', 'delete');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_Q8_LockTableInOtherCompany_AllSteps()
    // CLAIM: the steps of Q3, Q4 and Q5 together after a LockTable in another company do not let Modify(false) through: DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleWrite(Observer, 'lockother get side lockside', 'modify');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    local procedure ObserveStaleWrite(var Observer: Codeunit "Probe Observer"; Steps: Text; Write: Text)
    var
        Row: Record "REC StaleLk Row";
        Writer: Record "REC StaleLk Row";
        OtherName: Text;
        Step: Text;
        Stored: Text;
    begin
        OtherName := OtherCompany();
        Observer.Observe('other company', Format(OtherName <> ''));
        CleanUp();
        Row."No." := 1;
        Row.Body := 'start';
        Row.Insert(false);
        Writer.Get(1);
        Writer.Body := 'other';
        Writer.Modify(false);
        Commit();
        foreach Step in Steps.Split(' ') do
            RunStep(Step, OtherName);
        Row.Body := 'stale';
        asserterror begin
            WriteStale(Row, Write);
            Stored := StoredBody();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() <> NoErrorTxt then begin
            Observer.Observe('write|code', GetLastErrorCode());
            Stored := StoredBody();
        end else
            Observer.Observe('write|code', 'none');
        ClearLastError();
        Observer.Observe('stored', Stored);
        CleanUp();
        Commit();
    end;

    local procedure RunStep(Step: Text; OtherName: Text)
    var
        Any: Record "REC StaleLk Row";
        Side: Record "REC StaleLk Side";
    begin
        case Step of
            'lock':
                Any.LockTable();
            'lockother':
                begin
                    Any.ChangeCompany(OtherName);
                    Any.LockTable();
                end;
            'get':
                Any.Get(1);
            'side':
                begin
                    Side."No." := 1;
                    Side.Insert(false);
                end;
            'lockside':
                Side.LockTable();
        end;
    end;

    local procedure WriteStale(var Row: Record "REC StaleLk Row"; Write: Text)
    begin
        case Write of
            'modify':
                Row.Modify(false);
            'modifytrue':
                Row.Modify(true);
            'delete':
                Row.Delete(false);
        end;
    end;

    local procedure StoredBody(): Text
    var
        Stored: Record "REC StaleLk Row";
    begin
        if not Stored.Get(1) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure CleanUp()
    var
        Row: Record "REC StaleLk Row";
        Side: Record "REC StaleLk Side";
    begin
        Row.DeleteAll();
        Side.DeleteAll();
    end;

    local procedure OtherCompany(): Text
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            exit(Company.Name);
        exit('');
    end;
}
