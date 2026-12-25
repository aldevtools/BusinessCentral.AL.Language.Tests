namespace ALLanguage.IsolationProbe;

// Probe: a number sequence after a failed test when an earlier Commit() of the codeunit sits between the sequence calls and
// the failure, in the shapes of a partner test codeunit (AL Runner issue 10125, group E: rollback after a Commit()).
// Extends SqEarlierCommit.al, SqCalledCommit.al and SqMixedAccess.al, whose failed test raises Error() or runs a guarded
// Codeunit.Run itself. Shapes only; no Microsoft code.
//
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: NumberSequence.Insert / Next / Restart / Exists / Current after a test that fails, Commit(), asserterror,
// Codeunit.Run with and without a return value, a table OnInsert trigger, an event subscriber, a Message handler,
// [ErrorBehavior(Collect)], TestIsolation = Codeunit.
// Each cell is one test codeunit with three tests: a (passes) makes the sequence, takes a number, writes the row A1 and
// commits (NL: restarts it before the commit); b fails on purpose, in the way the title of the cell says; c reads the
// sequence and the rows in the same codeunit and asserts them (no SingleInstance log, AL Runner issue 8520). The sequence
// name carries a token made once per codeunit run, in Initialize.
// Readings of test c: name = state of the sequence ('missing' or cur=<Current>), name2 = the second sequence of NG, NH and
// NJ, rows = the keys of "LT SQN Row", next = what Next returns then, name after = the state after that Next.
// Measured on: BC 27.5, 28.5 and 29.0 (each on the Linux container setup of the corpus CI, run locally because this app
// has no Linux CI job), runner 130450 (Microsoft's Test Runner - Isol. Codeunit): the same readings, and the same
// failure text of test b, on every version.
//
// What BC did:
// - NA to NF: after a Commit() in b (Record insert B1, Commit(), a number taken), the failure of b leaves the sequence
//   and the number b took (cur=2: a took 1) and the row B1; the row of a (A1) stays. The way b fails makes no
//   difference: an unguarded Codeunit.Run whose OnRun inserts a row and raises (NA, the row RUN is gone), a table
//   OnInsert trigger that raises (NB), an event subscriber that raises (NC), a Message handler that raises (ND), a
//   Message handler that is not executed, so that the test fails after its body with "The following UI handlers were
//   not executed" (NE), a procedure with ErrorBehavior(Collect) whose collected error surfaces at its end (NF).
//   Next after the failed test returns 3.
// - NG, NH: a second sequence that b makes before its Commit() is kept (NG: cur=1); one that b makes after its Commit()
//   is gone (NH: missing). The first sequence is kept in both; the row B2 written after the Commit() is gone.
// - NI: Commit(), a number, an asserterror that catches an error, then a failure: B1 and the sequence with its number
//   are kept, the rows written after the Commit() (B2 before the asserterror, B3 after it) are gone.
// - NJ: a second sequence made in b before an asserterror and kept by b's Commit() after it: cur=1, kept; the first
//   sequence has the number b took after the Commit().
// - NK: a Restart to 50 after the Commit() of b, then a number: kept (cur=50).
// - NL: a Restart to 20 in a passing test before its Commit(), a later test takes a number and fails with no Commit()
//   of its own: the restart is kept, the number b took is kept (cur=20), the row B1 of b is gone.
// - NM: a guarded Codeunit.Run (return value used) that returns normally, after the Commit(), then the failure of b:
//   its row RUN is kept (the run commits), B1 and the sequence with its number are kept.
// - NN: a guarded Codeunit.Run (return value used) that raises, after the Commit(): its row RUN is gone, the rest is as
//   in NA.
// - NO: the Commit() three procedures down: as NA.

table 80208 "LT SQN Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Raise; Boolean) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        if Raise then
            Error('trigger raises');
    end;
}

codeunit 80209 "LT SQN Np Seq"
{
    procedure Create(Name: Text)
    begin
        NumberSequence.Insert(Name, 1, 1);
    end;

    procedure Take(Name: Text)
    begin
        if NumberSequence.Next(Name) = 0 then;
    end;

    procedure Restart(Name: Text; NewValue: BigInteger)
    begin
        NumberSequence.Restart(Name, NewValue);
    end;

    // 'missing', or 'cur=<Current>'.
    procedure State(Name: Text): Text
    begin
        if NumberSequence.Exists(Name) then
            exit('cur=' + Format(NumberSequence.Current(Name)));
        exit('missing');
    end;

    // 'missing', or what Next returns.
    procedure NextAbs(Name: Text): Text
    begin
        if NumberSequence.Exists(Name) then
            exit(Format(NumberSequence.Next(Name)));
        exit('missing');
    end;
}

codeunit 80210 "LT SQN Help"
{
    procedure InsertRow(RowKey: Code[30])
    var
        Row: Record "LT SQN Row";
    begin
        Row."Key" := RowKey;
        Row.Insert();
    end;

    procedure InsertTriggerRow(RaiseInTrigger: Boolean)
    var
        Row: Record "LT SQN Row";
    begin
        Row."Key" := 'TRIG';
        Row.Raise := RaiseInTrigger;
        Row.Insert(true);
    end;

    // The keys in key order, comma-separated, or 'none'.
    procedure Rows(): Text
    var
        Row: Record "LT SQN Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Row."Key";
            until Row.Next() = 0;
        if Result = '' then
            exit('none');
        exit(Result);
    end;

    procedure DeleteAllRows()
    var
        Row: Record "LT SQN Row";
    begin
        Row.DeleteAll();
    end;

    // A number, then a Commit() three procedures down.
    procedure CommitDeep(Name: Text)
    var
        Seq: Codeunit "LT SQN Np Seq";
    begin
        Seq.Take(Name);
        Level2();
    end;

    local procedure Level2()
    begin
        Level3();
    end;

    local procedure Level3()
    begin
        Commit();
    end;
}

// Inserts a row RUN, raises.
codeunit 80211 "LT SQN Raiser"
{
    trigger OnRun()
    var
        Help: Codeunit "LT SQN Help";
    begin
        Help.InsertRow('RUN');
        Error('run raises');
    end;
}

// Returns normally.
codeunit 80212 "LT SQN Passer"
{
    trigger OnRun()
    var
        Help: Codeunit "LT SQN Help";
    begin
        Help.InsertRow('RUN');
    end;
}

codeunit 80213 "LT SQN Events"
{
    procedure Ping()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}

codeunit 80214 "LT SQN Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SQN Events", 'OnPing', '', false, false)]
    local procedure RaiseOnPing()
    begin
        Error('subscriber raises');
    end;
}

// NA: the failed test ends in an unguarded Codeunit.Run whose OnRun raises, after a Commit().
// NAa: makes the sequence, takes a number, Record insert A1, Commit(); passes.
// NAb: Record insert B1, Commit(), takes a number, Codeunit.Run of a codeunit that inserts a row RUN and raises; fails.
// NAc: reads the sequences and the rows and asserts them.
codeunit 80218 "LT SQN NA"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NAa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NAb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
        Raiser.Run();
    end;

    [Test]
    procedure NAc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE NA: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNA' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNA' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NB: the failed test ends in a table OnInsert trigger that raises, after a Commit().
// NBa: as NA.
// NBb: Record insert B1, Commit(), takes a number, inserts a row whose OnInsert raises; fails.
// NBc: reads the sequences and the rows and asserts them.
codeunit 80219 "LT SQN NB"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NBa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NBb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
        Help.InsertTriggerRow(true);
    end;

    [Test]
    procedure NBc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE NB: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNB' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNB' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NC: the failed test ends in an event subscriber that raises, after a Commit().
// NCa: as NA.
// NCb: Record insert B1, Commit(), takes a number, raises an event whose subscriber raises; fails.
// NCc: reads the sequences and the rows and asserts them.
codeunit 80220 "LT SQN NC"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NCa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NCb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
        Events.Ping();
    end;

    [Test]
    procedure NCc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE NC: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNC' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNC' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// ND: the failed test ends in a Message handler that raises, after a Commit().
// NDa: as NA.
// NDb: Record insert B1, Commit(), takes a number, Message(); its handler raises; fails.
// NDc: reads the sequences and the rows and asserts them.
codeunit 80221 "LT SQN ND"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NDa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgRaises')]
    procedure NDb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
        Message('shown');
    end;

    [MessageHandler]
    procedure MsgRaises(Msg: Text[1024])
    begin
        Error('handler raises');
    end;

    [Test]
    procedure NDc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE ND: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNND' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBND' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NE: the failed test fails because its Message handler is not executed, after a Commit().
// NEa: as NA.
// NEb: Record insert B1, Commit(), takes a number, no Message(); the handler is not executed, so the test fails after its body.
// NEc: reads the sequences and the rows and asserts them.
codeunit 80222 "LT SQN NE"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NEa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgQuiet')]
    procedure NEb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
    end;

    [MessageHandler]
    procedure MsgQuiet(Msg: Text[1024])
    begin
    end;

    [Test]
    procedure NEc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE NE: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNE' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNE' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NF: the failed test ends in a procedure with ErrorBehavior Collect that collects an error, after a Commit().
// NFa: as NA.
// NFb: Record insert B1, Commit(), takes a number, a procedure with ErrorBehavior(Collect) raises an ErrorInfo error that surfaces at its end; fails.
// NFc: reads the sequences and the rows and asserts them.
codeunit 80223 "LT SQN NF"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NFa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NFb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
        Collecting();
    end;

    [Test]
    procedure NFc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE NF: %1', Actual);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure Collecting()
    begin
        Error(ErrorInfo.Create('collected error'));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNF' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNF' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NG: a sequence made by the failed test before its Commit(), then the test fails.
// NGa: as NA.
// NGb: makes a second sequence and takes a number, Record insert B1, Commit(), Record insert B2, fails.
// NGc: reads the sequences and the rows and asserts them.
codeunit 80224 "LT SQN NG"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NGa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NGb_FailsOnPurpose()
    begin
        Initialize();
        Seq.Create(Name2());
        Seq.Take(Name2());
        Help.InsertRow('B1');
        Commit();
        Help.InsertRow('B2');
        Error('NG fails on purpose');
    end;

    [Test]
    procedure NGc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | name2=' + Seq.State(Name2()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | name2=cur=1 | rows=A1,B1,INIT | next=2 | name after=cur=2' then
            Error('OBSERVE NG: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNG' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNG' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NH: a sequence made by the failed test after its Commit(), then the test fails.
// NHa: as NA.
// NHb: Record insert B1, Commit(), makes a second sequence and takes a number, Record insert B2, fails.
// NHc: reads the sequences and the rows and asserts them.
codeunit 80225 "LT SQN NH"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NHa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NHb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Create(Name2());
        Seq.Take(Name2());
        Help.InsertRow('B2');
        Error('NH fails on purpose');
    end;

    [Test]
    procedure NHc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | name2=' + Seq.State(Name2()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=1 | name2=missing | rows=A1,B1,INIT | next=2 | name after=cur=2' then
            Error('OBSERVE NH: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNH' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNH' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NI: the failed test: Commit(), then an asserterror that undoes a row, then a failure.
// NIa: as NA.
// NIb: Record insert B1, Commit(), takes a number, Record insert B2, asserterror Error, Record insert B3, fails.
// NIc: reads the sequences and the rows and asserts them.
codeunit 80226 "LT SQN NI"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NIa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NIb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
        Help.InsertRow('B2');
        asserterror Error('inner');
        Help.InsertRow('B3');
        Error('NI fails on purpose');
    end;

    [Test]
    procedure NIc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE NI: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNI' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNI' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NJ: the failed test: a new sequence in an asserterror before its Commit(), then a failure.
// NJa: as NA.
// NJb: makes a second sequence and takes a number, asserterror Error, Record insert B1, Commit(), takes a number, fails.
// NJc: reads the sequences and the rows and asserts them.
codeunit 80227 "LT SQN NJ"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NJa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NJb_FailsOnPurpose()
    begin
        Initialize();
        Seq.Create(Name2());
        Seq.Take(Name2());
        asserterror Error('inner');
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
        Error('NJ fails on purpose');
    end;

    [Test]
    procedure NJc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | name2=' + Seq.State(Name2()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | name2=cur=1 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE NJ: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNJ' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNJ' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NK: the failed test: a Restart after its Commit(), then a failure.
// NKa: as NA.
// NKb: Record insert B1, Commit(), Restart to 50, takes a number, fails.
// NKc: reads the sequences and the rows and asserts them.
codeunit 80228 "LT SQN NK"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NKa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NKb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Restart(Name(), 50);
        Seq.Take(Name());
        Error('NK fails on purpose');
    end;

    [Test]
    procedure NKc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=50 | rows=A1,B1,INIT | next=51 | name after=cur=51' then
            Error('OBSERVE NK: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNK' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNK' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NL: an earlier passing test restarts the sequence before its Commit(), then a later test fails.
// NLa: makes the sequence, takes a number, Restart to 20, Record insert A1, Commit(); passes.
// NLb: Record insert B1, takes a number, fails (no Commit() of its own).
// NLc: reads the sequences and the rows and asserts them.
codeunit 80229 "LT SQN NL"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NLa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Seq.Restart(Name(), 20);
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NLb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Seq.Take(Name());
        Error('NL fails on purpose');
    end;

    [Test]
    procedure NLc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=20 | rows=A1,INIT | next=21 | name after=cur=21' then
            Error('OBSERVE NL: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNL' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNL' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NM: the failed test: a guarded Codeunit.Run with a return value that passes, after a Commit(), then a failure.
// NMa: as NA.
// NMb: Record insert B1, Commit(), takes a number, Codeunit.Run (return value used) of a codeunit that inserts a row RUN and returns normally, fails.
// NMc: reads the sequences and the rows and asserts them.
codeunit 80230 "LT SQN NM"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NMa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NMb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
        if Passer.Run() then;
        Error('NM fails on purpose');
    end;

    [Test]
    procedure NMc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT,RUN | next=3 | name after=cur=3' then
            Error('OBSERVE NM: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNM' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNM' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NN: the failed test: a guarded Codeunit.Run with a return value that raises, after a Commit(), then a failure.
// NNa: as NA.
// NNb: Record insert B1, Commit(), takes a number, Codeunit.Run (return value used) of a codeunit that inserts a row RUN and raises, fails.
// NNc: reads the sequences and the rows and asserts them.
codeunit 80231 "LT SQN NN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NNa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NNb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Commit();
        Seq.Take(Name());
        if not Raiser.Run() then;
        Error('NN fails on purpose');
    end;

    [Test]
    procedure NNc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE NN: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNN' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNN' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}

// NO: the failed test: a Commit() in a procedure nested three deep, then a failure.
// NOa: as NA.
// NOb: Record insert B1, a Commit() three procedures deep after taking a number, Record insert B2, fails.
// NOc: reads the sequences and the rows and asserts them.
codeunit 80232 "LT SQN NO"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQN Np Seq";
        Help: Codeunit "LT SQN Help";
        Raiser: Codeunit "LT SQN Raiser";
        Passer: Codeunit "LT SQN Passer";
        Events: Codeunit "LT SQN Events";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure NOa_Passes()
    begin
        Initialize();
        Seq.Create(Name());
        Seq.Take(Name());
        Help.InsertRow('A1');
        Commit();
    end;

    [Test]
    procedure NOb_FailsOnPurpose()
    begin
        Initialize();
        Help.InsertRow('B1');
        Help.CommitDeep(Name());
        Help.InsertRow('B2');
        Error('NO fails on purpose');
    end;

    [Test]
    procedure NOc_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Actual := 'initialized=' + Format(IsInitialized);
        Initialize();
        Actual += ' | name=' + Seq.State(Name()) + ' | rows=' + Help.Rows();
        Actual += ' | next=' + Seq.NextAbs(Name()) + ' | name after=' + Seq.State(Name());
        if Actual <> 'initialized=Yes | name=cur=2 | rows=A1,B1,INIT | next=3 | name after=cur=3' then
            Error('OBSERVE NO: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQNNO' + Token);
    end;

    local procedure Name2(): Text
    begin
        exit('LTSQNBNO' + Token);
    end;

    // The first call deletes the rows of earlier cells, writes the INIT row and commits; later calls do nothing.
    // Token: a number sequence outlives the app and the run, so the name carries a token made once per codeunit run.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        Help.DeleteAllRows();
        Help.InsertRow('INIT');
        IsInitialized := true;
        Commit();
    end;
}
