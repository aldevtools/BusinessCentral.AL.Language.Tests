// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Probe (al-runner 9028, partner login caches; tests: tests/al-language/events/eventsubscriber/LmLoginAskCacheTests.al,
//   tests/al-language-onprem/app-lifecycle/install/general/LmLoginAskCacheInstallTests.al and
//   tests/al-language-testlibraries/app-lifecycle/install/general/LmLoginAskCacheTlTests.al): SingleInstance codeunits of a dependency
//   app (XApp A) that are changed only inside the trigger setup ask ("Global Triggers".GetDatabaseTableTriggerSetup) that the login
//   subscribers' writes cause, and the neighbors of that shape.
//   - Two login subscribers: L1 (98556) writes "LT LA XA T1", L2 (98557) writes "LT LA XA T2". Each inserts row 1 and deletes it
//     again (so every session asks with the same rows), only when GuiAllowed() is true, with `if Insert() then;` and
//     `if Delete() then;`. Their ids lie above every other login subscriber of XApp A, so they run after them.
//   - "LT LA XA Ask Cache": Code, Boolean, Integer, Dictionary, temporary Record and Record globals, changed only by its own setup
//     ask subscriber for T1 and T2.
//   - "LT LA XA Side Cache": no subscriber of its own; the setup ask subscriber of "LT LA XA Ask Sub" changes it for T1.
//   - "LT LA XA GTM Cache": changed by its own subscriber of Base Application's GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup.
//   - "LT LA XA Later Cache", "LT LA XA Bumped Cache", "LT LA XA Mixed Cache": +1 in their own ask subscriber for T1, then +10 by
//     L2, by a login subscriber of the corpus app, and by L1 itself (before its write).
//   - "LT LA XA Event Cache": +1 by a subscriber of an integration event that the ask subscriber of "LT LA XA Ask Sub" raises.
//   - "LT LA XA Foreign Cache": +1 by a setup ask subscriber of the corpus app.
//   - "LT LA XA Nested Cache": set in the ask of "LT LA XA T3", which "LT LA XA Insert Hook" writes (row 1, inserted and deleted)
//     inside the OnDatabaseInsert event of L1's insert into T1 (the hook turns that event on for T1).
//   - "LT LA XA Notes": every subscriber above appends a note, so the test sees where each ask ran.
//   The login runs in every session of the corpus run: no subscriber here can fail.
// Install code is not used in this app (the install codeunit of this probe is in the OnPrem test app).
// BC versions: 27 - 29

table 98540 "LT LA XA T1"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 98541 "LT LA XA T2"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 98542 "LT LA XA T3"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: the caches are filled at login; the test codeunits of three test apps read them, and what a later test codeunit of the same session reads is the probe.
codeunit 98543 "LT LA XA Ask Cache"
{
    SingleInstance = true;

    var
        Rows: Record "LT LA XA T1";
        InstallRows: Record "LT LA XA T1";
        Buf: Record "LT LA XA T2" temporary;
        Seen: Dictionary of [Integer, Text];
        LastAsk: Code[20];
        Asked: Boolean;
        AskCount: Integer;
        RowsInAskT1: Text;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Notes: Codeunit "LT LA XA Notes";
    begin
        if not (TableId in [Database::"LT LA XA T1", Database::"LT LA XA T2"]) then
            exit;
        if TableId = Database::"LT LA XA T1" then
            Notes.Add('ask-T1')
        else
            Notes.Add('ask-T2');
        LastAsk := 'ASKED-' + Format(TableId);
        Asked := true;
        AskCount += 1;
        Seen.Set(TableId, 'asked');
        Buf.Init();
        Buf."No." := TableId;
        Buf.Tag := 'asked';
        if Buf.Insert() then;
        // Rows sees only the keys 1 to 6 (L1 and L2 write row 1); InstallRows only key 7, the row the install codeunit of the
        // OnPrem test app writes. So the readings of Rows do not depend on whether that app is installed in the same database.
        Rows.SetRange("No.", 1, 6);
        if Rows.FindFirst() then;
        if TableId = Database::"LT LA XA T1" then
            RowsInAskT1 := Format(Rows."No.");
        InstallRows.SetRange("No.", 7);
        if InstallRows.FindFirst() then;
    end;

    procedure GetLastAsk(): Code[20]
    begin
        exit(LastAsk);
    end;

    procedure GetAsked(): Boolean
    begin
        exit(Asked);
    end;

    procedure GetAskCount(): Integer
    begin
        exit(AskCount);
    end;

    procedure GetSeen(): Text
    var
        SeenKey: Integer;
        Result: Text;
    begin
        foreach SeenKey in Seen.Keys() do
            Result += Format(SeenKey) + '=' + Seen.Get(SeenKey) + ';';
        exit(Result);
    end;

    procedure GetSeenCount(): Integer
    begin
        exit(Seen.Count());
    end;

    // Reads the temporary rows through a copy, so the global's position and filters stay as they are.
    procedure GetBuf(): Text
    var
        Copy: Record "LT LA XA T2" temporary;
        Result: Text;
    begin
        Copy.Copy(Buf, true);
        Copy.Reset();
        if Copy.FindSet() then
            repeat
                Result += Format(Copy."No.") + '=' + Copy.Tag + ';';
            until Copy.Next() = 0;
        exit(Result);
    end;

    procedure GetBufCurrentKey(): Integer
    begin
        exit(Buf."No.");
    end;

    procedure GetRowsCurrentKey(): Integer
    begin
        exit(Rows."No.");
    end;

    // The current key of Rows right after its FindFirst in the ask of T1 ('' when T1 was not asked).
    procedure GetRowsKeyInAskT1(): Text
    begin
        exit(RowsInAskT1);
    end;

    procedure GetInstallRowsCurrentKey(): Integer
    begin
        exit(InstallRows."No.");
    end;
}

// singleinstance-shared-on-purpose: see above.
codeunit 98544 "LT LA XA Notes"
{
    SingleInstance = true;

    var
        Notes: Text;

    procedure Add(Tag: Text)
    begin
        Notes += Tag + ';';
    end;

    procedure Get(): Text
    begin
        exit(Notes);
    end;
}

// singleinstance-shared-on-purpose: see above.
codeunit 98545 "LT LA XA Side Cache"
{
    SingleInstance = true;

    var
        Notes: Integer;

    procedure Note()
    begin
        Notes += 1;
    end;

    procedure Get(): Integer
    begin
        exit(Notes);
    end;
}

// Not SingleInstance: its setup ask subscriber changes "LT LA XA Side Cache" for T1 and raises OnAskRelay, whose subscriber below
// changes "LT LA XA Event Cache".
codeunit 98546 "LT LA XA Ask Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        SideCache: Codeunit "LT LA XA Side Cache";
    begin
        if TableId <> Database::"LT LA XA T1" then
            exit;
        SideCache.Note();
        OnAskRelay(TableId);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAskRelay(TableId: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LA XA Ask Sub", 'OnAskRelay', '', false, false)]
    local procedure OnRelay(TableId: Integer)
    var
        EventCache: Codeunit "LT LA XA Event Cache";
        Notes: Codeunit "LT LA XA Notes";
    begin
        Notes.Add('relay-T1');
        EventCache.Bump();
    end;
}

// singleinstance-shared-on-purpose: see above.
codeunit 98547 "LT LA XA GTM Cache"
{
    SingleInstance = true;

    var
        Asks: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Notes: Codeunit "LT LA XA Notes";
    begin
        if TableId <> Database::"LT LA XA T1" then
            exit;
        Notes.Add('gtm-T1');
        Asks += 1;
    end;

    procedure Get(): Integer
    begin
        exit(Asks);
    end;
}

// singleinstance-shared-on-purpose: see above.
codeunit 98548 "LT LA XA Later Cache"
{
    SingleInstance = true;

    var
        Value: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LT LA XA T1" then
            Value += 1;
    end;

    procedure Add10()
    begin
        Value += 10;
    end;

    procedure Get(): Integer
    begin
        exit(Value);
    end;
}

// singleinstance-shared-on-purpose: see above.
codeunit 98549 "LT LA XA Bumped Cache"
{
    SingleInstance = true;

    var
        Value: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LT LA XA T1" then
            Value += 1;
    end;

    procedure Add10()
    begin
        Value += 10;
    end;

    procedure Get(): Integer
    begin
        exit(Value);
    end;
}

// singleinstance-shared-on-purpose: see above.
codeunit 98551 "LT LA XA Mixed Cache"
{
    SingleInstance = true;

    var
        Value: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LT LA XA T1" then
            Value += 1;
    end;

    procedure Add10()
    begin
        Value += 10;
    end;

    procedure Get(): Integer
    begin
        exit(Value);
    end;
}

// singleinstance-shared-on-purpose: see above.
codeunit 98552 "LT LA XA Event Cache"
{
    SingleInstance = true;

    var
        Value: Integer;

    procedure Bump()
    begin
        Value += 1;
    end;

    procedure Get(): Integer
    begin
        exit(Value);
    end;
}

// singleinstance-shared-on-purpose: see above.
codeunit 98553 "LT LA XA Foreign Cache"
{
    SingleInstance = true;

    var
        Value: Integer;

    procedure Bump()
    begin
        Value += 1;
    end;

    procedure Get(): Integer
    begin
        exit(Value);
    end;
}

// singleinstance-shared-on-purpose: see above.
codeunit 98554 "LT LA XA Nested Cache"
{
    SingleInstance = true;

    var
        Nested: Boolean;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Notes: Codeunit "LT LA XA Notes";
    begin
        if TableId <> Database::"LT LA XA T3" then
            exit;
        Notes.Add('ask-T3');
        Nested := true;
    end;

    procedure Get(): Boolean
    begin
        exit(Nested);
    end;
}

// Not SingleInstance: turns on OnDatabaseInsert for T1 and writes T3 (row 1, inserted and deleted) inside that event.
codeunit 98555 "LT LA XA Insert Hook"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LT LA XA T1" then
            OnDatabaseInsert := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnInsert(RecRef: RecordRef)
    var
        Row: Record "LT LA XA T3";
        Notes: Codeunit "LT LA XA Notes";
    begin
        if RecRef.Number <> Database::"LT LA XA T1" then
            exit;
        Notes.Add('ins-T1-start');
        Row.Init();
        Row."No." := 1;
        Row.Tag := 'hook';
        if Row.Insert() then;
        if Row.Delete() then;
        Notes.Add('ins-T1-end');
    end;
}

// L1: the first login subscriber of this probe. Adds 10 to the Mixed cache, then writes T1.
codeunit 98556 "LT LA XA Login L1"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Row: Record "LT LA XA T1";
        Mixed: Codeunit "LT LA XA Mixed Cache";
        Notes: Codeunit "LT LA XA Notes";
    begin
        Notes.Add('L1-start');
        Mixed.Add10();
        if GuiAllowed() then begin
            Row.Init();
            Row."No." := 1;
            Row.Tag := 'L1';
            if Row.Insert() then;
            if Row.Delete() then;
        end;
        Notes.Add('L1-end');
    end;
}

// L2: the second login subscriber of this probe. Writes T2, then adds 10 to the Later cache.
codeunit 98557 "LT LA XA Login L2"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Row: Record "LT LA XA T2";
        Later: Codeunit "LT LA XA Later Cache";
        Notes: Codeunit "LT LA XA Notes";
    begin
        Notes.Add('L2-start');
        if GuiAllowed() then begin
            Row.Init();
            Row."No." := 1;
            Row.Tag := 'L2';
            if Row.Insert() then;
            if Row.Delete() then;
        end;
        Later.Add10();
        Notes.Add('L2-end');
    end;
}
