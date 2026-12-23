// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-delete-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 86550 and 86551, log codeunit 86552, subscriber codeunit 86553, writer
//   codeunit 86554, test codeunit 86555
// local object: the tests commit, and the OnDelete trigger and the delete events of the table are what is under test
// Area: Delete through a variable that inserted and then modified its row, after another variable modified the row and the change was
//   committed (stale), with an OnDelete trigger that raises, runs through, or deletes rows of another table, and subscribers of
//   OnBeforeDeleteEvent and OnAfterDeleteEvent. Controls: without the own Modify; a Get before the Delete; no Commit between the other
//   variable's Modify and the Delete; Delete(false).
// A reading is log=<what ran, in a SingleInstance codeunit, which an asserterror does not undo> code=<GetLastErrorCode>
//   row=<stored Value of the row, or none> deps=<rows of the dependent table>. The error text is asserted after it. A Delete that is
//   expected to fail runs in asserterror together with a marker: if the Delete succeeds, the log ends in "deleted".
// Derived, from pinned tests:
//   - a stale Delete is refused with DB:RecordChanged when the other write was committed and nothing was written since; the
//     OnBeforeDeleteEvent subscriber and the OnDelete trigger run before the refusal, OnAfterDeleteEvent does not, and what they wrote
//     is rolled back: Y32StaleDeleteTests.al (an own Insert without a Modify, two and three Commits back) and
//     TestRecordStaleBufferWrite.al (RU_Stale_InsertBuffer_Delete_NothingAfterCommit). The text is that of Y32StaleDeleteTests.al.
//   - an error of the OnDelete trigger comes before that check (from the same order);
//   - a fresh buffer (after Get) deletes, and without a Commit the other variable's write does not make the buffer stale
//     (TestRecordStaleBufferWrite.al); asserterror rolls back to the last Commit.
// Not derived, the CI run decides: the order of trigger, subscribers and refusal one Commit after the own write, with the own Modify
//   between the Insert and the other write (the Stale_ readings) and without it (StaleNoOwnModify_), read as the Y32 order.
// BC versions: 27, 28, 29

table 86550 "SDL Row"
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
        Dependent: Record "SDL Dependent";
        Log: Codeunit "SDL Log";
    begin
        Log.Add('trigger');
        case Log.GetMode() of
            'RAISE':
                Error('SDL OnDelete refuses.');
            'DEPENDENTS':
                begin
                    Dependent.SetRange("Row No.", "No.");
                    Dependent.DeleteAll();
                end;
        end;
    end;
}

table 86551 "SDL Dependent"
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

codeunit 86552 "SDL Log"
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

codeunit 86553 "SDL Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"SDL Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete(var Rec: Record "SDL Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "SDL Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('before(' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"SDL Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDelete(var Rec: Record "SDL Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "SDL Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('after(' + Format(RunTrigger) + ')');
    end;
}

codeunit 86554 "SDL Writer"
{
    procedure SetValue(No: Code[10]; NewValue: Integer)
    var
        Row: Record "SDL Row";
    begin
        Row.Get(No);
        Row.Value := NewValue;
        Row.Modify();
    end;
}

codeunit 86555 "SDL Stale Delete"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SDL Log";

    local procedure Cleanup()
    var
        Row: Record "SDL Row";
        Dependent: Record "SDL Dependent";
    begin
        Row.DeleteAll();
        Dependent.DeleteAll();
        Commit();
    end;

    // Row X inserted (Value 0) and, with OwnModify, modified (Value 1) through A, two dependent rows, then Value 2 through the writer.
    local procedure Prepare(Mode: Text; var A: Record "SDL Row"; OwnModify: Boolean; CommitAfter: Boolean)
    var
        Dependent: Record "SDL Dependent";
        Writer: Codeunit "SDL Writer";
        i: Integer;
    begin
        Observer.Discard();
        Cleanup();
        A.Init();
        A."No." := 'X';
        A.Insert();
        if OwnModify then begin
            A.Value := 1;
            A.Modify();
        end;
        for i := 1 to 2 do begin
            Dependent.Init();
            Dependent."Row No." := 'X';
            Dependent."Line No." := i;
            Dependent.Insert();
        end;
        Writer.SetValue('X', 2);
        if CommitAfter then
            Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    local procedure Check(Expected: Text; ExpectedText: Text)
    var
        Row: Record "SDL Row";
        Dependent: Record "SDL Dependent";
        ErrorText: Text;
        Stored: Text;
    begin
        ErrorText := GetLastErrorText();
        Stored := 'none';
        if Row.Get('X') then
            Stored := Format(Row.Value);
        Observer.Observe('reading', 'log=' + Log.Get() + ' code=' + GetLastErrorCode() + ' row=' + Stored + ' deps=' + Format(Dependent.Count()));
        Observer.Observe('text', ErrorText);
        Observer.Expect('reading', Expected);
        Observer.Expect('text', ExpectedText);
        ClearLastError();
        Cleanup();
        Observer.Verify();
    end;

    local procedure Refused(var A: Record "SDL Row"; RunTrigger: Boolean)
    begin
        asserterror
        begin
            A.Delete(RunTrigger);
            Log.Add('deleted');
            Error('SDL marker');
        end;
    end;

    local procedure ChangedText(): Text
    begin
        exit('The changes to the SDL Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''X''');
    end;

    [Test]
    procedure Stale_OnDeleteRaises()
    var
        A: Record "SDL Row";
    begin
        Prepare('RAISE', A, true, true);
        Refused(A, true);
        Check('log=before(Yes);trigger; code=Dialog row=2 deps=2', 'SDL OnDelete refuses.');
    end;

    [Test]
    procedure Stale_OnDeleteRunsThrough()
    var
        A: Record "SDL Row";
    begin
        Prepare('RUN', A, true, true);
        Refused(A, true);
        Check('log=before(Yes);trigger; code=DB:RecordChanged row=2 deps=2', ChangedText());
    end;

    [Test]
    procedure Stale_OnDeleteDeletesDependents()
    var
        A: Record "SDL Row";
    begin
        Prepare('DEPENDENTS', A, true, true);
        Refused(A, true);
        Check('log=before(Yes);trigger; code=DB:RecordChanged row=2 deps=2', ChangedText());
    end;

    [Test]
    procedure Stale_DeleteFalse()
    var
        A: Record "SDL Row";
    begin
        Prepare('RAISE', A, true, true);
        Refused(A, false);
        Check('log=before(No); code=DB:RecordChanged row=2 deps=2', ChangedText());
    end;

    [Test]
    procedure StaleNoOwnModify_OnDeleteRaises()
    var
        A: Record "SDL Row";
    begin
        Prepare('RAISE', A, false, true);
        Refused(A, true);
        Check('log=before(Yes);trigger; code=Dialog row=2 deps=2', 'SDL OnDelete refuses.');
    end;

    [Test]
    procedure StaleNoOwnModify_OnDeleteRunsThrough()
    var
        A: Record "SDL Row";
    begin
        Prepare('RUN', A, false, true);
        Refused(A, true);
        Check('log=before(Yes);trigger; code=DB:RecordChanged row=2 deps=2', ChangedText());
    end;

    [Test]
    procedure StaleNoOwnModify_OnDeleteDeletesDependents()
    var
        A: Record "SDL Row";
    begin
        Prepare('DEPENDENTS', A, false, true);
        Refused(A, true);
        Check('log=before(Yes);trigger; code=DB:RecordChanged row=2 deps=2', ChangedText());
    end;

    [Test]
    procedure StaleNoOwnModify_DeleteFalse()
    var
        A: Record "SDL Row";
    begin
        Prepare('RAISE', A, false, true);
        Refused(A, false);
        Check('log=before(No); code=DB:RecordChanged row=2 deps=2', ChangedText());
    end;

    [Test]
    procedure GetBeforeDelete_OnDeleteRaises()
    var
        A: Record "SDL Row";
    begin
        Prepare('RAISE', A, true, true);
        A.Get('X');
        Refused(A, true);
        Check('log=before(Yes);trigger; code=Dialog row=2 deps=2', 'SDL OnDelete refuses.');
    end;

    [Test]
    procedure GetBeforeDelete_OnDeleteRunsThrough()
    var
        A: Record "SDL Row";
    begin
        Prepare('RUN', A, true, true);
        A.Get('X');
        A.Delete(true);
        Check('log=before(Yes);trigger;after(Yes); code= row=none deps=2', '');
    end;

    [Test]
    procedure GetBeforeDelete_OnDeleteDeletesDependents()
    var
        A: Record "SDL Row";
    begin
        Prepare('DEPENDENTS', A, true, true);
        A.Get('X');
        A.Delete(true);
        Check('log=before(Yes);trigger;after(Yes); code= row=none deps=0', '');
    end;

    [Test]
    procedure GetBeforeDelete_DeleteFalse()
    var
        A: Record "SDL Row";
    begin
        Prepare('RAISE', A, true, true);
        A.Get('X');
        A.Delete(false);
        Check('log=before(No);after(No); code= row=none deps=2', '');
    end;

    [Test]
    procedure NoCommit_OnDeleteRaises()
    var
        A: Record "SDL Row";
    begin
        Prepare('RAISE', A, true, false);
        Refused(A, true);
        Check('log=before(Yes);trigger; code=Dialog row=none deps=0', 'SDL OnDelete refuses.');
    end;

    [Test]
    procedure NoCommit_OnDeleteRunsThrough()
    var
        A: Record "SDL Row";
    begin
        Prepare('RUN', A, true, false);
        A.Delete(true);
        Check('log=before(Yes);trigger;after(Yes); code= row=none deps=2', '');
    end;

    [Test]
    procedure NoCommit_OnDeleteDeletesDependents()
    var
        A: Record "SDL Row";
    begin
        Prepare('DEPENDENTS', A, true, false);
        A.Delete(true);
        Check('log=before(Yes);trigger;after(Yes); code= row=none deps=0', '');
    end;

    [Test]
    procedure NoCommit_DeleteFalse()
    var
        A: Record "SDL Row";
    begin
        Prepare('RAISE', A, true, false);
        A.Delete(false);
        Check('log=before(No);after(No); code= row=none deps=2', '');
    end;
}
