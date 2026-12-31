// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: none
// Probe (al-runner PR 11666): the login half of HeldStateCellTests.al in tests/al-language-held-state. The subscriber rewrites the rows,
//   isolated storage and number sequence its tests change, in every Web session. A second subscriber raises an error when BC asks a
//   second time for the database triggers of one of two tables.
// Object ids 89600-89609.
// BC versions: 27.5, 28.5, 29.0

table 89600 "HLS Cell Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; Val; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 89601 "HLS Cell Emptied"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; Val; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 89602 "HLS Cell Other"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; Val; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 89603 "HLS Cell Asked"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; Val; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 89604 "HLS Cell Late"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; Val; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 89605 "HLS Cell Seen"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Session No."; Integer) { } field(2; Name; Code[30]) { } field(3; Value; Text[250]) { } }
    keys { key(PK; "Session No.", Name) { Clustered = true; } }
}

// The id of the hub session, written by the first hub codeunit. No login writes it.
table 89606 "HLS Cell Hub"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Entry No."; Integer) { } field(2; "Session No."; Integer) { } }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: the state of one session, which every test codeunit of the probe reads.
codeunit 89607 "HLS Cell State"
{
    SingleInstance = true;

    var
        Logins: Integer;
        Counter: Integer;
        Stamp: Text;
        Asks: Dictionary of [Integer, Integer];

    procedure AddLogin(NewStamp: Text)
    begin
        Logins += 1;
        Stamp := NewStamp;
    end;

    procedure GetLogins(): Integer
    begin
        exit(Logins);
    end;

    procedure GetStamp(): Text
    begin
        exit(Stamp);
    end;

    procedure AddCount()
    begin
        Counter += 1;
    end;

    procedure GetCounter(): Integer
    begin
        exit(Counter);
    end;

    procedure AddAsk(TableId: Integer): Integer
    begin
        if not Asks.ContainsKey(TableId) then
            Asks.Add(TableId, 0);
        Asks.Set(TableId, Asks.Get(TableId) + 1);
        exit(Asks.Get(TableId));
    end;

    procedure GetAsks(TableId: Integer): Integer
    begin
        if Asks.ContainsKey(TableId) then
            exit(Asks.Get(TableId));
        exit(0);
    end;
}

codeunit 89608 "HLS Cell Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        State: Codeunit "HLS Cell State";
    begin
        if not (TableId in [Database::"HLS Cell Asked", Database::"HLS Cell Late"]) then
            exit;
        if State.AddAsk(TableId) > 1 then
            Error('second setup ask for %1', TableId);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        Row: Record "HLS Cell Row";
        Emptied: Record "HLS Cell Emptied";
        Asked: Record "HLS Cell Asked";
        Seen: Record "HLS Cell Seen";
        State: Codeunit "HLS Cell State";
        Stamp: Text;
        i: Integer;
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        Stamp := Format(CurrentDateTime(), 0, 9) + ' ' + Format(CreateGuid());
        State.AddLogin(Stamp);
        Seen.SetRange("Session No.", SessionId());
        Seen.DeleteAll();
        Seen."Session No." := SessionId();
        Seen.Name := 'STAMP';
        Seen.Value := CopyStr(Stamp, 1, 250);
        Seen.Insert();

        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row."No." := i;
            Row.Val := i * 10;
            Row.Insert();
        end;
        Emptied.DeleteAll();
        for i := 1 to 2 do begin
            Emptied."No." := i;
            Emptied.Val := i * 10;
            Emptied.Insert();
        end;
        Asked.DeleteAll();
        Asked."No." := 1;
        Asked.Insert(true);

        IsolatedStorage.Set('HLSCA', 'login', DataScope::Module);
        IsolatedStorage.Set('HLSCB', 'login', DataScope::Module);
        if IsolatedStorage.Contains('HLSCC', DataScope::Module) then
            IsolatedStorage.Delete('HLSCC', DataScope::Module);
        if NumberSequence.Exists('HLSCELLSEQ') then
            NumberSequence.Delete('HLSCELLSEQ');
        NumberSequence.Insert('HLSCELLSEQ', 100);
        if NumberSequence.Next('HLSCELLSEQ') = 0 then;
        if NumberSequence.Exists('HLSCELLNEW') then
            NumberSequence.Delete('HLSCELLNEW');
    end;
}

// Isolated storage of DataScope::Module belongs to the app whose code calls it: the tests reach the login's entries through this.
codeunit 89609 "HLS Cell Store"
{
    procedure Set(Name: Text; Value: Text)
    begin
        IsolatedStorage.Set(Name, Value, DataScope::Module);
    end;

    procedure Remove(Name: Text)
    begin
        IsolatedStorage.Delete(Name, DataScope::Module);
    end;

    procedure Get(Name: Text) Value: Text
    begin
        Value := 'none';
        if IsolatedStorage.Get(Name, DataScope::Module, Value) then;
    end;
}
