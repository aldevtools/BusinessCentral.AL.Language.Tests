// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-currenttransactiontype-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-transactiontype-property
// Scope: in-scope
// local object: an Update report run without its request page inside an asserterror, after the session's type is set to Update,
//   is what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 97186, report 97187, codeunit 97188, test codeunit 97189
// Probe (al-runner issue 8976): the sibling of "TxU Update Report Tx" (datatypes/database/commit/TxTypeUpdateReport.al), whose no-world cells run the
//   report outside an asserterror. Here the test method calls the steps of Library - Manufacturing.RefreshProdOrder inside an
//   asserterror (Commit, CurrentTransactionType(Update), RunModal of a TransactionType = Update report without its request page),
//   as Microsoft's tests do that expect the refresh to fail.
//   * TxA01, TxA02: the report itself fails after its Modify (a TestField). What the trapped error leaves: the error, the row the
//     library's first Commit committed, the report's Modify, and the session's type after the asserterror.
//   * TxA03, TxA04: the report succeeds, and the library raises an error after the run, before its second Commit. A world would
//     commit the report's Modify, so it would survive the trapped error; without a world it is rolled back.
//   * TxA05: the Commit and the set run before the asserterror, the run and the error inside it.
//   Each of these runs with the filter path (the caller filters the record) and with the Get path of the library.
//   Measured: no world in every cell. The trapped error rolls back the report's Modify, keeps the row the first Commit
//   committed, and the session's type after the asserterror is Update (the library's set back did not run). Observed on local
//   bc-linux legs of BC 29.0, 28.5 and 27.5 (the CI setup).
//   The session's type carries into the next test method, so every test ends with Commit() and
//   CurrentTransactionType(TransactionType::UpdateNoLocks).
// BC versions: 27, 28, 29
table 97186 "TxA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Touched; Boolean) { }
        field(3; Fail; Boolean) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// Shaped like report 99001025 "Refresh Production Order": a request page, TransactionType = Update, and a data item the caller
// filters with SetTableView, whose rows the report modifies. A row with Fail set fails a TestField after the Modify.
report 97187 "TxA Refresh Report"
{
    ProcessingOnly = true;
    TransactionType = Update;

    dataset
    {
        dataitem(TxARow; "TxA Row")
        {
            DataItemTableView = sorting("Entry No.");
            RequestFilterFields = "Entry No.";

            trigger OnAfterGetRecord()
            begin
                Touched := true;
                Modify();
                TestField(Fail, false);
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(Direction; Direction)
                    {
                        ApplicationArea = All;
                        Caption = 'Direction';
                        ToolTip = 'Unused.';
                    }
                }
            }
        }
    }

    var
        Direction: Option Forward,Backward;

    procedure InitializeRequest(NewDirection: Option Forward,Backward)
    begin
        Direction := NewDirection;
    end;
}

// The steps of Library - Manufacturing.RefreshProdOrder, around report 97187, in the procedure the test calls.
codeunit 97188 "TxA Library"
{
    procedure RefreshRow(var TxARow: Record "TxA Row")
    var
        TmpTxARow: Record "TxA Row";
        TxARefreshReport: Report "TxA Refresh Report";
        TempTransactionType: TransactionType;
        Direction: Option Forward,Backward;
    begin
        Commit();
        TempTransactionType := CurrentTransactionType;
        CurrentTransactionType(TransactionType::Update);

        Direction := Direction::Forward;
        if TxARow.HasFilter then
            TmpTxARow.CopyFilters(TxARow)
        else begin
            TxARow.Get(TxARow."Entry No.");
            TmpTxARow.SetRange("Entry No.", TxARow."Entry No.");
        end;
        TxARefreshReport.InitializeRequest(Direction);
        TxARefreshReport.SetTableView(TmpTxARow);
        TxARefreshReport.UseRequestPage := false;
        TxARefreshReport.RunModal();

        Commit();
        CurrentTransactionType(TempTransactionType);
    end;

    // The same steps, with an error after the run, before the second Commit.
    procedure RefreshRowThenError(var TxARow: Record "TxA Row")
    var
        TmpTxARow: Record "TxA Row";
        TxARefreshReport: Report "TxA Refresh Report";
        TempTransactionType: TransactionType;
        Direction: Option Forward,Backward;
    begin
        Commit();
        TempTransactionType := CurrentTransactionType;
        CurrentTransactionType(TransactionType::Update);

        Direction := Direction::Forward;
        if TxARow.HasFilter then
            TmpTxARow.CopyFilters(TxARow)
        else begin
            TxARow.Get(TxARow."Entry No.");
            TmpTxARow.SetRange("Entry No.", TxARow."Entry No.");
        end;
        TxARefreshReport.InitializeRequest(Direction);
        TxARefreshReport.SetTableView(TmpTxARow);
        TxARefreshReport.UseRequestPage := false;
        TxARefreshReport.RunModal();
        Error('txa error after the run (before the second Commit and the set back to %1)', TempTransactionType);
    end;
}

// The tests are declaration-ordered and share a codeunit. TxA00 deletes this codeunit's rows, without an attribute, so the platform
// commits the deletes at the test boundary: the tests below commit rows on purpose.
codeunit 97189 "TxA Update Report AssertError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure InsertRow(EntryNo: Integer; Fail: Boolean)
    var
        TxARow: Record "TxA Row";
    begin
        TxARow."Entry No." := EntryNo;
        TxARow.Fail := Fail;
        TxARow.Insert();
    end;

    local procedure RowExists(EntryNo: Integer): Boolean
    var
        TxARow: Record "TxA Row";
    begin
        exit(TxARow.Get(EntryNo));
    end;

    local procedure IsTouched(EntryNo: Integer): Boolean
    var
        TxARow: Record "TxA Row";
    begin
        if not TxARow.Get(EntryNo) then
            exit(false);
        exit(TxARow.Touched);
    end;

    local procedure TypeText(): Text
    begin
        exit(Format(CurrentTransactionType()));
    end;

    // Puts the session's transaction type back to the test runner's default: BC carries it into the next test method.
    local procedure RestoreType()
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
    end;

    local procedure ObserveRow(var Observer: Codeunit "Probe Observer"; EntryNo: Integer)
    begin
        Observer.Observe('row exists', Format(RowExists(EntryNo)));
        Observer.Observe('row touched', Format(IsTouched(EntryNo)));
        Observer.Observe('type', TypeText());
    end;

    // The run and an error after it, in the code that set the type before the asserterror (TxA05).
    local procedure RunThenError(EntryNo: Integer)
    var
        TxARow: Record "TxA Row";
        TxARefreshReport: Report "TxA Refresh Report";
    begin
        TxARow.SetRange("Entry No.", EntryNo);
        TxARefreshReport.SetTableView(TxARow);
        TxARefreshReport.UseRequestPage := false;
        TxARefreshReport.RunModal();
        Error('txa error after the run');
    end;

    [Test]
    procedure TxA00_ClearsTheRows()
    var
        TxARow: Record "TxA Row";
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxARow.DeleteAll();
        Observer.Observe('rows', Format(TxARow.Count()));
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TxA01_LibraryInAssertError_FilterPath_ReportFails()
    var
        TxARow: Record "TxA Row";
        TxALibrary: Codeunit "TxA Library";
        Observer: Codeunit "Probe Observer";
    begin
        InsertRow(97193011, true);
        TxARow.SetRange("Entry No.", 97193011);
        asserterror TxALibrary.RefreshRow(TxARow);
        Observer.ObserveError('error');
        ObserveRow(Observer, 97193011);
        RestoreType();
        Observer.Expect('error|text', 'Fail must be equal to ''No''  in TxA Row: Entry No.=97193011. Current value is ''Yes''.');
        Observer.Expect('error|code', 'TestField');
        Observer.Expect('row exists', 'Yes');
        Observer.Expect('row touched', 'No');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxA02_LibraryInAssertError_GetPath_ReportFails()
    var
        TxARow: Record "TxA Row";
        TxALibrary: Codeunit "TxA Library";
        Observer: Codeunit "Probe Observer";
    begin
        InsertRow(97193021, true);
        TxARow."Entry No." := 97193021;
        asserterror TxALibrary.RefreshRow(TxARow);
        Observer.ObserveError('error');
        ObserveRow(Observer, 97193021);
        RestoreType();
        Observer.Expect('error|text', 'Fail must be equal to ''No''  in TxA Row: Entry No.=97193021. Current value is ''Yes''.');
        Observer.Expect('error|code', 'TestField');
        Observer.Expect('row exists', 'Yes');
        Observer.Expect('row touched', 'No');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxA03_LibraryInAssertError_FilterPath_ErrorAfterRun()
    var
        TxARow: Record "TxA Row";
        TxALibrary: Codeunit "TxA Library";
        Observer: Codeunit "Probe Observer";
    begin
        InsertRow(97193031, false);
        TxARow.SetRange("Entry No.", 97193031);
        asserterror TxALibrary.RefreshRowThenError(TxARow);
        Observer.ObserveError('error');
        ObserveRow(Observer, 97193031);
        RestoreType();
        Observer.Expect('error|text', 'txa error after the run (before the second Commit and the set back to UpdateNoLocks)');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('row exists', 'Yes');
        Observer.Expect('row touched', 'No');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxA04_LibraryInAssertError_GetPath_ErrorAfterRun()
    var
        TxARow: Record "TxA Row";
        TxALibrary: Codeunit "TxA Library";
        Observer: Codeunit "Probe Observer";
    begin
        InsertRow(97193041, false);
        TxARow."Entry No." := 97193041;
        asserterror TxALibrary.RefreshRowThenError(TxARow);
        Observer.ObserveError('error');
        ObserveRow(Observer, 97193041);
        RestoreType();
        Observer.Expect('error|text', 'txa error after the run (before the second Commit and the set back to UpdateNoLocks)');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('row exists', 'Yes');
        Observer.Expect('row touched', 'No');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxA05_CommitSetBefore_RunInAssertError_ErrorAfterRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InsertRow(97193051, false);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror RunThenError(97193051);
        Observer.ObserveError('error');
        ObserveRow(Observer, 97193051);
        RestoreType();
        Observer.Expect('error|text', 'txa error after the run');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('row exists', 'Yes');
        Observer.Expect('row touched', 'No');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}
