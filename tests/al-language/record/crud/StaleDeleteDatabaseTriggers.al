// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-delete-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 86556 to 86558, log codeunit 86559, subscriber codeunit 86560, writer codeunit
//   86561, test codeunit 86562
// local object: the tests commit, and the database delete trigger of a table that nothing else touches is what is under test
// Area: the stale Delete of StaleDeleteTriggers.al (own Insert, own Modify, another variable's committed Modify, one Commit) in a table for which
//   "Global Triggers".GetDatabaseTableTriggerSetup sets database triggers, as Base Application does for many tables. "SDD Row": OnDatabaseDelete
//   on, and a subscriber of OnDatabaseDelete logs. "SDD Quiet Row": OnDatabaseDelete on, the subscriber writes no log entry and only
//   counts its calls (dbcalls= in the reading), so the order of the log is the one without database triggers. "SDD Other Row": insert,
//   modify and rename on, delete not. Each table has an OnDelete trigger and subscribers of OnBeforeDeleteEvent and OnAfterDeleteEvent.
// The setup is asked once per session and table and only by a write with RunTrigger true (TableTriggerSetupCalls.al), so each test first inserts
//   and deletes another row with RunTrigger true.
// A reading is log=<before(RunTrigger); trigger; db(<Value of the RecRef OnDatabaseDelete got>); after(RunTrigger)> code=<GetLastErrorCode>
//   row=<stored Value of the row, or none>. The error text is asserted after it.
// Derived, from StaleDeleteTriggers.al: without database triggers the OnBeforeDeleteEvent subscriber and the OnDelete trigger run, the Delete is
//   refused with DB:RecordChanged, OnAfterDeleteEvent does not run; an error of the OnDelete trigger comes first; a buffer read by Get deletes.
// Measured by corpus CI on BC 27.5, 28.5 and 29.0, as of commit 685aab47b: DbDelete_Stale_OnDeleteRunsThrough and DbDelete_Stale_OnDeleteRaises.
//   So with OnDatabaseDelete on and acted on, Delete(true) of a stale buffer runs the OnBeforeDeleteEvent subscriber, the OnDelete trigger and
//   then OnDatabaseDelete with the buffer of the deleting variable (Value 1), and is refused with DB:RecordChanged and the same text as without
//   database triggers, without OnAfterDeleteEvent; an error of the OnDelete trigger comes first, and OnDatabaseDelete does not run.
// The other seven readings are still guesses, not measured (those tests raised in their own setup): Delete(false) of a stale buffer, the two
//   fresh deletes, "SDD Quiet Row" (also that OnDatabaseDelete is called once, dbcalls=1) and "SDD Other Row".
// The "SDD Other Row" readings assume an environment where nothing else switches the delete trigger on for every table (Microsoft's
//   Tests-TestLibraries does; the main test legs do not install it).
// Two further cells on "SDD All Row" (tables 86563 and 86564, codeunit 86565), with all four database triggers on and logged, no subscriber of
//   OnBeforeDeleteEvent or OnAfterDeleteEvent, an OnModify trigger that calls Modify() and updates another row, an other writer that uses
//   Validate and Modify(true), and an OnDelete trigger that reads another table by a secondary key and then raises a label error (or returns,
//   in the control, and publishes an event). Their readings are guesses, the CI run decides: the delete (log, code, row, text) and then
//   writes=<the log of the own Insert, the own Modify and the other writer>.
// BC versions: 27, 28, 29

table 86556 "SDD Row"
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
        Log: Codeunit "SDD Log";
    begin
        Log.Add('trigger');
        if Log.GetMode() = 'RAISE' then
            Error('SDD OnDelete refuses.');
    end;
}

table 86557 "SDD Quiet Row"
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
        Log: Codeunit "SDD Log";
    begin
        Log.Add('trigger');
        if Log.GetMode() = 'RAISE' then
            Error('SDD OnDelete refuses.');
    end;
}

table 86558 "SDD Other Row"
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
        Log: Codeunit "SDD Log";
    begin
        Log.Add('trigger');
        if Log.GetMode() = 'RAISE' then
            Error('SDD OnDelete refuses.');
    end;
}

codeunit 86559 "SDD Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Mode: Text;
        QuietCalls: Integer;

    procedure Reset(NewMode: Text)
    begin
        QuietCalls := 0;
        Entries := '';
        Mode := NewMode;
    end;

    procedure CountQuiet()
    begin
        QuietCalls += 1;
    end;

    procedure GetQuietCalls(): Integer
    begin
        exit(QuietCalls);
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

codeunit 86560 "SDD Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if (TableId = Database::"SDD Row") or (TableId = Database::"SDD Quiet Row") then
            OnDatabaseDelete := true;
        if TableId = Database::"SDD Other Row" then begin
            OnDatabaseInsert := true;
            OnDatabaseModify := true;
            OnDatabaseRename := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDatabaseDelete(RecRef: RecordRef)
    var
        Log: Codeunit "SDD Log";
    begin
        if (RecRef.Number() = Database::"SDD Row") or (RecRef.Number() = Database::"SDD Other Row") then
            if not RecRef.IsTemporary() then
                Log.Add('db(' + Format(RecRef.Field(2).Value()) + ')');
        if (RecRef.Number() = Database::"SDD Quiet Row") and not RecRef.IsTemporary() then
            Log.CountQuiet();
    end;

    [EventSubscriber(ObjectType::Table, Database::"SDD Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteRow(var Rec: Record "SDD Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "SDD Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('before(' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"SDD Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteRow(var Rec: Record "SDD Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "SDD Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('after(' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"SDD Quiet Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteQuietRow(var Rec: Record "SDD Quiet Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "SDD Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('before(' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"SDD Quiet Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteQuietRow(var Rec: Record "SDD Quiet Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "SDD Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('after(' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"SDD Other Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteOtherRow(var Rec: Record "SDD Other Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "SDD Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('before(' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"SDD Other Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteOtherRow(var Rec: Record "SDD Other Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "SDD Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('after(' + Format(RunTrigger) + ')');
    end;
}

codeunit 86561 "SDD Writer"
{
    procedure SetRow(NewValue: Integer)
    var
        Row: Record "SDD Row";
    begin
        Row.Get('X');
        Row.Value := NewValue;
        Row.Modify();
    end;

    procedure SetQuietRow(NewValue: Integer)
    var
        Row: Record "SDD Quiet Row";
    begin
        Row.Get('X');
        Row.Value := NewValue;
        Row.Modify();
    end;

    procedure SetOtherRow(NewValue: Integer)
    var
        Row: Record "SDD Other Row";
    begin
        Row.Get('X');
        Row.Value := NewValue;
        Row.Modify();
    end;
}

codeunit 86562 "SDD Stale Delete"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SDD Log";

    // Row X inserted (Value 0) and modified (Value 1) through A, Value 2 through the writer, one Commit.
    local procedure PrepareRow(Mode: Text; var A: Record "SDD Row")
    var
        Other: Record "SDD Row";
        Writer: Codeunit "SDD Writer";
    begin
        Observer.Discard();
        // The log mode is SingleInstance state: without this, the OnDelete of the row below raises as the test before asked.
        Log.Reset('');
        Other.DeleteAll();
        Other."No." := 'P';
        Other.Insert(true);
        Other.Delete(true);
        Commit();
        A.Init();
        A."No." := 'X';
        A.Insert();
        A.Value := 1;
        A.Modify();
        Writer.SetRow(2);
        Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    local procedure CheckRow(Expected: Text; ExpectedText: Text)
    var
        Row: Record "SDD Row";
        ErrorText: Text;
        Stored: Text;
    begin
        ErrorText := GetLastErrorText();
        Stored := 'none';
        if Row.Get('X') then
            Stored := Format(Row.Value);
        Observer.Observe('reading', 'log=' + Log.Get() + ' code=' + GetLastErrorCode() + ' row=' + Stored);
        Observer.Observe('text', ErrorText);
        Observer.Expect('reading', Expected);
        Observer.Expect('text', ExpectedText);
        ClearLastError();
        Row.DeleteAll();
        Commit();
        Observer.Verify();
    end;

    // Row X inserted (Value 0) and modified (Value 1) through A, Value 2 through the writer, one Commit.
    local procedure PrepareQuietRow(Mode: Text; var A: Record "SDD Quiet Row")
    var
        Other: Record "SDD Quiet Row";
        Writer: Codeunit "SDD Writer";
    begin
        Observer.Discard();
        // The log mode is SingleInstance state: without this, the OnDelete of the row below raises as the test before asked.
        Log.Reset('');
        Other.DeleteAll();
        Other."No." := 'P';
        Other.Insert(true);
        Other.Delete(true);
        Commit();
        A.Init();
        A."No." := 'X';
        A.Insert();
        A.Value := 1;
        A.Modify();
        Writer.SetQuietRow(2);
        Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    local procedure CheckQuietRow(Expected: Text; ExpectedText: Text)
    var
        Row: Record "SDD Quiet Row";
        ErrorText: Text;
        Stored: Text;
    begin
        ErrorText := GetLastErrorText();
        Stored := 'none';
        if Row.Get('X') then
            Stored := Format(Row.Value);
        Observer.Observe('reading', 'log=' + Log.Get() + ' code=' + GetLastErrorCode() + ' row=' + Stored + ' dbcalls=' + Format(Log.GetQuietCalls()));
        Observer.Observe('text', ErrorText);
        Observer.Expect('reading', Expected);
        Observer.Expect('text', ExpectedText);
        ClearLastError();
        Row.DeleteAll();
        Commit();
        Observer.Verify();
    end;

    // Row X inserted (Value 0) and modified (Value 1) through A, Value 2 through the writer, one Commit.
    local procedure PrepareOtherRow(Mode: Text; var A: Record "SDD Other Row")
    var
        Other: Record "SDD Other Row";
        Writer: Codeunit "SDD Writer";
    begin
        Observer.Discard();
        // The log mode is SingleInstance state: without this, the OnDelete of the row below raises as the test before asked.
        Log.Reset('');
        Other.DeleteAll();
        Other."No." := 'P';
        Other.Insert(true);
        Other.Delete(true);
        Commit();
        A.Init();
        A."No." := 'X';
        A.Insert();
        A.Value := 1;
        A.Modify();
        Writer.SetOtherRow(2);
        Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    local procedure CheckOtherRow(Expected: Text; ExpectedText: Text)
    var
        Row: Record "SDD Other Row";
        ErrorText: Text;
        Stored: Text;
    begin
        ErrorText := GetLastErrorText();
        Stored := 'none';
        if Row.Get('X') then
            Stored := Format(Row.Value);
        Observer.Observe('reading', 'log=' + Log.Get() + ' code=' + GetLastErrorCode() + ' row=' + Stored);
        Observer.Observe('text', ErrorText);
        Observer.Expect('reading', Expected);
        Observer.Expect('text', ExpectedText);
        ClearLastError();
        Row.DeleteAll();
        Commit();
        Observer.Verify();
    end;

    [Test]
    procedure DbDelete_Stale_OnDeleteRunsThrough()
    var
        A: Record "SDD Row";
    begin
        PrepareRow('RUN', A);
        asserterror
        begin
            A.Delete(true);
            Log.Add('deleted');
            Error('SDD marker');
        end;
        CheckRow('log=before(Yes);trigger;db(1); code=DB:RecordChanged row=2', 'The changes to the SDD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''X''');
    end;

    [Test]
    procedure DbDelete_Stale_OnDeleteRaises()
    var
        A: Record "SDD Row";
    begin
        PrepareRow('RAISE', A);
        asserterror
        begin
            A.Delete(true);
            Log.Add('deleted');
            Error('SDD marker');
        end;
        CheckRow('log=before(Yes);trigger; code=Dialog row=2', 'SDD OnDelete refuses.');
    end;

    [Test]
    procedure DbDelete_Stale_DeleteFalse()
    var
        A: Record "SDD Row";
    begin
        PrepareRow('RAISE', A);
        asserterror
        begin
            A.Delete(false);
            Log.Add('deleted');
            Error('SDD marker');
        end;
        CheckRow('log=before(No);db(1); code=DB:RecordChanged row=2', 'The changes to the SDD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''X''');
    end;

    [Test]
    procedure DbDeleteNobodyActs_Stale_OnDeleteRunsThrough()
    var
        A: Record "SDD Quiet Row";
    begin
        PrepareQuietRow('RUN', A);
        asserterror
        begin
            A.Delete(true);
            Log.Add('deleted');
            Error('SDD marker');
        end;
        CheckQuietRow('log=before(Yes);trigger; code=DB:RecordChanged row=2 dbcalls=1', 'The changes to the SDD Quiet Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''X''');
    end;

    [Test]
    procedure DbDeleteNobodyActs_Stale_DeleteFalse()
    var
        A: Record "SDD Quiet Row";
    begin
        PrepareQuietRow('RAISE', A);
        asserterror
        begin
            A.Delete(false);
            Log.Add('deleted');
            Error('SDD marker');
        end;
        CheckQuietRow('log=before(No); code=DB:RecordChanged row=2 dbcalls=1', 'The changes to the SDD Quiet Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''X''');
    end;

    [Test]
    procedure DbOtherTriggersOnly_Stale_OnDeleteRunsThrough()
    var
        A: Record "SDD Other Row";
    begin
        PrepareOtherRow('RUN', A);
        asserterror
        begin
            A.Delete(true);
            Log.Add('deleted');
            Error('SDD marker');
        end;
        CheckOtherRow('log=before(Yes);trigger; code=DB:RecordChanged row=2', 'The changes to the SDD Other Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''X''');
    end;

    [Test]
    procedure DbOtherTriggersOnly_Stale_DeleteFalse()
    var
        A: Record "SDD Other Row";
    begin
        PrepareOtherRow('RAISE', A);
        asserterror
        begin
            A.Delete(false);
            Log.Add('deleted');
            Error('SDD marker');
        end;
        CheckOtherRow('log=before(No); code=DB:RecordChanged row=2', 'The changes to the SDD Other Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''X''');
    end;

    [Test]
    procedure DbDelete_Fresh_DeleteTrue()
    var
        A: Record "SDD Row";
    begin
        PrepareRow('RUN', A);
        A.Get('X');
        A.Delete(true);
        CheckRow('log=before(Yes);trigger;db(2);after(Yes); code= row=none', '');
    end;

    [Test]
    procedure DbDelete_Fresh_DeleteFalse()
    var
        A: Record "SDD Row";
    begin
        PrepareRow('RUN', A);
        A.Get('X');
        A.Delete(false);
        CheckRow('log=before(No);db(2);after(No); code= row=none', '');
    end;

    [Test]
    procedure DbAllOn_Stale_OnDeleteReadsThenRaises()
    var
        A: Record "SDD All Row";
        Writes: Text;
    begin
        PrepareAllRow('RAISE', A, Writes);
        asserterror
        begin
            A.Delete(true);
            Log.Add('deleted');
            Error('SDD marker');
        end;
        CheckAllRow(Writes, 'log=trigger; code=Dialog row=2', 'SDD row X is still in use.', 'dbinsert(0);dbmodify(1);validate;onmodify;dbmodify(2);dbmodify(2);'); // guess
    end;

    [Test]
    procedure DbAllOn_Stale_OnDeleteReadsAndReturns()
    var
        A: Record "SDD All Row";
        Writes: Text;
    begin
        PrepareAllRow('RUN', A, Writes);
        asserterror
        begin
            A.Delete(true);
            Log.Add('deleted');
            Error('SDD marker');
        end;
        CheckAllRow(Writes, 'log=trigger;event;dbdelete(1); code=DB:RecordChanged row=2', 'The changes to the SDD All Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''X''', 'dbinsert(0);dbmodify(1);validate;onmodify;dbmodify(2);dbmodify(2);'); // guess
    end;

    // Row X inserted (Value 0) and modified (Value 1) through A, then validated to 2 and modified with RunTrigger by the writer, one Commit.
    local procedure PrepareAllRow(Mode: Text; var A: Record "SDD All Row"; var Writes: Text)
    var
        Other: Record "SDD All Row";
        Ref: Record "SDD Ref Row";
        Writer: Codeunit "SDD All Database Triggers";
    begin
        Observer.Discard();
        // The log mode is SingleInstance state: without this, the OnDelete of the row below raises as the test before asked.
        Log.Reset('');
        Other.DeleteAll();
        Ref.DeleteAll();
        Ref."No." := 'R1';
        Ref.Category := 'C1';
        Ref.Insert();
        Other."No." := 'P';
        Other.Insert(true);
        Other.Delete(true);
        Commit();
        Log.Reset(Mode);
        A.Init();
        A."No." := 'X';
        A.Insert();
        A.Value := 1;
        A.Modify();
        Writer.SetRow(2);
        Commit();
        ClearLastError();
        Writes := Log.Get();
        Log.Reset(Mode);
    end;

    local procedure CheckAllRow(Writes: Text; Expected: Text; ExpectedText: Text; ExpectedWrites: Text)
    var
        Row: Record "SDD All Row";
        ErrorText: Text;
        Stored: Text;
    begin
        ErrorText := GetLastErrorText();
        Stored := 'none';
        if Row.Get('X') then
            Stored := Format(Row.Value);
        Observer.Observe('reading', 'log=' + Log.Get() + ' code=' + GetLastErrorCode() + ' row=' + Stored);
        Observer.Observe('text', ErrorText);
        Observer.Observe('writes', Writes);
        Observer.Expect('reading', Expected);
        Observer.Expect('text', ExpectedText);
        Observer.Expect('writes', ExpectedWrites);
        ClearLastError();
        Row.DeleteAll();
        Commit();
        Observer.Verify();
    end;
}

table 86563 "SDD All Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Value; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "SDD Log";
            begin
                Log.Add('validate');
            end;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Ref: Record "SDD Ref Row";
        Log: Codeunit "SDD Log";
    begin
        Log.Add('onmodify');
        Modify();
        if Ref.Get('R1') then begin
            Ref.Touched += 1;
            Ref.Modify();
        end;
    end;

    trigger OnDelete()
    var
        Ref: Record "SDD Ref Row";
        Log: Codeunit "SDD Log";
        InUseErr: Label 'SDD row %1 is still in use.', Comment = '%1 = the number of the row';
    begin
        Ref.SetCurrentKey(Category);
        Ref.SetRange(Category, 'C1');
        Log.Add('trigger');
        if not Ref.IsEmpty() then
            if Log.GetMode() = 'RAISE' then
                Error(InUseErr, "No.");
        OnAfterDeleteCheck(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterDeleteCheck(var Row: Record "SDD All Row")
    begin
    end;
}

table 86564 "SDD Ref Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Category; Code[10]) { DataClassification = SystemMetadata; }
        field(3; Touched; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByCategory; Category) { }
    }
}

codeunit 86565 "SDD All Database Triggers"
{
    procedure SetRow(NewValue: Integer)
    var
        Row: Record "SDD All Row";
    begin
        Row.Get('X');
        Row.Validate(Value, NewValue);
        Row.Modify(true);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId <> Database::"SDD All Row" then
            exit;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
        OnDatabaseRename := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnDatabaseInsert(RecRef: RecordRef)
    begin
        Note('dbinsert', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure OnDatabaseModify(RecRef: RecordRef)
    begin
        Note('dbmodify', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDatabaseDelete(RecRef: RecordRef)
    begin
        Note('dbdelete', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseRename', '', false, false)]
    local procedure OnDatabaseRename(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        Note('dbrename', RecRef);
    end;

    [EventSubscriber(ObjectType::Table, Database::"SDD All Row", 'OnAfterDeleteCheck', '', false, false)]
    local procedure OnAfterDeleteCheck(var Row: Record "SDD All Row")
    var
        Log: Codeunit "SDD Log";
    begin
        Log.Add('event');
    end;

    local procedure Note(Name: Text; var RecRef: RecordRef)
    var
        Log: Codeunit "SDD Log";
    begin
        if (RecRef.Number() = Database::"SDD All Row") and not RecRef.IsTemporary() then
            Log.Add(Name + '(' + Format(RecRef.Field(2).Value()) + ')');
    end;
}
