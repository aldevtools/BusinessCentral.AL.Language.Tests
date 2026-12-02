namespace ALLanguage.IsolationProbe;

// Probe: does a number sequence's existence share the fate of a plain table row written next to it, after a failed
// test (AL Runner issue 9473, premise check of the redesign of the failed-test rollback)? Each cell is a copy of a
// pinned cell with a row of "LT SQP Plain" (keyed by the sequence name) written next to every NumberSequence.Insert,
// Restart and Delete; the reader adds 'plain=' (none, or kind:value of the row) to the original readings.
// - MA (SqMixedAccess.al), EA to EG (SqEarlierCommit.al), CA to CR (SqCalledCommit.al): the copied helper writes the row
//   right after its NumberSequence.Insert (plain=insert:0, plain preview=insert:-2000000001 for the preview sequence).
// - PB1 to PB4: B1 to B4 of SqCommitFail.al (a sequence made in OnRun; Restart(500) or Delete, with or without a
//   Commit(), then the test fails), with a row written in OnRun and modified or deleted next to Restart or Delete.
// - PS1R, PS2F, PS2G: S1R, S2F, S2G of SqFailedSeq.al (raw Insert(Name, 1, 1) and Next, Commit()) plus the row.
// - PC13: C13 of SqCommitFail.al (raw Insert and Next, the test fails with no Commit()) plus the row.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: NumberSequence.Insert / Restart / Delete / Next / Exists / Current, Commit(), the rollback of a failed test.
// Fixtures used: SqPlainRowFixture.al.
// Probe: written against BC 27.5, 28.5 and 29.0 (local BC on Linux, the corpus CI setup), Microsoft's Test Runner -
// Isol. Codeunit (130450), as a standalone app first, then as this file. Runners 61301 and 61300 run in the Windows
// nightly only.
//
// What BC does (every cell, every version measured):
// - The row and the sequence have the same fate in all 34 cells: both there, or both gone. Where the original cell has
//   a table write in the same transaction as the sequence call (MA, EA-EG, CA-CR: the helper's entry insert), adding
//   the row changes no other reading.
// - Next is never rolled back: the counter stays where the failed test left it (EA cur=2, EF cur=3) while its entry
//   row is rolled back.
// - Restart and Delete are rolled back with the row when the failed test wrote the row and did not commit (PB3, PB4:
//   cur=2, row as OnRun wrote it). Without the row (B3, B4 of SqCommitFail.al) the Restart and the Delete stay.
// - A sequence inserted with no Commit() is rolled back with its row (PC13: both gone). Without the row (C13) it stays.
// - A raw Insert and Next with the row, then a Commit(), keep both after a later failed test (PS1R, PS2F, PS2G).
//   Without the row, S1R and S2F lose the sequence: a Commit() with no table access in its transaction does not keep it.
// So the sequence follows the row's rule when its transaction also accessed a table. A sequence call alone does not
// make a Commit() keep it or a failure undo it (S1R, S2F: undone by the later failed test that wrote a row; B3, B4,
// C13: still there after the failed test).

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
