// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-filters
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 68603 and 68604, queries 68605 and 68606
// Probe: what Query.Open does with plain Inserts that are still waiting in BC's insert buffer when the query filters on SystemRowVersion
// (aldevtools/BusinessCentral.AL.Runner#10600). RowVersionBulkFlush.al pins that a query over a table sends the table's waiting Inserts and that a query over
// another table does not; this file adds range filters on SystemRowVersion, a query with a Count column, row versions that another table
// takes in between, and an Open whose filter on another field matches none of the waiting rows.
// Every number is a difference to Start = Database.LastUsedRowVersion() after the Commit() in front of the cell. Observation names:
//   bound   the value the query filter gets, minus Start (the value is read with LastUsedRowVersion() at the named place)
//   afterfirst, first, last   LastUsedRowVersion() - Start after the first Insert of "RVQ Row" (afterfirst), after the first (first) and
//           after the last (last) checked Insert of "RVQ Other"
//   open    LastUsedRowVersion() - Start right after Query.Open(); read: the same after the last Query.Read()
//   rows    number of query rows; col: the SystemRowVersion column of each row; groups: group code and Count of each row
//   get     SystemRowVersion of the rows of "RVQ Row" by Get after the query; commit: LastUsedRowVersion() - Start after a Commit()
//   getc    the same rows by Get after that Commit(); other: the rows of "RVQ Other" by Get after that Commit()
// Each test runs its body up to four times and passes on the first attempt whose observations all match (corpus issue 1063: another
// session's write only raises a difference).
// Measured on BC 27.5, 28.5 and 29.0 (Linux):
// - A plain Insert hands out no version while it waits: a bound read before, between or after the Inserts is Start.
// - Open sends the queried table's waiting rows and numbers them before it applies its filters, also when a filter on Id matches none.
// - Waiting rows of another table stay waiting; checked Inserts of another table take their versions at once, below the queried rows.
// - The versions the query shows are final: a Get after the query and after a Commit() reads the same.
// On two local Windows containers (BC 27.5.54899.60106 and 28.5.54976.59776, run with al runtests) a plain Insert takes its version at
// once, so 10 of these 12 tests fail there. On the same containers RowVersionSendOrder.al fails 14 of its 33 tests,
// RowVersionWriteShapes.al 1 of 16 and RowVersionBulkFlush.al 63 of 66, with the values of an Insert that is sent at once. The
// container setup is the likely difference; its cause was not established (the server setting BufferedInsertEnabled could not be read).
// BC versions: 27+

// local object: the test inserts into it, commits and counts the row versions of its plain Inserts
table 68603 "RVQ Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Integer) { }
        field(3; "Group Code"; Code[10]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the second table, whose rows are inserted between the rows of "RVQ Row"
table 68604 "RVQ Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: a query with a SystemRowVersion column over "RVQ Row"
query 68605 "RVQ Row Versions"
{
    QueryType = Normal;
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Row; "RVQ Row")
        {
            column(Id; Id) { }
            column(Rv; SystemRowVersion) { }
        }
    }
}

// local object: a query with filter() elements on SystemRowVersion and SystemCreatedAt, a DataItemTableFilter, a group column and a Count
query 68606 "RVQ Row Count"
{
    QueryType = Normal;
    OrderBy = ascending(GroupCode);

    elements
    {
        dataitem(Row; "RVQ Row")
        {
            DataItemTableFilter = Kind = const(1);

            filter(RowVersionFilter; SystemRowVersion) { }
            filter(CreatedAtFilter; SystemCreatedAt) { }
            column(GroupCode; "Group Code") { }
            column(RowCount)
            {
                Method = Count;
            }
        }
    }
}

codeunit 68607 "RVQ Query Send"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Query_Open_RowVersionAboveBoundReadBeforeInserts_ReturnsTheWaitingRows()
    // CLAIM: Open sends the three waiting Inserts before the filter SystemRowVersion > bound applies: with the bound read before them, the query returns all three.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            rvBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        rvBefore_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_RowVersionAboveBoundReadBetweenInserts_ReturnsTheWaitingRows()
    // CLAIM: a bound read after the first waiting Insert is still the version before it, and SystemRowVersion > bound returns all three rows.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            rvBetween_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        rvBetween_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_RowVersionAboveBoundReadAfterInserts_ReturnsTheWaitingRows()
    // CLAIM: a bound read after three waiting Inserts is still the version before them, and SystemRowVersion > bound returns all three rows.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            rvAfter_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        rvAfter_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_RowVersionUpToBoundReadAfterInserts_ReturnsNoRowAndSendsTheRows()
    // CLAIM: SystemRowVersion <= a bound read while the rows wait returns no row, because Open numbers them above it.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            rvUpper_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        rvUpper_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_CountAboveBoundReadBeforeInserts_CountsTheWaitingRows()
    // CLAIM: a Count query filtered to SystemRowVersion > a bound read before three waiting Inserts counts all three.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            cntBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        cntBefore_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_CountAboveBoundReadBetweenInserts_CountsTheWaitingRows()
    // CLAIM: a Count query filtered to SystemRowVersion > a bound read after the first waiting Insert counts all three.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            cntBetween_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        cntBetween_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_CountAboveBoundReadAfterInserts_CountsTheWaitingRows()
    // CLAIM: a Count query filtered to SystemRowVersion > a bound read after three waiting Inserts counts all three.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            cntAfter_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        cntAfter_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_CountUpToBoundReadAfterInserts_ReturnsNoGroupAndSendsTheRows()
    // CLAIM: a Count query filtered to SystemRowVersion <= a bound read while the rows wait returns no group, and the rows are numbered above the bound.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            cntUpper_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        cntUpper_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_WaitingRowsOfOtherTableInBetween_SendsOnlyTheQueriedTable()
    // CLAIM: Open numbers the queried table's two waiting rows 1 and 2 above Start and leaves the three waiting rows of the other table to the Commit().
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            otherPlain_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        otherPlain_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_CheckedInsertsOfOtherTableInBetween_NumbersTheQueriedRowsAboveThem()
    // CLAIM: the queried table's waiting rows get versions above those of checked Inserts made before, between and after them, so SystemRowVersion > the version after the last one returns both.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            otherAfterLast_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        otherAfterLast_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_RangeOverCheckedInsertsOfOtherTable_ReturnsNoRow()
    // CLAIM: the range from after the first to after the last checked Insert of the other table returns no queried row, although both were inserted inside it.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            otherRange_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        otherRange_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Query_Open_FilterOnOtherFieldMatchesNoRow_StillSendsTheWaitingRows()
    // CLAIM: Open sends the three waiting rows although its filter on Id matches none of them.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        Initialize();
        for Attempt := 1 to 3 do begin
            Clear(Observer);
            noMatch_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        noMatch_Body(Observer);
        Observer.Verify();
    end;

    local procedure rvBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Row3: Record "RVQ Row";
        RowQuery: Query "RVQ Row Versions";
        Start: BigInteger;
        Bound: BigInteger;
        Versions: Text;
        Rows: Integer;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        Bound := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        InsertRow(Row2, 2, 'A');
        InsertRow(Row3, 3, 'B');
        Observer.Observe('bound', Format(Bound - Start));
        RowQuery.SetFilter(Rv, '>%1', Bound);
        RowQuery.Open();
        Observer.Observe('open', Since(Start));
        while RowQuery.Read() do begin
            Rows += 1;
            Versions += Format(RowQuery.Rv - Start) + ';';
        end;
        Observer.Observe('read', Since(Start));
        RowQuery.Close();
        Observer.Observe('rows', Format(Rows));
        Observer.Observe('col', Versions);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Expect('bound', '0');
        Observer.Expect('open', '3');
        Observer.Expect('read', '3');
        Observer.Expect('rows', '3');
        Observer.Expect('col', '1;2;3;');
        Observer.Expect('get', '1;2;3;');
        Observer.Expect('commit', '3');
        Observer.Expect('getc', '1;2;3;');
    end;

    local procedure rvBetween_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Row3: Record "RVQ Row";
        RowQuery: Query "RVQ Row Versions";
        Start: BigInteger;
        Bound: BigInteger;
        Versions: Text;
        Rows: Integer;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        Bound := Database.LastUsedRowVersion();
        InsertRow(Row2, 2, 'A');
        InsertRow(Row3, 3, 'B');
        Observer.Observe('bound', Format(Bound - Start));
        RowQuery.SetFilter(Rv, '>%1', Bound);
        RowQuery.Open();
        Observer.Observe('open', Since(Start));
        while RowQuery.Read() do begin
            Rows += 1;
            Versions += Format(RowQuery.Rv - Start) + ';';
        end;
        Observer.Observe('read', Since(Start));
        RowQuery.Close();
        Observer.Observe('rows', Format(Rows));
        Observer.Observe('col', Versions);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Expect('bound', '0');
        Observer.Expect('open', '3');
        Observer.Expect('read', '3');
        Observer.Expect('rows', '3');
        Observer.Expect('col', '1;2;3;');
        Observer.Expect('get', '1;2;3;');
        Observer.Expect('commit', '3');
        Observer.Expect('getc', '1;2;3;');
    end;

    local procedure rvAfter_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Row3: Record "RVQ Row";
        RowQuery: Query "RVQ Row Versions";
        Start: BigInteger;
        Bound: BigInteger;
        Versions: Text;
        Rows: Integer;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        InsertRow(Row2, 2, 'A');
        InsertRow(Row3, 3, 'B');
        Bound := Database.LastUsedRowVersion();
        Observer.Observe('bound', Format(Bound - Start));
        RowQuery.SetFilter(Rv, '>%1', Bound);
        RowQuery.Open();
        Observer.Observe('open', Since(Start));
        while RowQuery.Read() do begin
            Rows += 1;
            Versions += Format(RowQuery.Rv - Start) + ';';
        end;
        Observer.Observe('read', Since(Start));
        RowQuery.Close();
        Observer.Observe('rows', Format(Rows));
        Observer.Observe('col', Versions);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Expect('bound', '0');
        Observer.Expect('open', '3');
        Observer.Expect('read', '3');
        Observer.Expect('rows', '3');
        Observer.Expect('col', '1;2;3;');
        Observer.Expect('get', '1;2;3;');
        Observer.Expect('commit', '3');
        Observer.Expect('getc', '1;2;3;');
    end;

    local procedure rvUpper_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Row3: Record "RVQ Row";
        RowQuery: Query "RVQ Row Versions";
        Start: BigInteger;
        Bound: BigInteger;
        Versions: Text;
        Rows: Integer;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        InsertRow(Row2, 2, 'A');
        InsertRow(Row3, 3, 'B');
        Bound := Database.LastUsedRowVersion();
        Observer.Observe('bound', Format(Bound - Start));
        RowQuery.SetFilter(Rv, '<=%1', Bound);
        RowQuery.Open();
        Observer.Observe('open', Since(Start));
        while RowQuery.Read() do begin
            Rows += 1;
            Versions += Format(RowQuery.Rv - Start) + ';';
        end;
        Observer.Observe('read', Since(Start));
        RowQuery.Close();
        Observer.Observe('rows', Format(Rows));
        Observer.Observe('col', Versions);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Expect('bound', '0');
        Observer.Expect('open', '3');
        Observer.Expect('read', '3');
        Observer.Expect('rows', '0');
        Observer.Expect('col', '');
        Observer.Expect('get', '1;2;3;');
        Observer.Expect('commit', '3');
        Observer.Expect('getc', '1;2;3;');
    end;

    local procedure cntBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Row3: Record "RVQ Row";
        CountQuery: Query "RVQ Row Count";
        Start: BigInteger;
        Bound: BigInteger;
        Groups: Text;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        Bound := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        InsertRow(Row2, 2, 'A');
        InsertRow(Row3, 3, 'B');
        Observer.Observe('bound', Format(Bound - Start));
        CountQuery.SetFilter(RowVersionFilter, '>%1', Bound);
        CountQuery.Open();
        Observer.Observe('open', Since(Start));
        while CountQuery.Read() do
            Groups += CountQuery.GroupCode + '=' + Format(CountQuery.RowCount) + ';';
        Observer.Observe('read', Since(Start));
        CountQuery.Close();
        Observer.Observe('groups', Groups);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Expect('bound', '0');
        Observer.Expect('open', '3');
        Observer.Expect('read', '3');
        Observer.Expect('groups', 'A=2;B=1;');
        Observer.Expect('get', '1;2;3;');
        Observer.Expect('commit', '3');
        Observer.Expect('getc', '1;2;3;');
    end;

    local procedure cntBetween_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Row3: Record "RVQ Row";
        CountQuery: Query "RVQ Row Count";
        Start: BigInteger;
        Bound: BigInteger;
        Groups: Text;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        Bound := Database.LastUsedRowVersion();
        InsertRow(Row2, 2, 'A');
        InsertRow(Row3, 3, 'B');
        Observer.Observe('bound', Format(Bound - Start));
        CountQuery.SetFilter(RowVersionFilter, '>%1', Bound);
        CountQuery.Open();
        Observer.Observe('open', Since(Start));
        while CountQuery.Read() do
            Groups += CountQuery.GroupCode + '=' + Format(CountQuery.RowCount) + ';';
        Observer.Observe('read', Since(Start));
        CountQuery.Close();
        Observer.Observe('groups', Groups);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Expect('bound', '0');
        Observer.Expect('open', '3');
        Observer.Expect('read', '3');
        Observer.Expect('groups', 'A=2;B=1;');
        Observer.Expect('get', '1;2;3;');
        Observer.Expect('commit', '3');
        Observer.Expect('getc', '1;2;3;');
    end;

    local procedure cntAfter_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Row3: Record "RVQ Row";
        CountQuery: Query "RVQ Row Count";
        Start: BigInteger;
        Bound: BigInteger;
        Groups: Text;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        InsertRow(Row2, 2, 'A');
        InsertRow(Row3, 3, 'B');
        Bound := Database.LastUsedRowVersion();
        Observer.Observe('bound', Format(Bound - Start));
        CountQuery.SetFilter(RowVersionFilter, '>%1', Bound);
        CountQuery.Open();
        Observer.Observe('open', Since(Start));
        while CountQuery.Read() do
            Groups += CountQuery.GroupCode + '=' + Format(CountQuery.RowCount) + ';';
        Observer.Observe('read', Since(Start));
        CountQuery.Close();
        Observer.Observe('groups', Groups);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Expect('bound', '0');
        Observer.Expect('open', '3');
        Observer.Expect('read', '3');
        Observer.Expect('groups', 'A=2;B=1;');
        Observer.Expect('get', '1;2;3;');
        Observer.Expect('commit', '3');
        Observer.Expect('getc', '1;2;3;');
    end;

    local procedure cntUpper_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Row3: Record "RVQ Row";
        CountQuery: Query "RVQ Row Count";
        Start: BigInteger;
        Bound: BigInteger;
        Groups: Text;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        InsertRow(Row2, 2, 'A');
        InsertRow(Row3, 3, 'B');
        Bound := Database.LastUsedRowVersion();
        Observer.Observe('bound', Format(Bound - Start));
        CountQuery.SetFilter(RowVersionFilter, '<=%1', Bound);
        CountQuery.Open();
        Observer.Observe('open', Since(Start));
        while CountQuery.Read() do
            Groups += CountQuery.GroupCode + '=' + Format(CountQuery.RowCount) + ';';
        Observer.Observe('read', Since(Start));
        CountQuery.Close();
        Observer.Observe('groups', Groups);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Expect('bound', '0');
        Observer.Expect('open', '3');
        Observer.Expect('read', '3');
        Observer.Expect('groups', '');
        Observer.Expect('get', '1;2;3;');
        Observer.Expect('commit', '3');
        Observer.Expect('getc', '1;2;3;');
    end;

    local procedure otherPlain_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Other1: Record "RVQ Other";
        Other2: Record "RVQ Other";
        Other3: Record "RVQ Other";
        RowQuery: Query "RVQ Row Versions";
        Start: BigInteger;
        AfterFirst: BigInteger;
        Versions: Text;
        Rows: Integer;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertOther(Other1, 1);
        InsertRow(Row1, 1, 'A');
        AfterFirst := Database.LastUsedRowVersion();
        InsertOther(Other2, 2);
        InsertRow(Row2, 2, 'B');
        InsertOther(Other3, 3);
        Observer.Observe('afterfirst', Format(AfterFirst - Start));
        RowQuery.SetFilter(Rv, '>%1&<=%2', Start, Start + 2);
        RowQuery.Open();
        Observer.Observe('open', Since(Start));
        while RowQuery.Read() do begin
            Rows += 1;
            Versions += Format(RowQuery.Rv - Start) + ';';
        end;
        Observer.Observe('read', Since(Start));
        RowQuery.Close();
        Observer.Observe('rows', Format(Rows));
        Observer.Observe('col', Versions);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Observe('other', OtherVersions(Start));
        Observer.Expect('afterfirst', '0');
        Observer.Expect('open', '2');
        Observer.Expect('read', '2');
        Observer.Expect('rows', '2');
        Observer.Expect('col', '1;2;');
        Observer.Expect('get', '1;2;');
        Observer.Expect('commit', '5');
        Observer.Expect('getc', '1;2;');
        Observer.Expect('other', '3;4;5;');
    end;

    local procedure otherAfterLast_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Other1: Record "RVQ Other";
        Other2: Record "RVQ Other";
        Other3: Record "RVQ Other";
        RowQuery: Query "RVQ Row Versions";
        Start: BigInteger;
        First: BigInteger;
        Last: BigInteger;
        Versions: Text;
        Rows: Integer;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertOtherChecked(Other1, 1);
        First := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        InsertOtherChecked(Other2, 2);
        InsertRow(Row2, 2, 'B');
        InsertOtherChecked(Other3, 3);
        Last := Database.LastUsedRowVersion();
        Observer.Observe('first', Format(First - Start));
        Observer.Observe('last', Format(Last - Start));
        RowQuery.SetFilter(Rv, '>%1', Last);
        RowQuery.Open();
        Observer.Observe('open', Since(Start));
        while RowQuery.Read() do begin
            Rows += 1;
            Versions += Format(RowQuery.Rv - Start) + ';';
        end;
        Observer.Observe('read', Since(Start));
        RowQuery.Close();
        Observer.Observe('rows', Format(Rows));
        Observer.Observe('col', Versions);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Observe('other', OtherVersions(Start));
        Observer.Expect('first', '1');
        Observer.Expect('last', '3');
        Observer.Expect('open', '5');
        Observer.Expect('read', '5');
        Observer.Expect('rows', '2');
        Observer.Expect('col', '4;5;');
        Observer.Expect('get', '4;5;');
        Observer.Expect('commit', '5');
        Observer.Expect('getc', '4;5;');
        Observer.Expect('other', '1;2;3;');
    end;

    local procedure otherRange_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Other1: Record "RVQ Other";
        Other2: Record "RVQ Other";
        Other3: Record "RVQ Other";
        RowQuery: Query "RVQ Row Versions";
        Start: BigInteger;
        First: BigInteger;
        Last: BigInteger;
        Versions: Text;
        Rows: Integer;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertOtherChecked(Other1, 1);
        First := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        InsertOtherChecked(Other2, 2);
        InsertRow(Row2, 2, 'B');
        InsertOtherChecked(Other3, 3);
        Last := Database.LastUsedRowVersion();
        Observer.Observe('first', Format(First - Start));
        Observer.Observe('last', Format(Last - Start));
        RowQuery.SetFilter(Rv, '>%1&<=%2', First, Last);
        RowQuery.Open();
        Observer.Observe('open', Since(Start));
        while RowQuery.Read() do begin
            Rows += 1;
            Versions += Format(RowQuery.Rv - Start) + ';';
        end;
        Observer.Observe('read', Since(Start));
        RowQuery.Close();
        Observer.Observe('rows', Format(Rows));
        Observer.Observe('col', Versions);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Observe('other', OtherVersions(Start));
        Observer.Expect('first', '1');
        Observer.Expect('last', '3');
        Observer.Expect('open', '5');
        Observer.Expect('read', '5');
        Observer.Expect('rows', '0');
        Observer.Expect('col', '');
        Observer.Expect('get', '4;5;');
        Observer.Expect('commit', '5');
        Observer.Expect('getc', '4;5;');
        Observer.Expect('other', '1;2;3;');
    end;

    local procedure noMatch_Body(var Observer: Codeunit "Probe Observer")
    var
        Row1: Record "RVQ Row";
        Row2: Record "RVQ Row";
        Row3: Record "RVQ Row";
        RowQuery: Query "RVQ Row Versions";
        Start: BigInteger;
        Versions: Text;
        Rows: Integer;
    begin
        Initialize();
        Start := Database.LastUsedRowVersion();
        InsertRow(Row1, 1, 'A');
        InsertRow(Row2, 2, 'A');
        InsertRow(Row3, 3, 'B');
        Observer.Observe('before', Since(Start));
        RowQuery.SetRange(Id, 90, 99);
        RowQuery.Open();
        Observer.Observe('open', Since(Start));
        while RowQuery.Read() do begin
            Rows += 1;
            Versions += Format(RowQuery.Rv - Start) + ';';
        end;
        Observer.Observe('read', Since(Start));
        RowQuery.Close();
        Observer.Observe('rows', Format(Rows));
        Observer.Observe('col', Versions);
        Observer.Observe('get', RowVersions(Start));
        Commit();
        Observer.Observe('commit', Since(Start));
        Observer.Observe('getc', RowVersions(Start));
        Observer.Expect('before', '0');
        Observer.Expect('open', '3');
        Observer.Expect('read', '3');
        Observer.Expect('rows', '0');
        Observer.Expect('col', '');
        Observer.Expect('get', '1;2;3;');
        Observer.Expect('commit', '3');
        Observer.Expect('getc', '1;2;3;');
    end;

    local procedure Initialize()
    var
        Row: Record "RVQ Row";
        Other: Record "RVQ Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Commit();
    end;

    // A plain Insert through a variable of the caller: the row waits in the insert buffer while the caller runs.
    local procedure InsertRow(var Row: Record "RVQ Row"; Id: Integer; GroupCode: Code[10])
    begin
        Row.Id := Id;
        Row.Kind := 1;
        Row."Group Code" := GroupCode;
        Row.Insert();
    end;

    local procedure InsertOther(var Other: Record "RVQ Other"; Id: Integer)
    begin
        Other.Id := Id;
        Other.Insert();
    end;

    // An Insert whose return value is read is sent at once.
    local procedure InsertOtherChecked(var Other: Record "RVQ Other"; Id: Integer)
    begin
        Other.Id := Id;
        if not Other.Insert() then
            Error('Insert of the other row %1 failed', Id);
    end;

    local procedure Since(Start: BigInteger): Text
    begin
        exit(Format(Database.LastUsedRowVersion() - Start));
    end;

    local procedure RowVersions(Start: BigInteger) Result: Text
    var
        Row: Record "RVQ Row";
        Id: Integer;
    begin
        for Id := 1 to 3 do
            if Row.Get(Id) then
                Result += Format(Row.SystemRowVersion - Start) + ';';
    end;

    local procedure OtherVersions(Start: BigInteger) Result: Text
    var
        Other: Record "RVQ Other";
        Id: Integer;
    begin
        for Id := 1 to 3 do
            if Other.Get(Id) then
                Result += Format(Other.SystemRowVersion - Start) + ';';
    end;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;
}
