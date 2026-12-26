// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared table 50015 "ALT Shape 15"; queries 71968, 71969, 71970; test codeunit 71971
// Probe: al-runner issue 7827. Observed in the corpus CI (BC on Linux, 27.5, 28.5 and 29.0, run of 2026-11-14); the values were the same on all
//   three versions and were turned into the Expect lines by script.
// Facts: a second Open on a query that was read from while rows were left, with no SetFilter or SetRange between (al-runner issue 7827).
//   What Read, a column read, Open, Close and SetFilter do right after that second Open; whether the second Open's return value
//   is true; whether OnBeforeOpen runs again; the same on a query with a Sum column and a filter set before the first Open
//   (the issue's own shape); and after two Reads instead of one.
//   Already pinned elsewhere: the second Open as a statement followed by SetRange and Open (QueryClosedAfterLastRow.al:162).
// Result: the second Open starts the query over: Read then returns every row from the first (1,2,3), also after two Reads, after a
//   third Open, and with rows written before the second Open (1,2,3,4). Open returns true. A column read right after the second Open
//   fails with QueryNoDataSet. Close after the second Open leaves nothing to read. SetFilter then Open reads only the filtered row.
//   OnBeforeOpen runs again on the second Open. The Sum query with a filter set before the first Open reads from its first row
//   again (A=1), and a next row follows.
// The area around it (tests from RowsLeft_ModifyThenOpen_ThenReadAll on, own objects 93462 to 93499): one fact differs per test from "Open,
//   one Read, Open". Between Read and Open: writes to the query's table and to another one, before and after a further Read, Commit, a caught
//   error, a rollback, Close, SaveAsXml, SaveAsJson, SaveAsCsv, all rows returned but no Read after the last. Filters and row limits set before
//   or between, SecurityFilter Filtered, Ignored and Disallowed (a query refuses Validated). The variable: array element, assigned, passed by
//   value, declared with SecurityFiltering, kept into the next test (where it is still open). The caller: a procedure and a trigger of a table,
//   a page, a report and an XMLport, a page background task. The query: every join type (sorted by OrderBy), three dataitems, QueryType = API,
//   TopNumberOfRows, OrderBy, DataItemTableFilter, Caption, ColumnFilter, stored column types, every method, every FlowField formula, every
//   ReadState, DataAccessIntent, ReverseSign, properties that change no row (Access, Permissions, UsageCategory and others), a shared, an
//   extended and a platform table, an OnBeforeOpen that sets or clears a filter or sets the row limit. In the right and the full join every
//   child row has a parent, so they return the rows of the inner and the left join. One test has several of these facts at once.
// Result there: always the same. The second Open returns true and starts the query over, on the data and filters of that moment.
//   Observed on a local BC 28.5; 27.5, 28.5 and 29.0 by the CI of the pull request.
// Not measured: an OnBeforeOpen that raises or writes at the second Open; extension objects as callers; tables with a TableType; platform
//   tables other than Record Link. A query over a virtual table raises (metadata/platform-tables/FieldRelationFieldNoReaders.al).
// BC versions: 27, 28, 29 by CI

// local object: the query shape (plain columns) is part of the cell under test
query 71968 "QRY Reopen Rows"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "ALT Shape 15")
        {
            column(Id; Id) { }
            column(Grp; Grp) { }
        }
    }
}

// local object: the query shape (a Sum column and a filter element, the issue shape) is under test
query 71969 "QRY Reopen Sum"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "ALT Shape 15")
        {
            filter(IdFilter; Id) { }
            column(Grp; Grp) { }
            column(Total; Id) { Method = Sum; }
        }
    }
}

// local object: its OnBeforeOpen trigger is under test
query 71970 "QRY Reopen Before Open"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "ALT Shape 15")
        {
            column(Id; Id) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        BeforeOpenCount += 1;
    end;

    var
        BeforeOpenCount: Integer;

    procedure Opens(): Integer
    begin
        exit(BeforeOpenCount);
    end;
}

codeunit 71971 "QRY Reopen Rows Left Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Q: Query "QRY Reopen Rows";
        [SecurityFiltering(SecurityFilter::Filtered)]
        Declared: Query "QRY Reopen Own";
        KeptOpen: Query "QRY Reopen Own";

    local procedure Seed()
    var
        R: Record "ALT Shape 15";
    begin
        R.DeleteAll();
        R.Id := 1; R.Grp := 'A'; R.Insert();
        R.Id := 2; R.Grp := 'A'; R.Insert();
        R.Id := 3; R.Grp := 'B'; R.Insert();
        Clear(Q);
    end;

    local procedure OpenAndReadOne()
    begin
        Q.Open();
        Q.Read();
        Observer.Observe('first row', Format(Q.Id));
    end;

    [TryFunction]
    local procedure TryReadAll(var Rows: Text)
    begin
        Rows := '';
        while Q.Read() do
            Rows += Format(Q.Id) + ',';
    end;

    [TryFunction]
    local procedure TryColumn(var Value: Text)
    begin
        Value := Format(Q.Id);
    end;

    local procedure ObserveReadAll(Name: Text)
    var
        Rows: Text;
    begin
        if TryReadAll(Rows) then
            Observer.Observe(Name, Rows)
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure RowsLeft_OpenStatement_ThenReadAll()
    begin
        Seed();
        OpenAndReadOne();
        Q.Open();
        ObserveReadAll('read after second open');
        Observer.Expect('first row', '1');
        Observer.Expect('read after second open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_OpenResultUsed_ThenReadAll()
    begin
        Seed();
        OpenAndReadOne();
        Observer.Observe('second open', Format(Q.Open()));
        ObserveReadAll('read after second open');
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('read after second open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_Open_ThenColumnRead()
    var
        Value: Text;
    begin
        Seed();
        OpenAndReadOne();
        Q.Open();
        if TryColumn(Value) then
            Observer.Observe('column', Value)
        else
            Observer.ObserveError('column');
        Observer.Expect('first row', '1');
        Observer.Expect('column|text', 'You have not yet retrieved a data row for this query. The value for column ''Id'' can only be accessed after a row is retrieved with a call to the READ function.');
        Observer.Expect('column|code', 'QueryNoDataSet');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_OpenTwice_ThenReadAll()
    begin
        Seed();
        OpenAndReadOne();
        Q.Open();
        Q.Open();
        ObserveReadAll('read after third open');
        Observer.Expect('first row', '1');
        Observer.Expect('read after third open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_Open_ThenClose_ThenReadAll()
    begin
        Seed();
        OpenAndReadOne();
        Q.Open();
        Q.Close();
        ObserveReadAll('read after close');
        Observer.Expect('first row', '1');
        Observer.Expect('read after close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_Open_ThenSetFilter_ThenOpenAndReadAll()
    begin
        Seed();
        OpenAndReadOne();
        Q.Open();
        Q.SetFilter(Grp, 'B');
        Q.Open();
        ObserveReadAll('read after filter and open');
        Observer.Expect('first row', '1');
        Observer.Expect('read after filter and open', '3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoRowsRead_OpenStatement_ThenReadAll()
    begin
        Seed();
        OpenAndReadOne();
        Q.Read();
        Q.Open();
        ObserveReadAll('read after second open');
        Observer.Expect('first row', '1');
        Observer.Expect('read after second open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_WriteThenOpen_ThenReadAll()
    var
        R: Record "ALT Shape 15";
    begin
        Seed();
        OpenAndReadOne();
        R.Id := 4; R.Grp := 'B'; R.Insert();
        Q.Open();
        ObserveReadAll('read after write and second open');
        Observer.Expect('first row', '1');
        Observer.Expect('read after write and second open', '1,2,3,4,');
        Observer.Verify();
    end;

    [Test]
    procedure SumQuery_FilterBeforeOpen_ReopenAndRead()
    var
        S: Query "QRY Reopen Sum";
    begin
        Seed();
        S.SetFilter(IdFilter, '1|3');
        S.Open();
        S.Read();
        Observer.Observe('first', S.Grp + '=' + Format(S.Total));
        Observer.Observe('second open', Format(S.Open()));
        Observer.Observe('read', Format(S.Read()));
        Observer.Observe('row', S.Grp + '=' + Format(S.Total));
        Observer.Observe('next read', Format(S.Read()));
        Observer.Expect('first', 'A=1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('read', 'Yes');
        Observer.Expect('row', 'A=1');
        Observer.Expect('next read', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeOpen_RowsLeft_Reopen()
    var
        B: Query "QRY Reopen Before Open";
        Rows: Text;
    begin
        Seed();
        B.Open();
        B.Read();
        Observer.Observe('opens after first', Format(B.Opens()));
        B.Open();
        Observer.Observe('opens after second', Format(B.Opens()));
        while B.Read() do
            Rows += Format(B.Id) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('opens after first', '1');
        Observer.Expect('opens after second', '2');
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    // The area around the measured second Open (al-runner issue 7827): one fact differs per test from "Open, one Read, Open".
    local procedure SeedOwn()
    var
        C: Record "QRY Reopen Child";
        S: Record "QRY Reopen Shared";
        X: Record "QRY Reopen Extended";
        R: Record "QRY Reopen Own Row";
        I: Integer;
    begin
        R.DeleteAll();
        C.DeleteAll();
        S.DeleteAll();
        X.DeleteAll();
        InsertOwn(1, 'A');
        InsertOwn(2, 'A');
        InsertOwn(3, 'B');
        for I := 1 to 3 do begin
            S.Id := I;
            S.Grp := 'A';
            S.Insert();
            X.Id := I;
            X.Grp := 'A';
            X.More := I * 10;
            X.Insert();
            C.Id := I;
            C.RowId := (I + 1) div 2;
            C.Weight := I;
            C.Insert();
        end;
    end;

    local procedure InsertOwn(Id: Integer; Grp: Code[10])
    var
        R: Record "QRY Reopen Own Row";
    begin
        R.Id := Id;
        R.Grp := Grp;
        R.Num := Id * 10;
        R.Txt := 'T' + Format(Id);
        R.Amt := Id + 0.5;
        R.Flag := Id = 1;
        R.Day := DMY2Date(Id, Id, 2020 + Id);
        R.Tm := 000000T + Id * 1000;
        R.Stamp := CreateDateTime(20260101D, 0T) + Id * 1000;
        R.Span := Id * 1000;
        R.Big := Id * 10000000000L;
        Evaluate(R.Token, StrSubstNo('{00000000-0000-0000-0000-00000000000%1}', Id));
        R.Opt := Id mod 4;
        R.Kind := Enum::"QRY Reopen Kind".FromInteger(Id mod 4);
        Evaluate(R.Formula, StrSubstNo('<%1D>', Id));
        R.Insert();
    end;

    local procedure IdByValue(P: Query "QRY Reopen Own"): Text
    begin
        exit(Format(P.Id));
    end;

    local procedure ReadByValue(P: Query "QRY Reopen Join"): Boolean
    begin
        exit(P.Read());
    end;

    [TryFunction]
    local procedure TryFail()
    begin
        Error('stop');
    end;

    [Test]
    procedure RowsLeft_ModifyThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        R: Record "QRY Reopen Own Row";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        R.Get(3);
        R.Grp := 'C';
        R.Modify();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3C,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_DeleteThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        R: Record "QRY Reopen Own Row";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        R.Get(2);
        R.Delete();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_TwoInsertsThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        InsertOwn(4, 'B');
        InsertOwn(5, 'B');
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,4B,5B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_BulkWritesThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        R: Record "QRY Reopen Own Row";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        R.ModifyAll(Grp, 'D');
        R.SetRange(Id, 1);
        R.DeleteAll();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2D,3D,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_RenameThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        R: Record "QRY Reopen Own Row";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        R.Get(1);
        R.Rename(9);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2A,3B,9A,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ModifyReadThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        R: Record "QRY Reopen Own Row";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        R.Get(3);
        R.Grp := 'C';
        R.Modify();
        P.Read();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3C,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InsertReadThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        InsertOwn(4, 'B');
        P.Read();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,4B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_WriteBeforeFirstReadThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        InsertOwn(4, 'B');
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,4B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_WriteToAnotherTableThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        C: Record "QRY Reopen Child";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        C.Id := 9;
        C.Insert();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_CommitThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Commit();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_WriteCommitThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        InsertOwn(4, 'B');
        Commit();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,4B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_CaughtErrorThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        Commit();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        asserterror Error('stop');
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_WriteRolledBackThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        Commit();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        InsertOwn(4, 'B');
        asserterror Error('stop');
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_CaughtTryErrorThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        if not TryFail() then;
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_LastRowReturnedThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        P.Read();
        P.Read();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_CloseThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        P.Close();
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SaveAsJsonThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        TempBlob.CreateOutStream(OutStr);
        P.SaveAsJson(OutStr);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SaveAsCsvThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        TempBlob.CreateOutStream(OutStr);
        P.SaveAsCsv(OutStr);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InsertWithMethodsThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Methods";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', P.Grp + '=' + Format(P.Cnt, 0, 9) + '/' + Format(P.Total, 0, 9) + '/' + Format(P.Mean, 0, 9) + '/' + Format(P.Low, 0, 9) + '/' + Format(P.High, 0, 9));
        InsertOwn(4, 'B');
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += P.Grp + '=' + Format(P.Cnt, 0, 9) + '/' + Format(P.Total, 0, 9) + '/' + Format(P.Mean, 0, 9) + '/' + Format(P.Low, 0, 9) + '/' + Format(P.High, 0, 9) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', 'A=2/4/2/10/20');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', 'A=2/4/2/10/20,B=2/8/4/30/40,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SaveAsXmlThenOpen_ThenReadAll()
    var
        P: Query "QRY Reopen Own";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        TempBlob.CreateOutStream(OutStr);
        P.SaveAsXml(OutStr);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SetRangeOnColumnBefore_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.SetRange(Grp, 'A');
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SetFilterOnColumnBefore_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.SetFilter(Id, '2..');
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '2A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SetRangeOnFilterElementBefore_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.SetRange(IdFilter, 2, 3);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '2A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_TwoFiltersBefore_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.SetRange(IdFilter, 1, 3);
        P.SetFilter(Grp, 'A');
        P.SetRange(Id, 1, 2);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_TopNumberOfRowsBefore_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.TopNumberOfRows(2);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_TopNumberOfRowsBetween_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        P.TopNumberOfRows(2);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SecurityFilteringBefore_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.SecurityFiltering(SecurityFilter::Filtered);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SecurityFilteringBetween_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        P.SecurityFiltering(SecurityFilter::Filtered);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_DeclaredSecurityFiltering_Reopen()
    var
        Rows: Text;
    begin
        SeedOwn();
        Clear(Declared);
        Declared.Open();
        Declared.Read();
        Observer.Observe('first row', Format(Declared.Id) + Declared.Grp);
        Observer.Observe('second open', Format(Declared.Open()));
        while Declared.Read() do
            Rows += Format(Declared.Id) + Declared.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ArrayElement_Reopen()
    var
        P: array[2] of Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P[2].Open();
        P[2].Read();
        Observer.Observe('first row', Format(P[2].Id) + P[2].Grp);
        Observer.Observe('second open', Format(P[2].Open()));
        while P[2].Read() do
            Rows += Format(P[2].Id) + P[2].Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_AssignedVariable_Reopen()
    var
        P: Query "QRY Reopen Own";
        Other: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Other := P;
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_AssignedVariable_ReopenThroughOther()
    var
        P: Query "QRY Reopen Own";
        Other: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Other := P;
        Other.Open();
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_PassedByValue_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Observer.Observe('by value', IdByValue(P));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('by value', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ReopenInTableProcedure()
    var
        P: Query "QRY Reopen Own";
        C: Record "QRY Reopen Child";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        C.OpenAgain(P);
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('rows after second open', '1A,2A,3B,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_LeftJoin_Reopen()
    var
        P: Query "QRY Reopen Join";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + '-' + Format(P.ChildId));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + '-' + Format(P.ChildId) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1-1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1-1,1-2,2-3,3-0,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InnerJoin_Reopen()
    var
        P: Query "QRY Reopen Inner Join";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + '-' + Format(P.ChildId));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + '-' + Format(P.ChildId) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1-1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1-1,1-2,2-3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_RightJoin_Reopen()
    var
        P: Query "QRY Reopen Right Join";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + '-' + Format(P.ChildId));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + '-' + Format(P.ChildId) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1-1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1-1,1-2,2-3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_FullJoin_Reopen()
    var
        P: Query "QRY Reopen Full Join";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + '-' + Format(P.ChildId));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + '-' + Format(P.ChildId) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1-1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1-1,1-2,2-3,3-0,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_CrossJoin_Reopen()
    var
        P: Query "QRY Reopen Cross Join";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + '-' + Format(P.ChildId));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + '-' + Format(P.ChildId) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1-1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1-1,1-2,1-3,2-1,2-2,2-3,3-1,3-2,3-3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ThreeDataItems_Reopen()
    var
        P: Query "QRY Reopen Three Items";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + '-' + Format(P.ChildId) + '-' + Format(P.More));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + '-' + Format(P.ChildId) + '-' + Format(P.More) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1-1-10');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1-1-10,1-2-10,2-3-20,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ApiQuery_Reopen()
    var
        P: Query "QRY Reopen API";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_TopNumberOfRowsProperty_Reopen()
    var
        P: Query "QRY Reopen Top";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_OrderBy_Reopen()
    var
        P: Query "QRY Reopen Order";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '3');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '3,2,1,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_DataItemTableFilter_Reopen()
    var
        P: Query "QRY Reopen Table Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '2');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_Caption_Reopen()
    var
        P: Query "QRY Reopen Caption";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ColumnFilter_Reopen()
    var
        P: Query "QRY Reopen Column Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '2');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_EveryType_Reopen()
    var
        P: Query "QRY Reopen Types";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + '/' + P.Txt + '/' + Format(P.Amt, 0, 9) + '/' + Format(P.Flag, 0, 9) + '/' + Format(P.Day, 0, 9) + '/' + Format(P.Tm, 0, 9) + '/' + Format(P.Span, 0, 9) + '/' + Format(P.Big, 0, 9) + '/' + Format(P.Token, 0, 9) + '/' + Format(P.Opt, 0, 9) + '/' + Format(P.Kind, 0, 9) + '/' + Format(P.Formula, 0, 9) + '/' + Format(P.Stamp - CreateDateTime(20260101D, 0T), 0, 9));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + '/' + P.Txt + '/' + Format(P.Amt, 0, 9) + '/' + Format(P.Flag, 0, 9) + '/' + Format(P.Day, 0, 9) + '/' + Format(P.Tm, 0, 9) + '/' + Format(P.Span, 0, 9) + '/' + Format(P.Big, 0, 9) + '/' + Format(P.Token, 0, 9) + '/' + Format(P.Opt, 0, 9) + '/' + Format(P.Kind, 0, 9) + '/' + Format(P.Formula, 0, 9) + '/' + Format(P.Stamp - CreateDateTime(20260101D, 0T), 0, 9) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1/T1/1.5/true/2021-01-01/00:00:01/P0DT0H0M1.0S/10000000000/{00000000-0000-0000-0000-000000000001}/1/1/1D/P0DT0H0M1.0S');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1/T1/1.5/true/2021-01-01/00:00:01/P0DT0H0M1.0S/10000000000/{00000000-0000-0000-0000-000000000001}/1/1/1D/P0DT0H0M1.0S,2/T2/2.5/false/2022-02-02/00:00:02/P0DT0H0M2.0S/20000000000/{00000000-0000-0000-0000-000000000002}/2/2/2D/P0DT0H0M2.0S,3/T3/3.5/false/2023-03-03/00:00:03/P0DT0H0M3.0S/30000000000/{00000000-0000-0000-0000-000000000003}/3/3/3D/P0DT0H0M3.0S,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_EveryMethod_Reopen()
    var
        P: Query "QRY Reopen Methods";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', P.Grp + '=' + Format(P.Cnt, 0, 9) + '/' + Format(P.Total, 0, 9) + '/' + Format(P.Mean, 0, 9) + '/' + Format(P.Low, 0, 9) + '/' + Format(P.High, 0, 9));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += P.Grp + '=' + Format(P.Cnt, 0, 9) + '/' + Format(P.Total, 0, 9) + '/' + Format(P.Mean, 0, 9) + '/' + Format(P.Low, 0, 9) + '/' + Format(P.High, 0, 9) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', 'A=2/4/2/10/20');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', 'A=2/4/2/10/20,B=1/3.5/3.5/30/30,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_DateMethods_Reopen()
    var
        P: Query "QRY Reopen Date Methods";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + ':' + Format(P.Y, 0, 9) + '-' + Format(P.M, 0, 9) + '-' + Format(P.D, 0, 9));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ':' + Format(P.Y, 0, 9) + '-' + Format(P.M, 0, 9) + '-' + Format(P.D, 0, 9) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1:2021-1-1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1:2021-1-1,2:2022-2-2,3:2023-3-3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_FlowField_Reopen()
    var
        P: Query "QRY Reopen Flow";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + ':' + Format(P.Children));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ':' + Format(P.Children) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1:2');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1:2,2:1,3:0,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SharedTable_Reopen()
    var
        P: Query "QRY Reopen Shared";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp);
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A,2A,3A,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ExtendedTable_Reopen()
    var
        P: Query "QRY Reopen Extended";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + P.Grp + Format(P.More));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + P.Grp + Format(P.More) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1A10');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1A10,2A20,3A30,');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeOpen_SetsFilterAtTheSecondOpen_Reopen()
    var
        P: Query "QRY Reopen Trigger Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2,');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeOpen_ClearsFilterAtTheSecondOpen_Reopen()
    var
        P: Query "QRY Reopen Trigger Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.SetMode(1);
        P.SetRange(Id, 2, 3);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '2');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeOpen_SetsFilterElementAtTheSecondOpen_Reopen()
    var
        P: Query "QRY Reopen Trigger Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.SetMode(2);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_DataItemTableFilterOnLinkedItem_Reopen()
    var
        P: Query "QRY Reopen Child Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + '-' + Format(P.ChildId));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + '-' + Format(P.ChildId) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1-2');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1-2,2-3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ColumnFilterOnFilterElement_Reopen()
    var
        P: Query "QRY Reopen Element Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '2');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ColumnFilterOnMethodColumn_Reopen()
    var
        P: Query "QRY Reopen Method Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', P.Grp + '=' + Format(P.Total, 0, 9));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += P.Grp + '=' + Format(P.Total, 0, 9) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', 'A=30');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', 'A=30,B=30,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_EveryFlowFieldFormula_Reopen()
    var
        P: Query "QRY Reopen Flow Kinds";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id, 0, 9) + '/' + Format(P.ChildSum, 0, 9) + '/' + Format(P.ChildLookup, 0, 9) + '/' + Format(P.ChildExist, 0, 9) + '/' + Format(P.ChildMin, 0, 9) + '/' + Format(P.ChildMax, 0, 9) + '/' + Format(P.ChildMean, 0, 9));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id, 0, 9) + '/' + Format(P.ChildSum, 0, 9) + '/' + Format(P.ChildLookup, 0, 9) + '/' + Format(P.ChildExist, 0, 9) + '/' + Format(P.ChildMin, 0, 9) + '/' + Format(P.ChildMax, 0, 9) + '/' + Format(P.ChildMean, 0, 9) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1/3/1/true/1/2/1.5');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1/3/1/true/1/2/1.5,2/3/3/true/3/3/3,3/0/0/false/0/0/0,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ReadStateReverseSignDescription_Reopen()
    var
        P: Query "QRY Reopen Read State";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + ':' + Format(P.Num, 0, 9));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ':' + Format(P.Num, 0, 9) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1:-10');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1:-10,2:-20,3:-30,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SeveralFactsAtOnce_Reopen()
    var
        P: Query "QRY Reopen Join";
        R: Record "QRY Reopen Own Row";
        C: Record "QRY Reopen Child";
        Rows: Text;
    begin
        SeedOwn();
        P.SetFilter(Id, '<>2');
        P.TopNumberOfRows(3);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id) + '-' + Format(P.ChildId));
        R.Get(2);
        R.Delete();
        C.Get(1);
        C.Delete();
        Commit();
        Observer.Observe('by value', Format(ReadByValue(P)));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + '-' + Format(P.ChildId) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1-1');
        Observer.Expect('by value', 'Yes');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1-2,3-0,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InPageProcedure_Reopen()
    var
        Card: Page "QRY Reopen Card";
    begin
        SeedOwn();
        Observer.Observe('rows', Card.Reopen());
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_PlatformTable_Reopen()
    var
        R: Record "QRY Reopen Own Row";
        P: Query "QRY Reopen Platform";
        First: Integer;
    begin
        SeedOwn();
        R.Get(1);
        R.DeleteLinks();
        R.AddLink('https://localhost/1');
        R.AddLink('https://localhost/2');
        P.Open();
        P.Read();
        First := P.Id;
        Observer.Observe('second open', Format(P.Open()));
        Observer.Observe('read', Format(P.Read()));
        Observer.Observe('same first row', Format(P.Id = First));
        Observer.Expect('second open', 'Yes');
        Observer.Expect('read', 'Yes');
        Observer.Expect('same first row', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InXmlportProcedure_Reopen()
    var
        Port: XmlPort "QRY Reopen Xmlport";
    begin
        SeedOwn();
        Observer.Observe('rows', Port.Reopen());
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InReportProcedure_Reopen()
    var
        Rep: Report "QRY Reopen Report";
    begin
        SeedOwn();
        Observer.Observe('rows', Rep.Reopen());
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InPageBackgroundTask_Reopen()
    var
        Card: TestPage "QRY Reopen Card";
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
    begin
        SeedOwn();
        Commit();
        Card.OpenView();
        Results := Card.RunPageBackgroundTask(Codeunit::"QRY Reopen Worker", Parameters, true);
        Card.Close();
        Observer.Observe('rows', Results.Get('rows'));
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_KeptOpenForTheNextTest_FirstRow()
    begin
        SeedOwn();
        Clear(KeptOpen);
        KeptOpen.Open();
        KeptOpen.Read();
        Observer.Observe('first row', Format(KeptOpen.Id));
        Observer.Expect('first row', '1');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_OpenedInThePreviousTest_Reopen()
    var
        Rows: Text;
    begin
        Observer.Observe('still open', Format(KeptOpen.Read()) + ' ' + Format(KeptOpen.Id));
        SeedOwn();
        Observer.Observe('open', Format(KeptOpen.Open()));
        while KeptOpen.Read() do
            Rows += Format(KeptOpen.Id) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('still open', 'Yes 2');
        Observer.Expect('open', 'Yes');
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeOpen_SetFilterAtTheSecondOpen_Reopen()
    var
        P: Query "QRY Reopen Trigger Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.SetMode(3);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeOpen_SetFilterOnFilterElementAtTheSecondOpen_Reopen()
    var
        P: Query "QRY Reopen Trigger Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.SetMode(4);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,3,');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeOpen_TopNumberOfRowsAtTheSecondOpen_Reopen()
    var
        P: Query "QRY Reopen Trigger Filter";
        Rows: Text;
    begin
        SeedOwn();
        P.SetMode(5);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SecurityFilteringIgnored_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.SecurityFiltering(SecurityFilter::Ignored);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_SecurityFilteringDisallowed_Reopen()
    var
        P: Query "QRY Reopen Own";
        Rows: Text;
    begin
        SeedOwn();
        P.SecurityFiltering(SecurityFilter::Disallowed);
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_ReadShared_Reopen()
    var
        P: Query "QRY Reopen Read Shared";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,3,');
        Observer.Verify();
    end;

#if BC29PLUS // ReadState = ReadCommitted needs runtime 18
    [Test]
    procedure RowsLeft_ReadCommitted_Reopen()
    var
        P: Query "QRY Reopen Read Committed";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,3,');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure RowsLeft_PropertiesThatChangeNoRow_Reopen()
    var
        P: Query "QRY Reopen Properties";
        Rows: Text;
    begin
        SeedOwn();
        P.Open();
        P.Read();
        Observer.Observe('first row', Format(P.Id));
        Observer.Observe('second open', Format(P.Open()));
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Observer.Observe('rows after second open', Rows);
        Observer.Expect('first row', '1');
        Observer.Expect('second open', 'Yes');
        Observer.Expect('rows after second open', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InTableOnInsert_Reopen()
    var
        C: Record "QRY Reopen Child";
    begin
        SeedOwn();
        C.Id := 9;
        C.Insert(true);
        Observer.Observe('rows', C.TriggerRows());
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InPageTriggers_Reopen()
    var
        Card: TestPage "QRY Reopen Trigger Card";
    begin
        SeedOwn();
        Card.OpenView();
        Observer.Observe('OnOpenPage', Card.OpenRows.Value());
        Observer.Observe('OnAfterGetRecord', Card.RecordRows.Value());
        Card.Close();
        Observer.Expect('OnOpenPage', '1,2,3,');
        Observer.Expect('OnAfterGetRecord', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InReportOnAfterGetRecord_Reopen()
    var
        Rep: Report "QRY Reopen Trigger Report";
    begin
        SeedOwn();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observer.Observe('rows', Rep.TriggerRows());
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RowsLeft_InXmlportTrigger_Reopen()
    var
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "QRY Reopen Trigger Xmlport";
        Out: OutStream;
    begin
        SeedOwn();
        TempBlob.CreateOutStream(Out);
        Port.SetDestination(Out);
        Port.Export();
        Observer.Observe('rows', Port.TriggerRows());
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;
}

// local object: the tests commit, and its stored field types, FlowField and missing extension are under test
table 93462 "QRY Reopen Own Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Code[10]) { }
        field(3; Num; Integer) { }
        field(4; Txt; Text[30]) { }
        field(5; Amt; Decimal) { }
        field(6; Flag; Boolean) { }
        field(7; Day; Date) { }
        field(8; Tm; Time) { }
        field(9; Stamp; DateTime) { }
        field(10; Span; Duration) { }
        field(11; Big; BigInteger) { }
        field(12; Token; Guid) { }
        field(13; Opt; Option) { OptionMembers = Zero,One,Two,Three; }
        field(15; Kind; Enum "QRY Reopen Kind") { }
        field(16; Formula; DateFormula) { }
        field(17; ChildSum; Integer) { FieldClass = FlowField; CalcFormula = sum("QRY Reopen Child".Id where(RowId = field(Id))); }
        field(18; ChildLookup; Integer) { FieldClass = FlowField; CalcFormula = lookup("QRY Reopen Child".Id where(RowId = field(Id))); }
        field(19; ChildExist; Boolean) { FieldClass = FlowField; CalcFormula = exist("QRY Reopen Child" where(RowId = field(Id))); }
        field(20; ChildMin; Integer) { FieldClass = FlowField; CalcFormula = min("QRY Reopen Child".Id where(RowId = field(Id))); }
        field(21; ChildMax; Integer) { FieldClass = FlowField; CalcFormula = max("QRY Reopen Child".Id where(RowId = field(Id))); }
        field(22; ChildMean; Decimal) { FieldClass = FlowField; CalcFormula = average("QRY Reopen Child".Weight where(RowId = field(Id))); }
        field(14; Children; Integer) { FieldClass = FlowField; CalcFormula = count("QRY Reopen Child" where(RowId = field(Id))); }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: an Enum column is under test
enum 93466 "QRY Reopen Kind"
{
    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
    value(3; Three) { }
}

// local object: the joined table, and a table procedure and an OnInsert trigger that open the query are under test
table 93463 "QRY Reopen Child"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; RowId; Integer) { }
        field(3; Weight; Decimal) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    procedure OpenAgain(var P: Query "QRY Reopen Own")
    begin
        P.Open();
    end;

    trigger OnInsert()
    var
        P: Query "QRY Reopen Own";
    begin
        P.Open();
        P.Read();
        P.Open();
        while P.Read() do
            InsertRows += Format(P.Id) + ',';
    end;

    procedure TriggerRows(): Text
    begin
        exit(InsertRows);
    end;

    var
        InsertRows: Text;
}

// local object: DataPerCompany = false is under test
table 93464 "QRY Reopen Shared"
{
    DataPerCompany = false;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Code[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: a table with an extension is under test
table 93465 "QRY Reopen Extended"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Code[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 93465 "QRY Reopen Extended Ext" extends "QRY Reopen Extended"
{
    fields
    {
        field(93465; More; Integer) { }
    }
}

// local object: the query variable (array, assignment, declaration) over the own table is under test
query 93467 "QRY Reopen Own"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            filter(IdFilter; Id) { }
            column(Id; Id) { }
            column(Grp; Grp) { }
        }
    }
}

// local object: a join is under test
query 93468 "QRY Reopen Join"
{
    QueryType = Normal;
    OrderBy = ascending(Id, ChildId);
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            dataitem(Child; "QRY Reopen Child")
            {
                DataItemLink = RowId = Row.Id;
                SqlJoinType = LeftOuterJoin;
                column(ChildId; Id) { }
            }
        }
    }
}

// local object: SqlJoinType = InnerJoin is under test
query 93469 "QRY Reopen Inner Join"
{
    QueryType = Normal;
    OrderBy = ascending(Id, ChildId);
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            dataitem(Child; "QRY Reopen Child")
            {
                DataItemLink = RowId = Row.Id;
                SqlJoinType = InnerJoin;
                column(ChildId; Id) { }
            }
        }
    }
}

// local object: SqlJoinType = RightOuterJoin is under test
query 93470 "QRY Reopen Right Join"
{
    QueryType = Normal;
    OrderBy = ascending(Id, ChildId);
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            dataitem(Child; "QRY Reopen Child")
            {
                DataItemLink = RowId = Row.Id;
                SqlJoinType = RightOuterJoin;
                column(ChildId; Id) { }
            }
        }
    }
}

// local object: SqlJoinType = FullOuterJoin is under test
query 93471 "QRY Reopen Full Join"
{
    QueryType = Normal;
    OrderBy = ascending(Id, ChildId);
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            dataitem(Child; "QRY Reopen Child")
            {
                DataItemLink = RowId = Row.Id;
                SqlJoinType = FullOuterJoin;
                column(ChildId; Id) { }
            }
        }
    }
}

// local object: SqlJoinType = CrossJoin is under test
query 93472 "QRY Reopen Cross Join"
{
    QueryType = Normal;
    OrderBy = ascending(Id, ChildId);
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            dataitem(Child; "QRY Reopen Child")
            {
                SqlJoinType = CrossJoin;
                column(ChildId; Id) { }
            }
        }
    }
}

// local object: a join of three dataitems, one linked to the first is under test
query 93473 "QRY Reopen Three Items"
{
    QueryType = Normal;
    OrderBy = ascending(Id, ChildId);
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            dataitem(Child; "QRY Reopen Child")
            {
                DataItemLink = RowId = Row.Id;
                SqlJoinType = InnerJoin;
                column(ChildId; Id) { }
                dataitem(Third; "QRY Reopen Extended")
                {
                    DataItemLink = Id = Row.Id;
                    SqlJoinType = InnerJoin;
                    column(More; More) { }
                }
            }
        }
    }
}

// local object: QueryType = API is under test
query 93474 "QRY Reopen API"
{
    QueryType = API;
    APIPublisher = 'corpus';
    APIGroup = 'reopen';
    APIVersion = 'v1.0';
    EntityName = 'reopenRow';
    EntitySetName = 'reopenRows';
    DataAccessIntent = ReadOnly;
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(id; Id) { }
        }
    }
}

// local object: the property TopNumberOfRows is under test
query 93475 "QRY Reopen Top"
{
    QueryType = Normal;
    TopNumberOfRows = 2;
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
        }
    }
}

// local object: the property OrderBy is under test
query 93476 "QRY Reopen Order"
{
    QueryType = Normal;
    OrderBy = descending(Id);
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
        }
    }
}

// local object: DataItemTableFilter is under test
query 93477 "QRY Reopen Table Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            DataItemTableFilter = Id = filter(> 1);
            column(Id; Id) { }
        }
    }
}

// local object: a Caption of the query and of a column is under test
query 93478 "QRY Reopen Caption"
{
    QueryType = Normal;
    Caption = 'Rows';
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { Caption = 'Number'; }
        }
    }
}

// local object: ColumnFilter is under test
query 93479 "QRY Reopen Column Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { ColumnFilter = Id = filter(> 1); }
        }
    }
}

// local object: every stored column type is under test
query 93480 "QRY Reopen Types"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            column(Txt; Txt) { }
            column(Amt; Amt) { }
            column(Flag; Flag) { }
            column(Day; Day) { }
            column(Tm; Tm) { }
            column(Stamp; Stamp) { }
            column(Span; Span) { }
            column(Big; Big) { }
            column(Token; Token) { }
            column(Opt; Opt) { }
            column(Kind; Kind) { }
            column(Formula; Formula) { }
        }
    }
}

// local object: every column method is under test
query 93481 "QRY Reopen Methods"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Grp; Grp) { }
            column(Cnt) { Method = Count; }
            column(Total; Amt) { Method = Sum; }
            column(Mean; Amt) { Method = Average; }
            column(Low; Num) { Method = Min; }
            column(High; Num) { Method = Max; }
        }
    }
}

// local object: the date methods is under test
query 93482 "QRY Reopen Date Methods"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            column(D; Day) { Method = Day; }
            column(M; Day) { Method = Month; }
            column(Y; Day) { Method = Year; }
        }
    }
}

// local object: a FlowField column is under test
query 93483 "QRY Reopen Flow"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            column(Children; Children) { }
        }
    }
}

// local object: a table with DataPerCompany = false is under test
query 93484 "QRY Reopen Shared"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Shared")
        {
            column(Id; Id) { }
            column(Grp; Grp) { }
        }
    }
}

// local object: a table with an extension is under test
query 93485 "QRY Reopen Extended"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Extended")
        {
            column(Id; Id) { }
            column(Grp; Grp) { }
            column(More; More) { }
        }
    }
}

// local object: an OnBeforeOpen that sets a filter at the second Open is under test
query 93486 "QRY Reopen Trigger Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            filter(IdFilter; Id) { }
            column(Id; Id) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        Opens += 1;
        if Opens = 2 then
            case Mode of
                0:
                    CurrQuery.SetRange(Id, 2);
                1:
                    CurrQuery.SetRange(Id);
                2:
                    CurrQuery.SetRange(IdFilter, 2, 3);
                3:
                    CurrQuery.SetFilter(Id, '2..');
                4:
                    CurrQuery.SetFilter(IdFilter, '1|3');
                5:
                    CurrQuery.TopNumberOfRows(2);
            end;
    end;

    var
        Mode: Integer;
        Opens: Integer;

    procedure SetMode(NewMode: Integer)
    begin
        Mode := NewMode;
    end;
}

// local object: DataItemTableFilter on a linked dataitem is under test
query 93487 "QRY Reopen Child Filter"
{
    QueryType = Normal;
    OrderBy = ascending(Id, ChildId);
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            dataitem(Child; "QRY Reopen Child")
            {
                DataItemLink = RowId = Row.Id;
                DataItemTableFilter = Id = filter(2 ..);
                SqlJoinType = LeftOuterJoin;
                column(ChildId; Id) { }
            }
        }
    }
}

// local object: ColumnFilter on a filter element is under test
query 93488 "QRY Reopen Element Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            filter(IdFilter; Id) { ColumnFilter = IdFilter = filter(2 ..); }
            column(Id; Id) { }
        }
    }
}

// local object: ColumnFilter on a column with a Method is under test
query 93489 "QRY Reopen Method Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Grp; Grp) { }
            column(Total; Num) { Method = Sum; ColumnFilter = Total = filter(> 0); }
        }
    }
}

// local object: a FlowField column of each other formula is under test
query 93490 "QRY Reopen Flow Kinds"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            column(ChildSum; ChildSum) { }
            column(ChildLookup; ChildLookup) { }
            column(ChildExist; ChildExist) { }
            column(ChildMin; ChildMin) { }
            column(ChildMax; ChildMax) { }
            column(ChildMean; ChildMean) { }
        }
    }
}

// local object: a platform table is under test
query 93491 "QRY Reopen Platform"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "Record Link")
        {
            column(Id; "Link ID") { }
        }
    }
}

// local object: ReadState, with ReverseSign and Description on a column is under test
query 93492 "QRY Reopen Read State"
{
    QueryType = Normal;
    ReadState = ReadUncommitted;
    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { Description = 'number'; }
            column(Num; Num) { ReverseSign = true; }
        }
    }
}

// local object: a page background task that opens the query again is under test
codeunit 93493 "QRY Reopen Worker"
{
    trigger OnRun()
    var
        P: Query "QRY Reopen Own";
        Result: Dictionary of [Text, Text];
        Rows: Text;
    begin
        P.Open();
        P.Read();
        P.Open();
        while P.Read() do
            Rows += Format(P.Id) + ',';
        Result.Add('rows', Rows);
        Page.SetBackgroundTaskResult(Result);
    end;
}

// local object: a page procedure that opens the query again, and the page of the background task
page 93494 "QRY Reopen Card"
{
    PageType = Card;
    SourceTable = "QRY Reopen Own Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }

    procedure Reopen() Rows: Text
    var
        P: Query "QRY Reopen Own";
    begin
        P.Open();
        P.Read();
        P.Open();
        while P.Read() do
            Rows += Format(P.Id) + ',';
    end;
}

// local object: a report procedure that opens the query again is under test
report 93495 "QRY Reopen Report"
{
    ProcessingOnly = true;

    procedure Reopen() Rows: Text
    var
        P: Query "QRY Reopen Own";
    begin
        P.Open();
        P.Read();
        P.Open();
        while P.Read() do
            Rows += Format(P.Id) + ',';
    end;
}

// local object: an XMLport procedure that opens the query again is under test
xmlport 93496 "QRY Reopen Xmlport"
{
    schema
    {
        textelement(Root) { }
    }

    procedure Reopen() Rows: Text
    var
        P: Query "QRY Reopen Own";
    begin
        P.Open();
        P.Read();
        P.Open();
        while P.Read() do
            Rows += Format(P.Id) + ',';
    end;
}

// local object: ReadState = ReadShared is under test
query 93497 "QRY Reopen Read Shared"
{
    QueryType = Normal;
    ReadState = ReadShared;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            column(Grp; Grp) { }
        }
    }
}

#if BC29PLUS // ReadState = ReadCommitted needs runtime 18
// local object: ReadState = ReadCommitted is under test
query 93498 "QRY Reopen Read Committed"
{
    QueryType = Normal;
    ReadState = ReadCommitted;

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            column(Grp; Grp) { }
        }
    }
}
#endif

// local object: query properties that change no row are under test
query 93499 "QRY Reopen Properties"
{
    QueryType = Normal;
    Access = Internal;
    Caption = 'Reopen properties';
    DataAccessIntent = ReadWrite;
    Description = 'properties';
    Permissions = tabledata "QRY Reopen Own Row" = r;
    InherentPermissions = X;
    InherentEntitlements = X;
    UsageCategory = Lists;
    AboutTitle = 'title';
    AboutText = 'text';

    elements
    {
        dataitem(Row; "QRY Reopen Own Row")
        {
            column(Id; Id) { }
            column(Grp; Grp) { }
        }
    }
}

// local object: OnOpenPage and OnAfterGetRecord triggers that open the query again are under test
page 93497 "QRY Reopen Trigger Card"
{
    PageType = Card;
    SourceTable = "QRY Reopen Own Row";

    layout
    {
        area(Content)
        {
            field(OpenRows; OpenRows) { ApplicationArea = All; }
            field(RecordRows; RecordRows) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        P: Query "QRY Reopen Own";
    begin
        OpenRows := '';
        P.Open();
        P.Read();
        P.Open();
        while P.Read() do
            OpenRows += Format(P.Id) + ',';
    end;

    trigger OnAfterGetRecord()
    var
        P: Query "QRY Reopen Own";
    begin
        RecordRows := '';
        P.Open();
        P.Read();
        P.Open();
        while P.Read() do
            RecordRows += Format(P.Id) + ',';
    end;

    var
        OpenRows: Text;
        RecordRows: Text;
}

// local object: an OnAfterGetRecord trigger of a report dataitem that opens the query again is under test
report 93498 "QRY Reopen Trigger Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Item; "QRY Reopen Own Row")
        {
            trigger OnAfterGetRecord()
            var
                P: Query "QRY Reopen Own";
            begin
                Rows := '';
                P.Open();
                P.Read();
                P.Open();
                while P.Read() do
                    Rows += Format(P.Id) + ',';
            end;
        }
    }

    procedure TriggerRows(): Text
    begin
        exit(Rows);
    end;

    var
        Rows: Text;
}

// local object: an OnPreXmlPort trigger that opens the query again is under test
xmlport 93499 "QRY Reopen Trigger Xmlport"
{
    Direction = Export;

    schema
    {
        textelement(Root)
        {
            textelement(Line) { }
        }
    }

    trigger OnPreXmlPort()
    var
        P: Query "QRY Reopen Own";
    begin
        Rows := '';
        P.Open();
        P.Read();
        P.Open();
        while P.Read() do
            Rows += Format(P.Id) + ',';
    end;

    procedure TriggerRows(): Text
    begin
        exit(Rows);
    end;

    var
        Rows: Text;
}
