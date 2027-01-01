// Fixture app of the first-session login probe (al-runner issue 10624; tests: tests/al-language-login-first). It plays the
//   part of a dependency app: it subscribes to "Global Triggers".GetDatabaseTableTriggerSetup and to
//   "System Initialization".OnAfterLogin, notes which tables BC asked about before its login subscriber ran, and holds three
//   SingleInstance codeunits that fill themselves once: the login subscriber fills each, and the ask subscriber fills each
//   only when the table it is asked about is the holder's own (9008, 9150, or a table that nothing writes).
// Published only by the CI job test-login-first: the list of asks is that of a database on which no one logged in yet, so no
//   other app with a login subscriber and no other test app may be in that job (the Base Application has such subscribers;
//   the tests assert the values with and without it). The fixture writes no database row.

// Nothing writes this table.
table 98220 "LFS Never Written"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Integer) { } }

    keys { key(PK; "No.") { Clustered = true; } }
}

// Temporary rows of the holders only.
table 98221 "LFS Holder Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Txt; Text[30]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: the probe is what the asks and the login leave for every test codeunit of the session.
codeunit 98222 "LFS Log"
{
    SingleInstance = true;

    var
        Asked: List of [Integer];
        BeforeLogin: Text;
        Logins: Integer;

    procedure Ask(TableId: Integer)
    begin
        Asked.Add(TableId);
    end;

    // The login subscriber: keeps the asks made until now, in order.
    procedure AtLogin()
    var
        TableId: Integer;
    begin
        Logins += 1;
        BeforeLogin := '';
        foreach TableId in Asked do begin
            if BeforeLogin <> '' then
                BeforeLogin += ',';
            BeforeLogin += Format(TableId, 0, 9);
        end;
    end;

    procedure Before(): Text
    begin
        exit(BeforeLogin);
    end;

    procedure LoginCount(): Integer
    begin
        exit(Logins);
    end;
}

// singleinstance-shared-on-purpose: the probe is what the asks and the login leave for every test codeunit of the session.
codeunit 98223 "LFS Holder 9008"
{
    SingleInstance = true;

    var
        Names: Dictionary of [Text, Text];
        TempRow: Record "LFS Holder Row" temporary;

    procedure Load(From: Text)
    begin
        if Names.Count() > 0 then
            exit;
        Names.Add('k', From);
        TempRow."No." := 1;
        TempRow.Txt := CopyStr(From, 1, MaxStrLen(TempRow.Txt));
        TempRow.Insert();
    end;

    procedure Dump(): Text
    begin
        if Names.Count() = 0 then
            exit('empty');
        exit('dict=' + Format(Names.Count()) + '/' + Names.Get('k') + ' temp=' + Format(TempRow.Count()) + '/' + TempRow.Txt);
    end;
}

// singleinstance-shared-on-purpose: the probe is what the asks and the login leave for every test codeunit of the session.
codeunit 98224 "LFS Holder 9150"
{
    SingleInstance = true;

    var
        Names: Dictionary of [Text, Text];
        TempRow: Record "LFS Holder Row" temporary;

    procedure Load(From: Text)
    begin
        if Names.Count() > 0 then
            exit;
        Names.Add('k', From);
        TempRow."No." := 1;
        TempRow.Txt := CopyStr(From, 1, MaxStrLen(TempRow.Txt));
        TempRow.Insert();
    end;

    procedure Dump(): Text
    begin
        if Names.Count() = 0 then
            exit('empty');
        exit('dict=' + Format(Names.Count()) + '/' + Names.Get('k') + ' temp=' + Format(TempRow.Count()) + '/' + TempRow.Txt);
    end;
}

// singleinstance-shared-on-purpose: the probe is what the asks and the login leave for every test codeunit of the session.
codeunit 98225 "LFS Holder Never"
{
    SingleInstance = true;

    var
        Names: Dictionary of [Text, Text];
        TempRow: Record "LFS Holder Row" temporary;

    procedure Load(From: Text)
    begin
        if Names.Count() > 0 then
            exit;
        Names.Add('k', From);
        TempRow."No." := 1;
        TempRow.Txt := CopyStr(From, 1, MaxStrLen(TempRow.Txt));
        TempRow.Insert();
    end;

    procedure Dump(): Text
    begin
        if Names.Count() = 0 then
            exit('empty');
        exit('dict=' + Format(Names.Count()) + '/' + Names.Get('k') + ' temp=' + Format(TempRow.Count()) + '/' + TempRow.Txt);
    end;
}

codeunit 98226 "LFS Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Log: Codeunit "LFS Log";
        Holder9008: Codeunit "LFS Holder 9008";
        Holder9150: Codeunit "LFS Holder 9150";
        HolderNever: Codeunit "LFS Holder Never";
    begin
        Log.Ask(TableId);
        case TableId of
            9008:
                Holder9008.Load('ask');
            9150:
                Holder9150.Load('ask');
            Database::"LFS Never Written":
                HolderNever.Load('ask');
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Log: Codeunit "LFS Log";
        Holder9008: Codeunit "LFS Holder 9008";
        Holder9150: Codeunit "LFS Holder 9150";
        HolderNever: Codeunit "LFS Holder Never";
    begin
        Log.AtLogin();
        Holder9008.Load('login');
        Holder9150.Load('login');
        HolderNever.Load('login');
    end;
}
