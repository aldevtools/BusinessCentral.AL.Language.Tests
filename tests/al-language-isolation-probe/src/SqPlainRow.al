namespace ALLanguage.IsolationProbe;

// Probe: does a number sequence share the fate of a plain table row written next to it, after a failed test (AL Runner
// issue 9473, premise check of the redesign of the failed-test rollback)? Each cell is a copy of a pinned cell with a row
// of "LT SQP Plain" (keyed by the sequence name) written next to the sequence calls; the readers add 'plain=' (none, or
// kind:value of the row) to the original readings. Two reading points: the next test of the same codeunit (each cell's
// own reading test) and a later test codeunit ("LT SQP Reader", 55899, at the end of this file).
// - MA (SqMixedAccess.al), EA to EG (SqEarlierCommit.al), CA to CR (SqCalledCommit.al): the copied helper writes the row
//   right after its NumberSequence.Insert (plain=insert:0, plain preview=insert:-2000000001 for the preview sequence).
// - PB1 to PB4: B1 to B4 of SqCommitFail.al (a sequence made in OnRun; Restart(500) or Delete, with or without a
//   Commit(), then the test fails), with a row written in OnRun and modified or deleted after Restart or Delete.
// - PB3x, PB4x, PC13x: PB3, PB4, PC13 with the row written BEFORE the sequence call (row Modify then Restart, row Delete
//   then Delete, row Insert then NumberSequence.Insert).
// - PB3n, PB4n: the row only in the failed test (OnRun writes no row). PB3o, PB4o: the row only in OnRun (the failed test
//   writes none).
// - PB3z, PB4z, PC13z: controls, copies of B3, B4 and C13 of SqCommitFail.al with no row and no table access at all, run
//   in this app so that they compare with the other cells on the same platform.
// - PS1R, PS2F, PS2G: S1R, S2F, S2G of SqFailedSeq.al (raw Insert(Name, 1, 1) and Next, Commit()) plus the row.
// - PC13: C13 of SqCommitFail.al (raw Insert and Next, the test fails with no Commit()) plus the row.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: NumberSequence.Insert / Restart / Delete / Next / Exists / Current, Commit(), the rollback of a failed test and of
// the end of a test codeunit.
// Fixtures used: SqPlainRowFixture.al ("LT SQP Log" keeps each cell's sequence names for the later reading).
// Probe: measured on BC 27.5, 28.5 and 29.0 (the same readings on all three versions). A reading depends on the route
// that runs the test codeunit, not on the platform (corpus issue 1817). Routes measured:
// - Runner 130450 (Microsoft's Test Runner - Isol. Codeunit), the route of the Windows nightly:
//   - BC on Windows (remote containers), this app, 130450 called through Test Suite Mgt. in one API session (discovery
//     pass, then the run). This route cannot open a TestPage: CK, CM and EG stop there with a NotSupportedException.
//   - local BC on Linux, this app as a standalone app, every codeunit through the websocket test runner under 130450, in
//     one session (2026-12-02; each failure's call stack shows 130450). This route opens TestPages. It gives the 130450
//     reading of CK, CM and EG, and the same reading as the Windows route on every other cell.
// - The hub (TestRunnerHub, no runner codeunit): local BC on Linux, where the corpus tool runs every codeunit with
//   TestPermissions = Disabled and no handler on the hub. A Windows hub gives the same values as the Linux hub. The hub
//   readings are evidence only; no CI leg runs this app on the hub.
// The expected strings are the 130450 readings: this app runs only in the Windows nightly (runners 130450, 61301, 61300).
// Runner 61301 (Isol Probe Runner Codeunit): the same readings on the local websocket route (2026-12-02, every version)
// and on the Windows route (non-TestPage cells). Runner 61300 is NOT measured (under 61300 the readers fail and their
// messages carry what was seen).
// Name tokens: each sequence name carries a token made once per codeunit run in Initialize, once per OnRun call (PB1 to
// PB4z) or in the failed test itself (PC13z). A discovery pass runs no test method, and the sequence an OnRun makes during
// discovery has a name of its own that no reading looks at. So the discovery pass cannot change a reading: PB3n and PB4n
// read missing under 130450 with discovery in the same session and in another session.
//
// What BC does (runner 130450, every version measured). 130450 and the hub agree on every cell except PB3n, PB4n and
// PC13z:
// - Next test of the codeunit, Restart or Delete in the failed test without a Commit(), the failed test wrote a table
//   row: PB3, PB3x, PB4, PB4x: undone at the end of the failed test (cur=2, the row as OnRun left it).
//   PB3n, PB4n (row Insert only in the failed test, OnRun writes no row): 130450: the sequence OnRun made is gone too
//   (missing); hub: cur=2.
// - The failed test wrote no row, with or without a row written in OnRun (PB3o, PB3z: cur=500; PB4o, PB4z: missing;
//   PB4o keeps its OnRun row): not undone at the end of the failed test.
// - Next test of the codeunit, a sequence inserted in the failed test without a Commit(): gone when the failed test wrote
//   a row, before or after the insert (PC13, PC13x). Without a row (PC13z): 130450 keeps it (cur=1, as the pinned C13 of
//   SqReader.al); hub: gone.
// - With a Commit() after the call, the next test sees the sequence and the row as committed (PB1 cur=500 with
//   restart:500, PB2 both deleted, PS1R, PS2F, PS2G cur=1 with insert:1). MA, EA-EG, CA-CR: the row changes no other
//   reading of the original cell; it is there exactly when the sequence is.
// - A later test codeunit finds neither the sequence nor the row in any cell, CK, CM and EG included: at the end of the
//   test codeunit everything a cell made is undone, committed or not, including the sequence its OnRun made.
// - The pinned SqCommitFail.al and SqReader.al pass unchanged under 130450 on the Windows route (27.5, 28.5, 29.0). On
//   the hub (Linux and Windows) they read differently: B1-B6 later missing, C10, C11, C13 after missing, C2 and D7 after
//   cur=1. B1-B6 later cur=2 needs discovery in the same session under 130450 (corpus issue 1817); the hub and 130450
//   with discovery in another session read missing.

// MA: new sequence: helper and every mixed kind, Commit, Record write, then the test fails.
// MAa: Initialize only.
// MAb: the helper takes a number and inserts an entry, Record insert B1, a temporary Record (Insert, FindSet, Modify, DeleteAll), session builtins (CompanyName, UserId, GuiAllowed, WorkDate, ...), a Query Open, Read, Close, RecordRef calls the helper does not make (FieldCount, Field, SetRecFilter, GetFilters), Commit(), Record insert B2, then fails.
// MAc: reads the sequences and the tables and asserts them.
codeunit 55830 "LT SQP MA"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure MAa_Earlier()
    begin
        Initialize();
    end;

    [Test]
    procedure MAb_FailsOnPurpose()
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
        Error('MAb fails on purpose');
    end;

    [Test]
    procedure MAc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
        Cell := 'MA';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// EA: rollbacks before the insert, then an earlier test that passes makes the sequence in a mixed stretch and commits, then a later test fails.
// EAa: fails on purpose before any sequence exists (a Record write, then Error).
// EAb: the helper takes a number and inserts an entry, a second table and sequence (InsertEntry2), Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2 and a temporary Record; passes.
// EAc: Record insert C1, Commit(), the helper takes the next number and inserts an entry, Record insert C2, then fails.
// EAd: reads the sequences and the tables and asserts them.
codeunit 55831 "LT SQP EA"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Actual += ' | plain2=' + Seq.Plain(Name2()) + ' | plain preview2=' + Seq.Plain(Seq.PreviewName(Name2()));
        Seq.Remember(Cell, Name(), Name2(), true);
        if Actual <> 'initialized=Yes | name=cur=2 | preview=cur=-2000000001 | name2=cur=1 | preview2=cur=-2000000001 | entries2=1 | rows=B1,B2,C1,INIT | entries=1 | next=3 | preview next=-2000000000 | name after=cur=3 | plain=insert:0 | plain preview=insert:-2000000001 | plain2=insert:0 | plain preview2=insert:-2000000001' then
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
codeunit 55832 "LT SQP EB"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | pv=No:'''' | rows=B1,C1,D1,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55833 "LT SQP EC"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55834 "LT SQP ED"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,C1,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55835 "LT SQP EE"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,C1,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55836 "LT SQP EF"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=3 | preview=cur=-2000000001 | rows=B1,B2,D1,INIT | entries=1 | next=4 | preview next=-2000000000 | name after=cur=4 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55837 "LT SQP EG"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
            Error('OBSERVE %1: %2', Cell, Actual);
    end;

    [PageHandler]
    procedure RowCardHandler(var RowCard: TestPage "LT SQP Row Card")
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

// CA: Commit() in a local procedure of the test codeunit ends the earlier test's insert.
// CAa: the helper takes a number and inserts an entry, Record insert B1, a local procedure that commits, Record insert B2; passes.
// CAb: Record insert C1, then fails.
// CAc: reads the sequences and the tables and asserts them.
codeunit 55838 "LT SQP CA"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55839 "LT SQP CB"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Committer: Codeunit "LT SQPC Committer";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55840 "LT SQP CC"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Committer: Codeunit "LT SQPC Committer";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55841 "LT SQP CD"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55842 "LT SQP CE"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55843 "LT SQP CF"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,C1,C2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55844 "LT SQP CG"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,C1,C2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55845 "LT SQP CH"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        RowCard: TestPage "LT SQP Row Card";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55846 "LT SQP CI"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        RowList: TestPage "LT SQP Row List";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55847 "LT SQP CJ"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        RowList: TestPage "LT SQP Row List";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=2 | preview=cur=-2000000001 | rows=B1,B1X,B2,C1,C2,INIT | descriptions=none | entries=1,2 | next=3 | preview next=-2000000000 | name after=cur=3 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55848 "LT SQP CK"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        RowCard: TestPage "LT SQP Row Card";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=2 | preview=cur=-2000000001 | rows=B1,B1X,B2,C1,C2,C2X,INIT | descriptions=B1:CKb | entries=1,2 | next=3 | preview next=-2000000000 | name after=cur=3 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55849 "LT SQP CL"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55850 "LT SQP CM"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        IsInitialized: Boolean;
        Token: Text;
        Cell: Code[10];

    [Test]
    procedure CMa_InsertsAndPasses()
    var
        RowCard: TestPage "LT SQP Row Card";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=B1:CMa | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55851 "LT SQP CN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55852 "LT SQP CO"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B1Y,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55853 "LT SQP CP"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55854 "LT SQP CQ"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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
codeunit 55855 "LT SQP CR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        PageRead: Codeunit "LT SQP TestPage Read";
        Library: Codeunit "LT SQPC Library";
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
        Actual += ' | plain=' + Seq.Plain(Name()) + ' | plain preview=' + Seq.Plain(Seq.PreviewName(Name()));
        Seq.Remember(Cell, Name(), '', true);
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B1X,B2,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2 | plain=insert:0 | plain preview=insert:-2000000001' then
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

// PB1: B1 of SqCommitFail.al plus a plain row: Restart(500) and a row Modify, Commit(), then the test fails.
// PB1a: changes, then fails. PB1b: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes the
// plain row next to it; no Commit().
codeunit 55870 "LT SQP PB1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            Seq.MarkPlain(Name(), 'onrun', 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name()) + ' plain ' + Seq.Plain(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB1a_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        NumberSequence.Restart(Name, 500);
        Seq.MarkPlain(Name, 'restart', 500);
        Commit();
        Error('PB1a fails on purpose');
    end;

    [Test]
    procedure PB1b_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB1', Name(), '', false);
        if Actual <> 'onrun=cur=2 plain onrun:1 | name=cur=500 | plain=restart:500 | next=500 | name after=cur=500' then
            Error('OBSERVE %1: %2', 'PB1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB1' + Token);
    end;
}

// PB2: B2 of SqCommitFail.al plus a plain row: Delete and a row Delete, Commit(), then the test fails.
// PB2a: changes, then fails. PB2b: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes the
// plain row next to it; no Commit().
codeunit 55871 "LT SQP PB2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            Seq.MarkPlain(Name(), 'onrun', 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name()) + ' plain ' + Seq.Plain(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB2a_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        NumberSequence.Delete(Name);
        Seq.DeletePlain(Name);
        Commit();
        Error('PB2a fails on purpose');
    end;

    [Test]
    procedure PB2b_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB2', Name(), '', false);
        if Actual <> 'onrun=cur=2 plain onrun:1 | name=missing | plain=none | next=missing | name after=missing' then
            Error('OBSERVE %1: %2', 'PB2', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB2' + Token);
    end;
}

// PB3: B3 of SqCommitFail.al plus a plain row: Restart(500) and a row Modify, then the test fails without a Commit().
// PB3a: changes, then fails. PB3b: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes the
// plain row next to it; no Commit().
codeunit 55872 "LT SQP PB3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            Seq.MarkPlain(Name(), 'onrun', 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name()) + ' plain ' + Seq.Plain(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB3a_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        NumberSequence.Restart(Name, 500);
        Seq.MarkPlain(Name, 'restart', 500);
        Error('PB3a fails on purpose');
    end;

    [Test]
    procedure PB3b_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB3', Name(), '', false);
        if Actual <> 'onrun=cur=2 plain onrun:1 | name=cur=2 | plain=onrun:1 | next=3 | name after=cur=3' then
            Error('OBSERVE %1: %2', 'PB3', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB3' + Token);
    end;
}

// PB4: B4 of SqCommitFail.al plus a plain row: Delete and a row Delete, then the test fails without a Commit().
// PB4a: changes, then fails. PB4b: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes the
// plain row next to it; no Commit().
codeunit 55873 "LT SQP PB4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            Seq.MarkPlain(Name(), 'onrun', 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name()) + ' plain ' + Seq.Plain(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB4a_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        NumberSequence.Delete(Name);
        Seq.DeletePlain(Name);
        Error('PB4a fails on purpose');
    end;

    [Test]
    procedure PB4b_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB4', Name(), '', false);
        if Actual <> 'onrun=cur=2 plain onrun:1 | name=cur=2 | plain=onrun:1 | next=3 | name after=cur=3' then
            Error('OBSERVE %1: %2', 'PB4', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB4' + Token);
    end;
}

// PS1R: S1R of SqFailedSeq.al plus a plain row: an earlier test inserts the sequence, takes a number, writes the plain row, commits and passes; a later test writes a Record and fails.
// PS1Ra: Initialize, then the insert. PS1Rb: fails on purpose. PS1Rc: reads the sequence, the plain row and the rows and asserts them.
codeunit 55874 "LT SQP PS1R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure PS1Ra_Earlier()
    begin
        Initialize();
        NumberSequence.Insert(Name(), 1, 1);
        if NumberSequence.Next(Name()) = 0 then;
        Seq.MarkPlain(Name(), 'insert', 1);
        Commit();
    end;

    [Test]
    procedure PS1Rb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('B1');
        Error('PS1Rb fails on purpose');
    end;

    [Test]
    procedure PS1Rc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name()) + ' | rows=' + Access.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PS1R', Name(), '', false);
        if Actual <> 'initialized=Yes | name=cur=1 | plain=insert:1 | rows=INIT | next=2 | name after=cur=2' then
            Error('OBSERVE %1: %2', 'PS1R', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPS1R' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// PS2F: S2F of SqFailedSeq.al plus a plain row: the failed test inserts the sequence, takes a number, writes the plain row, commits, writes a Record and fails.
// PS2Fa: Initialize only. PS2Fb: fails on purpose. PS2Fc: reads the sequence, the plain row and the rows and asserts them.
codeunit 55875 "LT SQP PS2F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure PS2Fa_Earlier()
    begin
        Initialize();
    end;

    [Test]
    procedure PS2Fb_FailsOnPurpose()
    begin
        Initialize();
        NumberSequence.Insert(Name(), 1, 1);
        if NumberSequence.Next(Name()) = 0 then;
        Seq.MarkPlain(Name(), 'insert', 1);
        Commit();
        Access.InsertRow('B2');
        Error('PS2Fb fails on purpose');
    end;

    [Test]
    procedure PS2Fc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name()) + ' | rows=' + Access.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PS2F', Name(), '', false);
        if Actual <> 'initialized=Yes | name=cur=1 | plain=insert:1 | rows=INIT | next=2 | name after=cur=2' then
            Error('OBSERVE %1: %2', 'PS2F', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPS2F' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// PS2G: S2G of SqFailedSeq.al plus a plain row: the failed test inserts the sequence, takes a number, writes the plain row, commits and fails.
// PS2Ga: Initialize only. PS2Gb: fails on purpose. PS2Gc: reads the sequence, the plain row and the rows and asserts them.
codeunit 55876 "LT SQP PS2G"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure PS2Ga_Earlier()
    begin
        Initialize();
    end;

    [Test]
    procedure PS2Gb_FailsOnPurpose()
    begin
        Initialize();
        NumberSequence.Insert(Name(), 1, 1);
        if NumberSequence.Next(Name()) = 0 then;
        Seq.MarkPlain(Name(), 'insert', 1);
        Commit();
        Error('PS2Gb fails on purpose');
    end;

    [Test]
    procedure PS2Gc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name()) + ' | rows=' + Access.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PS2G', Name(), '', false);
        if Actual <> 'initialized=Yes | name=cur=1 | plain=insert:1 | rows=INIT | next=2 | name after=cur=2' then
            Error('OBSERVE %1: %2', 'PS2G', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPS2G' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// PC13: C13 of SqCommitFail.al plus a plain row: the failed test inserts the sequence, takes a number, writes the plain row and fails with no Commit().
// PC13a: Initialize only. PC13b: fails on purpose. PC13c: reads the sequence, the plain row and the rows and asserts them.
codeunit 55877 "LT SQP PC13"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure PC13a_Earlier()
    begin
        Initialize();
    end;

    [Test]
    procedure PC13b_FailsOnPurpose()
    begin
        Initialize();
        NumberSequence.Insert(Name(), 1, 1);
        if NumberSequence.Next(Name()) = 0 then;
        Seq.MarkPlain(Name(), 'insert', 1);
        Error('PC13b fails on purpose');
    end;

    [Test]
    procedure PC13c_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name()) + ' | rows=' + Access.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PC13', Name(), '', false);
        if Actual <> 'initialized=Yes | name=missing | plain=none | rows=INIT | next=missing | name after=missing' then
            Error('OBSERVE %1: %2', 'PC13', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPC13' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// PB3x: PB3 with the row written first: a row Modify, then Restart(500), then the test fails without a Commit().
// PB3xa: changes, then fails. PB3xb: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes the
// plain row next to it; no Commit().
codeunit 55878 "LT SQP PB3x"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            Seq.MarkPlain(Name(), 'onrun', 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name()) + ' plain ' + Seq.Plain(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB3xa_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        Seq.MarkPlain(Name, 'restart', 500);
        NumberSequence.Restart(Name, 500);
        Error('PB3xa fails on purpose');
    end;

    [Test]
    procedure PB3xb_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB3x', Name(), '', false);
        if Actual <> 'onrun=cur=2 plain onrun:1 | name=cur=2 | plain=onrun:1 | next=3 | name after=cur=3' then
            Error('OBSERVE %1: %2', 'PB3x', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB3x' + Token);
    end;
}

// PB4x: PB4 with the row written first: a row Delete, then NumberSequence.Delete, then the test fails without a Commit().
// PB4xa: changes, then fails. PB4xb: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes the
// plain row next to it; no Commit().
codeunit 55879 "LT SQP PB4x"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            Seq.MarkPlain(Name(), 'onrun', 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name()) + ' plain ' + Seq.Plain(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB4xa_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        Seq.DeletePlain(Name);
        NumberSequence.Delete(Name);
        Error('PB4xa fails on purpose');
    end;

    [Test]
    procedure PB4xb_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB4x', Name(), '', false);
        if Actual <> 'onrun=cur=2 plain onrun:1 | name=cur=2 | plain=onrun:1 | next=3 | name after=cur=3' then
            Error('OBSERVE %1: %2', 'PB4x', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB4x' + Token);
    end;
}

// PC13x: PC13 with the row written first: the failed test inserts the plain row, then inserts the sequence and takes a number, and fails with no Commit().
// PC13xa: Initialize only. PC13xb: fails on purpose. PC13xc: reads the sequence, the plain row and the rows and asserts them.
codeunit 55880 "LT SQP PC13x"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure PC13xa_Earlier()
    begin
        Initialize();
    end;

    [Test]
    procedure PC13xb_FailsOnPurpose()
    begin
        Initialize();
        Seq.MarkPlain(Name(), 'insert', 1);
        NumberSequence.Insert(Name(), 1, 1);
        if NumberSequence.Next(Name()) = 0 then;
        Error('PC13xb fails on purpose');
    end;

    [Test]
    procedure PC13xc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name()) + ' | rows=' + Access.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PC13x', Name(), '', false);
        if Actual <> 'initialized=Yes | name=missing | plain=none | rows=INIT | next=missing | name after=missing' then
            Error('OBSERVE %1: %2', 'PC13x', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPC13x' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// PB3n: B3 with a row only in the failed test: OnRun writes no row; the test writes the row (Insert), then Restart(500), then fails without a Commit().
// PB3na: changes, then fails. PB3nb: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes no
// row and reads no table; no Commit().
codeunit 55881 "LT SQP PB3n"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB3na_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        Seq.MarkPlain(Name, 'restart', 500);
        NumberSequence.Restart(Name, 500);
        Error('PB3na fails on purpose');
    end;

    [Test]
    procedure PB3nb_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB3n', Name(), '', false);
        if Actual <> 'onrun=cur=2 | name=missing | plain=none | next=missing | name after=missing' then
            Error('OBSERVE %1: %2', 'PB3n', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB3n' + Token);
    end;
}

// PB3o: B3 with a row only in OnRun: the failed test calls Restart(500) and writes no row, then fails without a Commit().
// PB3oa: changes, then fails. PB3ob: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes the
// plain row next to it; no Commit().
codeunit 55882 "LT SQP PB3o"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            Seq.MarkPlain(Name(), 'onrun', 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name()) + ' plain ' + Seq.Plain(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB3oa_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        NumberSequence.Restart(Name, 500);
        Error('PB3oa fails on purpose');
    end;

    [Test]
    procedure PB3ob_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB3o', Name(), '', false);
        if Actual <> 'onrun=cur=2 plain onrun:1 | name=cur=500 | plain=onrun:1 | next=500 | name after=cur=500' then
            Error('OBSERVE %1: %2', 'PB3o', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB3o' + Token);
    end;
}

// PB4n: B4 with a row only in the failed test: OnRun writes no row; the test writes the row (Insert), then NumberSequence.Delete, then fails without a Commit().
// PB4na: changes, then fails. PB4nb: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes no
// row and reads no table; no Commit().
codeunit 55883 "LT SQP PB4n"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB4na_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        Seq.MarkPlain(Name, 'delete', 0);
        NumberSequence.Delete(Name);
        Error('PB4na fails on purpose');
    end;

    [Test]
    procedure PB4nb_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB4n', Name(), '', false);
        if Actual <> 'onrun=cur=2 | name=missing | plain=none | next=missing | name after=missing' then
            Error('OBSERVE %1: %2', 'PB4n', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB4n' + Token);
    end;
}

// PB4o: B4 with a row only in OnRun: the failed test calls NumberSequence.Delete and writes no row, then fails without a Commit().
// PB4oa: changes, then fails. PB4ob: reads the sequence and the plain row and asserts them.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes the
// plain row next to it; no Commit().
codeunit 55884 "LT SQP PB4o"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            Seq.MarkPlain(Name(), 'onrun', 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name()) + ' plain ' + Seq.Plain(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB4oa_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        NumberSequence.Delete(Name);
        Error('PB4oa fails on purpose');
    end;

    [Test]
    procedure PB4ob_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name()) + ' | plain=' + Seq.Plain(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.Remember('PB4o', Name(), '', false);
        if Actual <> 'onrun=cur=2 plain onrun:1 | name=missing | plain=onrun:1 | next=missing | name after=missing' then
            Error('OBSERVE %1: %2', 'PB4o', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB4o' + Token);
    end;
}

// PB3z: control, a copy of B3 of SqCommitFail.al with no plain row and no table access anywhere: OnRun makes the sequence, the failed test calls Restart(500) and fails without a Commit(); the reading test reads only the sequence.
// PB3za: changes, then fails. PB3zb: reads the sequence and asserts it.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes no
// row and reads no table; no Commit().
codeunit 55885 "LT SQP PB3z"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB3za_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        NumberSequence.Restart(Name, 500);
        Error('PB3za fails on purpose');
    end;

    [Test]
    procedure PB3zb_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.RememberSeqOnly('PB3z', Name());
        if Actual <> 'onrun=cur=2 | name=cur=500 | next=500 | name after=cur=500' then
            Error('OBSERVE %1: %2', 'PB3z', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB3z' + Token);
    end;
}

// PB4z: control, a copy of B4 of SqCommitFail.al with no plain row and no table access anywhere: OnRun makes the sequence, the failed test deletes it and fails without a Commit(); the reading test reads only the sequence.
// PB4za: changes, then fails. PB4zb: reads the sequence and asserts it.
// OnRun (once per codeunit run) makes the sequence with Insert(Name, 1, 1) and two Next calls (Current 2) and writes no
// row and reads no table; no Commit().
codeunit 55886 "LT SQP PB4z"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not NumberSequence.Exists(Name()) then begin
            NumberSequence.Insert(Name(), 1, 1);
            if NumberSequence.Next(Name()) = 0 then;
            if NumberSequence.Next(Name()) = 0 then;
        end;
        OnRunState := Seq.State(Name());
    end;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure PB4za_ChangesThenFails()
    var
        Name: Text;
    begin
        Name := Name();
        NumberSequence.Delete(Name);
        Error('PB4za fails on purpose');
    end;

    [Test]
    procedure PB4zb_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'onrun=' + OnRunState;
        Actual += ' | name=' + Seq.State(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.RememberSeqOnly('PB4z', Name());
        if Actual <> 'onrun=cur=2 | name=missing | next=missing | name after=missing' then
            Error('OBSERVE %1: %2', 'PB4z', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPB4z' + Token);
    end;
}

// PC13z: control, a copy of C13 of SqCommitFail.al with no plain row and no table access anywhere: the first test inserts
// the sequence, takes a number and fails with no Commit(); the next test reads only the sequence.
codeunit 55887 "LT SQP PC13z"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQP Seq";
        Token: Text;

    [Test]
    procedure PC13za_InsertsFails()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        NumberSequence.Insert(Name(), 1, 1);
        if NumberSequence.Next(Name()) = 0 then;
        Error('PC13za fails on purpose');
    end;

    [Test]
    procedure PC13zb_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'name=' + Seq.State(Name());
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        Seq.RememberSeqOnly('PC13z', Name());
        if Actual <> 'name=cur=1 | next=2 | name after=cur=2' then
            Error('OBSERVE %1: %2', 'PC13z', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQPPC13z' + Token);
    end;
}

// The later reading of every cell above: what a later test codeunit sees of the cell's sequence and its plain row, after
// the cell codeunit ended (it runs after them, a higher id). Test A reads every cell remembered in "LT SQP Log", in the
// order the cells ran: state, plain row (not for the controls PB3z, PB4z and PC13z), (preview state and row,) (second
// sequence and its row,) then the number Next gives. The tests after it assert one cell each; a failure message carries what was observed.
codeunit 55899 "LT SQP Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT SQP Log";
        Seq: Codeunit "LT SQP Seq";

    // Runs first. The first loop reads the state of every cell's sequence before this test touches any table; the
    // second reads the plain rows (and the preview and second sequences) and then takes a number with Next.
    [Test]
    procedure A_ReadsInLaterCodeunit()
    var
        States: Dictionary of [Text, Text];
        Cell: Text;
        Reading: Text;
    begin
        foreach Cell in Log.Cells() do
            States.Set(Cell, Seq.State(Log.Name(Cell)));
        foreach Cell in Log.Cells() do begin
            Reading := 'name=' + States.Get(Cell);
            if Log.WithPlain(Cell) then
                Reading += ' | plain=' + Seq.Plain(Log.Name(Cell));
            if Log.WithPreview(Cell) then
                Reading += ' | preview=' + Seq.State(Seq.PreviewName(Log.Name(Cell))) +
                    ' | plain preview=' + Seq.Plain(Seq.PreviewName(Log.Name(Cell)));
            if Log.Name2(Cell) <> '' then
                Reading += ' | name2=' + Seq.State(Log.Name2(Cell)) + ' | plain2=' + Seq.Plain(Log.Name2(Cell));
            Reading += ' | next=' + Seq.NextAbs(Log.Name(Cell));
            Log.Put(Cell, Reading);
        end;
    end;

    [Test]
    procedure MA_Later()
    begin
        Check('MA', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure EA_Later()
    begin
        Check('EA', 'name=missing | plain=none | preview=missing | plain preview=none | name2=missing | plain2=none | next=missing');
    end;

    [Test]
    procedure EB_Later()
    begin
        Check('EB', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure EC_Later()
    begin
        Check('EC', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure ED_Later()
    begin
        Check('ED', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure EE_Later()
    begin
        Check('EE', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure EF_Later()
    begin
        Check('EF', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure EG_Later()
    begin
        Check('EG', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CA_Later()
    begin
        Check('CA', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CB_Later()
    begin
        Check('CB', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CC_Later()
    begin
        Check('CC', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CD_Later()
    begin
        Check('CD', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CE_Later()
    begin
        Check('CE', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CF_Later()
    begin
        Check('CF', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CG_Later()
    begin
        Check('CG', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CH_Later()
    begin
        Check('CH', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CI_Later()
    begin
        Check('CI', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CJ_Later()
    begin
        Check('CJ', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CK_Later()
    begin
        Check('CK', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CL_Later()
    begin
        Check('CL', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CM_Later()
    begin
        Check('CM', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CN_Later()
    begin
        Check('CN', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CO_Later()
    begin
        Check('CO', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CP_Later()
    begin
        Check('CP', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CQ_Later()
    begin
        Check('CQ', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure CR_Later()
    begin
        Check('CR', 'name=missing | plain=none | preview=missing | plain preview=none | next=missing');
    end;

    [Test]
    procedure PB1_Later()
    begin
        Check('PB1', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB2_Later()
    begin
        Check('PB2', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB3_Later()
    begin
        Check('PB3', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB4_Later()
    begin
        Check('PB4', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PS1R_Later()
    begin
        Check('PS1R', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PS2F_Later()
    begin
        Check('PS2F', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PS2G_Later()
    begin
        Check('PS2G', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PC13_Later()
    begin
        Check('PC13', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB3x_Later()
    begin
        Check('PB3x', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB4x_Later()
    begin
        Check('PB4x', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PC13x_Later()
    begin
        Check('PC13x', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB3n_Later()
    begin
        Check('PB3n', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB3o_Later()
    begin
        Check('PB3o', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB4n_Later()
    begin
        Check('PB4n', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB4o_Later()
    begin
        Check('PB4o', 'name=missing | plain=none | next=missing');
    end;

    [Test]
    procedure PB3z_Later()
    begin
        Check('PB3z', 'name=missing | next=missing');
    end;

    [Test]
    procedure PB4z_Later()
    begin
        Check('PB4z', 'name=missing | next=missing');
    end;

    [Test]
    procedure PC13z_Later()
    begin
        Check('PC13z', 'name=missing | next=missing');
    end;

    local procedure Check(Cell: Text; Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Log.Get(Cell);
        if Actual <> Expected then
            Error('OBSERVE %1: %2', Cell + '_later', Actual);
    end;
}
