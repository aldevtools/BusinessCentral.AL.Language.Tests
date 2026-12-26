// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-delete-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 90671 to 90673, log codeunit 90674, subscriber codeunit 90675, writer
//   codeunit 90676, test codeunit 90677
// local object: the tests commit, and what the delete hooks of the table do before and instead of the refusal is under test
// Area: Delete(true) through a variable that inserted and then modified its row, after the stored row was made newer by another variable and
//   that was committed (stale). Cells: the OnDelete trigger or an OnBeforeDeleteEvent subscriber commits and raises, with a write to another
//   table before the Commit; one and two Commits between the own Insert and the own Modify; a failed guarded Insert of the same variable; the
//   stored row deleted and inserted again, or a row renamed to its key, by the other variable.
// A reading is log=<what ran, in a SingleInstance codeunit, which an asserterror does not undo> code=<GetLastErrorCode> rows=<every row of the
//   table as No.:Value> deps=<rows of the dependent table> notes=<rows of the note table>. The error text is asserted after it. A row's Value
//   tells who wrote it: 0 the variable's Insert, 1 its Modify, 2 the other variable, 7 a second row. Every Delete runs in asserterror with a
//   marker: if the Delete succeeds, the log ends in "deleted".
// Every expected value is a guess; the corpus CI run of this file is the measurement. The reason of each guess stands above its test.
// BC versions: 27, 28, 29

table 90671 "SDH Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Value; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Dependent: Record "SDH Dependent";
        Note: Record "SDH Note";
        Log: Codeunit "SDH Log";
    begin
        Log.Add('trigger');
        case Log.GetMode() of
            'DEPENDENTS':
                begin
                    Dependent.SetRange("Row No.", "No.");
                    Dependent.DeleteAll();
                end;
            'COMMITRAISE':
                begin
                    Commit();
                    Error('SDH OnDelete refuses.');
                end;
            'WRITECOMMITRAISE':
                begin
                    Note.Write('trigger');
                    Commit();
                    Error('SDH OnDelete refuses.');
                end;
            'WRITECOMMIT':
                begin
                    Note.Write('trigger');
                    Commit();
                end;
        end;
    end;
}

table 90672 "SDH Dependent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Row No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Row No.", "Line No.") { Clustered = true; }
    }
}

table 90673 "SDH Note"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    procedure Write(NewCode: Code[10])
    begin
        Init();
        "Code" := NewCode;
        Insert();
    end;
}

codeunit 90674 "SDH Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        Entries := '';
        Mode := NewMode;
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}

codeunit 90675 "SDH Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"SDH Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete(var Rec: Record "SDH Row"; RunTrigger: Boolean)
    var
        Note: Record "SDH Note";
        Log: Codeunit "SDH Log";
    begin
        if Rec.IsTemporary() then
            exit;
        Log.Add('before(' + Format(RunTrigger) + ')');
        case Log.GetMode() of
            'BEFORERAISE':
                begin
                    Note.Write('before');
                    Error('SDH OnBeforeDelete refuses.');
                end;
            'BEFORECOMMITRAISE':
                begin
                    Note.Write('before');
                    Commit();
                    Error('SDH OnBeforeDelete refuses.');
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"SDH Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDelete(var Rec: Record "SDH Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "SDH Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('after(' + Format(RunTrigger) + ')');
    end;
}

codeunit 90676 "SDH Writer"
{
    procedure SetValue(No: Code[10]; NewValue: Integer)
    var
        Row: Record "SDH Row";
    begin
        Row.Get(No);
        Row.Value := NewValue;
        Row.Modify();
    end;

    procedure InsertAgain(No: Code[10]; NewValue: Integer)
    var
        Row: Record "SDH Row";
    begin
        Row.Get(No);
        Row.Delete();
        Row.Init();
        Row."No." := No;
        Row.Value := NewValue;
        Row.Insert();
    end;

    procedure Rename(FromNo: Code[10]; ToNo: Code[10])
    var
        Row: Record "SDH Row";
    begin
        Row.Get(FromNo);
        Row.Rename(ToNo);
    end;

    procedure Remove(No: Code[10])
    var
        Row: Record "SDH Row";
    begin
        Row.Get(No);
        Row.Delete();
    end;
}

codeunit 90677 "SDH Stale Delete Hooks"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SDH Log";

    // Guess: as measured for this shape in StaleDeleteTriggers.al: the trigger runs, the refusal follows and its writes are undone.
    [Test]
    procedure Control_TriggerDeletesDependents()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        OwnModify(A);
        Writer.SetValue('X', 2);
        Commit();
        Refused(A, 'DEPENDENTS');
        Check('log=before(Yes);trigger; code=DB:RecordChanged rows=X:2 deps=2 notes=0', ChangedText());
    end;

    // Guess: the error of the trigger comes before the refusal.
    [Test]
    procedure TriggerCommitsThenRaises()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        OwnModify(A);
        Writer.SetValue('X', 2);
        Commit();
        Refused(A, 'COMMITRAISE');
        Check('log=before(Yes);trigger; code=Dialog rows=X:2 deps=2 notes=0', 'SDH OnDelete refuses.');
    end;

    // Guess: what the trigger committed stays.
    [Test]
    procedure TriggerWritesCommitsThenRaises()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        OwnModify(A);
        Writer.SetValue('X', 2);
        Commit();
        Refused(A, 'WRITECOMMITRAISE');
        Check('log=before(Yes);trigger; code=Dialog rows=X:2 deps=2 notes=1', 'SDH OnDelete refuses.');
    end;

    // Guess: a Commit in the trigger does not make the variable fresh, and what it committed stays.
    [Test]
    procedure TriggerWritesCommitsAndReturns()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        OwnModify(A);
        Writer.SetValue('X', 2);
        Commit();
        Refused(A, 'WRITECOMMIT');
        Check('log=before(Yes);trigger; code=DB:RecordChanged rows=X:2 deps=2 notes=1', ChangedText());
    end;

    // Guess: the subscriber runs before the trigger and its write is undone.
    [Test]
    procedure BeforeSubscriberRaises()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        OwnModify(A);
        Writer.SetValue('X', 2);
        Commit();
        Refused(A, 'BEFORERAISE');
        Check('log=before(Yes); code=Dialog rows=X:2 deps=2 notes=0', 'SDH OnBeforeDelete refuses.');
    end;

    // Guess: what the subscriber committed stays.
    [Test]
    procedure BeforeSubscriberCommitsThenRaises()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        OwnModify(A);
        Writer.SetValue('X', 2);
        Commit();
        Refused(A, 'BEFORECOMMITRAISE');
        Check('log=before(Yes); code=Dialog rows=X:2 deps=2 notes=1', 'SDH OnBeforeDelete refuses.');
    end;

    // Guess: the own Modify counts in a later transaction too, so the variable is as stale as without the Commit.
    [Test]
    procedure OneCommitBetweenInsertAndModify()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        InsertOnly(A);
        Commit();
        A.Value := 1;
        A.Modify();
        Writer.SetValue('X', 2);
        Commit();
        Refused(A, 'DEPENDENTS');
        Check('log=before(Yes);trigger; code=DB:RecordChanged rows=X:2 deps=2 notes=0', ChangedText());
    end;

    // Guess: the own Modify counts in a later transaction too, so the variable is as stale as without the Commit.
    [Test]
    procedure TwoCommitsBetweenInsertAndModify()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        InsertOnly(A);
        Commit();
        Commit();
        A.Value := 1;
        A.Modify();
        Writer.SetValue('X', 2);
        Commit();
        Refused(A, 'DEPENDENTS');
        Check('log=before(Yes);trigger; code=DB:RecordChanged rows=X:2 deps=2 notes=0', ChangedText());
    end;

    // Guess: an Insert that returns false leaves the variable as it was.
    [Test]
    procedure FailedInsertAfterOwnModify()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
        DuplicateInserted: Boolean;
    begin
        Start(A);
        OwnModify(A);
        DuplicateInserted := A.Insert();
        Writer.SetValue('X', 2);
        Commit();
        RefusedAfterInsert(A, 'DEPENDENTS', DuplicateInserted);
        Check('log=insert(No);before(Yes);trigger; code=DB:RecordChanged rows=X:2 deps=2 notes=0', ChangedText());
    end;

    // Guess: an Insert that returns false leaves the variable as it was.
    [Test]
    procedure FailedInsertAfterInsert()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
        DuplicateInserted: Boolean;
    begin
        Start(A);
        InsertOnly(A);
        DuplicateInserted := A.Insert();
        Writer.SetValue('X', 2);
        Commit();
        RefusedAfterInsert(A, 'DEPENDENTS', DuplicateInserted);
        Check('log=insert(No);before(Yes);trigger; code=DB:RecordChanged rows=X:2 deps=2 notes=0', ChangedText());
    end;

    // Guess: the new row under the key is newer than the variable.
    [Test]
    procedure DeletedAndInsertedAgain()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        OwnModify(A);
        Writer.InsertAgain('X', 2);
        Commit();
        Refused(A, 'DEPENDENTS');
        Check('log=before(Yes);trigger; code=DB:RecordChanged rows=X:2 deps=2 notes=0', ChangedText());
    end;

    // Guess: the row now under the key is not the one the variable wrote.
    [Test]
    procedure AnotherRowRenamedToKeyAfterDelete()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        InsertSecond();
        OwnModify(A);
        Writer.Remove('X');
        Writer.Rename('Y', 'X');
        Commit();
        Refused(A, 'DEPENDENTS');
        Check('log=before(Yes);trigger; code=DB:RecordChanged rows=X:7 deps=2 notes=0', ChangedText());
    end;

    // Guess: the row now under the key is not the one the variable wrote.
    [Test]
    procedure AnotherRowRenamedToKeyAfterRename()
    var
        A: Record "SDH Row";
        Writer: Codeunit "SDH Writer";
    begin
        Start(A);
        InsertSecond();
        OwnModify(A);
        Writer.Rename('X', 'Z');
        Writer.Rename('Y', 'X');
        Commit();
        Refused(A, 'DEPENDENTS');
        Check('log=before(Yes);trigger; code=DB:RecordChanged rows=X:7,Z:1 deps=2 notes=0', ChangedText());
    end;

    // Empty tables, two dependent rows of X, and a fresh variable.
    local procedure Start(var A: Record "SDH Row")
    var
        Row: Record "SDH Row";
        Dependent: Record "SDH Dependent";
        i: Integer;
    begin
        // A test that fails before Verify() leaves its observations behind.
        Observer.Discard();
        Log.Reset('');
        Cleanup();
        for i := 1 to 2 do begin
            Dependent.Init();
            Dependent."Row No." := 'X';
            Dependent."Line No." := i;
            Dependent.Insert();
        end;
        Commit();
        Clear(A);
    end;

    local procedure Cleanup()
    var
        Row: Record "SDH Row";
        Dependent: Record "SDH Dependent";
        Note: Record "SDH Note";
    begin
        Row.DeleteAll();
        Dependent.DeleteAll();
        Note.DeleteAll();
        Commit();
    end;

    local procedure InsertOnly(var A: Record "SDH Row")
    begin
        A.Init();
        A."No." := 'X';
        A.Insert();
    end;

    local procedure OwnModify(var A: Record "SDH Row")
    begin
        InsertOnly(A);
        A.Value := 1;
        A.Modify();
    end;

    local procedure InsertSecond()
    var
        Row: Record "SDH Row";
    begin
        Row.Init();
        Row."No." := 'Y';
        Row.Value := 7;
        Row.Insert();
    end;

    local procedure Refused(var A: Record "SDH Row"; Mode: Text)
    begin
        ClearLastError();
        Log.Reset(Mode);
        DeleteRefused(A);
    end;

    local procedure RefusedAfterInsert(var A: Record "SDH Row"; Mode: Text; Inserted: Boolean)
    begin
        ClearLastError();
        Log.Reset(Mode);
        Log.Add('insert(' + Format(Inserted) + ')');
        DeleteRefused(A);
    end;

    local procedure DeleteRefused(var A: Record "SDH Row")
    begin
        asserterror
        begin
            A.Delete(true);
            Log.Add('deleted');
            Error('SDH marker');
        end;
    end;

    local procedure Check(Expected: Text; ExpectedText: Text)
    var
        Row: Record "SDH Row";
        Dependent: Record "SDH Dependent";
        Note: Record "SDH Note";
        ErrorText: Text;
        Stored: Text;
        Reading: Text;
    begin
        ErrorText := GetLastErrorText();
        if Row.FindSet() then
            repeat
                if Stored <> '' then
                    Stored += ',';
                Stored += Row."No." + ':' + Format(Row.Value);
            until Row.Next() = 0;
        Reading := 'log=' + Log.Get() + ' code=' + GetLastErrorCode() + ' rows=' + Stored + ' deps=' + Format(Dependent.Count()) + ' notes=' + Format(Note.Count());
        Observer.Observe('reading', Reading);
        Observer.Observe('text', ErrorText);
        Observer.Expect('reading', Expected);
        Observer.Expect('text', ExpectedText);
        ClearLastError();
        // The subscriber also runs for Cleanup's DeleteAll: no mode may be left that raises.
        Log.Reset('');
        Cleanup();
        // Verify() shows one value and only a part of a long one, so a difference raises everything that was read.
        if (Reading <> Expected) or (ErrorText <> ExpectedText) then
            Error('reading=[%1] text=[%2]', Reading, ErrorText);
        Observer.Verify();
    end;

    local procedure ChangedText(): Text
    begin
        exit('The changes to the SDH Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''X''');
    end;
}
