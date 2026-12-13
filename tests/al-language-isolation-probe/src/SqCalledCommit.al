namespace ALLanguage.IsolationProbe;

// Probe: a number sequence whose insert transaction is ended by a Commit() in a procedure the test calls, not in the
// test body (AL Runner issue 9473): a local procedure, a method of another codeunit, a posting codeunit run with an
// unguarded Codeunit.Run below a library, nested local procedures; then a test fails, alone or after TestPages.
// Extends SqEarlierCommit.al and SqTestPageAfterCommit.al, whose Commit() is in the inserting body. Shapes only; no
// Microsoft code. Fixtures: SqMixedAccessFixture.al, SqTestPageFixture.al, SqCalledCommitFixture.al.
// Routes measured (BC 27.5, 28.5 and 29.0, 2026-12-02; the same readings on every version). A reading depends on
// the route that runs the test codeunit, not on the platform (corpus issue 1817):
// - Runner 130450 (Test Runner - Isol. Codeunit), the route of the Windows nightly: BC on Windows, 130450 called through
//   Test Suite Mgt. in one API session (every cell without a TestPage), and local BC on Linux, every codeunit through the
//   websocket test runner under 130450 in one session (every cell; each failure's call stack shows 130450). The
//   expected strings are these readings. The Windows route cannot open a TestPage: CH, CI, CJ, CK and CM stop there with a
//   NotSupportedException.
// - Runner 61301 (Isol Probe Runner Codeunit): the same readings, on the same two routes.
// - Earlier local runs went through the hub (TestRunnerHub, no runner codeunit), because the corpus tool runs a
//   codeunit with TestPermissions = Disabled and no handler there. The hub gave the same readings for every cell of this
//   file. Runner 61300 is not measured.
// Name tokens: each sequence name carries a token made once per codeunit run, in Initialize. A discovery pass runs no
// test method, so it cannot make a sequence that a reading sees.
//
// What BC did (runners 130450 and 61301, every version):
// - CA to CE, CL, CN to CR: a Commit() in a called procedure keeps the sequence the earlier test made, with its entry
//   and the rows written before that Commit(): a local procedure (CA), nested local procedures (CN), a method of another
//   codeunit (CB, CC), the OnRun of a codeunit run by id (CL), a posting codeunit under a library run unguarded by id
//   (CD) or through a codeunit variable (CE), run guarded (CP), a guarded Run inside an unguarded one (CO), a nested
//   unguarded Run with the Commit() in OnRun (CR). CQ: a guarded Run with no Commit() inside; the end of the passing
//   test keeps the sequence too. The failed test's rows are rolled back (cur=1, entries=1).
// - CF, CG: a sequence first made by the failed test and committed by a called procedure is kept (cur=1), with the
//   rows written before that Commit() (C1, C2); the rows after it are rolled back (C2X, C3).
// - CH, CI: a card TestPage edit or a failing list TestPage assertion after the called Commit(): kept, edit rolled back.
// - CJ: the failed test posts again (Next kept, cur=2; entry 2 and row C2 committed by the poster stay; C2X, C3 do not).
// - CK: a passing test posts again with a TestPage edit; all of it stays (cur=2, B1:CKb), then a test fails.
// - CM: a TestPage edit between the insert and a Commit() in a local procedure is kept, and so is the sequence.

// CA: Commit() in a local procedure of the test codeunit ends the earlier test's insert.
// CAa: the helper takes a number and inserts an entry, Record insert B1, a local procedure that commits, Record insert B2; passes.
// CAb: Record insert C1, then fails.
// CAc: reads the sequences and the tables and asserts them.
codeunit 79305 "LT SQM CA"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CAa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        CommitWork();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CAb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CAb fails on purpose');
    end;

    [Test]
    procedure CAc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure CommitWork()
    begin
        Commit();
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CA';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CB: Commit() in a method of another codeunit.
// CBa: the helper takes a number and inserts an entry, Record insert B1, Committer.CommitNow(), Record insert B2; passes.
// CBb: Record insert C1, then fails.
// CBc: reads the sequences and the tables and asserts them.
codeunit 79306 "LT SQM CB"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Committer: Codeunit "LT SQC Committer";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CBa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Committer.CommitNow();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CBb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CBb fails on purpose');
    end;

    [Test]
    procedure CBc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CB';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CC: the insert, the write and the Commit() all in another codeunit, reached through a local procedure.
// CCa: a local procedure calls Committer.InsertAndCommit (takes a number and inserts an entry, Record insert B1, Commit() in its local procedure); Record insert B2; passes.
// CCb: Record insert C1, then fails.
// CCc: reads the sequences and the tables and asserts them.
codeunit 79307 "LT SQM CC"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Committer: Codeunit "LT SQC Committer";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CCa_InsertsAndPasses()
    begin
        Initialize();
        Prepare();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CCb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CCb fails on purpose');
    end;

    [Test]
    procedure CCc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Prepare()
    begin
        Committer.InsertAndCommit(Name(), Cell, 'B1');
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CC';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CD: the insert and the Commit() inside a posting codeunit run with Codeunit.Run by id, below a library and a local procedure.
// CDa: a local procedure calls the library, which runs the poster with Codeunit.Run by id (the poster commits, takes a number and inserts an entry, writes row B1, commits in a local procedure two calls below OnRun, writes row B1X); Record insert B2; passes.
// CDb: Record insert C1, then fails.
// CDc: reads the sequences and the tables and asserts them.
codeunit 79308 "LT SQM CD"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CDa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CDb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CDb fails on purpose');
    end;

    [Test]
    procedure CDc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostById(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CD';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CE: the same as CD, the poster run through a codeunit variable (Poster.Run(Row)).
// CEa: as CD, the library runs the poster through a codeunit variable; Record insert B2; passes.
// CEb: Record insert C1, then fails.
// CEc: reads the sequences and the tables and asserts them.
codeunit 79309 "LT SQM CE"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CEa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CEb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CEb fails on purpose');
    end;

    [Test]
    procedure CEc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostByVariable(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CE';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CF: the sequence is made by the failed test, inside the poster run by Codeunit.Run, which commits after the insert.
// CFa: Record insert B1, Commit(), Record insert B2; passes.
// CFb: Record insert C1, a local procedure calls the library, which runs the poster by id (Commit(), insert, row C2, Commit() two calls below OnRun, row C2X), Record insert C3, then fails.
// CFc: reads the sequences and the tables and asserts them.
codeunit 76082 "LT SQM CF"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CFa_CommitsAndPasses()
    begin
        Initialize();
        Access.InsertRow('B1');
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CFb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Post('C2');
        Access.InsertRow('C3');
        Error('CFb fails on purpose');
    end;

    [Test]
    procedure CFc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,C1,C2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostById(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CF';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CG: the sequence is made by the failed test, and a local procedure of the test codeunit commits after the insert.
// CGa: Record insert B1, Commit(), Record insert B2; passes.
// CGb: Record insert C1, the helper takes a number and inserts an entry, Record insert C2, a local procedure that commits, Record insert C3, then fails.
// CGc: reads the sequences and the tables and asserts them.
codeunit 76083 "LT SQM CG"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CGa_CommitsAndPasses()
    begin
        Initialize();
        Access.InsertRow('B1');
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CGb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('C2');
        CommitWork();
        Access.InsertRow('C3');
        Error('CGb fails on purpose');
    end;

    [Test]
    procedure CGc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,C1,C2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure CommitWork()
    begin
        Commit();
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CG';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CH: CD, then a card TestPage edit in the failed test.
// CHa: a local procedure calls the library, which runs the poster with Codeunit.Run by id (the poster commits, takes a number and inserts an entry, writes row B1, commits in a local procedure two calls below OnRun, writes row B1X); Record insert B2; passes.
// CHb: Record insert C1, TestPage card OpenEdit, GoToKey('B1'), Description set, Close, Record insert C2, then fails.
// CHc: reads the sequences and the tables and asserts them.
codeunit 76084 "LT SQM CH"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CHa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CHb_FailsOnPurpose()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Description.SetValue('CHb');
        RowCard.Close();
        Access.InsertRow('C2');
        Error('CHb fails on purpose');
    end;

    [Test]
    procedure CHc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostById(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CH';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CI: CD, then a list TestPage in the failed test, whose field assertion fails.
// CIa: a local procedure calls the library, which runs the poster with Codeunit.Run by id (the poster commits, takes a number and inserts an entry, writes row B1, commits in a local procedure two calls below OnRun, writes row B1X); Record insert B2; passes.
// CIb: Record insert C1, TestPage list OpenView, GoToKey('B1'), Description AssertEquals('wrong') fails.
// CIc: reads the sequences and the tables and asserts them.
codeunit 76085 "LT SQM CI"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CIa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CIb_FailsOnPurpose()
    var
        RowList: TestPage "LT SQM Row List";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowList.OpenView();
        RowList.GoToKey('B1');
        RowList.Description.AssertEquals('wrong');
    end;

    [Test]
    procedure CIc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostById(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CI';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CJ: CD, then the failed test posts again (the poster takes the next number and commits) and opens a list TestPage.
// CJa: a local procedure calls the library, which runs the poster with Codeunit.Run by id (the poster commits, takes a number and inserts an entry, writes row B1, commits in a local procedure two calls below OnRun, writes row B1X); Record insert B2; passes.
// CJb: Record insert C1, a local procedure runs the poster by id (Commit(), next number and entry, row C2, Commit(), row C2X), TestPage list OpenView, GoToKey('B1'), Close, Record insert C3, then fails.
// CJc: reads the sequences and the tables and asserts them.
codeunit 76086 "LT SQM CJ"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CJa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CJb_FailsOnPurpose()
    var
        RowList: TestPage "LT SQM Row List";
    begin
        Initialize();
        Access.InsertRow('C1');
        Post('C2');
        RowList.OpenView();
        RowList.GoToKey('B1');
        RowList.Close();
        Access.InsertRow('C3');
        Error('CJb fails on purpose');
    end;

    [Test]
    procedure CJc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | preview=cur=-2000000001 | rows=B1,B1X,B2,C1,C2,INIT | descriptions=none | entries=1,2 | next=3 | preview next=-2000000000 | name after=cur=3' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostById(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CJ';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CK: CD, then a passing test posts again with a card TestPage edit, then a test fails.
// CKa: a local procedure calls the library, which runs the poster with Codeunit.Run by id (the poster commits, takes a number and inserts an entry, writes row B1, commits in a local procedure two calls below OnRun, writes row B1X); Record insert B2; passes.
// CKb: Record insert C1, a local procedure runs the poster by id (next number and entry, row C2, Commit(), row C2X), TestPage card OpenEdit, GoToKey('B1'), Description set, Close; passes.
// CKc: Record insert D1, then fails.
// CKd: reads the sequences and the tables and asserts them.
codeunit 76087 "LT SQM CK"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CKa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CKb_PostsAndPasses()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Access.InsertRow('C1');
        Post('C2');
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Description.SetValue('CKb');
        RowCard.Close();
    end;

    [Test]
    procedure CKc_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('D1');
        Error('CKc fails on purpose');
    end;

    [Test]
    procedure CKd_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | preview=cur=-2000000001 | rows=B1,B1X,B2,C1,C2,C2X,INIT | descriptions=B1:CKb | entries=1,2 | next=3 | preview next=-2000000000 | name after=cur=3' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostById(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CK';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CL: the insert in the test body, the Commit() in the OnRun of a codeunit run with Codeunit.Run by id from the library.
// CLa: the helper takes a number and inserts an entry, Record insert B1, Library.CommitById() (Codeunit.Run of the committer, whose OnRun commits in a local procedure), Record insert B2; passes.
// CLb: Record insert C1, then fails.
// CLc: reads the sequences and the tables and asserts them.
codeunit 76088 "LT SQM CL"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CLa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Library.CommitById();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CLb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CLb fails on purpose');
    end;

    [Test]
    procedure CLc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CL';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CM: a card TestPage edit between the insert and a Commit() in a local procedure of the test codeunit.
// CMa: the helper takes a number and inserts an entry, Record insert B1, TestPage card OpenEdit, GoToKey('B1'), Description set, Close, a local procedure that commits, Record insert B2; passes.
// CMb: Record insert C1, then fails.
// CMc: reads the sequences and the tables and asserts them.
codeunit 76447 "LT SQM CM"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CMa_InsertsAndPasses()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Description.SetValue('CMa');
        RowCard.Close();
        CommitWork();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CMb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CMb fails on purpose');
    end;

    [Test]
    procedure CMc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=B1:CMa | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure CommitWork()
    begin
        Commit();
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CM';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CN: Commit() two local procedures deep in the test codeunit.
// CNa: the helper takes a number and inserts an entry, Record insert B1, Level1() calls Level2(), which commits, Record insert B2; passes.
// CNb: Record insert C1, then fails.
// CNc: reads the sequences and the tables and asserts them.
codeunit 76448 "LT SQM CN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CNa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Level1();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CNb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CNb fails on purpose');
    end;

    [Test]
    procedure CNc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Level1()
    begin
        Level2();
    end;

    local procedure Level2()
    begin
        Commit();
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CN';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CO: the poster under a guarded Run inside a receipt poster run unguarded through a codeunit variable, below a library and a local procedure.
// COa: a local procedure calls the library, which runs the receipt poster (Commit(), then if Poster.Run(Row) then: the poster commits, inserts, writes row B1, commits, writes B1X; then row B1Y and Commit()); Record insert B2; passes.
// COb: Record insert C1, then fails.
// COc: reads the sequences and the tables and asserts them.
codeunit 76449 "LT SQM CO"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure COa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure COb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('COb fails on purpose');
    end;

    [Test]
    procedure COc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B1Y,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostReceipt(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CO';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CP: the poster under a guarded Codeunit.Run by id, after a Commit() in the library.
// CPa: a local procedure calls the library, which commits and runs the poster with if Codeunit.Run(...) then (Commit(), insert, row B1, Commit() two calls below OnRun, row B1X); Record insert B2; passes.
// CPb: Record insert C1, then fails.
// CPc: reads the sequences and the tables and asserts them.
codeunit 97016 "LT SQM CP"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CPa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CPb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CPb fails on purpose');
    end;

    [Test]
    procedure CPc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostGuarded(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CP';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CQ: the insert inside a guarded Codeunit.Run that has no Commit() of its own.
// CQa: a local procedure calls the library, which commits and runs the releaser with if Codeunit.Run(...) then (insert, row B1, no Commit()); Record insert B2; passes.
// CQb: Record insert C1, then fails.
// CQc: reads the sequences and the tables and asserts them.
codeunit 97017 "LT SQM CQ"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CQa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CQb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CQb fails on purpose');
    end;

    [Test]
    procedure CQc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.ReleaseGuarded(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CQ';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// CR: the insert inside a nested unguarded Codeunit.Run by id, the Commit() in the OnRun of the document poster run through a codeunit variable.
// CRa: a local procedure calls the library, which runs the document poster (Codeunit.Run of the releaser: insert, row B1; then Commit() in OnRun, row B1X); Record insert B2; passes.
// CRb: Record insert C1, then fails.
// CRc: reads the sequences and the tables and asserts them.
codeunit 97019 "LT SQM CR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        Library: Codeunit "LT SQC Library";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CRa_InsertsAndPasses()
    begin
        Initialize();
        Post('B1');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure CRb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('CRb fails on purpose');
    end;

    [Test]
    procedure CRc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Post(RowKey: Code[30])
    begin
        Library.PostDocument(Name(), RowKey);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'CR';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}
