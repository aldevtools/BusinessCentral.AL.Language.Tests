// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/optimize-sql-bulk-inserts
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 59277 to 59280, XMLport 59277, page 59277, codeunits 59277 and 59278
// local object: the cells need a table that nothing else reads or writes, because any access may send waiting rows
// Probe (AL Runner issue 10598): where the buffer of a failed Insert got its row version, and what ran while the rows waited. The shapes that corpus pull
//   requests 2275, 2285, 2293, 2314 to 2316 and 2325 (FailedInsertEdgeShapes.al) do not have.
// Each cell inserts S/10000 and A/10000, commits, and runs its steps. Then the key of the buffer is moved to T/10000, which exists, its guarded Insert fails,
//   its Body is set and Modify(true) runs without a Find. When T/10000 was sent in one insert batch with the later row T/20000 and was not modified since,
//   the Modify raises DB:RecordChanged; otherwise it writes (FailedInsertTargetNotLast.al).
// Rows are inserted with the statement Insert(), by one variable. T/10000 and T/20000 are inserted before the buffer's read, in the W cells after it. The steps and the answers:
//   C1  control: the buffer reads S/10000 by FindSet                                           raised
//   C2  control: as C1, without T/20000                                                        written
//   W1  the buffer itself inserted A/30000 in an earlier transaction                           raised
//   W2  the buffer read S/10000 and modified it                                                raised
//   W3  the buffer read S/10000 and renamed it to S/15000                                      raised
//   W4  the buffer read S/10000 and deleted it                                                 raised
//   W5  a RecordRef of the buffer modified S/10000, SetTable gives it back                     raised
//   R1  a RecordRef read S/10000, SetTable gives it to the buffer                              raised
//   R2  the buffer read S/10000 by GetBySystemId                                               raised
//   R3  SetTable of a RecordRef that read A/10000 over a buffer that read S/10000              raised
//   K1  the key is kept, a ModifyAll changed S/10000 since                                     raised
//   K2  the key is kept, S/10000 was deleted and inserted again with S/20000 after it          raised
//   Q1  SystemRowVersion of the inserted buffer is read between T/10000 and T/20000            written
//   Q2  the same through a FieldRef                                                            written
//   Q3  a Rename of the parent row rewrites T/10000 and T/20000                                raised
//   Q4  an XMLport import inserts A/20000 between T/10000 and T/20000                          raised
//   Q5  an XMLport import inserts A/20000 after T/10000, which has no T/20000                  raised
//   Q6  an XMLport import inserts T/10000 and T/20000                                          raised
//   Q7  a page inserts A/20000 after T/10000, which has no T/20000                             written
//   L1  a RecordRef with ReadIsolation UpdLock read the table                                  raised
//   L2  a RecordRef locked the table                                                           written
//   L3  a variable got ReadIsolation RepeatableRead, and again after a Commit                   raised
//   L4  a RecordRef with ReadIsolation UpdLock read the table, another locked the parent table  raised
//   L5  a temporary record of the table got ReadIsolation UpdLock                              raised
//   O1  all rows and the buffer are in the other company                                       raised
//   R4  without T/20000: the buffer got S/10000 by Get, GetTable and SetTable                  written
// The G cells insert S/10000, T/10000 and T/20000, read S/10000 by Get and go on as above, on two tables with code of their own. The trigger table
//   has an OnInsert and an OnModify that Commit when Act of the buffer says so; a subscriber that does nothing hears OnBeforeModifyEvent of
//   the event table, so that ModifyAll may write row by row there.
//   G1  trigger table: control                                                                 raised
//   G2  trigger table: ModifyAll(Body, value, true) over both T rows                           written
//   G3  trigger table: ModifyAll(Body, value) over both T rows                                 raised
//   G4  trigger table: OnInsert of the failed Insert commits                                   raised
//   G5  trigger table: OnModify of the Modify commits                                          raised
//   G6  event table: control                                                                   raised
//   G7  event table: ModifyAll(Body, value) over both T rows                                   written
// The last cells use the trigger table too, with other steps before the Modify:
//   G8  the rows are committed before the read; OnModify modifies T/10000                      raised
//   G9  the buffer modified S/10000 after the read; OnModify modifies T/10000                  written
//   G10 OnModify runs ModifyAll(Body, value) over T/10000                                      raised
//   X5  T/10000 is the last row; an Insert on T/5000 failed before the one on T/10000          written
//   X6  as X5, T/10000 was T/15000 and was renamed after the read, the result of the Modify is used written
//   X7  T/10000 is the last row; the Insert on it failed twice                                 written
// Readings: insert, modify|code and modify|text ('none' when it returned), stored (the Body of the row with the key of the buffer), read inside the asserterror when the
//   Modify returned and after its rollback when it raised.
// MEASURED in run 49805014959, the same on 27.5, 28.5 and 29.0: every cell, with the text of every Modify that raises. It is the text of FailedInsertTargetNotLast.al, but in G8
//   the long one that names the row. Q4 and Q5 were predicted written; BC raises, so an imported row goes into the batch of the rows that AL code inserted.
// C1 and C2 follow cells A3 and A1 of FailedInsertTargetNotLast.al, with three differences: (1) the modify step: here the buffer's Body is set,
//   there TransferFields runs; (2) here A/10000 is inserted and Commit() runs after the S and A rows, before the T rows; (3) here the key of the
//   variable that read the row is moved, there the row is first copied to a second variable (NewRow := Row). They stay as the controls of this
//   file's modify step, which every other cell uses; G1 and G6 are the same controls on the trigger table and the event table.
// No Initialize(), and no dependence on the test isolation: every helper empties its tables and commits before the cell's rows are written, and
//   empties them again at its end, so a cell that fails after a Commit leaves nothing the next cell reads.
// Names: FailedInsert_<cell>_<shape>. The cell code ties a test to its row in the table above, and each test's CLAIM line states the outcome
//   (raises or writes), so the names stay those of the cited run.
// BC versions: 27, 28, 29 by CI

table 59277 "REC FailOb Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Body; Text[30]) { }
        field(4; Parent; Code[10])
        {
            TableRelation = "REC FailOb Parent";
        }
    }

    keys
    {
        key(PK; Grp, "Line No.") { Clustered = true; }
    }
}

table 59278 "REC FailOb Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

xmlport 59277 "REC FailOb Import"
{
    // local object: it inserts into the table of this probe.
    Direction = Import;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "REC FailOb Row")
            {
                fieldelement(Grp; Row.Grp) { }
                fieldelement(LineNo; Row."Line No.") { }
            }
        }
    }
}

page 59277 "REC FailOb Card"
{
    // local object: it inserts into the table of this probe.
    PageType = Card;
    SourceTable = "REC FailOb Row";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            field(Grp; Rec.Grp) { ApplicationArea = All; }
            field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        }
    }
}

table 59279 "REC FailOb Trigger Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Body; Text[30]) { }
        field(4; Act; Text[10]) { }
    }

    keys
    {
        key(PK; Grp, "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        if Act = 'insert' then
            Commit();
    end;

    trigger OnModify()
    var
        Target: Record "REC FailOb Trigger Row";
    begin
        case Act of
            'modify':
                Commit();
            'target':
                begin
                    Target.Get(Grp, "Line No.");
                    Target.Body := 'trigger';
                    Target.Modify();
                end;
            'all':
                begin
                    Target.SetRange(Grp, Grp);
                    Target.SetRange("Line No.", "Line No.");
                    Target.ModifyAll(Body, 'trigger');
                end;
        end;
    end;
}

table 59280 "REC FailOb Event Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Body; Text[30]) { }
        field(4; Act; Text[10]) { }
    }

    keys
    {
        key(PK; Grp, "Line No.") { Clustered = true; }
    }
}

codeunit 59278 "REC FailOb Subscriber"
{
    // local object: it hears the event of a table of this probe.
    [EventSubscriber(ObjectType::Table, Database::"REC FailOb Event Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure HearModify(var Rec: Record "REC FailOb Event Row")
    begin
    end;
}

codeunit 59277 "REC FailOb Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Inserter: Record "REC FailOb Row";
        NoErrorTxt: Label 'REC_FAILED_NO_ERROR', Locked = true;
        SourceTok: Label 'S', Locked = true;
        TargetTok: Label 'T', Locked = true;
        AnyTok: Label 'A', Locked = true;
        OwnTok: Label 'own', Locked = true;

    [Test]
    procedure FailedInsert_C1_Control()
    // CLAIM: C1, control: the buffer reads S/10000 by FindSet: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'C1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_C2_ControlTargetLast()
    // CLAIM: C2, control: as C1, without T/20000: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'C2');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_W1_OwnInsert()
    // CLAIM: W1, the buffer itself inserted A/30000 in an earlier transaction: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'W1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_W2_OwnModify()
    // CLAIM: W2, the buffer read S/10000 and modified it: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'W2');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_W3_OwnRename()
    // CLAIM: W3, the buffer read S/10000 and renamed it to S/15000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'W3');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_W4_OwnDelete()
    // CLAIM: W4, the buffer read S/10000 and deleted it: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'W4');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_W5_OwnModifyByRecordRef()
    // CLAIM: W5, a RecordRef of the buffer modified S/10000, SetTable gives it back: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'W5');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_R1_ReadByRecordRef()
    // CLAIM: R1, a RecordRef read S/10000, SetTable gives it to the buffer: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'R1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_R2_GetBySystemId()
    // CLAIM: R2, the buffer read S/10000 by GetBySystemId: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'R2');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_R3_FieldsOfAnotherRow()
    // CLAIM: R3, setTable of a RecordRef that read A/10000 over a buffer that read S/10000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'R3');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_K1_KeyKept_ModifyAll()
    // CLAIM: K1, the key is kept, a ModifyAll changed S/10000 since: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'K1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'start');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_K2_KeyKept_DeletedAndInserted()
    // CLAIM: K2, the key is kept, S/10000 was deleted and inserted again with S/20000 after it: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'K2');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'start');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Q1_VersionReadBetween()
    // CLAIM: Q1, systemRowVersion of the inserted buffer is read between T/10000 and T/20000: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'Q1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Q2_VersionReadByFieldRefBetween()
    // CLAIM: Q2, the same through a FieldRef: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'Q2');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Q3_RenameOfRelatedRow()
    // CLAIM: Q3, a Rename of the parent row rewrites T/10000 and T/20000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'Q3');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Q4_XmlPortBetween()
    // CLAIM: Q4, an XMLport import inserts A/20000 between T/10000 and T/20000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'Q4');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Q5_XmlPortLast()
    // CLAIM: Q5, an XMLport import inserts A/20000 after T/10000, which has no T/20000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'Q5');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Q6_XmlPortInsertsTheTarget()
    // CLAIM: Q6, an XMLport import inserts T/10000 and T/20000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'Q6');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Q7_PageInsertLast()
    // CLAIM: Q7, a page inserts A/20000 after T/10000, which has no T/20000: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'Q7');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_L1_RecordRefLockingRead()
    // CLAIM: L1, a RecordRef with ReadIsolation UpdLock read the table: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'L1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_L2_RecordRefLockTable()
    // CLAIM: L2, a RecordRef locked the table: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'L2');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_L3_RepeatableReadAgain()
    // CLAIM: L3, a variable got ReadIsolation RepeatableRead, and again after a Commit: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'L3');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_L4_TwoLocks()
    // CLAIM: L4, a RecordRef with ReadIsolation UpdLock read the table, another locked the parent table: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'L4');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_L5_LockingTemporaryRecord()
    // CLAIM: L5, a temporary record of the table got ReadIsolation UpdLock: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'L5');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_O1_OtherCompany()
    // CLAIM: O1, all rows and the buffer are in the other company: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'O1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_R4_Get_SetTable_TargetLast()
    // CLAIM: R4, without T/20000: the buffer got S/10000 by Get, GetTable and SetTable: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'R4');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;
    [Test]
    procedure FailedInsert_G1_TriggerTable_Control()
    // CLAIM: G1, trigger table: control: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerTable(Observer, 'none', '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_G2_TriggerTable_ModifyAllTrue()
    // CLAIM: G2, trigger table: ModifyAll(Body, value, true) over both T rows: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerTable(Observer, 'true', '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_G3_TriggerTable_ModifyAllFalse()
    // CLAIM: G3, trigger table: ModifyAll(Body, value) over both T rows: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerTable(Observer, 'false', '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_G4_TriggerTable_InsertCommits()
    // CLAIM: G4, trigger table: OnInsert of the failed Insert commits: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerTable(Observer, 'none', 'insert');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'start');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_G5_TriggerTable_ModifyCommits()
    // CLAIM: G5, trigger table: OnModify of the Modify commits: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerTable(Observer, 'none', 'modify');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'start');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_G6_EventTable_Control()
    // CLAIM: G6, event table: control: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEventTable(Observer, 'none', '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_G7_EventTable_ModifyAll()
    // CLAIM: G7, event table: ModifyAll(Body, value) over both T rows: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEventTable(Observer, 'false', '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_G8_TriggerChangesTarget_ReadBeforeWrite()
    // CLAIM: G8, the rows are committed before the read; OnModify modifies T/10000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerSteps(Observer, 'committed two', 'target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'The changes to the REC FailOb Trigger Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Grp=''T'',Line No.=''10000''');
        Observer.Expect('stored', 'start');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_G9_TriggerChangesTarget_OwnModify()
    // CLAIM: G9, the buffer modified S/10000 after the read; OnModify modifies T/10000: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerSteps(Observer, 'own two', 'target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_G10_TriggerModifyAllOfTarget()
    // CLAIM: G10, onModify runs ModifyAll(Body, value) over T/10000: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerSteps(Observer, 'two', 'all');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_X5_TargetLast_Trigger_SecondFailure()
    // CLAIM: X5, T/10000 is the last row; an Insert on T/5000 failed before the one on T/10000: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerSteps(Observer, 'second', '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_X6_TargetLast_AllFour()
    // CLAIM: X6, as X5, T/10000 was T/15000 and was renamed after the read, the result of the Modify is used: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerSteps(Observer, 'second rename used', '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_X7_TargetLast_SameKeyTwice()
    // CLAIM: X7, T/10000 is the last row; the Insert on it failed twice: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTriggerSteps(Observer, 'twice', '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    // One of the last cells. Steps has the words of it: committed (Commit before the read), two (a row T/20000 follows), own (the buffer
    //   modified its row), rename (T/15000 becomes T/10000 after the read), second and twice (an Insert failed before), used.
    local procedure ObserveTriggerSteps(var Observer: Codeunit "Probe Observer"; Steps: Text; Act: Text)
    var
        Buffer: Record "REC FailOb Trigger Row";
        Stored: Record "REC FailOb Trigger Row";
        Other: Record "REC FailOb Trigger Row";
        Failed: Text;
        StoredText: Text;
    begin
        Other.DeleteAll();
        Commit();
        AddTriggerRow(SourceTok, 10000);
        AddTriggerRow(TargetTok, 5000);
        if Steps.Contains('rename') then
            AddTriggerRow(TargetTok, 15000)
        else
            AddTriggerRow(TargetTok, 10000);
        if Steps.Contains('two') then
            AddTriggerRow(TargetTok, 20000);
        if Steps.Contains('committed') then
            Commit();
        Buffer.Get(SourceTok, 10000);
        if Steps.Contains('rename') then begin
            Other.Get(TargetTok, 15000);
            Other.Rename(TargetTok, 10000);
        end;
        if Steps.Contains('own') then begin
            Buffer.Body := 'own';
            Buffer.Modify();
        end;
        Buffer.Grp := TargetTok;
        Buffer.Act := CopyStr(Act, 1, MaxStrLen(Buffer.Act));
        Failed := 'done';
        if Steps.Contains('second') then begin
            Buffer."Line No." := 5000;
            if Buffer.Insert(true) then
                Failed := 'first';
            Buffer."Line No." := 10000;
        end;
        if Steps.Contains('twice') then
            if Buffer.Insert(true) then
                Failed := 'first';
        if not Buffer.Insert(true) then
            if Failed = 'done' then
                Failed := 'failed';
        Observer.Observe('insert', Failed);
        Buffer.Body := 'changed';
        asserterror begin
            if Steps.Contains('used') then begin
                if not Buffer.Modify(true) then
                    Error('false');
            end else
                Buffer.Modify(true);
            if Stored.Get(TargetTok, 10000) then
                StoredText := Stored.Body;
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() = NoErrorTxt then begin
            Observer.Observe('modify|code', 'none');
            Observer.Observe('modify|text', 'none');
        end else begin
            Observer.Observe('modify|code', GetLastErrorCode());
            Observer.Observe('modify|text', GetLastErrorText());
            StoredText := 'no row';
            if Stored.Get(TargetTok, 10000) then
                StoredText := Stored.Body;
        end;
        ClearLastError();
        Observer.Observe('stored', StoredText);
        Other.Reset();
        Other.DeleteAll();
        Commit();
    end;

    // One G cell in a transaction of its own; All: the RunTrigger of the ModifyAll over the T rows, or none.
    local procedure ObserveTriggerTable(var Observer: Codeunit "Probe Observer"; All: Text; Act: Text)
    var
        Buffer: Record "REC FailOb Trigger Row";
        Stored: Record "REC FailOb Trigger Row";
        Other: Record "REC FailOb Trigger Row";
        Failed: Text;
        StoredText: Text;
    begin
        Other.DeleteAll();
        Commit();
        AddTriggerRow(SourceTok, 10000);
        AddTriggerRow(TargetTok, 10000);
        AddTriggerRow(TargetTok, 20000);
        Buffer.Get(SourceTok, 10000);
        Other.SetRange(Grp, TargetTok);
        case All of
            'true':
                Other.ModifyAll(Body, 'all', true);
            'false':
                Other.ModifyAll(Body, 'all');
        end;
        Buffer.Grp := TargetTok;
        Buffer.Act := CopyStr(Act, 1, MaxStrLen(Buffer.Act));
        Failed := 'done';
        if not Buffer.Insert(true) then
            Failed := 'failed';
        Observer.Observe('insert', Failed);
        Buffer.Body := 'changed';
        asserterror begin
            Buffer.Modify(true);
            if Stored.Get(TargetTok, 10000) then
                StoredText := Stored.Body;
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() = NoErrorTxt then begin
            Observer.Observe('modify|code', 'none');
            Observer.Observe('modify|text', 'none');
        end else begin
            Observer.Observe('modify|code', GetLastErrorCode());
            Observer.Observe('modify|text', GetLastErrorText());
            StoredText := 'no row';
            if Stored.Get(TargetTok, 10000) then
                StoredText := Stored.Body;
        end;
        ClearLastError();
        Observer.Observe('stored', StoredText);
        Other.Reset();
        Other.DeleteAll();
        Commit();
    end;

    local procedure AddTriggerRow(Grp: Code[10]; LineNo: Integer)
    var
        Row: Record "REC FailOb Trigger Row";
    begin
        Row.Grp := Grp;
        Row."Line No." := LineNo;
        Row.Body := 'start';
        Row.Insert();
    end;

    // One G cell in a transaction of its own; All: the RunTrigger of the ModifyAll over the T rows, or none. Act is not read: the event table
    // has no trigger that could act on it.
    local procedure ObserveEventTable(var Observer: Codeunit "Probe Observer"; All: Text; Act: Text)
    var
        Buffer: Record "REC FailOb Event Row";
        Stored: Record "REC FailOb Event Row";
        Other: Record "REC FailOb Event Row";
        Failed: Text;
        StoredText: Text;
    begin
        Other.DeleteAll();
        Commit();
        AddEventRow(SourceTok, 10000);
        AddEventRow(TargetTok, 10000);
        AddEventRow(TargetTok, 20000);
        Buffer.Get(SourceTok, 10000);
        Other.SetRange(Grp, TargetTok);
        case All of
            'true':
                Other.ModifyAll(Body, 'all', true);
            'false':
                Other.ModifyAll(Body, 'all');
        end;
        Buffer.Grp := TargetTok;
        Buffer.Act := CopyStr(Act, 1, MaxStrLen(Buffer.Act));
        Failed := 'done';
        if not Buffer.Insert(true) then
            Failed := 'failed';
        Observer.Observe('insert', Failed);
        Buffer.Body := 'changed';
        asserterror begin
            Buffer.Modify(true);
            if Stored.Get(TargetTok, 10000) then
                StoredText := Stored.Body;
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() = NoErrorTxt then begin
            Observer.Observe('modify|code', 'none');
            Observer.Observe('modify|text', 'none');
        end else begin
            Observer.Observe('modify|code', GetLastErrorCode());
            Observer.Observe('modify|text', GetLastErrorText());
            StoredText := 'no row';
            if Stored.Get(TargetTok, 10000) then
                StoredText := Stored.Body;
        end;
        ClearLastError();
        Observer.Observe('stored', StoredText);
        Other.Reset();
        Other.DeleteAll();
        Commit();
    end;

    local procedure AddEventRow(Grp: Code[10]; LineNo: Integer)
    var
        Row: Record "REC FailOb Event Row";
    begin
        Row.Grp := Grp;
        Row."Line No." := LineNo;
        Row.Body := 'start';
        Row.Insert();
    end;


    // One cell in a transaction of its own.
    local procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Cell: Text)
    var
        Buffer: Record "REC FailOb Row";
        Source: Record "REC FailOb Row";
        TempRow: Record "REC FailOb Row" temporary;
        KeepKey: Boolean;
        Failed: Text;
        Stored: Text;
    begin
        EmptyTables();
        AddRow(SourceTok, 10000);
        AddRow(AnyTok, 10000);
        Commit();
        case Cell of
            'C1':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                end;
            'C2':
                begin
                    AddRow(TargetTok, 10000);
                    ReadSource(Buffer);
                end;
            'W1':
                begin
                    OwnInsert(Buffer);
                    Commit();
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                end;
            'W2':
                begin
                    Buffer.Get(SourceTok, 10000);
                    Buffer.Body := OwnTok;
                    Buffer.Modify();
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                end;
            'W3':
                begin
                    Buffer.Get(SourceTok, 10000);
                    Buffer.Rename(SourceTok, 15000);
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                end;
            'W4':
                begin
                    Buffer.Get(SourceTok, 10000);
                    Buffer.Delete();
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                end;
            'W5':
                begin
                    Buffer.Get(SourceTok, 10000);
                    ModifyByRef(Buffer);
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                end;
            'R1':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadByRef(Buffer);
                end;
            'R2':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    Source.Get(SourceTok, 10000);
                    Buffer.GetBySystemId(Source.SystemId);
                end;
            'R3':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                    SetOtherRow(Buffer);
                end;
            'K1':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                    ModifyAllSource();
                    KeepKey := true;
                end;
            'K2':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                    InsertSourceAgain();
                    KeepKey := true;
                end;
            'Q1':
                begin
                    AddAndReadVersion(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                end;
            'Q2':
                begin
                    AddAndReadVersionByRef(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                end;
            'Q3':
                begin
                    AddWithParent();
                    ReadSource(Buffer);
                    RenameParent();
                end;
            'Q4':
                begin
                    AddRow(TargetTok, 10000);
                    Import('<Row><Grp>A</Grp><LineNo>20000</LineNo></Row>');
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                end;
            'Q5':
                begin
                    AddRow(TargetTok, 10000);
                    Import('<Row><Grp>A</Grp><LineNo>20000</LineNo></Row>');
                    ReadSource(Buffer);
                end;
            'Q6':
                begin
                    Import('<Row><Grp>T</Grp><LineNo>10000</LineNo></Row><Row><Grp>T</Grp><LineNo>20000</LineNo></Row>');
                    ReadSource(Buffer);
                end;
            'Q7':
                begin
                    AddRow(TargetTok, 10000);
                    InsertByPage();
                    ReadSource(Buffer);
                end;
            'L1':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                    ReadLockingByRef();
                end;
            'L2':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    LockByRef();
                    ReadSource(Buffer);
                end;
            'L3':
                begin
                    Source.ReadIsolation := IsolationLevel::RepeatableRead;
                    Commit();
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                    Source.ReadIsolation := IsolationLevel::RepeatableRead;
                end;
            'L4':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                    ReadLockingByRef();
                    LockParentByRef();
                end;
            'L5':
                begin
                    AddRow(TargetTok, 10000);
                    AddRow(TargetTok, 20000);
                    ReadSource(Buffer);
                    TempRow.ReadIsolation := IsolationLevel::UpdLock;
                end;
            'O1':
                begin
                    Buffer.ChangeCompany(OtherCompany());
                    Source.ChangeCompany(OtherCompany());
                    AddInOther();
                    Source.Get(SourceTok, 10000);
                    Buffer.Get(SourceTok, 10000);
                end;
            'R4':
                begin
                    AddRow(TargetTok, 10000);
                    Buffer.Get(SourceTok, 10000);
                    ThroughRef(Buffer);
                end;
            else
                Error('Unknown cell %1.', Cell);
        end;
        if not KeepKey then begin
            Buffer.Grp := TargetTok;
            Buffer."Line No." := 10000;
        end;
        Failed := 'done';
        if not Buffer.Insert(true) then
            Failed := 'failed';
        Observer.Observe('insert', Failed);
        Buffer.Body := 'changed';
        asserterror begin
            Buffer.Modify(true);
            Stored := StoredBody(Buffer);
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() = NoErrorTxt then begin
            Observer.Observe('modify|code', 'none');
            Observer.Observe('modify|text', 'none');
        end else begin
            Observer.Observe('modify|code', GetLastErrorCode());
            Observer.Observe('modify|text', GetLastErrorText());
            Stored := StoredBody(Buffer);
        end;
        ClearLastError();
        Observer.Observe('stored', Stored);
        EmptyTables();
    end;

    local procedure StoredBody(var Buffer: Record "REC FailOb Row"): Text
    var
        Row: Record "REC FailOb Row";
    begin
        Row.ChangeCompany(Buffer.CurrentCompany());
        if not Row.Get(Buffer.Grp, Buffer."Line No.") then
            exit('no row');
        exit(Row.Body);
    end;

    // Every row by the statement Insert() of one variable.
    local procedure AddRow(Grp: Code[10]; LineNo: Integer)
    begin
        Clear(Inserter);
        Inserter.Grp := Grp;
        Inserter."Line No." := LineNo;
        Inserter.Body := 'start';
        Inserter.Insert();
    end;

    local procedure AddWithParent()
    var
        Parent: Record "REC FailOb Parent";
        LineNo: Integer;
    begin
        Parent."Code" := 'P1';
        Parent.Insert();
        foreach LineNo in LineNos() do begin
            Clear(Inserter);
            Inserter.Grp := TargetTok;
            Inserter."Line No." := LineNo;
            Inserter.Body := 'start';
            Inserter.Parent := 'P1';
            Inserter.Insert();
        end;
    end;

    local procedure LineNos() Result: List of [Integer]
    begin
        Result.Add(10000);
        Result.Add(20000);
    end;

    local procedure RenameParent()
    var
        Parent: Record "REC FailOb Parent";
    begin
        Parent.Get('P1');
        Parent.Rename('P2');
    end;

    local procedure AddInOther()
    var
        Row: Record "REC FailOb Row";
        LineNo: Integer;
    begin
        Row.ChangeCompany(OtherCompany());
        Row.Grp := SourceTok;
        Row."Line No." := 10000;
        Row.Body := 'start';
        Row.Insert();
        Commit();
        foreach LineNo in LineNos() do begin
            Row.Init();
            Row.Grp := TargetTok;
            Row."Line No." := LineNo;
            Row.Body := 'start';
            Row.Insert();
        end;
    end;

    local procedure AddAndReadVersion(Grp: Code[10]; LineNo: Integer)
    begin
        AddRow(Grp, LineNo);
        if Inserter.SystemRowVersion = 0 then
            Error('The row has no version.');
    end;

    local procedure AddAndReadVersionByRef(Grp: Code[10]; LineNo: Integer)
    var
        Ref: RecordRef;
        Version: BigInteger;
    begin
        AddRow(Grp, LineNo);
        Ref.GetTable(Inserter);
        Version := Ref.Field(Inserter.FieldNo(SystemRowVersion)).Value();
        if Version = 0 then
            Error('The row has no version.');
    end;

    local procedure ReadSource(var Buffer: Record "REC FailOb Row")
    begin
        Buffer.SetRange(Grp, SourceTok);
        Buffer.FindSet();
        Buffer.Reset();
    end;

    local procedure OwnInsert(var Buffer: Record "REC FailOb Row")
    begin
        Buffer.Grp := AnyTok;
        Buffer."Line No." := 30000;
        Buffer.Insert();
    end;

    local procedure ModifyByRef(var Buffer: Record "REC FailOb Row")
    var
        Ref: RecordRef;
    begin
        Ref.GetTable(Buffer);
        Ref.Field(Buffer.FieldNo(Body)).Value := OwnTok;
        Ref.Modify();
        Ref.SetTable(Buffer);
    end;

    local procedure ReadByRef(var Buffer: Record "REC FailOb Row")
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"REC FailOb Row");
        Ref.Field(Buffer.FieldNo(Grp)).SetRange(SourceTok);
        Ref.FindFirst();
        Ref.SetTable(Buffer);
        Buffer.Reset();
    end;

    local procedure ThroughRef(var Buffer: Record "REC FailOb Row")
    var
        Read: Record "REC FailOb Row";
        Ref: RecordRef;
    begin
        Read := Buffer;
        Clear(Buffer);
        Ref.GetTable(Read);
        Ref.SetTable(Buffer);
    end;

    local procedure SetOtherRow(var Buffer: Record "REC FailOb Row")
    var
        Row: Record "REC FailOb Row";
        Ref: RecordRef;
    begin
        Row.Get(AnyTok, 10000);
        Ref.GetTable(Row);
        Ref.SetTable(Buffer);
    end;

    local procedure ModifyAllSource()
    var
        Row: Record "REC FailOb Row";
    begin
        Row.SetRange(Grp, SourceTok);
        Row.ModifyAll(Body, 'start');
    end;

    local procedure InsertSourceAgain()
    var
        Row: Record "REC FailOb Row";
    begin
        Row.Get(SourceTok, 10000);
        Row.Delete();
        AddRow(SourceTok, 10000);
        AddRow(SourceTok, 20000);
    end;

    local procedure Import(Rows: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        OutStr.WriteText('<Root>' + Rows + '</Root>');
        TempBlob.CreateInStream(InStr);
        Xmlport.Import(Xmlport::"REC FailOb Import", InStr);
    end;

    local procedure InsertByPage()
    var
        Card: TestPage "REC FailOb Card";
    begin
        Card.OpenNew();
        Card.Grp.SetValue(AnyTok);
        Card."Line No.".SetValue(20000);
        Card.Close();
    end;

    local procedure ReadLockingByRef()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"REC FailOb Row");
        Ref.ReadIsolation := IsolationLevel::UpdLock;
        Ref.FindFirst();
    end;

    local procedure LockByRef()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"REC FailOb Row");
        Ref.LockTable();
    end;

    local procedure LockParentByRef()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"REC FailOb Parent");
        Ref.LockTable();
    end;

    local procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(Company.Name);
    end;

    // Empties the tables in both companies and ends the transaction.
    local procedure EmptyTables()
    var
        Row: Record "REC FailOb Row";
        OtherRow: Record "REC FailOb Row";
        Parent: Record "REC FailOb Parent";
    begin
        Row.DeleteAll();
        OtherRow.ChangeCompany(OtherCompany());
        OtherRow.DeleteAll();
        Parent.DeleteAll();
        Commit();
    end;
}
