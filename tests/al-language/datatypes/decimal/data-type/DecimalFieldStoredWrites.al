// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/decimal/decimal-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALTFixtureCleanup; own tables 95944, 95946, 95947, codeunits 95945 (log), 95948 (cells),
//   95949 (tests), 95952 (subscribers)
// local object: the tables differ in the code that runs at a write (none; triggers and event subscribers; database triggers turned on),
//   which is under test; the log and the subscribers show the order.
// Area: a stored write of a value past the range of a Decimal field, -999,999,999,999,999.99 .. 999,999,999,999,999.99: when does the
//   error come? The value is a sum that CalcSums reads into the field without an error ("DEC FieldWrite Tests"/
//   Stored_CalcSums_PastRange); ModifyAll gets it as its argument. Insert, Modify and ModifyAll, with and without triggers, as a
//   statement and with the result used, on the three tables. None of the tables has a Blob field.
//   A result is the steps that ran, for a positive value, a negative one and one in range: `before` and `after` (event subscribers),
//   `trigger` (OnInsert, OnModify), `database` (OnDatabaseInsert, OnDatabaseModify), `true` or `false` (the result used), `returned` (the statement ended),
//   `read` (the next read of the table ended), then `raises <value>` for the range error, or `done`.
//   Measured on a local BC 28.5 (Linux, W1, en-US session).
// BC versions: 27, 28, 29 by CI
table 95944 "DEC StoredWrite Plain Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 95945 "DEC StoredWrite Log"
{
    SingleInstance = true;

    var
        Steps: List of [Text];

    procedure Clear()
    begin
        System.Clear(Steps);
    end;

    procedure Add(Step: Text)
    begin
        Steps.Add(Step);
    end;

    procedure AsText() T: Text
    var
        Step: Text;
    begin
        foreach Step in Steps do
            T += Step + ';';
    end;
}

table 95946 "DEC StoredWrite Log Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        StepLog: Codeunit "DEC StoredWrite Log";

    trigger OnInsert()
    begin
        StepLog.Add('trigger');
    end;

    trigger OnModify()
    begin
        StepLog.Add('trigger');
    end;
}

table 95947 "DEC StoredWrite Db Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 95952 "DEC StoredWrite Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"DEC StoredWrite Log Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert()
    var
        StepLog: Codeunit "DEC StoredWrite Log";
    begin
        StepLog.Add('before');
    end;

    [EventSubscriber(ObjectType::Table, Database::"DEC StoredWrite Log Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert()
    var
        StepLog: Codeunit "DEC StoredWrite Log";
    begin
        StepLog.Add('after');
    end;

    [EventSubscriber(ObjectType::Table, Database::"DEC StoredWrite Log Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify()
    var
        StepLog: Codeunit "DEC StoredWrite Log";
    begin
        StepLog.Add('before');
    end;

    [EventSubscriber(ObjectType::Table, Database::"DEC StoredWrite Log Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify()
    var
        StepLog: Codeunit "DEC StoredWrite Log";
    begin
        StepLog.Add('after');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure TurnOn(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId <> Database::"DEC StoredWrite Db Row" then
            exit;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure DatabaseInsert(RecRef: RecordRef)
    var
        StepLog: Codeunit "DEC StoredWrite Log";
    begin
        if RecRef.Number = Database::"DEC StoredWrite Db Row" then
            StepLog.Add('database');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure DatabaseModify(RecRef: RecordRef)
    var
        StepLog: Codeunit "DEC StoredWrite Log";
    begin
        if RecRef.Number = Database::"DEC StoredWrite Db Row" then
            StepLog.Add('database');
    end;
}

codeunit 95948 "DEC StoredWrite Probe"
{
    var
        StepLog: Codeunit "DEC StoredWrite Log";

    procedure Cell(var Observer: Codeunit "Probe Observer"; Table: Text; Form: Text)
    begin
        Observer.Observe(Table + ' ' + Form, Run(Table, Form, 999999999999999.99) + ' | ' + Run(Table, Form, -999999999999999.99) + ' | ' + Run(Table, Form, 1));
    end;

    // The error at the end rolls the rows back.
    local procedure Run(Table: Text; Form: Text; V: Decimal): Text
    var
        T: Text;
        Before: Text;
        Behind: Text;
    begin
        asserterror
        begin
            case Table of
                'plain':
                    WritePlain(Form, V);
                'log':
                    WriteLog(Form, V);
                'database':
                    WriteDb(Form, V);
            end;
            Error('done');
        end;
        T := GetLastErrorText();
        Before := 'The value of Decimal parameter  is outside of the permitted range. The current value is: ';
        Behind := '. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.';
        if (GetLastErrorCode() = 'OutsidePermittedRange') and T.StartsWith(Before) and T.EndsWith(Behind) then
            T := 'raises ' + CopyStr(T, StrLen(Before) + 1, StrLen(T) - StrLen(Before) - StrLen(Behind));
        exit(StepLog.AsText() + T);
    end;

    // The sum of the two rows, as an argument.
    local procedure Past(V: Decimal): Decimal
    begin
        exit(V + V);
    end;

    local procedure WritePlain(Form: Text; V: Decimal)
    var
        Row: Record "DEC StoredWrite Plain Row";
        Other: Record "DEC StoredWrite Plain Row";
    begin
        // Two rows with V: their sum is the value that is written.
        Row.Amount := V;
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Row.Get(1);
        Row.CalcSums(Amount);
        if Form.StartsWith('insert') then
            Row.Id := 3;
        StepLog.Clear();
        case Form of
            'insert':
                Row.Insert();
            'insert true':
                Row.Insert(true);
            'insert used':
                StepLog.Add(Format(Row.Insert(), 0, 9));
            'insert true used':
                StepLog.Add(Format(Row.Insert(true), 0, 9));
            'modify':
                Row.Modify();
            'modify true':
                Row.Modify(true);
            'modify used':
                StepLog.Add(Format(Row.Modify(), 0, 9));
            'modify true used':
                StepLog.Add(Format(Row.Modify(true), 0, 9));
            'modifyall no row':
                begin
                    Other.SetRange(Id, 7);
                    Other.ModifyAll(Amount, Past(V));
                end;
            'modifyall true no row':
                begin
                    Other.SetRange(Id, 7);
                    Other.ModifyAll(Amount, Past(V), true);
                end;
            'modifyall':
                Other.ModifyAll(Amount, Past(V));
            'modifyall true':
                Other.ModifyAll(Amount, Past(V), true);
        end;
        StepLog.Add('returned');
        Other.Reset();
        if Other.FindLast() then;
        StepLog.Add('read');
    end;

    local procedure WriteLog(Form: Text; V: Decimal)
    var
        Row: Record "DEC StoredWrite Log Row";
        Other: Record "DEC StoredWrite Log Row";
    begin
        // Two rows with V: their sum is the value that is written.
        Row.Amount := V;
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Row.Get(1);
        Row.CalcSums(Amount);
        if Form.StartsWith('insert') then
            Row.Id := 3;
        StepLog.Clear();
        case Form of
            'insert':
                Row.Insert();
            'insert true':
                Row.Insert(true);
            'insert used':
                StepLog.Add(Format(Row.Insert(), 0, 9));
            'insert true used':
                StepLog.Add(Format(Row.Insert(true), 0, 9));
            'modify':
                Row.Modify();
            'modify true':
                Row.Modify(true);
            'modify used':
                StepLog.Add(Format(Row.Modify(), 0, 9));
            'modify true used':
                StepLog.Add(Format(Row.Modify(true), 0, 9));
            'modifyall no row':
                begin
                    Other.SetRange(Id, 7);
                    Other.ModifyAll(Amount, Past(V));
                end;
            'modifyall true no row':
                begin
                    Other.SetRange(Id, 7);
                    Other.ModifyAll(Amount, Past(V), true);
                end;
            'modifyall':
                Other.ModifyAll(Amount, Past(V));
            'modifyall true':
                Other.ModifyAll(Amount, Past(V), true);
        end;
        StepLog.Add('returned');
        Other.Reset();
        if Other.FindLast() then;
        StepLog.Add('read');
    end;

    local procedure WriteDb(Form: Text; V: Decimal)
    var
        Row: Record "DEC StoredWrite Db Row";
        Other: Record "DEC StoredWrite Db Row";
    begin
        // Two rows with V: their sum is the value that is written.
        Row.Amount := V;
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Row.Get(1);
        Row.CalcSums(Amount);
        if Form.StartsWith('insert') then
            Row.Id := 3;
        StepLog.Clear();
        case Form of
            'insert':
                Row.Insert();
            'insert true':
                Row.Insert(true);
            'insert used':
                StepLog.Add(Format(Row.Insert(), 0, 9));
            'insert true used':
                StepLog.Add(Format(Row.Insert(true), 0, 9));
            'modify':
                Row.Modify();
            'modify true':
                Row.Modify(true);
            'modify used':
                StepLog.Add(Format(Row.Modify(), 0, 9));
            'modify true used':
                StepLog.Add(Format(Row.Modify(true), 0, 9));
            'modifyall no row':
                begin
                    Other.SetRange(Id, 7);
                    Other.ModifyAll(Amount, Past(V));
                end;
            'modifyall true no row':
                begin
                    Other.SetRange(Id, 7);
                    Other.ModifyAll(Amount, Past(V), true);
                end;
            'modifyall':
                Other.ModifyAll(Amount, Past(V));
            'modifyall true':
                Other.ModifyAll(Amount, Past(V), true);
        end;
        StepLog.Add('returned');
        Other.Reset();
        if Other.FindLast() then;
        StepLog.Add('read');
    end;
}

codeunit 95949 "DEC StoredWrite Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        FixtureCleanup.Initialize();
    end;

    [Test]
    // CLAIM: an Insert of a row with a value past the range: as a statement, with and without RunTrigger, the statement returns and the next read of the table raises; with its result used, Insert raises itself.
    procedure Stored_Insert_TableWithoutCode_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'plain', 'insert');
        Probe.Cell(Observer, 'plain', 'insert true');
        Probe.Cell(Observer, 'plain', 'insert used');
        Probe.Cell(Observer, 'plain', 'insert true used');

        Observer.Expect('plain insert', 'returned;raises 1,999,999,999,999,999.98 | returned;raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('plain insert true', 'returned;raises 1,999,999,999,999,999.98 | returned;raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('plain insert used', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | true;returned;read;done');
        Observer.Expect('plain insert true used', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | true;returned;read;done');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a Modify of a row with a value past the range raises at the statement in all four forms.
    procedure Stored_Modify_TableWithoutCode_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'plain', 'modify');
        Probe.Cell(Observer, 'plain', 'modify true');
        Probe.Cell(Observer, 'plain', 'modify used');
        Probe.Cell(Observer, 'plain', 'modify true used');

        Observer.Expect('plain modify', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('plain modify true', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('plain modify used', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | true;returned;read;done');
        Observer.Expect('plain modify true used', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | true;returned;read;done');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a ModifyAll of a value past the range raises at the statement.
    procedure Stored_ModifyAll_TableWithoutCode_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'plain', 'modifyall');
        Probe.Cell(Observer, 'plain', 'modifyall true');

        Observer.Expect('plain modifyall', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('plain modifyall true', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: an Insert of a row with a value past the range: as a statement, after the event before, OnInsert and the event after it ran, the statement returns and the next read of the table raises; with its result used, Insert raises itself, after the event before and OnInsert, and the event after it does not run.
    procedure Stored_Insert_TriggerAndSubscribers_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'log', 'insert');
        Probe.Cell(Observer, 'log', 'insert true');
        Probe.Cell(Observer, 'log', 'insert used');
        Probe.Cell(Observer, 'log', 'insert true used');

        Observer.Expect('log insert', 'before;after;returned;raises 1,999,999,999,999,999.98 | before;after;returned;raises -1,999,999,999,999,999.98 | before;after;returned;read;done');
        Observer.Expect('log insert true', 'before;trigger;after;returned;raises 1,999,999,999,999,999.98 | before;trigger;after;returned;raises -1,999,999,999,999,999.98 | before;trigger;after;returned;read;done');
        Observer.Expect('log insert used', 'before;raises 1,999,999,999,999,999.98 | before;raises -1,999,999,999,999,999.98 | before;after;true;returned;read;done');
        Observer.Expect('log insert true used', 'before;trigger;raises 1,999,999,999,999,999.98 | before;trigger;raises -1,999,999,999,999,999.98 | before;trigger;after;true;returned;read;done');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a Modify of a row with a value past the range raises at the statement, after the event before and OnModify; the event after it does not run.
    procedure Stored_Modify_TriggerAndSubscribers_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'log', 'modify');
        Probe.Cell(Observer, 'log', 'modify true');
        Probe.Cell(Observer, 'log', 'modify used');
        Probe.Cell(Observer, 'log', 'modify true used');

        Observer.Expect('log modify', 'before;raises 1,999,999,999,999,999.98 | before;raises -1,999,999,999,999,999.98 | before;after;returned;read;done');
        Observer.Expect('log modify true', 'before;trigger;raises 1,999,999,999,999,999.98 | before;trigger;raises -1,999,999,999,999,999.98 | before;trigger;after;returned;read;done');
        Observer.Expect('log modify used', 'before;raises 1,999,999,999,999,999.98 | before;raises -1,999,999,999,999,999.98 | before;after;true;returned;read;done');
        Observer.Expect('log modify true used', 'before;trigger;raises 1,999,999,999,999,999.98 | before;trigger;raises -1,999,999,999,999,999.98 | before;trigger;after;true;returned;read;done');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a ModifyAll of a value past the range raises at the statement, before any event or OnModify runs.
    procedure Stored_ModifyAll_TriggerAndSubscribers_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'log', 'modifyall');
        Probe.Cell(Observer, 'log', 'modifyall true');

        Observer.Expect('log modifyall', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | before;after;before;after;returned;read;done');
        Observer.Expect('log modifyall true', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | before;trigger;after;before;trigger;after;returned;read;done');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: an Insert of a row with a value past the range: as a statement, after OnDatabaseInsert ran, the statement returns and the next read of the table raises; with its result used, Insert raises itself, after OnDatabaseInsert ran.
    procedure Stored_Insert_DatabaseTriggersOn_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'database', 'insert');
        Probe.Cell(Observer, 'database', 'insert true');
        Probe.Cell(Observer, 'database', 'insert used');
        Probe.Cell(Observer, 'database', 'insert true used');

        Observer.Expect('database insert', 'database;returned;raises 1,999,999,999,999,999.98 | database;returned;raises -1,999,999,999,999,999.98 | database;returned;read;done');
        Observer.Expect('database insert true', 'database;returned;raises 1,999,999,999,999,999.98 | database;returned;raises -1,999,999,999,999,999.98 | database;returned;read;done');
        Observer.Expect('database insert used', 'database;raises 1,999,999,999,999,999.98 | database;raises -1,999,999,999,999,999.98 | database;true;returned;read;done');
        Observer.Expect('database insert true used', 'database;raises 1,999,999,999,999,999.98 | database;raises -1,999,999,999,999,999.98 | database;true;returned;read;done');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a Modify of a row with a value past the range raises at the statement, after OnDatabaseModify ran.
    procedure Stored_Modify_DatabaseTriggersOn_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'database', 'modify');
        Probe.Cell(Observer, 'database', 'modify true');
        Probe.Cell(Observer, 'database', 'modify used');
        Probe.Cell(Observer, 'database', 'modify true used');

        Observer.Expect('database modify', 'database;raises 1,999,999,999,999,999.98 | database;raises -1,999,999,999,999,999.98 | database;returned;read;done');
        Observer.Expect('database modify true', 'database;raises 1,999,999,999,999,999.98 | database;raises -1,999,999,999,999,999.98 | database;returned;read;done');
        Observer.Expect('database modify used', 'database;raises 1,999,999,999,999,999.98 | database;raises -1,999,999,999,999,999.98 | database;true;returned;read;done');
        Observer.Expect('database modify true used', 'database;raises 1,999,999,999,999,999.98 | database;raises -1,999,999,999,999,999.98 | database;true;returned;read;done');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a ModifyAll of a value past the range raises at the statement, before OnDatabaseModify runs.
    procedure Stored_ModifyAll_DatabaseTriggersOn_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'database', 'modifyall');
        Probe.Cell(Observer, 'database', 'modifyall true');

        Observer.Expect('database modifyall', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | database;database;returned;read;done');
        Observer.Expect('database modifyall true', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | database;database;returned;read;done');
        Observer.Verify();
    end;

    // The result over no row depends on the environment: a local BC 28.5 raised no error for the three tables.
    [Test]
    // CLAIM: a ModifyAll of a value past the range over no row raises at the statement on all three tables.
    procedure Stored_ModifyAll_NoRow_PastRange()
    var
        Probe: Codeunit "DEC StoredWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'plain', 'modifyall no row');
        Probe.Cell(Observer, 'plain', 'modifyall true no row');
        Probe.Cell(Observer, 'log', 'modifyall no row');
        Probe.Cell(Observer, 'log', 'modifyall true no row');
        Probe.Cell(Observer, 'database', 'modifyall no row');
        Probe.Cell(Observer, 'database', 'modifyall true no row');

        Observer.Expect('plain modifyall no row', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('plain modifyall true no row', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('log modifyall no row', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('log modifyall true no row', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('database modifyall no row', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Expect('database modifyall true no row', 'raises 1,999,999,999,999,999.98 | raises -1,999,999,999,999,999.98 | returned;read;done');
        Observer.Verify();
    end;
}
