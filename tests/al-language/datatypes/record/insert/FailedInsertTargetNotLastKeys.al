// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 85724 of FailedInsertTargetNotLast.al; own tables and helper codeunits 85984 to 85986, test
//   codeunits 85987 to 85990
// local object: the key cells need tables with other primary keys, and each needs a test codeunit of its own (see "One test" in
//   FailedInsertTargetNotLast.al)
// Probe (AL Runner issue 10598): two questions next to FailedInsertTargetNotLast.al and FailedInsertTargetNotLastShapes.al.
//
// KEY CELLS: the steps of A3 (source, target and one row after it, FindSet, :=, the key moved, the Insert fails, TransferFields(Row, false),
//   Modify(true)) on tables with another primary key. Does the key layout change the answer?
//
// COMPANY CELLS: a variable inserts a row, another variable modifies it, Commit, then the first one modifies it. Nothing in between refuses it, and a
//   LockTable and Get by another variable let it through (RU_Stale_InsertBuffer_* of TestRecordStaleBufferWrite.al). Does a LockTable of the same
//   table in another company count?
//
// MEASURED in run 49751005123 (head 733e6bc1) on BC 27.5, 28.5 and 29.0, the same on the three. Every prediction held, so the key layout changes
//   nothing (Y5 to Y7), and a LockTable in another company does not count (Q2):
//   Y5  key of one Code[20] field                 raised, Sorry
//   Y6  key of one Integer field                  raised, Sorry
//   Y7  key of two Code and one Integer field     raised, Sorry
//   Q1  nothing in between (control)              DB:RecordChanged
//   Q2  LockTable in the other company            DB:RecordChanged
//   Q1 has the steps and the answer of RU_Stale_InsertBuffer_NothingAfterCommit (TestRecordStaleBufferWrite.al) on another table. It stays on
//   purpose, as the control of Q2 on the same table, so the two differ only in the LockTable.
// Not measured: a Rename after the failed Insert, a temporary record as the buffer, a temporary table that holds the target row, and what else FailedInsertTargetNotLastShapes.al lists.
// BC versions: 27, 28, 29 by CI
table 85984 "REC FailIns K Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(10; Body; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 85984 "REC FailIns K Code Cells"
{
    var
        NoErrorTxt: Label 'REC_FAILINS_NO_ERROR', Locked = true;

    /// <summary>Runs the steps of A3 and observes insert, modify, stored and rows.</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "REC FailIns K Code";
        NewRow: Record "REC FailIns K Code";
        Stored: Text;
        Rows: Text;
    begin
        InsertRow('S', 'source');
        InsertRow('T', 'target');
        InsertRow('U', 'after');
        Row.SetRange("No.", 'S');
        Row.FindSet();
        NewRow := Row;
        NewRow."No." := 'T';
        if NewRow.Insert(true) then
            Observer.Observe('insert', 'done')
        else
            Observer.Observe('insert', 'failed');
        NewRow.TransferFields(Row, false);
        asserterror begin
            NewRow.Modify(true);
            Stored := StoredTarget();
            Rows := RowCount();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() <> NoErrorTxt then begin
            Observer.ObserveError('modify');
            Stored := StoredTarget();
            Rows := RowCount();
        end else begin
            ClearLastError();
            Observer.Observe('modify|text', 'none');
            Observer.Observe('modify|code', 'none');
        end;
        Observer.Observe('stored', Stored);
        Observer.Observe('rows', Rows);
        Row.Reset();
        Row.DeleteAll();
    end;

    local procedure InsertRow(P1: Code[20]; Body: Text[30])
    var
        Row: Record "REC FailIns K Code";
    begin
        Row."No." := P1;
        Row.Body := Body;
        Row.Insert();
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailIns K Code";
    begin
        if not Stored.Get('T') then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailIns K Code";
    begin
        exit(Format(Stored.Count()));
    end;
}

table 85985 "REC FailIns K Int"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(10; Body; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 85985 "REC FailIns K Int Cells"
{
    var
        NoErrorTxt: Label 'REC_FAILINS_NO_ERROR', Locked = true;

    /// <summary>Runs the steps of A3 and observes insert, modify, stored and rows.</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "REC FailIns K Int";
        NewRow: Record "REC FailIns K Int";
        Stored: Text;
        Rows: Text;
    begin
        InsertRow(1, 'source');
        InsertRow(2, 'target');
        InsertRow(3, 'after');
        Row.SetRange("Entry No.", 1);
        Row.FindSet();
        NewRow := Row;
        NewRow."Entry No." := 2;
        if NewRow.Insert(true) then
            Observer.Observe('insert', 'done')
        else
            Observer.Observe('insert', 'failed');
        NewRow.TransferFields(Row, false);
        asserterror begin
            NewRow.Modify(true);
            Stored := StoredTarget();
            Rows := RowCount();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() <> NoErrorTxt then begin
            Observer.ObserveError('modify');
            Stored := StoredTarget();
            Rows := RowCount();
        end else begin
            ClearLastError();
            Observer.Observe('modify|text', 'none');
            Observer.Observe('modify|code', 'none');
        end;
        Observer.Observe('stored', Stored);
        Observer.Observe('rows', Rows);
        Row.Reset();
        Row.DeleteAll();
    end;

    local procedure InsertRow(P1: Integer; Body: Text[30])
    var
        Row: Record "REC FailIns K Int";
    begin
        Row."Entry No." := P1;
        Row.Body := Body;
        Row.Insert();
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailIns K Int";
    begin
        if not Stored.Get(2) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailIns K Int";
    begin
        exit(Format(Stored.Count()));
    end;
}

table 85986 "REC FailIns K Three"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; Sub; Code[10]) { }
        field(3; "Line No."; Integer) { }
        field(10; Body; Text[30]) { }
    }

    keys
    {
        key(PK; Grp, Sub, "Line No.") { Clustered = true; }
    }
}

codeunit 85986 "REC FailIns K Three Cells"
{
    var
        NoErrorTxt: Label 'REC_FAILINS_NO_ERROR', Locked = true;

    /// <summary>Runs the steps of A3 and observes insert, modify, stored and rows.</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "REC FailIns K Three";
        NewRow: Record "REC FailIns K Three";
        Stored: Text;
        Rows: Text;
    begin
        InsertRow('S', 'X', 10000, 'source');
        InsertRow('T', 'X', 10000, 'target');
        InsertRow('T', 'X', 20000, 'after');
        Row.SetRange(Grp, 'S');
        Row.FindSet();
        NewRow := Row;
        NewRow.Grp := 'T';
        if NewRow.Insert(true) then
            Observer.Observe('insert', 'done')
        else
            Observer.Observe('insert', 'failed');
        NewRow.TransferFields(Row, false);
        asserterror begin
            NewRow.Modify(true);
            Stored := StoredTarget();
            Rows := RowCount();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() <> NoErrorTxt then begin
            Observer.ObserveError('modify');
            Stored := StoredTarget();
            Rows := RowCount();
        end else begin
            ClearLastError();
            Observer.Observe('modify|text', 'none');
            Observer.Observe('modify|code', 'none');
        end;
        Observer.Observe('stored', Stored);
        Observer.Observe('rows', Rows);
        Row.Reset();
        Row.DeleteAll();
    end;

    local procedure InsertRow(P1: Code[10]; P2: Code[10]; P3: Integer; Body: Text[30])
    var
        Row: Record "REC FailIns K Three";
    begin
        Row.Grp := P1;
        Row.Sub := P2;
        Row."Line No." := P3;
        Row.Body := Body;
        Row.Insert();
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailIns K Three";
    begin
        if not Stored.Get('T', 'X', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailIns K Three";
    begin
        exit(Format(Stored.Count()));
    end;
}

codeunit 85987 "REC FailIns Y5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_Y5_CodeKey_RowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns K Code Cells";
    begin
        Cells.ObserveCell(Observer);
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

codeunit 85988 "REC FailIns Y6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_Y6_IntegerKey_RowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns K Int Cells";
    begin
        Cells.ObserveCell(Observer);
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

codeunit 85989 "REC FailIns Y7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_Y7_ThreeFieldKey_RowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns K Three Cells";
    begin
        Cells.ObserveCell(Observer);
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

// local object: the tests commit, and one of them locks the table in another company.
codeunit 85990 "REC Stale Lock Company"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        NoErrorTxt: Label 'REC_STALE_NO_ERROR', Locked = true;

    [Test]
    procedure StaleInsertBuffer_Q1_NothingBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleModify(Observer, false);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_Q2_LockTableInOtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStaleModify(Observer, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    local procedure ObserveStaleModify(var Observer: Codeunit "Probe Observer"; LockOther: Boolean)
    var
        Row: Record "REC FailIns Row";
        Writer: Record "REC FailIns Row";
        InOther: Record "REC FailIns Row";
        OtherName: Text;
        Stored: Text;
    begin
        OtherName := OtherCompany();
        Observer.Observe('other company', Format(OtherName <> ''));
        Row.DeleteAll();
        Row.Grp := 'S';
        Row."Line No." := 10000;
        Row.Body := 'start';
        Row.Insert(false);
        Writer.Get('S', 10000);
        Writer.Body := 'other';
        Writer.Modify(false);
        Commit();
        if LockOther then begin
            InOther.ChangeCompany(OtherName);
            InOther.LockTable();
        end;
        Row.Body := 'stale';
        asserterror begin
            Row.Modify(false);
            Stored := StoredBody();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() <> NoErrorTxt then begin
            Observer.Observe('modify|code', GetLastErrorCode());
            Stored := StoredBody();
        end else
            Observer.Observe('modify|code', 'none');
        ClearLastError();
        Observer.Observe('stored', Stored);
        Writer.Reset();
        Writer.DeleteAll();
        Commit();
    end;

    local procedure StoredBody(): Text
    var
        Stored: Record "REC FailIns Row";
    begin
        if not Stored.Get('S', 10000) then
            exit('no row');
        exit(Stored.Body);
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
