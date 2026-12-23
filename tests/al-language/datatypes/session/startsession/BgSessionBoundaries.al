// Probe: transaction boundaries for AL Runner issue 10993 (background session that commits and then raises)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope
// Fixtures used: self-contained tables 69625, 69626; codeunits 69633 (session worker), 69634 (tests); Probe Observer (69160)
//
// A background session (Session.StartSession without Timeout) whose run raises. The measured base is BgSessionRollback.al in this
// folder (BR03-BR06, BC 28.5, 29.0): a failed session's writes since its last Commit are rolled back and what it committed stays.
// The cells here are the shapes BR03-BR06 do not cover:
//   S01-S04 a write, the Commit, the Error in a helper, and all three two helper levels down.
//   S05-S06 2 and 5 inserts, then Error. S07-S09 the one Commit before, between and after the inserts.
//   S10-S11 an insert whose OnInsert inserts into the same table, into a second table. S12 a literal Error in OnInsert.
//   S13-S17 contrasts: two write kinds (insert, Commit, Modify), an Error with a Label text, a duplicate-key Insert of a row the starter
//      committed (platform error), Modify then Commit, two Commits.
//   S18-S20 controls for S10, S11 and S13 (review of pull request 2405): the same write is committed and must stay, so a rolled-back
//      write in S10, S11 and S13 cannot be a write that never ran. S18 the same-table trigger write of S10, S19 the second-table trigger
//      write of S11, each then Commit, a plain insert C, Error. S20 the Get and Modify of S13 at the same place (after a first Commit),
//      then a second Commit, an insert B, Error; it adds to S13 only that second Commit and insert B. S20 is chosen over a NumberSequence
//      number after the Modify (as in S05-S07) because the number would only show that the worker got past the Modify, while S20
//      shows that the Modify wrote the row, in the row itself.
// Control of S05-S07 (every row absent, so the rows alone cannot tell a rolled-back session from one that never wrote): the worker
//   takes a NumberSequence number just before its final Error; the starter takes the next one after the session. A number taken in a
//   rolled-back transaction stays taken (datatypes/numbersequence/data-type/TestNumberSequenceRuntimeContracts.al:56-71, asserterror in the test session);
//   for a background session the first CI of pull request 2405 read 2 on BC 28.5 and 29.0, measured before this follow-up, which the
//   line now asserts. The NumberSequence call is not a table write, so the measured transaction shape stays as it was.
// Harness and version handling copied from BgSessionRollback.al: StartSession inside a test needs TestIsolation = Disabled. On BC 28 and
// later the session starts and ends; on BC 27 "Test Runner - Isol. Codeunit" (130450) refuses it with TestStartSessionNotAllowed,
// pinned by RQ_D03's #else branch (testing/requiredtestisolation/RqIsolationModes.al) and asserted as in BgSessionRollback.al:302. On BC 28 and
// later the harness lines are asserted as in BgSessionRollback.al:292 and the rows as BC 28.5 and 29.0 gave them, the same on both
// (measured before this follow-up, cited in pull request 2405): the writes up to the session's last Commit stay and the writes after it
// are rolled back, whatever the error source (literal, helper, Label, OnInsert, duplicate key), wherever the write, Commit or Error runs
// (helpers, two levels down), for 1, 2 and 5 rows, for trigger writes to the same or a second table, and for Modify as for Insert. A
// Commit with nothing after it keeps everything (S09); with two Commits both committed parts stay (S17).
// S18-S20 are MEASURED in run 50664278552, the same on BC 27.5 (the refusal) and, as predicted, on 28.5 and 29.0: their Expect lines follow from S09 (a Commit keeps what came before it) and S08 (the insert after
// the last Commit is rolled back): S18 S18-B and S18-B-T stay, S18-C is rolled back; S19 S19-B and its "TxB Ses Side" row stay, S19-C is
// rolled back; S20 S20-A stays, S20-M has the value SESSION, S20-B is rolled back. BC 27 asserts the refusal, as every cell.
// BC versions: 27.5, 28.5, 29.0

// local object: the rows the background session writes. OnInsert (Insert(true)) by Value: 'SAME' inserts the row Key + '-T' in this
// table, 'SIDE' inserts Key into "TxB Ses Side", 'RAISE' raises.
table 69625 "TxB Ses Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Value; Text[30]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Row: Record "TxB Ses Row";
        Side: Record "TxB Ses Side";
    begin
        case Value of
            'SAME':
                begin
                    Row."Key" := CopyStr("Key" + '-T', 1, MaxStrLen(Row."Key"));
                    Row.Value := 'TRIGGER';
                    Row.Insert();
                end;
            'SIDE':
                begin
                    Side."Key" := "Key";
                    Side.Insert();
                end;
            'RAISE':
                Error('txb session trigger refuses the insert');
        end;
    end;
}

// local object: the second table the OnInsert of "TxB Ses Row" writes.
table 69626 "TxB Ses Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// local object: runs in the background session; the record's Key names the scenario. Row keys start with the scenario key.
codeunit 69633 "TxB Ses Worker"
{
    TableNo = "TxB Ses Row";

    var
        FailLbl: Label 'txb session fails from a label';

    trigger OnRun()
    var
        i: Integer;
    begin
        case Rec."Key" of
            'S01':
                begin
                    PutHere('S01-A');
                    Commit();
                    Put('S01-B');
                    Error('txb session fails');
                end;
            'S02':
                begin
                    Put('S02-A');
                    CommitHere();
                    Put('S02-B');
                    Error('txb session fails');
                end;
            'S03':
                begin
                    Put('S03-A');
                    Commit();
                    Put('S03-B');
                    FailHere();
                end;
            'S04':
                begin
                    PutTwoDown('S04-A');
                    CommitTwoDown();
                    PutTwoDown('S04-B');
                    FailTwoDown();
                end;
            'S05':
                begin
                    Put('S05-1');
                    Put('S05-2');
                    TakeControl(Rec."Key");
                    Error('txb session fails');
                end;
            'S06':
                begin
                    for i := 1 to 5 do
                        Put('S06-' + Format(i));
                    TakeControl(Rec."Key");
                    Error('txb session fails');
                end;
            'S07':
                begin
                    Commit();
                    Put('S07-A');
                    Put('S07-B');
                    TakeControl(Rec."Key");
                    Error('txb session fails');
                end;
            'S08':
                begin
                    Put('S08-A1');
                    Put('S08-A2');
                    Commit();
                    Put('S08-B1');
                    Put('S08-B2');
                    Error('txb session fails');
                end;
            'S09':
                begin
                    Put('S09-A');
                    Put('S09-B');
                    Commit();
                    Error('txb session fails');
                end;
            'S10':
                begin
                    Put('S10-A');
                    Commit();
                    PutTrig('S10-B', 'SAME');
                    Error('txb session fails');
                end;
            'S11':
                begin
                    Put('S11-A');
                    Commit();
                    PutTrig('S11-B', 'SIDE');
                    Error('txb session fails');
                end;
            'S12':
                begin
                    Put('S12-A');
                    Commit();
                    PutTrig('S12-B', 'RAISE');
                end;
            'S13':
                begin
                    Put('S13-A');
                    Commit();
                    SetValue('S13-M');
                    Error('txb session fails');
                end;
            'S14':
                begin
                    Put('S14-A');
                    Commit();
                    Put('S14-B');
                    Error(FailLbl);
                end;
            'S15':
                begin
                    Put('S15-A');
                    Commit();
                    Put('S15-B');
                    Put('S15-D');
                end;
            'S16':
                begin
                    SetValue('S16-M');
                    Commit();
                    Put('S16-B');
                    Error('txb session fails');
                end;
            'S17':
                begin
                    Put('S17-A');
                    Commit();
                    Put('S17-B');
                    Commit();
                    Put('S17-C');
                    Error('txb session fails');
                end;
            'S18':
                begin
                    PutTrig('S18-B', 'SAME');
                    Commit();
                    Put('S18-C');
                    Error('txb session fails');
                end;
            'S19':
                begin
                    PutTrig('S19-B', 'SIDE');
                    Commit();
                    Put('S19-C');
                    Error('txb session fails');
                end;
            'S20':
                begin
                    Put('S20-A');
                    Commit();
                    SetValue('S20-M');
                    Commit();
                    Put('S20-B');
                    Error('txb session fails');
                end;
            else
                Error('unknown scenario %1', Rec."Key");
        end;
    end;

    local procedure Put(RowKey: Code[30])
    var
        Row: Record "TxB Ses Row";
    begin
        Row."Key" := RowKey;
        Row.Value := 'SESSION';
        Row.Insert();
    end;

    local procedure PutTrig(RowKey: Code[30]; Value: Text[30])
    var
        Row: Record "TxB Ses Row";
    begin
        Row."Key" := RowKey;
        Row.Value := Value;
        Row.Insert(true);
    end;

    local procedure SetValue(RowKey: Code[30])
    var
        Row: Record "TxB Ses Row";
    begin
        Row.Get(RowKey);
        Row.Value := 'SESSION';
        Row.Modify();
    end;

    // The control of S05-S07: a NumberSequence number taken just before the final Error. A number taken in a transaction that is
    // rolled back stays taken (datatypes/numbersequence/data-type/TestNumberSequenceRuntimeContracts.al:56-71).
    local procedure TakeControl(Scenario: Code[30])
    var
        Taken: BigInteger;
    begin
        Taken := NumberSequence.Next('TXB-' + Scenario);
    end;

    local procedure PutHere(RowKey: Code[30])
    begin
        Put(RowKey);
    end;

    local procedure PutTwoDown(RowKey: Code[30])
    begin
        PutHere(RowKey);
    end;

    local procedure CommitHere()
    begin
        Commit();
    end;

    local procedure CommitTwoDown()
    begin
        CommitHere();
    end;

    local procedure FailHere()
    begin
        Error('txb session helper fails');
    end;

    local procedure FailTwoDown()
    begin
        FailHere();
    end;
}

codeunit 69634 "TxB Session Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure Session_StartSession_InsertInHelperCommitThenError_CommittedRowStays()
    // CLAIM: On BC 28 and later: (S01) The session inserts A in a helper, commits, inserts B and raises: A stays, B is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S01', 'S01-A|S01-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S01-A', 'Yes');
        Observer.Expect('S01-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_CommitInHelperThenError_CommittedRowStays()
    // CLAIM: On BC 28 and later: (S02) The session inserts A, commits in a helper, inserts B and raises: A stays, B is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S02', 'S02-A|S02-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S02-A', 'Yes');
        Observer.Expect('S02-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_ErrorInHelperAfterCommit_CommittedRowStays()
    // CLAIM: On BC 28 and later: (S03) The session inserts A, commits, inserts B and raises in a helper: A stays, B is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S03', 'S03-A|S03-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S03-A', 'Yes');
        Observer.Expect('S03-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_WriteCommitErrorTwoHelpersDown_CommittedRowStays()
    // CLAIM: On BC 28 and later: (S04) The insert, the Commit and the Error each run two helper levels down: A stays, B is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S04', 'S04-A|S04-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S04-A', 'Yes');
        Observer.Expect('S04-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_TwoInsertsThenError_NoRowStays()
    // CLAIM: On BC 28 and later: (S05) The session inserts two rows and raises: neither row stays; the control shows the session reached its Error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        PrepareControl('TXB-S05');
        StartAndObserve('S05', 'S05-1|S05-2', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S05-1', 'No');
        Observer.Expect('S05-2', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
#if BC28PLUS
        // Measured on BC 28.5 and 29.0 before this follow-up (pull request 2405): the worker's Next stayed taken, so the starter's is 2.
        Observer.Observe('control: Next after the session', ControlNext('TXB-S05'));
        Observer.Expect('control: Next after the session', '2');
        Observer.Verify();
#else
        RemoveControl('TXB-S05');
#endif
    end;

    [Test]
    procedure Session_StartSession_FiveInsertsThenError_NoRowStays()
    // CLAIM: On BC 28 and later: (S06) The session inserts five rows and raises: no row stays; the control shows the session reached its Error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        PrepareControl('TXB-S06');
        StartAndObserve('S06', 'S06-1|S06-2|S06-3|S06-4|S06-5', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S06-1', 'No');
        Observer.Expect('S06-2', 'No');
        Observer.Expect('S06-3', 'No');
        Observer.Expect('S06-4', 'No');
        Observer.Expect('S06-5', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
#if BC28PLUS
        // Measured on BC 28.5 and 29.0 before this follow-up (pull request 2405): the worker's Next stayed taken, so the starter's is 2.
        Observer.Observe('control: Next after the session', ControlNext('TXB-S06'));
        Observer.Expect('control: Next after the session', '2');
        Observer.Verify();
#else
        RemoveControl('TXB-S06');
#endif
    end;

    [Test]
    procedure Session_StartSession_CommitBeforeInsertsThenError_NoRowStays()
    // CLAIM: On BC 28 and later: (S07) The session commits, inserts two rows and raises: neither row stays; the control shows the session reached its Error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        PrepareControl('TXB-S07');
        StartAndObserve('S07', 'S07-A|S07-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S07-A', 'No');
        Observer.Expect('S07-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
#if BC28PLUS
        // Measured on BC 28.5 and 29.0 before this follow-up (pull request 2405): the worker's Next stayed taken, so the starter's is 2.
        Observer.Observe('control: Next after the session', ControlNext('TXB-S07'));
        Observer.Expect('control: Next after the session', '2');
        Observer.Verify();
#else
        RemoveControl('TXB-S07');
#endif
    end;

    [Test]
    procedure Session_StartSession_CommitBetweenInsertsThenError_RowsBeforeCommitStay()
    // CLAIM: On BC 28 and later: (S08) Two inserts, Commit, two inserts, Error: the two rows before the Commit stay, the two after it are rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S08', 'S08-A1|S08-A2|S08-B1|S08-B2', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S08-A1', 'Yes');
        Observer.Expect('S08-A2', 'Yes');
        Observer.Expect('S08-B1', 'No');
        Observer.Expect('S08-B2', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_CommitAfterInsertsThenError_AllRowsStay()
    // CLAIM: On BC 28 and later: (S09) Two inserts, Commit, Error: both rows stay.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S09', 'S09-A|S09-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S09-A', 'Yes');
        Observer.Expect('S09-B', 'Yes');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_TriggerInsertSameTableAfterCommit_TriggerRowsRolledBack()
    // CLAIM: On BC 28 and later: (S10) A, Commit, an insert whose OnInsert inserts a second row in the same table, Error: A stays, both trigger-path rows are rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S10', 'S10-A|S10-B|S10-B-T', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S10-A', 'Yes');
        Observer.Expect('S10-B', 'No');
        Observer.Expect('S10-B-T', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_TriggerInsertSecondTableAfterCommit_TriggerRowsRolledBack()
    // CLAIM: On BC 28 and later: (S11) A, Commit, an insert whose OnInsert inserts into a second table, Error: A stays, the row and the second-table row are rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S11', 'S11-A|S11-B', '', 'S11-B', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S11-A', 'Yes');
        Observer.Expect('S11-B', 'No');
        Observer.Expect('S11-B side', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_ErrorInOnInsertAfterCommit_CommittedRowStays()
    // CLAIM: On BC 28 and later: (S12) A, Commit, an insert whose OnInsert raises: A stays, the insert is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S12', 'S12-A|S12-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S12-A', 'Yes');
        Observer.Expect('S12-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_ModifyAfterCommitThenError_ModifyRolledBack()
    // CLAIM: On BC 28 and later: (S13) Insert A, Commit, modify a starter-committed row, Error: A stays, the row keeps the starter's value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S13', 'S13-A', 'S13-M', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S13-A', 'Yes');
        Observer.Expect('S13-M value', 'STARTER');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_LabelErrorAfterCommit_CommittedRowStays()
    // CLAIM: On BC 28 and later: (S14) A, Commit, B, Error with a Label text: A stays, B is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S14', 'S14-A|S14-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S14-A', 'Yes');
        Observer.Expect('S14-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_DuplicateKeyAfterCommit_CommittedRowStays()
    // CLAIM: On BC 28 and later: (S15) A, Commit, B, then an Insert of a starter-committed key: A stays, B is rolled back, the starter's row keeps its value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S15', 'S15-A|S15-B', 'S15-D', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S15-A', 'Yes');
        Observer.Expect('S15-B', 'No');
        Observer.Expect('S15-D value', 'STARTER');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_ModifyCommitThenError_ModifyStays()
    // CLAIM: On BC 28 and later: (S16) Modify a starter-committed row, Commit, insert B, Error: the modification stays, B is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S16', 'S16-B', 'S16-M', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S16-B', 'No');
        Observer.Expect('S16-M value', 'SESSION');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_TwoCommitsThenError_BothCommittedRowsStay()
    // CLAIM: On BC 28 and later: (S17) A, Commit, B, Commit, C, Error: A and B stay, C is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S17', 'S17-A|S17-B|S17-C', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S17-A', 'Yes');
        Observer.Expect('S17-B', 'Yes');
        Observer.Expect('S17-C', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_TriggerInsertSameTableThenCommit_TriggerRowsStay()
    // CLAIM: On BC 28 and later: (S18, control of S10) An insert whose OnInsert inserts a second row in the same table, Commit, insert C, Error: both trigger-path rows stay, C is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S18', 'S18-B|S18-B-T|S18-C', '', '', Observer);
#if BC28PLUS
        // Measured in run 50664278552: S09 (a Commit keeps what came before it) and S08 (an insert after the last Commit is rolled back).
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S18-B', 'Yes');
        Observer.Expect('S18-B-T', 'Yes');
        Observer.Expect('S18-C', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_TriggerInsertSecondTableThenCommit_TriggerRowsStay()
    // CLAIM: On BC 28 and later: (S19, control of S11) An insert whose OnInsert inserts into a second table, Commit, insert C, Error: the row and the second-table row stay, C is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S19', 'S19-B|S19-C', '', 'S19-B', Observer);
#if BC28PLUS
        // Measured in run 50664278552: as S18.
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S19-B', 'Yes');
        Observer.Expect('S19-C', 'No');
        Observer.Expect('S19-B side', 'Yes');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_ModifyAfterCommitThenCommitThenError_ModifyStays()
    // CLAIM: On BC 28 and later: (S20, control of S13) Insert A, Commit, modify a starter-committed row, Commit, insert B, Error: A stays, the row has the session's value, B is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S20', 'S20-A|S20-B', 'S20-M', '', Observer);
#if BC28PLUS
        // Measured in run 50664278552: S16 (a committed Modify stays) with the Modify after a first Commit, as in S13.
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S20-A', 'Yes');
        Observer.Expect('S20-B', 'No');
        Observer.Expect('S20-M value', 'SESSION');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    // Cleans the scenario's rows, seeds SeedKey (Value STARTER) when given, starts the worker and, when it started, observes
    // whether each row of Keys (separated by |) is there, the value of SeedKey and whether SideKey is in "TxB Ses Side".
    // The test asserts: BC 28 and later the harness lines and the readings, BC 27 the refusal of RQ_D03 (BgSessionRollback.al:302).
    local procedure StartAndObserve(Scenario: Code[30]; Keys: Text; SeedKey: Code[30]; SideKey: Code[30]; var Observer: Codeunit "Probe Observer")
    var
        RowKey: Text;
    begin
        Clean(Scenario, SeedKey);
        if StartAndWait(Scenario, Observer) then begin
            foreach RowKey in Keys.Split('|') do
                Observer.Observe(RowKey, Has(CopyStr(RowKey, 1, 30)));
            if SeedKey <> '' then
                Observer.Observe(SeedKey + ' value', ValueOf(SeedKey));
            if SideKey <> '' then
                Observer.Observe(SideKey + ' side', HasSide(SideKey));
        end;
    end;

    // Removes the scenario's rows of both tables, puts SeedKey back with the value STARTER when given, and commits, so the session
    // starts with no open write transaction in the starter.
    local procedure Clean(Scenario: Code[30]; SeedKey: Code[30])
    var
        Row: Record "TxB Ses Row";
        Side: Record "TxB Ses Side";
    begin
        Row.SetFilter("Key", Scenario + '*');
        Row.DeleteAll();
        Side.SetFilter("Key", Scenario + '*');
        Side.DeleteAll();
        if SeedKey <> '' then begin
            Row.Init();
            Row."Key" := SeedKey;
            Row.Value := 'STARTER';
            Row.Insert();
        end;
        Commit();
    end;

    // The control sequence of S05-S07: starts at 1, committed before the session starts.
    local procedure PrepareControl(Name: Text)
    begin
        RemoveControl(Name);
        NumberSequence.Insert(Name, 1, 1);
        Commit();
    end;

    // The next number after the session: 2 when the worker took 1 just before its Error, 1 when it never got there.
    local procedure ControlNext(Name: Text): Text
    var
        NextNo: BigInteger;
    begin
        if not NumberSequence.Exists(Name) then
            exit('<no sequence>');
        NextNo := NumberSequence.Next(Name);
        RemoveControl(Name);
        exit(Format(NextNo));
    end;

    local procedure RemoveControl(Name: Text)
    begin
        if NumberSequence.Exists(Name) then
            NumberSequence.Delete(Name);
        Commit();
    end;

    local procedure Has(RowKey: Code[30]): Text
    var
        Row: Record "TxB Ses Row";
    begin
        exit(Format(Row.Get(RowKey)));
    end;

    local procedure HasSide(RowKey: Code[30]): Text
    var
        Side: Record "TxB Ses Side";
    begin
        exit(Format(Side.Get(RowKey)));
    end;

    local procedure ValueOf(RowKey: Code[30]): Text
    var
        Row: Record "TxB Ses Row";
    begin
        if not Row.Get(RowKey) then
            exit('<no row>');
        exit(Row.Value);
    end;

    // As BgSessionRollback.al StartAndWait: starts "TxB Ses Worker" with the scenario key, waits up to 30 seconds for the session to
    // end and observes start_ok, start|text, start|code, session_id_positive and, when it started, session_ended.
    local procedure StartAndWait(Scenario: Code[30]; var Observer: Codeunit "Probe Observer"): Boolean
    var
        Row: Record "TxB Ses Row";
        SessionId: Integer;
        Started: Boolean;
        Tries: Integer;
    begin
        Row."Key" := Scenario;
        ClearLastError();
        Started := TryStart(SessionId, Row);
        Observer.Observe('start_ok', Format(Started));
        Observer.ObserveError('start');
        Observer.Observe('session_id_positive', Format(SessionId > 0));
        if not Started then
            exit(false);
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
        Observer.Observe('session_ended', Format(not Session.IsSessionActive(SessionId)));
        exit(true);
    end;

    [TryFunction]
    local procedure TryStart(var SessionId: Integer; var Row: Record "TxB Ses Row")
    begin
        Session.StartSession(SessionId, Codeunit::"TxB Ses Worker", CompanyName(), Row);
    end;

    // RQ_D03 (testing/requiredtestisolation/RqIsolationModes.al), as BgSessionRollback.al:292, BC 28+: the session starts and ends within the wait.
    local procedure ExpectStartedAndEnded(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('start|text', '');
        Observer.Expect('start|code', '');
        Observer.Expect('session_id_positive', 'Yes');
        Observer.Expect('session_ended', 'Yes');
    end;

    // RQ_D03's #else branch (testing/requiredtestisolation/RqIsolationModes.al), as BgSessionRollback.al:302: BC 27 under 130450 refuses StartSession.
    local procedure ExpectRefused(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'No');
        Observer.Expect('start|text', 'Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
        Observer.Expect('session_id_positive', 'No');
    end;
}
