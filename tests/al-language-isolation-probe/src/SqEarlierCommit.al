namespace ALLanguage.IsolationProbe;

// Probe: a number sequence that an earlier test of the codeunit made and committed in a stretch that mixes
// access kinds, then a later test fails (AL Runner issue 9473). Extends SqMixedAccess.al, whose cells make the sequence
// in the failed test itself. Shapes only; no Microsoft code. Fixtures: SqMixedAccessFixture.al.
// Routes measured (BC 27.5, 28.5 and 29.0, 2026-12-02; the same readings on every version). A reading depends on
// the route that runs the test codeunit, not on the platform (corpus issue 1817):
// - Runner 130450 (Test Runner - Isol. Codeunit), the route of the Windows nightly: BC on Windows, 130450 called through
//   Test Suite Mgt. in one API session (every cell but EG), and local BC on Linux, every codeunit through the websocket
//   test runner under 130450 in one session (every cell; each failure's call stack shows 130450). The expected strings
//   are these readings. The Windows route cannot run EG's page: EGb stops there with a NotSupportedException.
// - Runner 61301 (Isol Probe Runner Codeunit): the same readings, on the same two routes.
// - Earlier local runs (2026-11-30) went through the hub (TestRunnerHub, no runner codeunit) for every cell but EG,
//   because the corpus tool runs a codeunit with TestPermissions = Disabled and no handler there. The hub gave the same
//   readings for every cell of this file. Runner 61300 is not measured.
// Name tokens: each sequence name carries a token made once per codeunit run, in Initialize. A discovery pass runs no
// test method, so it cannot make a sequence that a reading sees.

// EA: rollbacks before the insert, then an earlier test that passes makes the sequence in a mixed stretch and commits, then a later test fails.
// EAa: fails on purpose before any sequence exists (a Record write, then Error).
// EAb: the helper takes a number and inserts an entry, a second table and sequence (InsertEntry2), Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2 and a temporary Record; passes.
// EAc: Record insert C1, Commit(), the helper takes the next number and inserts an entry, Record insert C2, then fails.
// EAd: reads the sequences and the tables and asserts them.
codeunit 79578 "LT SQM EA"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure EAa_FailsBeforeInsert()
    begin
        Initialize();
        Access.InsertRow('A1');
        Error('EAa fails on purpose');
    end;

    [Test]
    procedure EAb_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Seq.InsertEntry2(Name2(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
        Access.TempRecord();
    end;

    [Test]
    procedure EAc_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Commit();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('C2');
        Error('EAc fails on purpose');
    end;

    [Test]
    procedure EAd_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | name2=' + Seq.State(Name2()) + ' | preview2=' + Seq.State(Seq.PreviewName(Name2())) + ' | entries2=' + Seq.Entries2();
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | preview=cur=-2000000001 | name2=cur=1 | preview2=cur=-2000000001 | entries2=1 | rows=B1,B2,C1,INIT | entries=1 | next=3 | preview next=-2000000000 | name after=cur=3' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQM2' + Cell + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'EA';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// EB: an earlier test that passes makes the sequence in a mixed stretch and commits; a later test that passes rolls back twice (asserterror, guarded Codeunit.Run); then a test fails.
// EBa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(); passes.
// EBb: asserterror of a call that writes a row and ends with Error(''), Commit(), the guarded Codeunit.Run of the preview engine (no sequence, ends with Error('')), Record insert D1; passes.
// EBc: Record insert C1, Commit(), Record insert C2, then fails.
// EBd: reads the sequences and the tables and asserts them.
codeunit 79579 "LT SQM EB"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Pv: Text;
        Cell: Code[10];

    [Test]
    procedure EBa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
    end;

    [Test]
    procedure EBb_RollsBackAndPasses()
    begin
        Initialize();
        asserterror Access.PreviewInline('');
        Commit();
        Pv := Access.RunPreview('', 0);
        Access.InsertRow('D1');
    end;

    [Test]
    procedure EBc_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Commit();
        Access.InsertRow('C2');
        Error('EBc fails on purpose');
    end;

    [Test]
    procedure EBd_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | pv=' + Pv;
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | pv=No:'''' | rows=B1,C1,D1,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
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
        Cell := 'EB';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// EC: an earlier test that passes makes the sequence in a mixed stretch and commits; the next test writes a row and fails (no Commit()).
// ECa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// ECb: Record insert C1, then fails.
// ECc: reads the sequences and the tables and asserts them.
codeunit 79580 "LT SQM EC"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure ECa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure ECb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('ECb fails on purpose');
    end;

    [Test]
    procedure ECc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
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
        Cell := 'EC';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// ED: control of EC: the same, but test b passes.
// EDa: as ECa.
// EDb: Record insert C1; passes.
// EDc: reads the sequences and the tables and asserts them.
codeunit 79581 "LT SQM ED"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure EDa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure EDb_Passes()
    begin
        Initialize();
        Access.InsertRow('C1');
    end;

    [Test]
    procedure EDc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,C1,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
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
        Cell := 'ED';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// EE: an earlier test that passes makes the sequence in a mixed stretch and commits; the failed test commits, rolls back with asserterror, then fails.
// EEa: as ECa.
// EEb: Record insert C1, Commit(), asserterror of a call that writes a row and ends with Error(''), Record insert C2, then fails.
// EEc: reads the sequences and the tables and asserts them.
codeunit 79582 "LT SQM EE"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure EEa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure EEb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Commit();
        asserterror Access.PreviewInline('');
        Access.InsertRow('C2');
        Error('EEb fails on purpose');
    end;

    [Test]
    procedure EEc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,C1,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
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
        Cell := 'EE';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// EF: an earlier test that passes makes the sequence in a mixed stretch and commits; two later tests fail.
// EFa: as ECa.
// EFb: Record insert C1, the helper takes the next number and inserts an entry, then fails.
// EFc: Record insert D1, Commit(), the helper takes the next number and inserts an entry, Record insert D2, then fails.
// EFd: reads the sequences and the tables and asserts them.
codeunit 79583 "LT SQM EF"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure EFa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure EFb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Seq.InsertEntry(Name(), Cell);
        Error('EFb fails on purpose');
    end;

    [Test]
    procedure EFc_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('D1');
        Commit();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('D2');
        Error('EFc fails on purpose');
    end;

    [Test]
    procedure EFd_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=3 | preview=cur=-2000000001 | rows=B1,B2,D1,INIT | entries=1 | next=4 | preview next=-2000000000 | name after=cur=4' then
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
        Cell := 'EF';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// EG: an earlier test that passes makes the sequence in a mixed stretch and commits; a later test runs a page, writes a row and fails.
// EGa: as ECa.
// EGb: Record insert C1, Page.Run of a card page, Record insert C2, then fails.
// EGc: reads the sequences and the tables and asserts them.
codeunit 79584 "LT SQM EG"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure EGa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    [HandlerFunctions('RowCardHandler')]
    procedure EGb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Access.RunPage();
        Access.InsertRow('C2');
        Error('EGb fails on purpose');
    end;

    [Test]
    procedure EGc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    [PageHandler]
    procedure RowCardHandler(var RowCard: TestPage "LT SQM Row Card")
    begin
        RowCard.Close();
    end;

    local procedure Name(): Text
    begin
        exit('LTSQM' + Cell + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        Cell := 'EG';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// Cells EH-EK: the earlier test's committed sequence is restarted after that commit (AL Runner issue 9473, codeunit 137302 shape).

// EH: an earlier test makes the sequence in a mixed stretch and commits; a later test restarts it through the helper and fails
// with no Commit() (the shape of codeunit 137302: an entry written without the sequence, then the next number).
// EHa: the helper takes a number and inserts entry 1, Record insert B1, a temporary Record, session builtins, a Query read,
// RecordRef calls, Commit(), Record insert B2; passes.
// EHb: entry 6 inserted without the sequence, the helper takes the next number (its check restarts the sequence after entry
// 6) and inserts the entry, Record insert C1, then fails.
// EHc: reads the sequence and the tables and asserts them.
// BC 27.5, 28.5 and 29.0 (runners 130450 and 61301, the routes in the file header):
// BC: the failed test's restart, entry 6 and C1 are rolled back; the sequence keeps the value EHa committed (cur=1).
codeunit 79364 "LT SQM EH"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure EHa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure EHb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertDirectEntry(6, Cell);
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('C1');
        Error('EHb fails on purpose');
    end;

    [Test]
    procedure EHc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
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
        Cell := 'EH';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// EI: as EH, but the failed test commits after the restart: entry 6 inserted without the sequence, the helper takes the next
// number (restart) and inserts the entry, Record insert C1, Commit(), Record insert C2, then fails.
// EIc: reads the sequence and the tables and asserts them.
// BC 27.5, 28.5 and 29.0 (runners 130450 and 61301, the routes in the file header):
// BC: the Commit() keeps the restart, entries 6 and 7 and C1; only C2 is rolled back (cur=7).
codeunit 79365 "LT SQM EI"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure EIa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure EIb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertDirectEntry(6, Cell);
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('C1');
        Commit();
        Access.InsertRow('C2');
        Error('EIb fails on purpose');
    end;

    [Test]
    procedure EIc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=7 | preview=cur=-2000000001 | rows=B1,B2,C1,INIT | entries=1,6,7 | next=8 | preview next=-2000000000 | name after=cur=8' then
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
        Cell := 'EI';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// EJ: as EH, but the restart is in a test that passes, and the next test fails: EJb inserts entry 6 without the sequence,
// the helper takes the next number (restart) and inserts the entry, Record insert C1; passes. EJb2: Record insert D1, then
// fails. EJc: reads the sequence and the tables and asserts them.
// BC 27.5, 28.5 and 29.0 (runners 130450 and 61301, the routes in the file header):
// BC: EJb's restart, entries 6 and 7 and C1 stay; EJb2's D1 is rolled back (cur=7).
codeunit 79366 "LT SQM EJ"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure EJa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure EJb_RestartsAndPasses()
    begin
        Initialize();
        Access.InsertDirectEntry(6, Cell);
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('C1');
    end;

    [Test]
    procedure EJb2_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('D1');
        Error('EJb2 fails on purpose');
    end;

    [Test]
    procedure EJc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=7 | preview=cur=-2000000001 | rows=B1,B2,C1,INIT | entries=1,6,7 | next=8 | preview next=-2000000000 | name after=cur=8' then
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
        Cell := 'EJ';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// EK: as EH, but the failed test calls NumberSequence.Restart(Name, 100) itself (no helper, no entry), Record insert C1,
// then fails. EKc: reads the sequence and the tables and asserts them.
// BC 27.5, 28.5 and 29.0 (runners 130450 and 61301, the routes in the file header):
// BC: NumberSequence.Restart(Name, 100) in the failed test is rolled back with C1 (cur=1).
codeunit 79367 "LT SQM EK"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure EKa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure EKb_FailsOnPurpose()
    begin
        Initialize();
        NumberSequence.Restart(Name(), 100);
        Access.InsertRow('C1');
        Error('EKb fails on purpose');
    end;

    [Test]
    procedure EKc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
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
        Cell := 'EK';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}
