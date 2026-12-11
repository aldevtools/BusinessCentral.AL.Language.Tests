namespace ALLanguage.IsolationProbe;

// Probe: a number sequence that an earlier test of the codeunit made and committed, then TestPages are opened between
// that Commit() and a failed test (AL Runner issue 9473); and four insert shapes beside SqEarlierCommit.al (cells UA to
// UD). Extends SqEarlierCommit.al, whose cell EG uses Page.Run with a handler. Shapes only; no Microsoft code.
// Fixtures: SqMixedAccessFixture.al, SqTestPageFixture.al.
// Routes measured (BC 27.5, 28.5 and 29.0, 2026-12-02; the same readings on every version). A reading depends on
// the route that runs the test codeunit, not on the platform (corpus issue 1817):
// - Runner 130450 (Test Runner - Isol. Codeunit), the route of the Windows nightly: BC on Windows, 130450 called through
//   Test Suite Mgt. in one API session (every cell without a TestPage), and local BC on Linux, every codeunit through the
//   websocket test runner under 130450 in one session (every cell; each failure's call stack shows 130450). The
//   expected strings are these readings. The Windows route cannot open a TestPage: TA to TM stop there with a
//   NotSupportedException.
// - Runner 61301 (Isol Probe Runner Codeunit): the same readings, on the same two routes.
// - Earlier local runs went through the hub (TestRunnerHub, no runner codeunit), because the corpus tool runs a
//   codeunit with TestPermissions = Disabled and no handler there. The hub gave the same readings for every cell of this
//   file. Runner 61300 is not measured.
// Name tokens: each sequence name carries a token made once per codeunit run, in Initialize. A discovery pass runs no
// test method, so it cannot make a sequence that a reading sees.
//
// What BC did (runners 130450 and 61301, every version):
// - TA to TL: the sequence made and committed by the earlier test is kept after a failed test that opened a TestPage
//   (card or list; OpenEdit, OpenNew, OpenView or Trap with Page.Run; with or without a field set and Close; a page
//   still open at the failure; a failure raised by a TestPage field assertion). The rows and field values that the
//   failed test wrote after its last Commit(), through Record calls or the TestPage, are rolled back.
// - TI: TestPages opened by a passing test between the Commit() and the failed test: the passing test's writes stay.
// - TJ, TK: a NumberSequence.Next taken by the failed test after a TestPage edit is kept (cur=2); its entry is rolled
//   back. TK: the failed test's own Commit() keeps C1; the TestPage edit after that Commit() is rolled back.
// - TM: a TestPage edit between the insert and the Commit() of the earlier test is kept, and so is the sequence.
// - UA: an insert at the end of a passing test body, with no Commit(): the sequence, the entry and B1 are kept.
// - UB: an asserterror rollback after the insert removes the sequence (missing) with the entry and B1; B2 stays.
// - UC: a restart by a later passing test that commits is kept (cur=11, entries 1,10,11).
// - UD: a sequence first made by the failed test, with no Commit() after it, is rolled back (missing).

// TA: card page OpenEdit, a field set and Close in the failed test after the earlier Commit().
// TAa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TAb: Record insert C1, TestPage card OpenEdit, GoToKey('B1'), Description set, Close, Record insert C2, then fails.
// TAc: reads the sequences and the tables and asserts them.
codeunit 76483 "LT SQM TA"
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
    procedure TAa_InsertsAndPasses()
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
    procedure TAb_FailsOnPurpose()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Description.SetValue('TAb');
        RowCard.Close();
        Access.InsertRow('C2');
        Error('TAb fails on purpose');
    end;

    [Test]
    procedure TAc_ReadsAndAsserts()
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
        Cell := 'TA';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TB: card page OpenEdit and Close, no field set.
// TBa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TBb: Record insert C1, TestPage card OpenEdit, GoToKey('B1'), Close, Record insert C2, then fails.
// TBc: reads the sequences and the tables and asserts them.
codeunit 76484 "LT SQM TB"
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
    procedure TBa_InsertsAndPasses()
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
    procedure TBb_FailsOnPurpose()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Close();
        Access.InsertRow('C2');
        Error('TBb fails on purpose');
    end;

    [Test]
    procedure TBc_ReadsAndAsserts()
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
        Cell := 'TB';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TC: card page OpenEdit and a field set, the page is still open when the test fails.
// TCa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TCb: Record insert C1, TestPage card OpenEdit, GoToKey('B1'), Description set (no Close), Record insert C2, then fails.
// TCc: reads the sequences and the tables and asserts them.
codeunit 76485 "LT SQM TC"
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
    procedure TCa_InsertsAndPasses()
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
    procedure TCb_FailsOnPurpose()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Description.SetValue('TCb');
        Access.InsertRow('C2');
        Error('TCb fails on purpose');
    end;

    [Test]
    procedure TCc_ReadsAndAsserts()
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
        Cell := 'TC';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TD: card page OpenNew: the page inserts a row.
// TDa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TDb: Record insert C1, TestPage card OpenNew, Key set to P1, Description set, Close, Record insert C2, then fails.
// TDc: reads the sequences and the tables and asserts them.
codeunit 76486 "LT SQM TD"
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
    procedure TDa_InsertsAndPasses()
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
    procedure TDb_FailsOnPurpose()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowCard.OpenNew();
        RowCard."Key".SetValue('P1');
        RowCard.Description.SetValue('TDb');
        RowCard.Close();
        Access.InsertRow('C2');
        Error('TDb fails on purpose');
    end;

    [Test]
    procedure TDc_ReadsAndAsserts()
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
        Cell := 'TD';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TE: card page OpenView and Close.
// TEa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TEb: Record insert C1, TestPage card OpenView, GoToKey('B1'), Close, Record insert C2, then fails.
// TEc: reads the sequences and the tables and asserts them.
codeunit 76487 "LT SQM TE"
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
    procedure TEa_InsertsAndPasses()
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
    procedure TEb_FailsOnPurpose()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowCard.OpenView();
        RowCard.GoToKey('B1');
        RowCard.Close();
        Access.InsertRow('C2');
        Error('TEb fails on purpose');
    end;

    [Test]
    procedure TEc_ReadsAndAsserts()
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
        Cell := 'TE';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TF: list page OpenView; the failure is a TestPage field assertion while the page is open.
// TFa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TFb: Record insert C1, TestPage list OpenView, GoToKey('B1'), Description.AssertEquals of a value the row does not have, so the test fails.
// TFc: reads the sequences and the tables and asserts them.
codeunit 76488 "LT SQM TF"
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
    procedure TFa_InsertsAndPasses()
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
    procedure TFb_FailsOnPurpose()
    var
        RowList: TestPage "LT SQM Row List";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowList.OpenView();
        RowList.GoToKey('B1');
        RowList.Description.AssertEquals('TFb');
    end;

    [Test]
    procedure TFc_ReadsAndAsserts()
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
        Cell := 'TF';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TG: list page OpenEdit, a field set and Close.
// TGa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TGb: Record insert C1, TestPage list OpenEdit, GoToKey('B1'), Description set, Close, Record insert C2, then fails.
// TGc: reads the sequences and the tables and asserts them.
codeunit 76489 "LT SQM TG"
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
    procedure TGa_InsertsAndPasses()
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
    procedure TGb_FailsOnPurpose()
    var
        RowList: TestPage "LT SQM Row List";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowList.OpenEdit();
        RowList.GoToKey('B1');
        RowList.Description.SetValue('TGb');
        RowList.Close();
        Access.InsertRow('C2');
        Error('TGb fails on purpose');
    end;

    [Test]
    procedure TGc_ReadsAndAsserts()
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
        Cell := 'TG';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TH: list page OpenNew: the page inserts a row.
// THa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// THb: Record insert C1, TestPage list OpenNew, Key set to P1, Description set, Close, Record insert C2, then fails.
// THc: reads the sequences and the tables and asserts them.
codeunit 76490 "LT SQM TH"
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
    procedure THa_InsertsAndPasses()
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
    procedure THb_FailsOnPurpose()
    var
        RowList: TestPage "LT SQM Row List";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowList.OpenNew();
        RowList."Key".SetValue('P1');
        RowList.Description.SetValue('THb');
        RowList.Close();
        Access.InsertRow('C2');
        Error('THb fails on purpose');
    end;

    [Test]
    procedure THc_ReadsAndAsserts()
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
        Cell := 'TH';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TI: the TestPages are opened by a test that passes, between the earlier Commit() and the failed test.
// TIa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TIb: Record insert C1, TestPage card OpenEdit, GoToKey('B1'), Description set, Close, TestPage list OpenView, Close; passes.
// TIc: Record insert D1, then fails.
// TId: reads the sequences and the tables and asserts them.
codeunit 76491 "LT SQM TI"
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
    procedure TIa_InsertsAndPasses()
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
    procedure TIb_PagesAndPasses()
    var
        RowCard: TestPage "LT SQM Row Card";
        RowList: TestPage "LT SQM Row List";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Description.SetValue('TIb');
        RowCard.Close();
        RowList.OpenView();
        RowList.Close();
    end;

    [Test]
    procedure TIc_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('D1');
        Error('TIc fails on purpose');
    end;

    [Test]
    procedure TId_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,C1,INIT | descriptions=B1:TIb | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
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
        Cell := 'TI';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TJ: the failed test takes the next number after a TestPage edit.
// TJa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TJb: Record insert C1, TestPage card OpenEdit, GoToKey('B1'), Description set, Close, the helper takes the next number and inserts an entry, Record insert C2, then fails.
// TJc: reads the sequences and the tables and asserts them.
codeunit 76492 "LT SQM TJ"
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
    procedure TJa_InsertsAndPasses()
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
    procedure TJb_FailsOnPurpose()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Description.SetValue('TJb');
        RowCard.Close();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('C2');
        Error('TJb fails on purpose');
    end;

    [Test]
    procedure TJc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=none | entries=1 | next=3 | preview next=-2000000000 | name after=cur=3' then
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
        Cell := 'TJ';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TK: the failed test commits, edits on a TestPage, takes the next number, then fails on a TestPage field assertion.
// TKa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TKb: Record insert C1, Commit(), TestPage card OpenEdit, GoToKey('B1'), Description set, Close, the helper takes the next number and inserts an entry, TestPage list OpenView, GoToKey('B1'), Description.AssertEquals of a value the row does not have, so the test fails.
// TKc: reads the sequences and the tables and asserts them.
codeunit 76493 "LT SQM TK"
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
    procedure TKa_InsertsAndPasses()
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
    procedure TKb_FailsOnPurpose()
    var
        RowCard: TestPage "LT SQM Row Card";
        RowList: TestPage "LT SQM Row List";
    begin
        Initialize();
        Access.InsertRow('C1');
        Commit();
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Description.SetValue('TKb');
        RowCard.Close();
        Seq.InsertEntry(Name(), Cell);
        RowList.OpenView();
        RowList.GoToKey('B1');
        RowList.Description.AssertEquals('TKx');
    end;

    [Test]
    procedure TKc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | preview=cur=-2000000001 | rows=B1,B2,C1,INIT | descriptions=none | entries=1 | next=3 | preview next=-2000000000 | name after=cur=3' then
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
        Cell := 'TK';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TL: TestPage Trap and Page.Run of the card in the failed test.
// TLa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// TLb: Record insert C1, TestPage card Trap, Page.Run of the card on row INIT, Description set, Close, Record insert C2, then fails.
// TLc: reads the sequences and the tables and asserts them.
codeunit 76494 "LT SQM TL"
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
    procedure TLa_InsertsAndPasses()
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
    procedure TLb_FailsOnPurpose()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Access.InsertRow('C1');
        RowCard.Trap();
        Access.RunPage();
        RowCard.Description.SetValue('TLb');
        RowCard.Close();
        Access.InsertRow('C2');
        Error('TLb fails on purpose');
    end;

    [Test]
    procedure TLc_ReadsAndAsserts()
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
        Cell := 'TL';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// TM: a TestPage edit between the insert and the Commit() of the earlier test.
// TMa: the helper takes a number and inserts an entry, Record insert B1, TestPage card OpenEdit, GoToKey('B1'), Description set, Close, Commit(), Record insert B2; passes.
// TMb: Record insert C1, then fails.
// TMc: reads the sequences and the tables and asserts them.
codeunit 76495 "LT SQM TM"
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
    procedure TMa_InsertsAndPasses()
    var
        RowCard: TestPage "LT SQM Row Card";
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        RowCard.OpenEdit();
        RowCard.GoToKey('B1');
        RowCard.Description.SetValue('TMa');
        RowCard.Close();
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure TMb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('TMb fails on purpose');
    end;

    [Test]
    procedure TMc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,B2,INIT | descriptions=B1:TMa | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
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
        Cell := 'TM';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// UD: the sequence is made by the failed test, with no Commit() after the insert.
// UDa: Record insert B1, Commit(), Record insert B2; passes.
// UDb: Record insert C1, the helper takes a number and inserts an entry (the sequence is made here), a temporary Record, session builtins, a Query read, RecordRef calls, Record insert C2, then fails.
// UDc: reads the sequences and the tables and asserts them.
codeunit 76496 "LT SQM UD"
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
    procedure UDa_CommitsAndPasses()
    begin
        Initialize();
        Access.InsertRow('B1');
        Commit();
        Access.InsertRow('B2');
    end;

    [Test]
    procedure UDb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Seq.InsertEntry(Name(), Cell);
        Access.TempRecord();
        Access.Builtins();
        Access.QueryRead();
        Access.RecordRefExtra();
        Access.InsertRow('C2');
        Error('UDb fails on purpose');
    end;

    [Test]
    procedure UDc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=missing | preview=missing | rows=B1,B2,INIT | descriptions=none | entries=none | next=missing | preview next=missing | name after=missing' then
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
        Cell := 'UD';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// UA: the earlier test makes the sequence at the end of its body, with no Commit() after it.
// UAa: Record insert B1, the helper takes a number and inserts an entry; passes.
// UAb: Record insert C1, then fails.
// UAc: reads the sequences and the tables and asserts them.
codeunit 76497 "LT SQM UA"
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
    procedure UAa_InsertsAndPasses()
    begin
        Initialize();
        Access.InsertRow('B1');
        Seq.InsertEntry(Name(), Cell);
    end;

    [Test]
    procedure UAb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('UAb fails on purpose');
    end;

    [Test]
    procedure UAc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | preview=cur=-2000000001 | rows=B1,INIT | descriptions=none | entries=1 | next=2 | preview next=-2000000000 | name after=cur=2' then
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
        Cell := 'UA';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// UB: the insert stretch of the earlier test ends at an asserterror rollback, not at a Commit().
// UBa: the helper takes a number and inserts an entry, Record insert B1, asserterror of a call that writes a row and ends with Error(''), Record insert B2; passes.
// UBb: Record insert C1, then fails.
// UBc: reads the sequences and the tables and asserts them.
codeunit 76498 "LT SQM UB"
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
    procedure UBa_InsertsAndPasses()
    begin
        Initialize();
        Seq.InsertEntry(Name(), Cell);
        Access.InsertRow('B1');
        asserterror Access.PreviewInline('');
        Access.InsertRow('B2');
    end;

    [Test]
    procedure UBb_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('C1');
        Error('UBb fails on purpose');
    end;

    [Test]
    procedure UBc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=missing | preview=missing | rows=B2,INIT | descriptions=none | entries=none | next=missing | preview next=missing | name after=missing' then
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
        Cell := 'UB';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// UC: the sequence made and committed by the earlier test is restarted by a later test, then a test fails.
// UCa: the helper takes a number and inserts an entry, Record insert B1, a temporary Record, session builtins, a Query read, RecordRef calls, Commit(), Record insert B2; passes.
// UCb: an entry 10 written without the sequence, the helper takes the next number (the sequence is behind the table, so the helper restarts it and its preview sequence), Record insert C1, Commit(), Record insert C2; passes.
// UCc: Record insert D1, then fails.
// UCd: reads the sequences and the tables and asserts them.
codeunit 76499 "LT SQM UC"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
        PageRead: Codeunit "LT SQM TestPage Read";
        IsInitialized: Boolean;
        Token: Text;
        Restart: Text;
        Cell: Code[10];

    [Test]
    procedure UCa_InsertsAndPasses()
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
    procedure UCb_RestartsAndPasses()
    begin
        Initialize();
        Access.InsertDirectEntry(10, Cell);
        Seq.InsertEntry(Name(), Cell);
        Restart := Seq.LastCreate();
        Access.InsertRow('C1');
        Commit();
        Access.InsertRow('C2');
    end;

    [Test]
    procedure UCc_FailsOnPurpose()
    begin
        Initialize();
        Access.InsertRow('D1');
        Error('UCc fails on purpose');
    end;

    [Test]
    procedure UCd_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | preview=' + Seq.State(Seq.PreviewName(Name()));
        Actual += ' | b made=' + Restart;
        Actual += ' | rows=' + Access.Rows() + ' | descriptions=' + PageRead.Descriptions() + ' | entries=' + Seq.Entries();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | preview next=' + Seq.NextAbs(Seq.PreviewName(Name()));
        Actual += ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=11 | preview=cur=-2000000001 | b made=restart | rows=B1,B2,C1,C2,INIT | descriptions=none | entries=1,10,11 | next=12 | preview next=-2000000000 | name after=cur=12' then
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
        Cell := 'UC';
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Access.DeleteAllRows();
        Access.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}
