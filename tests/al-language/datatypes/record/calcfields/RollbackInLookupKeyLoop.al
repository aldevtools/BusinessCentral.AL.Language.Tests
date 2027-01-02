// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables FFM Ops Detail and FFM Ops Header (64501, 64502) of FfmOperations.al
// local object: DataPerCompany = false and the CalcFormula of the two shared tables are what their tests measure. The tables with an own
//   trigger, an event subscriber, a Media field, a table extension trigger, or database triggers turned on by a subscriber of this app are
//   each the cause their tests measure; the two subscriber codeunits belong to those tables.
// ModifyAll and DeleteAll of no row: the set based tests (FlowFieldSort_NextInLoop_ModifyAllOfNoRow_TakesTheCalculatedPlace,
//   DeleteAllOfNoRow, the two RunTrigger true tests on a table with no trigger, and ModifyAll on the table with a Media field) hold when BC
//   sends one statement. When an installed app turns database triggers on for all tables (Tests-TestLibraries, Data Archive, as on a Windows
//   container), BC goes row by row and their result is that of the row by row tests (KeepsTheReadPlace).
// Area: a loop in the order of a lookup and of a -lookup FlowField of a Decimal, when a rollback inside the loop takes back a write to the
//   table of the loop that was made before FindSet: modified, inserted and deleted row, with and without a write to the looked up table
//   (taken back too, or made after the rollback), with a second write to the table of the loop, each without and with CalcFields before Next.
//   The value the read row is ordered by, changed before or after the read and taken back. What else ends or keeps the set of rows: a write that
//   finds no row or an existing one, LockTable, ModifyAll and DeleteAll of no row (one statement ends it, row by row keeps it), a write or
//   LockTable in another company, a table that all companies share, an error of the OnModify trigger, a write that is refused: a unique secondary key, another SystemId, a stale record, a date
//   its SQL column cannot hold, ModifyAll of a primary key field.
//   Not covered: a rollback by a failing Codeunit.Run (its return value cannot be used while a write is pending).
// Nearby: FfmOperations.al (loops over the same tables that change the looked up rows)

table 93009 "REC FlowKey Shared Detail"
{
    DataClassification = CustomerContent;
    DataPerCompany = false;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Owner; Code[10]) { }
        field(3; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 93010 "REC FlowKey Shared Header"
{
    DataClassification = CustomerContent;
    DataPerCompany = false;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Rank; Integer) { }
        field(3; LkDecF; Decimal) { FieldClass = FlowField; CalcFormula = lookup("REC FlowKey Shared Detail".Amt where(Owner = field(Code))); }
        field(4; NLkDecF; Decimal) { FieldClass = FlowField; CalcFormula = -lookup("REC FlowKey Shared Detail".Amt where(Owner = field(Code))); }
        field(5; "Unique No."; Integer) { }
        field(6; Day; Date) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
        key(UniqueNo; "Unique No.") { Unique = true; }
    }

    trigger OnModify()
    begin
        if Rank = 99 then
            Error('raised by the trigger');
    end;
}

table 93012 "REC FlowKey Trigger Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Rank; Integer) { }
        field(3; LkDecF; Decimal) { FieldClass = FlowField; CalcFormula = lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(4; NLkDecF; Decimal) { FieldClass = FlowField; CalcFormula = -lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnModify()
    begin
        Rank := Rank;
    end;

    trigger OnDelete()
    begin
        Rank := Rank;
    end;
}

// The subscriber of codeunit "REC FlowKey DbTrigger Setup" turns OnDatabaseModify and OnDatabaseDelete on for this table.
table 93013 "REC FlowKey DbTrigger Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Rank; Integer) { }
        field(3; LkDecF; Decimal) { FieldClass = FlowField; CalcFormula = lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(4; NLkDecF; Decimal) { FieldClass = FlowField; CalcFormula = -lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 93014 "REC FlowKey Subscribed Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Rank; Integer) { }
        field(3; LkDecF; Decimal) { FieldClass = FlowField; CalcFormula = lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(4; NLkDecF; Decimal) { FieldClass = FlowField; CalcFormula = -lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 93015 "REC FlowKey Media Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Rank; Integer) { }
        field(3; LkDecF; Decimal) { FieldClass = FlowField; CalcFormula = lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(4; NLkDecF; Decimal) { FieldClass = FlowField; CalcFormula = -lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(5; Picture; Media) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 93016 "REC FlowKey Extended Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Rank; Integer) { }
        field(3; LkDecF; Decimal) { FieldClass = FlowField; CalcFormula = lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(4; NLkDecF; Decimal) { FieldClass = FlowField; CalcFormula = -lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

tableextension 93012 "REC FlowKey Extended Triggers" extends "REC FlowKey Extended Header"
{
    trigger OnBeforeModify()
    begin
        Rank := Rank;
    end;

    trigger OnBeforeDelete()
    begin
        Rank := Rank;
    end;
}

codeunit 93012 "REC FlowKey DbTrigger Setup"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure TurnOnForTheDbTriggerHeader(TableId: Integer; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean)
    begin
        if TableId = Database::"REC FlowKey DbTrigger Header" then begin
            OnDatabaseModify := true;
            OnDatabaseDelete := true;
        end;
    end;
}

codeunit 93013 "REC FlowKey Event Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"REC FlowKey Subscribed Header", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "REC FlowKey Subscribed Header")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FlowKey Subscribed Header", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDelete(var Rec: Record "REC FlowKey Subscribed Header")
    begin
    end;
}

codeunit 93008 "REC FlowKey Rollback Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        StepResults: Text;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowModified_NothingWrittenInTheLoop_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table is modified before FindSet, nothing is written after it, and an asserterror takes the write back, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'modify', 'none', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'modify', 'none', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'modify', 'none', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'modify', 'none', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowModified_LookedUpRowWritten_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table is modified before FindSet, the current row (H2) moves after it, and an asserterror takes both writes back, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'modify', 'before', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'modify', 'before', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'modify', 'before', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'modify', 'before', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowModified_LookedUpRowWrittenAfterTheRollback_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table is modified before FindSet, an asserterror takes the write back, and the current row (H2) moves after that, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'modify', 'after', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'modify', 'after', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'modify', 'after', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'modify', 'after', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowInserted_LookedUpRowWritten_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table (H6) is inserted before FindSet, the current row (H2) moves after it, and an asserterror takes both writes back, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'insert', 'before', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'insert', 'before', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'insert', 'before', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'insert', 'before', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowDeleted_LookedUpRowWritten_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table (H4) is deleted before FindSet, the current row (H2) moves after it, and an asserterror takes both writes back, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'delete', 'before', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'delete', 'before', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'delete', 'before', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'delete', 'before', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowModifiedAgain_InTheLoop_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table is modified before FindSet and once more after it, and an asserterror takes both writes back, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'modify', 'own', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'modify', 'own', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'modify', 'own', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'modify', 'own', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_InsertOfAnExistingRow_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and an Insert into the same table finds the row already there (its return value is used), without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'insertexisting', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'insertexisting', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'insertexisting', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'insertexisting', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'false,false,false,false,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_ModifyOfAMissingRow_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and a Modify on the same table finds no row (its return value is used), without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'modifymissing', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'modifymissing', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'modifymissing', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'modifymissing', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'false,false,false,false,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_DeleteOfAMissingRow_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and a Delete on the same table finds no row (its return value is used), without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'deletemissing', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'deletemissing', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'deletemissing', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'deletemissing', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'false,false,false,false,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_RenameOfAMissingRow_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and a Rename on the same table finds no row (its return value is used), without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'renamemissing', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'renamemissing', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'renamemissing', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'renamemissing', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'false,false,false,false,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_LockTable_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and LockTable is called on another variable of the same table, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'locktable', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'locktable', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'locktable', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'locktable', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_RecordRefLockTable_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and LockTable is called on a RecordRef of the same table, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'recreflocktable', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'recreflocktable', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'recreflocktable', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'recreflocktable', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_LockTableOfTheLookedUpTable_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and LockTable is called on the looked up table, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'sourcelocktable', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'sourcelocktable', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'sourcelocktable', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'sourcelocktable', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_ModifyAllOfNoRow_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and a ModifyAll on the same table finds no row, without and with CalcFields of the FlowField before the next Next: without CalcFields Next goes on from the value the row was read with, after CalcFields from the calculated value.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'modifyallnone', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'modifyallnone', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'modifyallnone', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'modifyallnone', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_DeleteAllOfNoRow_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and a DeleteAll on the same table finds no row, without and with CalcFields of the FlowField before the next Next: without CalcFields Next goes on from the value the row was read with, after CalcFields from the calculated value.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'deleteallnone', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'deleteallnone', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'deleteallnone', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'deleteallnone', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_ModifyAllRunTriggerOfNoRow_NoTrigger_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, ModifyAll with RunTrigger true that finds no row, on a table with no trigger, does the same as with RunTrigger false: without CalcFields Next goes on from the value the row was read with, after CalcFields from the calculated value.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'modifyallruntrigger', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'modifyallruntrigger', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'modifyallruntrigger', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'modifyallruntrigger', true));
        DeleteCommittedRows();
        ExpectCalculatedPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_DeleteAllRunTriggerOfNoRow_NoTrigger_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, DeleteAll with RunTrigger true that finds no row, on a table with no trigger, does the same as with RunTrigger false: without CalcFields Next goes on from the value the row was read with, after CalcFields from the calculated value.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'deleteallruntrigger', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'deleteallruntrigger', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'deleteallruntrigger', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'deleteallruntrigger', true));
        DeleteCommittedRows();
        ExpectCalculatedPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_ModifyAllOfNoRow_MarkedOnlyWithoutAMark_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a ModifyAll on a variable of the same table with MarkedOnly and no marked row, Next goes on from the value the row was read with, without and with CalcFields of the FlowField before it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-markedonly-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'modifyallmarked', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'modifyallmarked', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'modifyallmarked', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'modifyallmarked', true));
        DeleteCommittedRows();
        ExpectReadPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_DeleteAllOfNoRow_MarkedOnlyWithoutAMark_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a DeleteAll on a variable of the same table with MarkedOnly and no marked row, Next goes on from the value the row was read with, without and with CalcFields of the FlowField before it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-markedonly-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'deleteallmarked', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'deleteallmarked', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'deleteallmarked', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'deleteallmarked', true));
        DeleteCommittedRows();
        ExpectReadPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_ModifyAllRunTriggerOfNoRow_OwnTrigger_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a ModifyAll with RunTrigger true that finds no row, on a table with an OnModify trigger, Next goes on from the value the row was read with, without and with CalcFields of the FlowField before it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', TriggerTableRows(false, false, false));
        Observer.Observe('lookup.CalcFields', TriggerTableRows(false, false, true));
        Observer.Observe('neglookup.Plain', TriggerTableRows(true, false, false));
        Observer.Observe('neglookup.CalcFields', TriggerTableRows(true, false, true));
        DeleteCommittedRows();
        ExpectReadPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_DeleteAllRunTriggerOfNoRow_OwnTrigger_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a DeleteAll with RunTrigger true that finds no row, on a table with an OnDelete trigger, Next goes on from the value the row was read with, without and with CalcFields of the FlowField before it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', TriggerTableRows(false, true, false));
        Observer.Observe('lookup.CalcFields', TriggerTableRows(false, true, true));
        Observer.Observe('neglookup.Plain', TriggerTableRows(true, true, false));
        Observer.Observe('neglookup.CalcFields', TriggerTableRows(true, true, true));
        DeleteCommittedRows();
        ExpectReadPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_ModifyAllOfNoRow_DatabaseTriggerOn_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a ModifyAll that finds no row, on a table for which a GetDatabaseTableTriggerSetup subscriber turns OnDatabaseModify on, Next goes on from the value the row was read with, without and with CalcFields of the FlowField before it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', DbTriggerTableRows(false, false, false));
        Observer.Observe('lookup.CalcFields', DbTriggerTableRows(false, false, true));
        Observer.Observe('neglookup.Plain', DbTriggerTableRows(true, false, false));
        Observer.Observe('neglookup.CalcFields', DbTriggerTableRows(true, false, true));
        DeleteCommittedRows();
        ExpectReadPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_DeleteAllOfNoRow_DatabaseTriggerOn_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a DeleteAll that finds no row, on a table for which a GetDatabaseTableTriggerSetup subscriber turns OnDatabaseDelete on, Next goes on from the value the row was read with, without and with CalcFields of the FlowField before it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', DbTriggerTableRows(false, true, false));
        Observer.Observe('lookup.CalcFields', DbTriggerTableRows(false, true, true));
        Observer.Observe('neglookup.Plain', DbTriggerTableRows(true, true, false));
        Observer.Observe('neglookup.CalcFields', DbTriggerTableRows(true, true, true));
        DeleteCommittedRows();
        ExpectReadPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_ModifyAllAndDeleteAllOfNoRow_EventSubscriber_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a ModifyAll or a DeleteAll that finds no row, on a table with subscribers to OnBeforeModifyEvent and OnBeforeDeleteEvent, Next goes on from the value the row was read with, without and with CalcFields of the FlowField before it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
    begin
        Initialize();
        Observer.Observe('modifyall.lookup.Plain', SubscribedTableRows(false, false, false));
        Observer.Observe('modifyall.lookup.CalcFields', SubscribedTableRows(false, false, true));
        Observer.Observe('modifyall.neglookup.Plain', SubscribedTableRows(true, false, false));
        Observer.Observe('modifyall.neglookup.CalcFields', SubscribedTableRows(true, false, true));
        Observer.Observe('deleteall.lookup.Plain', SubscribedTableRows(false, true, false));
        Observer.Observe('deleteall.lookup.CalcFields', SubscribedTableRows(false, true, true));
        Observer.Observe('deleteall.neglookup.Plain', SubscribedTableRows(true, true, false));
        Observer.Observe('deleteall.neglookup.CalcFields', SubscribedTableRows(true, true, true));
        DeleteCommittedRows();
        ExpectReadPlace('modifyall.');
        ExpectReadPlace('deleteall.');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_DeleteAllOfNoRow_MediaField_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a DeleteAll that finds no row, on a table with a Media field, Next goes on from the value the row was read with, without and with CalcFields of the FlowField before it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', MediaTableRows(false, true, false));
        Observer.Observe('lookup.CalcFields', MediaTableRows(false, true, true));
        Observer.Observe('neglookup.Plain', MediaTableRows(true, true, false));
        Observer.Observe('neglookup.CalcFields', MediaTableRows(true, true, true));
        DeleteCommittedRows();
        ExpectReadPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_ModifyAllOfNoRow_MediaField_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a ModifyAll of another field that finds no row, on a table with a Media field, Next goes on without CalcFields from the value the row was read with, and after CalcFields from the calculated value.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', MediaTableRows(false, false, false));
        Observer.Observe('lookup.CalcFields', MediaTableRows(false, false, true));
        Observer.Observe('neglookup.Plain', MediaTableRows(true, false, false));
        Observer.Observe('neglookup.CalcFields', MediaTableRows(true, false, true));
        DeleteCommittedRows();
        ExpectCalculatedPlace('');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_ModifyAllAndDeleteAllRunTriggerOfNoRow_TableExtensionTrigger_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, after a ModifyAll or a DeleteAll with RunTrigger true that finds no row, on a table whose table extension has OnBeforeModify and OnBeforeDelete, Next goes on from the value the row was read with, without and with CalcFields of the FlowField before it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
    begin
        Initialize();
        Observer.Observe('modifyall.lookup.Plain', ExtendedTableRows(false, false, false));
        Observer.Observe('modifyall.lookup.CalcFields', ExtendedTableRows(false, false, true));
        Observer.Observe('modifyall.neglookup.Plain', ExtendedTableRows(true, false, false));
        Observer.Observe('modifyall.neglookup.CalcFields', ExtendedTableRows(true, false, true));
        Observer.Observe('deleteall.lookup.Plain', ExtendedTableRows(false, true, false));
        Observer.Observe('deleteall.lookup.CalcFields', ExtendedTableRows(false, true, true));
        Observer.Observe('deleteall.neglookup.Plain', ExtendedTableRows(true, true, false));
        Observer.Observe('deleteall.neglookup.CalcFields', ExtendedTableRows(true, true, true));
        DeleteCommittedRows();
        ExpectReadPlace('modifyall.');
        ExpectReadPlace('deleteall.');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_FindSetWithLock_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and another variable of the same table calls FindSet(true), without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'findsetlock', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'findsetlock', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'findsetlock', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'findsetlock', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_OtherCompany_RowModified_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and a row of the same table is modified in another company, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        DeleteRowsOfOtherCompany();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'othermodify', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'othermodify', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'othermodify', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'othermodify', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_OtherCompany_RowModifiedAndTakenBack_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and a row of the same table is modified in another company and an asserterror takes that back, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        DeleteRowsOfOtherCompany();
        StepResults := '';
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'othertakenback', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'othertakenback', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'othertakenback', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'othertakenback', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('step.Results', 'Dialog,Dialog,Dialog,Dialog,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextInLoop_OtherCompany_LockTable_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the looked up value of the current row (H2) moves to a later place and LockTable is called on the same table in another company, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        DeleteRowsOfOtherCompany();
        Observer.Observe('lookup.Plain', RowsAfterStep(false, 'otherlocktable', false));
        Observer.Observe('lookup.CalcFields', RowsAfterStep(false, 'otherlocktable', true));
        Observer.Observe('neglookup.Plain', RowsAfterStep(true, 'otherlocktable', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterStep(true, 'otherlocktable', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_WriteInAnotherCompany_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a row of the same table is modified through a variable of another company, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'othermodify', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'othermodify', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'othermodify', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'othermodify', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_WriteInAnotherCompanyTakenBack_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a row of the same table is modified through a variable of another company and an asserterror takes that back, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'othertakenback', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'othertakenback', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'othertakenback', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'othertakenback', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'Dialog,Dialog,Dialog,Dialog,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_TriggerRaisesBeforeTheWrite_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and the OnModify trigger of the same table raises an error, so no row is written, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'triggererror', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'triggererror', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'triggererror', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'triggererror', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('step.Results', 'Dialog,Dialog,Dialog,Dialog,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_ValueOfTheReadRow_ChangedBeforeTheRead_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet when the looked up value of the first row (H1) was moved further to the front before FindSet and an asserterror takes that back after it, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterValueTakenBack(false, -60, true, false));
        Observer.Observe('lookup.CalcFields', RowsAfterValueTakenBack(false, -60, true, true));
        Observer.Observe('neglookup.Plain', RowsAfterValueTakenBack(true, -60, true, false));
        Observer.Observe('neglookup.CalcFields', RowsAfterValueTakenBack(true, -60, true, true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H1:H1,H2,H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1:H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1:H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1:H1,H2,H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_ValueOfTheReadRow_ChangedAfterTheRead_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet when the looked up value of the first row (H1) is moved further to the front after FindSet and an asserterror takes that back, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterValueTakenBack(false, -60, false, false));
        Observer.Observe('lookup.CalcFields', RowsAfterValueTakenBack(false, -60, false, true));
        Observer.Observe('neglookup.Plain', RowsAfterValueTakenBack(true, -60, false, false));
        Observer.Observe('neglookup.CalcFields', RowsAfterValueTakenBack(true, -60, false, true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H1:H2,H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1:H2,H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1:H2,H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1:H2,H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_ValueOfALaterRow_ChangedBeforeTheRead_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet when the looked up value of the first row (H1) was moved behind the third before FindSet and an asserterror takes that back after it, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterValueTakenBack(false, -25, true, false));
        Observer.Observe('lookup.CalcFields', RowsAfterValueTakenBack(false, -25, true, true));
        Observer.Observe('neglookup.Plain', RowsAfterValueTakenBack(true, -25, true, false));
        Observer.Observe('neglookup.CalcFields', RowsAfterValueTakenBack(true, -25, true, true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_InsertOfATakenUniqueValue_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a row is inserted into the same table whose value of a unique secondary key another row has, so Insert returns false, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'uniqueinsert', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'uniqueinsert', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'uniqueinsert', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'uniqueinsert', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'false,false,false,false,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_ModifyToATakenUniqueValue_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a Modify of a row of the same table to a value of a unique secondary key that another row has raises an error, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'uniquemodify', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'uniquemodify', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'uniquemodify', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'uniquemodify', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'DB:RecordExists,DB:RecordExists,DB:RecordExists,DB:RecordExists,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_RenameWithATakenUniqueValue_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a Rename in the same table with a value of a unique secondary key that another row has raises an error, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'uniquerename', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'uniquerename', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'uniquerename', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'uniquerename', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'DB:RecordExists,DB:RecordExists,DB:RecordExists,DB:RecordExists,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_ModifyAllToATakenUniqueValue_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a ModifyAll of the same table that gives every row one value of a unique secondary key raises an error, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'uniquemodifyall', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'uniquemodifyall', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'uniquemodifyall', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'uniquemodifyall', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'DB:RecordExists,DB:RecordExists,DB:RecordExists,DB:RecordExists,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_ModifyAllOfThePrimaryKey_KeepsTheReadPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a ModifyAll of the primary key field of the same table raises an error, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the row was read with, also after CalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'keymodifyall', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'keymodifyall', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'keymodifyall', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'keymodifyall', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('step.Results', 'DB:Ok,DB:Ok,DB:Ok,DB:Ok,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_ModifyWithAnotherSystemId_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a Modify of a row of the same table with another SystemId raises an error, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'systemid', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'systemid', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'systemid', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'systemid', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', '19@1438,19@1438,19@1438,19@1438,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_ModifyOfADateBeforeTheSqlRange_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a Modify of a row of the same table with the date 1700-01-01 raises an error, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'date', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'date', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'date', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'date', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'NDBCS:BadCSideData,NDBCS:BadCSideData,NDBCS:BadCSideData,NDBCS:BadCSideData,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_ModifyOfAStaleRecord_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a Modify of a record of the same table that another record variable changed and committed before the loop raises an error, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'stalemodify', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'stalemodify', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'stalemodify', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'stalemodify', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'DB:RecordChanged,DB:RecordChanged,DB:RecordChanged,DB:RecordChanged,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverSharedTable_DeleteOfAStaleRecord_TakesTheCalculatedPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next in a table with DataPerCompany = false when the looked up value of the current row (H2) moves to a later place and a Delete of a record of the same table that another record variable changed and committed before the loop raises an error, without and with CalcFields of the FlowField before the next Next: Next goes on from the value the variable holds, so CalcFields changes the place (after CalcFields of a -lookup, which gives the value without its sign, no row follows).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        StepResults := '';
        Observer.Observe('lookup.Plain', SharedRowsAfterStep(false, 'staledelete', false));
        Observer.Observe('lookup.CalcFields', SharedRowsAfterStep(false, 'staledelete', true));
        Observer.Observe('neglookup.Plain', SharedRowsAfterStep(true, 'staledelete', false));
        Observer.Observe('neglookup.CalcFields', SharedRowsAfterStep(true, 'staledelete', true));
        Observer.Observe('step.Results', StepResults);
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Expect('step.Results', 'DB:RecordChanged,DB:RecordChanged,DB:RecordChanged,DB:RecordChanged,');
        Observer.Verify();
    end;

    local procedure RowsAfterRollback(Negated: Boolean; Before: Text; Inside: Text; Calc: Boolean): Text
    // The key values of H1..H5 are -50, -40, -30, -20 and -10.
    var
        G: Record "FFM Ops Header";
        H: Record "FFM Ops Header";
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        Commit();
        case Before of
            'modify':
                ModifyRow('H5', 4);
            'insert':
                AddHeader('H6');
            'delete':
                begin
                    G.Get('H4');
                    G.Delete();
                end;
        end;
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        H.Next();
        Result := H.Code + ':';
        case Inside of
            'before':
                SetKeyValue(Negated, 2, -15);
            'own':
                ModifyRow('H5', 3);
        end;
        asserterror Error('taken back');
        if Inside = 'after' then
            SetKeyValue(Negated, 2, -15);
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
    end;

    local procedure RowsAfterStep(Negated: Boolean; Step: Text; Calc: Boolean): Text
    // The key values of H1..H5 are -50, -40, -30, -20 and -10; H2 moves to -15 before the step.
    var
        D: Record "FFM Ops Detail";
        G: Record "FFM Ops Header";
        H: Record "FFM Ops Header";
        RecRef: RecordRef;
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        if Step in ['othermodify', 'othertakenback', 'otherlocktable'] then begin
            G.ChangeCompany(OtherCompany());
            G.Init();
            G.Code := 'H5';
            G.Insert();
        end;
        Commit();
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        H.Next();
        Result := H.Code + ':';
        SetKeyValue(Negated, 2, -15);
        Commit();
        case Step of
            'insertexisting':
                begin
                    G.Code := 'H5';
                    NoteAnswer(G.Insert());
                end;
            'modifymissing':
                begin
                    G.Code := 'ZZ';
                    NoteAnswer(G.Modify());
                end;
            'deletemissing':
                begin
                    G.Code := 'ZZ';
                    NoteAnswer(G.Delete());
                end;
            'renamemissing':
                begin
                    G.Code := 'ZZ';
                    NoteAnswer(G.Rename('ZY'));
                end;
            'locktable', 'otherlocktable':
                G.LockTable();
            'recreflocktable':
                begin
                    RecRef.Open(Database::"FFM Ops Header");
                    RecRef.LockTable();
                end;
            'sourcelocktable':
                D.LockTable();
            'modifyallnone':
                begin
                    G.SetRange(Code, 'ZZ');
                    G.ModifyAll(Rank, 7);
                end;
            'deleteallnone':
                begin
                    G.SetRange(Code, 'ZZ');
                    G.DeleteAll();
                end;
            'findsetlock':
                G.FindSet(true);
            'modifyallruntrigger':
                begin
                    G.SetRange(Code, 'ZZ');
                    G.ModifyAll(Rank, 7, true);
                end;
            'deleteallruntrigger':
                begin
                    G.SetRange(Code, 'ZZ');
                    G.DeleteAll(true);
                end;
            'modifyallmarked':
                begin
                    G.MarkedOnly(true);
                    G.ModifyAll(Rank, 7);
                end;
            'deleteallmarked':
                begin
                    G.MarkedOnly(true);
                    G.DeleteAll();
                end;
            'othermodify', 'othertakenback':
                begin
                    G.Get('H5');
                    G.Rank := 4;
                    G.Modify();
                    if Step = 'othertakenback' then begin
                        asserterror Error('taken back');
                        NoteError();
                    end;
                end;
        end;
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        if Step in ['othermodify', 'othertakenback', 'otherlocktable'] then begin
            G.Get('H5');
            G.Delete();
        end;
        exit(Result);
    end;

    local procedure SharedRowsAfterStep(Negated: Boolean; Step: Text; Calc: Boolean): Text
    // As RowsAfterStep, over the tables that all companies share.
    var
        D: Record "REC FlowKey Shared Detail";
        G: Record "REC FlowKey Shared Header";
        H: Record "REC FlowKey Shared Header";
        Stale: Record "REC FlowKey Shared Header";
        I: Integer;
        Rows: Integer;
        Result: Text;
    begin
        D.DeleteAll();
        H.DeleteAll();
        for I := 1 to 5 do begin
            D."Entry No." := I;
            D.Owner := 'H' + Format(I);
            D.Amt := KeyAmount(Negated, 10 * I - 60);
            D.Insert();
            H.Code := 'H' + Format(I);
            H."Unique No." := I;
            H.Insert();
        end;
        Commit();
        Stale.Get('H5');
        if Step in ['stalemodify', 'staledelete'] then begin
            G.Get('H5');
            G.Rank := 2;
            G.Modify();
            Commit();
        end;
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        H.Next();
        Result := H.Code + ':';
        D.Get(2);
        D.Amt := KeyAmount(Negated, -15);
        D.Modify();
        Commit();
        G.Get('H5');
        case Step of
            'triggererror':
                begin
                    G.Rank := 99;
                    asserterror G.Modify(true);
                    NoteError();
                end;
            'uniqueinsert':
                begin
                    G.Code := 'H9';
                    G."Unique No." := 4;
                    NoteAnswer(G.Insert());
                end;
            'uniquemodify':
                begin
                    G."Unique No." := 4;
                    asserterror G.Modify();
                    NoteError();
                end;
            'uniquerename':
                begin
                    G."Unique No." := 4;
                    asserterror G.Rename('H9');
                    NoteError();
                end;
            'uniquemodifyall':
                begin
                    asserterror G.ModifyAll("Unique No.", 4);
                    NoteError();
                end;
            'keymodifyall':
                begin
                    asserterror G.ModifyAll(Code, 'H9');
                    NoteError();
                end;
            'systemid':
                begin
                    G.SystemId := CreateGuid();
                    asserterror G.Modify();
                    NoteError();
                end;
            'date':
                begin
                    G.Day := DMY2Date(1, 1, 1700);
                    asserterror G.Modify();
                    NoteError();
                end;
            'stalemodify':
                begin
                    asserterror Stale.Modify();
                    NoteError();
                end;
            'staledelete':
                begin
                    asserterror Stale.Delete();
                    NoteError();
                end;
            else begin
                G.ChangeCompany(OtherCompany());
                G.Get('H5');
                G.Rank := 4;
                G.Modify();
                if Step = 'othertakenback' then begin
                    asserterror Error('taken back');
                    NoteError();
                end;
            end;
        end;
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
    end;

    local procedure NoteAnswer(Answer: Boolean)
    // The answer of the write of a step, one for each of the four loops of a test.
    begin
        StepResults += Format(Answer, 0, 9) + ',';
    end;

    local procedure NoteError()
    // The code of the error a step raised, one for each of the four loops of a test.
    begin
        StepResults += GetLastErrorCode() + ',';
    end;

    local procedure RowsAfterValueTakenBack(Negated: Boolean; KeyValue: Decimal; BeforeTheRead: Boolean; Calc: Boolean): Text
    var
        H: Record "FFM Ops Header";
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        Commit();
        if BeforeTheRead then
            SetKeyValue(Negated, 1, KeyValue);
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        Result := H.Code + ':';
        if not BeforeTheRead then
            SetKeyValue(Negated, 1, KeyValue);
        asserterror Error('taken back');
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
    end;

    local procedure OtherCompany(): Text[30]
    // The first company that is not the one of the session.
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(Company.Name);
    end;

    local procedure TriggerTableRows(Negated: Boolean; Delete: Boolean; Calc: Boolean): Text
    // As RowsAfterStep, over the table with OnModify and OnDelete: the write of no row has RunTrigger true.
    var
        G: Record "REC FlowKey Trigger Header";
        H: Record "REC FlowKey Trigger Header";
        I: Integer;
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        H.DeleteAll();
        for I := 1 to 5 do begin
            H.Init();
            H.Code := 'H' + Format(I);
            H.Rank := 1;
            H.Insert();
        end;
        Commit();
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        H.Next();
        Result := H.Code + ':';
        SetKeyValue(Negated, 2, -15);
        Commit();
        G.SetRange(Code, 'ZZ');
        if Delete then
            G.DeleteAll(true)
        else
            G.ModifyAll(Rank, 7, true);
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
    end;

    local procedure DbTriggerTableRows(Negated: Boolean; Delete: Boolean; Calc: Boolean): Text
    // As RowsAfterStep, over the table whose database triggers a subscriber turns on.
    var
        G: Record "REC FlowKey DbTrigger Header";
        H: Record "REC FlowKey DbTrigger Header";
        I: Integer;
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        H.DeleteAll();
        for I := 1 to 5 do begin
            H.Init();
            H.Code := 'H' + Format(I);
            H.Rank := 1;
            H.Insert();
        end;
        Commit();
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        H.Next();
        Result := H.Code + ':';
        SetKeyValue(Negated, 2, -15);
        Commit();
        G.SetRange(Code, 'ZZ');
        if Delete then
            G.DeleteAll()
        else
            G.ModifyAll(Rank, 7);
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
    end;

    local procedure SubscribedTableRows(Negated: Boolean; Delete: Boolean; Calc: Boolean): Text
    // As RowsAfterStep, over the table with event subscribers.
    var
        G: Record "REC FlowKey Subscribed Header";
        H: Record "REC FlowKey Subscribed Header";
        I: Integer;
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        H.DeleteAll();
        for I := 1 to 5 do begin
            H.Init();
            H.Code := 'H' + Format(I);
            H.Rank := 1;
            H.Insert();
        end;
        Commit();
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        H.Next();
        Result := H.Code + ':';
        SetKeyValue(Negated, 2, -15);
        Commit();
        G.SetRange(Code, 'ZZ');
        if Delete then
            G.DeleteAll()
        else
            G.ModifyAll(Rank, 7);
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
    end;

    local procedure MediaTableRows(Negated: Boolean; Delete: Boolean; Calc: Boolean): Text
    // As RowsAfterStep, over the table with a Media field.
    var
        G: Record "REC FlowKey Media Header";
        H: Record "REC FlowKey Media Header";
        I: Integer;
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        H.DeleteAll();
        for I := 1 to 5 do begin
            H.Init();
            H.Code := 'H' + Format(I);
            H.Rank := 1;
            H.Insert();
        end;
        Commit();
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        H.Next();
        Result := H.Code + ':';
        SetKeyValue(Negated, 2, -15);
        Commit();
        G.SetRange(Code, 'ZZ');
        if Delete then
            G.DeleteAll()
        else
            G.ModifyAll(Rank, 7);
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
    end;

    local procedure ExtendedTableRows(Negated: Boolean; Delete: Boolean; Calc: Boolean): Text
    // As RowsAfterStep, over the table with table extension triggers: the write of no row has RunTrigger true.
    var
        G: Record "REC FlowKey Extended Header";
        H: Record "REC FlowKey Extended Header";
        I: Integer;
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        H.DeleteAll();
        for I := 1 to 5 do begin
            H.Init();
            H.Code := 'H' + Format(I);
            H.Rank := 1;
            H.Insert();
        end;
        Commit();
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        H.Next();
        Result := H.Code + ':';
        SetKeyValue(Negated, 2, -15);
        Commit();
        G.SetRange(Code, 'ZZ');
        if Delete then
            G.DeleteAll(true)
        else
            G.ModifyAll(Rank, 7, true);
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
    end;

    local procedure ExpectCalculatedPlace(Prefix: Text)
    // Next without CalcFields goes on from the value the row was read with, after CalcFields from the calculated one.
    begin
        Observer.Expect(Prefix + 'lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect(Prefix + 'lookup.CalcFields', 'H2:H5,');
        Observer.Expect(Prefix + 'neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect(Prefix + 'neglookup.CalcFields', 'H2:');
    end;

    local procedure ExpectReadPlace(Prefix: Text)
    // Next goes on from the value the row was read with, without and with CalcFields.
    begin
        Observer.Expect(Prefix + 'lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect(Prefix + 'lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect(Prefix + 'neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect(Prefix + 'neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
    end;

    local procedure Initialize()
    begin
        DeleteCommittedRows();
    end;

    local procedure DeleteCommittedRows()
    var
        D: Record "FFM Ops Detail";
        H: Record "FFM Ops Header";
        SharedDetail: Record "REC FlowKey Shared Detail";
        SharedHeader: Record "REC FlowKey Shared Header";
        TriggerHeader: Record "REC FlowKey Trigger Header";
        DbTriggerHeader: Record "REC FlowKey DbTrigger Header";
        SubscribedHeader: Record "REC FlowKey Subscribed Header";
        MediaHeader: Record "REC FlowKey Media Header";
        ExtendedHeader: Record "REC FlowKey Extended Header";
    begin
        D.DeleteAll();
        H.DeleteAll();
        SharedDetail.DeleteAll();
        SharedHeader.DeleteAll();
        TriggerHeader.DeleteAll();
        DbTriggerHeader.DeleteAll();
        SubscribedHeader.DeleteAll();
        MediaHeader.DeleteAll();
        ExtendedHeader.DeleteAll();
        Commit();
    end;

    local procedure DeleteRowsOfOtherCompany()
    // A test that stopped in the middle left its row there.
    var
        H: Record "FFM Ops Header";
    begin
        H.ChangeCompany(OtherCompany());
        H.DeleteAll();
        Commit();
    end;

    local procedure LoopRows(Negated: Boolean)
    var
        D: Record "FFM Ops Detail";
        H: Record "FFM Ops Header";
        I: Integer;
    begin
        D.DeleteAll();
        H.DeleteAll();
        for I := 1 to 5 do begin
            D.Init();
            D."Entry No." := I;
            D.Owner := 'H' + Format(I);
            D.Amt := KeyAmount(Negated, 10 * I - 60);
            D.Insert();
            AddHeader('H' + Format(I));
        end;
    end;

    local procedure AddHeader(HeaderCode: Code[10])
    var
        H: Record "FFM Ops Header";
    begin
        H.Init();
        H.Code := HeaderCode;
        H.Rank := 1;
        H.Insert();
    end;

    local procedure ModifyRow(HeaderCode: Code[10]; RankValue: Integer)
    var
        H: Record "FFM Ops Header";
    begin
        H.Get(HeaderCode);
        H.Rank := RankValue;
        H.Modify();
    end;

    local procedure SetKeyValue(Negated: Boolean; EntryNo: Integer; KeyValue: Decimal)
    var
        D: Record "FFM Ops Detail";
    begin
        D.Get(EntryNo);
        D.Amt := KeyAmount(Negated, KeyValue);
        D.Modify();
    end;

    local procedure KeyAmount(Negated: Boolean; KeyValue: Decimal): Decimal
    begin
        if Negated then
            exit(-KeyValue);
        exit(KeyValue);
    end;
}
