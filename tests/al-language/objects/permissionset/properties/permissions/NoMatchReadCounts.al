// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Permissions Mock (131006) from the dependencies;
//   own tables 89400 and 89401, permission sets 89402 to 89406, codeunit 89407
// local object: the table and the permission sets are what the cells vary
// Probe (AL Runner issue 7854, pull request 10879): reads whose filter matches no row of a table that has rows, when the session has no Read
//   permission on the table, with other numbers of rows and of assigned sets. Y19PermExtAndCompose.al (test PC_C_NoMatchReadsAndDelete) has the
//   shape A: an Integer key, two rows, SetRange(Id, 100), read by a local procedure of the test codeunit, one assigned set. There IsEmpty returns
//   true, and FindSet, FindLast, Find('-') and Count are denied. Corpus PR 2294 measured the same with three rows (its cell B) and with two sets
//   (its cell SA).
//   Question: does it hold with one row, four rows and twenty rows, and with three, four and five assigned sets, none of which grants the table?
// Cells. Each runs five reads: IsEmpty, FindSet, FindLast, Find('-') and Count, all with their result used.
//   A      control: two rows, one set
//   R1     as A, one row
//   R4     as A, four rows
//   R20    as A, twenty rows
//   S3     as A, three sets: the first by Set, two more by Assign
//   S4     as A, four sets
//   S5     as A, five sets
//   The rows have the Ids 1 to n, so SetRange(Id, 100) matches none of them. Every set grants Read on "LT NRC Other" only.
// Shape: each read clears the assignment, seeds, assigns, and runs inside asserterror, which ends with the own error 'LT NRC ok <result>'; text
//   and code are observed. `perm` is ReadPermission() of the table in the test codeunit under the assigned sets.
// PREDICTED, not yet measured: as A in every cell. IsEmpty returns true, the other four are denied with Read.
// One test per cell, on purpose: a cell is one run of five reads with the same rows and sets. A failing read still names itself, because each
//   reading is keyed <cell>_<read>.
// Not measured: other reads (FindFirst, Get, Find('+'), CountApprox, CalcSums), other filters, keys or isolation levels, a set that grants the
//   table.
// BC versions: 27, 28, 29 by CI
table 89400 "LT NRC Int"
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

table 89401 "LT NRC Other"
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

permissionset 89402 "LT NRC Set 1"
{
    Assignable = true;
    Permissions = tabledata "LT NRC Other" = R;
}

permissionset 89403 "LT NRC Set 2"
{
    Assignable = true;
    Permissions = tabledata "LT NRC Other" = R;
}

permissionset 89404 "LT NRC Set 3"
{
    Assignable = true;
    Permissions = tabledata "LT NRC Other" = R;
}

permissionset 89405 "LT NRC Set 4"
{
    Assignable = true;
    Permissions = tabledata "LT NRC Other" = R;
}

permissionset 89406 "LT NRC Set 5"
{
    Assignable = true;
    Permissions = tabledata "LT NRC Other" = R;
}

codeunit 89407 "LT NRC Read Counts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mock: Codeunit "Permissions Mock";

    [Test]
    procedure NRC_A_TwoRows_OneSet()
    // CLAIM: cell A, 2 rows, one set (the shape of Y19PermExtAndCompose.al, PC_C_NoMatchReadsAndDelete), ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied
    //   (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := StartMock();
        RunCell('A');
        RestoreMock(WasStarted);
        Observer.Expect('A_perm', 'No');
        Observer.Expect('A_isempty|text', 'LT NRC ok Yes');
        Observer.Expect('A_isempty|code', 'Dialog');
        Observer.Expect('A_findset|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('A_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('A_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('A_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('A_find-|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('A_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('A_count|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('A_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_R1_OneRow()
    // CLAIM: cell R1, one row, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied
    //   (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := StartMock();
        RunCell('R1');
        RestoreMock(WasStarted);
        Observer.Expect('R1_perm', 'No');
        Observer.Expect('R1_isempty|text', 'LT NRC ok Yes');
        Observer.Expect('R1_isempty|code', 'Dialog');
        Observer.Expect('R1_findset|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R1_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('R1_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R1_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('R1_find-|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R1_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('R1_count|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R1_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_R4_FourRows()
    // CLAIM: cell R4, four rows, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied
    //   (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := StartMock();
        RunCell('R4');
        RestoreMock(WasStarted);
        Observer.Expect('R4_perm', 'No');
        Observer.Expect('R4_isempty|text', 'LT NRC ok Yes');
        Observer.Expect('R4_isempty|code', 'Dialog');
        Observer.Expect('R4_findset|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R4_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('R4_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R4_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('R4_find-|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R4_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('R4_count|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R4_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_R20_TwentyRows()
    // CLAIM: cell R20, twenty rows, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied
    //   (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := StartMock();
        RunCell('R20');
        RestoreMock(WasStarted);
        Observer.Expect('R20_perm', 'No');
        Observer.Expect('R20_isempty|text', 'LT NRC ok Yes');
        Observer.Expect('R20_isempty|code', 'Dialog');
        Observer.Expect('R20_findset|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R20_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('R20_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R20_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('R20_find-|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R20_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('R20_count|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('R20_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_S3_ThreeSets()
    // CLAIM: cell S3, three sets, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied
    //   (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := StartMock();
        RunCell('S3');
        RestoreMock(WasStarted);
        Observer.Expect('S3_perm', 'No');
        Observer.Expect('S3_isempty|text', 'LT NRC ok Yes');
        Observer.Expect('S3_isempty|code', 'Dialog');
        Observer.Expect('S3_findset|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S3_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('S3_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S3_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('S3_find-|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S3_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('S3_count|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S3_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_S4_FourSets()
    // CLAIM: cell S4, four sets, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied
    //   (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := StartMock();
        RunCell('S4');
        RestoreMock(WasStarted);
        Observer.Expect('S4_perm', 'No');
        Observer.Expect('S4_isempty|text', 'LT NRC ok Yes');
        Observer.Expect('S4_isempty|code', 'Dialog');
        Observer.Expect('S4_findset|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S4_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('S4_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S4_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('S4_find-|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S4_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('S4_count|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S4_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_S5_FiveSets()
    // CLAIM: cell S5, five sets, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied
    //   (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := StartMock();
        RunCell('S5');
        RestoreMock(WasStarted);
        Observer.Expect('S5_perm', 'No');
        Observer.Expect('S5_isempty|text', 'LT NRC ok Yes');
        Observer.Expect('S5_isempty|code', 'Dialog');
        Observer.Expect('S5_findset|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S5_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('S5_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S5_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('S5_find-|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S5_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('S5_count|text', 'Sorry, the current permissions prevented the action. (TableData 89400 LT NRC Int Read: AL Language Coverage Tests)');
        Observer.Expect('S5_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // The mock as LT Y19 Perm Helper (record/Y19PermObjects.al) starts and restores it.
    local procedure StartMock() WasStarted: Boolean
    begin
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
    end;

    local procedure RestoreMock(WasStarted: Boolean)
    begin
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
    end;

    local procedure Initialize()
    var
        IntRow: Record "LT NRC Int";
    begin
        IntRow.DeleteAll();
    end;

    local procedure RunCell(Cell: Text)
    var
        IntRow: Record "LT NRC Int";
    begin
        Prepare(Cell);
        Observer.Observe(Cell + '_perm', Format(IntRow.ReadPermission()));
        RunRead(Cell, 'isempty');
        RunRead(Cell, 'findset');
        RunRead(Cell, 'findlast');
        RunRead(Cell, 'find-');
        RunRead(Cell, 'count');
    end;

    local procedure RunRead(Cell: Text; Method: Text)
    begin
        Prepare(Cell);
        asserterror Op(Method);
        Observer.ObserveError(Cell + '_' + Method);
        Mock.ClearAssignments();
    end;

    // The rows of the cell, then its sets: the first by Set, the others by Assign.
    local procedure Prepare(Cell: Text)
    var
        i: Integer;
    begin
        Mock.ClearAssignments();
        Seed(RowCount(Cell));
        Mock.Set('LT NRC Set 1');
        for i := 2 to SetCount(Cell) do
            Mock.Assign(CopyStr('LT NRC Set ' + Format(i), 1, 20));
    end;

    local procedure RowCount(Cell: Text): Integer
    begin
        case Cell of
            'R1':
                exit(1);
            'R4':
                exit(4);
            'R20':
                exit(20);
        end;
        exit(2);
    end;

    local procedure SetCount(Cell: Text): Integer
    begin
        case Cell of
            'S3':
                exit(3);
            'S4':
                exit(4);
            'S5':
                exit(5);
        end;
        exit(1);
    end;

    local procedure Seed(Rows: Integer)
    var
        IntRow: Record "LT NRC Int";
        i: Integer;
    begin
        IntRow.DeleteAll();
        for i := 1 to Rows do begin
            IntRow.Id := i;
            IntRow.Insert();
        end;
    end;

    local procedure Op(Method: Text)
    var
        IntRow: Record "LT NRC Int";
    begin
        IntRow.SetRange(Id, 100);
        case Method of
            'isempty':
                Error('LT NRC ok %1', IntRow.IsEmpty());
            'findset':
                Error('LT NRC ok %1', IntRow.FindSet());
            'findlast':
                Error('LT NRC ok %1', IntRow.FindLast());
            'find-':
                Error('LT NRC ok %1', IntRow.Find('-'));
            'count':
                Error('LT NRC ok %1', IntRow.Count());
        end;
    end;
}
