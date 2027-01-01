// Holders of the login cells that another app's subscribers reach, or that only the login subscriber changes (al-runner
//   issues 10624 and, in this repository, 3110; tests: tests/al-language-login-holders). This app plays the dependency app.
//   Its OnAfterLogin subscriber (codeunit "LFH Subscribers") calls "LFC Login Cells" after it noted the asks, so the writes
//   here do not change the list of "LFH Log".
// BC versions: 27 - 29

table 98270 "LFC Other Ask Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 98271 "LFC Fill Ask Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 98272 "LFC Own Ask Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 98273 "LFC Global Modify Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; "Value"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 98274 "LFC Table Modify Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; "Value"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: the login and another app's subscribers change it; one test codeunit reads it.
codeunit 98270 "LFC Holder Other Only"
{
    SingleInstance = true;

    var
        Changes: Integer;
        Trace: Code[250];

    procedure Add(Step: Code[20])
    begin
        Changes += 1;
        Trace := CopyStr(Trace + '+' + Step, 1, MaxStrLen(Trace));
    end;

    procedure Dump(): Text
    begin
        exit(Format(Changes) + ':' + Trace);
    end;
}

// singleinstance-shared-on-purpose: as "LFC Holder Other Only".
codeunit 98271 "LFC Holder Ask And Other"
{
    SingleInstance = true;

    var
        Changes: Integer;
        Trace: Code[250];

    procedure Add(Step: Code[20])
    begin
        Changes += 1;
        Trace := CopyStr(Trace + '+' + Step, 1, MaxStrLen(Trace));
    end;

    procedure Dump(): Text
    begin
        exit(Format(Changes) + ':' + Trace);
    end;
}

// singleinstance-shared-on-purpose: as "LFC Holder Other Only".
codeunit 98272 "LFC Holder Login Only"
{
    SingleInstance = true;

    var
        Changes: Integer;
        Trace: Code[250];

    procedure Add(Step: Code[20])
    begin
        Changes += 1;
        Trace := CopyStr(Trace + '+' + Step, 1, MaxStrLen(Trace));
    end;

    procedure Dump(): Text
    begin
        exit(Format(Changes) + ':' + Trace);
    end;
}

// Its own setup subscriber changes it in the ask that the login's insert causes, and the login changes it after the insert.
// singleinstance-shared-on-purpose: as "LFC Holder Other Only".
codeunit 98273 "LFC Holder Own Ask And Login"
{
    SingleInstance = true;

    var
        Changes: Integer;
        Trace: Code[250];

    procedure Add(Step: Code[20])
    begin
        Changes += 1;
        Trace := CopyStr(Trace + '+' + Step, 1, MaxStrLen(Trace));
    end;

    procedure Dump(): Text
    begin
        exit(Format(Changes) + ':' + Trace);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LFC Own Ask Row" then
            Add('OWNASK');
    end;
}

// singleinstance-shared-on-purpose: as "LFC Holder Other Only".
codeunit 98274 "LFC Holder Global Modify"
{
    SingleInstance = true;

    var
        Changes: Integer;
        Trace: Code[250];

    procedure Add(Step: Code[20])
    begin
        Changes += 1;
        Trace := CopyStr(Trace + '+' + Step, 1, MaxStrLen(Trace));
    end;

    procedure Dump(): Text
    begin
        exit(Format(Changes) + ':' + Trace);
    end;
}

// singleinstance-shared-on-purpose: as "LFC Holder Other Only".
codeunit 98275 "LFC Holder Table Modify"
{
    SingleInstance = true;

    var
        Changes: Integer;
        Trace: Code[250];

    procedure Add(Step: Code[20])
    begin
        Changes += 1;
        Trace := CopyStr(Trace + '+' + Step, 1, MaxStrLen(Trace));
    end;

    procedure Dump(): Text
    begin
        exit(Format(Changes) + ':' + Trace);
    end;
}

// singleinstance-shared-on-purpose: as "LFC Holder Other Only".
codeunit 98276 "LFC Holder Own Event"
{
    SingleInstance = true;

    var
        Changes: Integer;
        Trace: Code[250];

    procedure Add(Step: Code[20])
    begin
        Changes += 1;
        Trace := CopyStr(Trace + '+' + Step, 1, MaxStrLen(Trace));
    end;

    procedure Dump(): Text
    begin
        exit(Format(Changes) + ':' + Trace);
    end;
}

// The login subscriber's work of these cells.
codeunit 98288 "LFC Login Cells"
{
    procedure Login()
    var
        OtherRow: Record "LFC Other Ask Row";
        FillRow: Record "LFC Fill Ask Row";
        OwnRow: Record "LFC Own Ask Row";
        GlobalRow: Record "LFC Global Modify Row";
        TableRow: Record "LFC Table Modify Row";
        LoginOnly: Codeunit "LFC Holder Login Only";
        OwnAskAndLogin: Codeunit "LFC Holder Own Ask And Login";
        GlobalModify: Codeunit "LFC Holder Global Modify";
        TableModify: Codeunit "LFC Holder Table Modify";
        OwnEvent: Codeunit "LFC Holder Own Event";
    begin
        OtherRow."No." := OtherRow.Count() + 1;
        OtherRow.Insert();

        FillRow."No." := FillRow.Count() + 1;
        FillRow.Insert();

        LoginOnly.Add('LOGIN');

        OwnRow."No." := OwnRow.Count() + 1;
        OwnRow.Insert();
        OwnAskAndLogin.Add('LOGIN');

        GlobalRow."No." := GlobalRow.Count() + 1;
        GlobalRow.Insert();
        GlobalModify.Add('LOGIN');
        GlobalRow."Value" := 1;
        GlobalRow.Modify();

        TableRow."No." := TableRow.Count() + 1;
        TableRow.Insert();
        TableModify.Add('LOGIN');
        TableRow."Value" := 1;
        TableRow.Modify();

        OwnEvent.Add('LOGIN');
        OnAfterLoginCells();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterLoginCells()
    begin
    end;
}

// The app's own setup subscriber: turns the global insert and modify triggers on, and fills "LFC Holder Ask And Other" on the
// ask for table 9008, which BC asks about before the login.
codeunit 98289 "LFC Own Setup"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        AskAndOther: Codeunit "LFC Holder Ask And Other";
    begin
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
        if TableId = 9008 then
            AskAndOther.Add('OWNASK9008');
    end;
}
