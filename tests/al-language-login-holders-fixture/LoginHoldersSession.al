// Fixture app of the login holder probe (al-runner issue 10624; tests: tests/al-language-login-holders). It plays the part
//   of a dependency app. The objects here have the shape of those in tests/al-language-login-first-fixture, under their own
//   names and ids: it notes which tables BC asked about before its login subscriber ran, and holds three SingleInstance
//   codeunits that fill themselves once. The login subscriber fills each, and the ask subscriber fills each only when the
//   table it is asked about is the holder's own (9008, 9150, or a table that nothing writes). The login subscriber then does
//   the writes of the "LFC" cells (LoginHolders.al, LoginHoldersGlobals.al).
// Published only by the CI job test-login-holders: the list of asks is that of a database on which no one logged in yet, so
//   no other app with a login subscriber and no other test app may be in that job. app.json names `application`, so the Base
//   Application is installed there.
// BC versions: 27 - 29

// Nothing writes this table.
table 98280 "LFH Never Written"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Integer) { } }

    keys { key(PK; "No.") { Clustered = true; } }
}

// Temporary rows of the holders only.
table 98281 "LFH Holder Row"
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
codeunit 98291 "LFH Log"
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
codeunit 98292 "LFH Holder 9008"
{
    SingleInstance = true;

    var
        Names: Dictionary of [Text, Text];
        TempRow: Record "LFH Holder Row" temporary;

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
codeunit 98293 "LFH Holder 9150"
{
    SingleInstance = true;

    var
        Names: Dictionary of [Text, Text];
        TempRow: Record "LFH Holder Row" temporary;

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
codeunit 98294 "LFH Holder Never"
{
    SingleInstance = true;

    var
        Names: Dictionary of [Text, Text];
        TempRow: Record "LFH Holder Row" temporary;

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

codeunit 98295 "LFH Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Log: Codeunit "LFH Log";
        Holder9008: Codeunit "LFH Holder 9008";
        Holder9150: Codeunit "LFH Holder 9150";
        HolderNever: Codeunit "LFH Holder Never";
    begin
        Log.Ask(TableId);
        case TableId of
            9008:
                Holder9008.Load('ask');
            9150:
                Holder9150.Load('ask');
            Database::"LFH Never Written":
                HolderNever.Load('ask');
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Log: Codeunit "LFH Log";
        Holder9008: Codeunit "LFH Holder 9008";
        Holder9150: Codeunit "LFH Holder 9150";
        HolderNever: Codeunit "LFH Holder Never";
        LoginCells: Codeunit "LFC Login Cells";
        LoginGlobals: Codeunit "LFC Login Globals";
    begin
        Log.AtLogin();
        Holder9008.Load('login');
        Holder9150.Load('login');
        HolderNever.Load('login');
        // The writes of the "LFC" cells come after AtLogin, so "LFH Log" does not list their asks.
        LoginCells.Login();
        LoginGlobals.Login();
    end;
}
