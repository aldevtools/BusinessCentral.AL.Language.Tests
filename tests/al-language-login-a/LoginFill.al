// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Probe (al-runner issue 10624; tests: tests/al-language-login-session/language/types/LoginFillByAsk.al): SingleInstance holders
//   that a "System Initialization".OnAfterLogin subscriber writes and a GetDatabaseTableTriggerSetup subscriber reads, fills when
//   not loaded yet, or overwrites. The ask subscriber is another codeunit, or the holder itself. The login writes no database row.
// Observed on the BC 28 series with a standalone dependency app: BC asks before the login subscribers run, so a holder that the
//   ask fills keeps the ask's values.
// Not measured: the holder read by its own ask subscriber after a test changed it; a later test codeunit reading a holder with
//   Dictionary and temporary Record globals that the ask filled.
// BC versions: 27 - 29

table 81783 "ML F Fresh"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Integer) { } }

    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 81784 "ML F Cache" implements "ML G Face"
{
    SingleInstance = true;

    var
        Touches: Integer;

    procedure Touch()
    begin
        Touches += 1;
    end;

    procedure Count(): Integer
    begin
        exit(Touches);
    end;
}

// singleinstance-shared-on-purpose: the probe is what the login leaves for every later test codeunit of the session.
codeunit 81785 "ML F Held"
{
    SingleInstance = true;

    var
        ActiveCache: Interface "ML G Face";
        Names: Dictionary of [Text, Text];
        TempRow: Record "ML G Row" temporary;
        IsSet: Boolean;

    procedure Fill()
    var
        Impl: Codeunit "ML F Cache";
    begin
        if IsSet then
            exit;
        ActiveCache := Impl;
        ActiveCache.Touch();
        Names.Add('k', 'login');
        AddRow(1, 'one');
        AddRow(2, 'two');
        IsSet := true;
    end;

    procedure Change()
    begin
        ActiveCache.Touch();
        Names.Set('k', 'test');
        AddRow(3, 'three');
    end;

    procedure Dump(): Text
    begin
        if not IsSet then
            exit('not set');
        exit('count=' + Format(ActiveCache.Count()) + ' dict=' + Format(Names.Count()) + '/' + Names.Get('k') + ' temp=' + Format(TempRow.Count()) + '/' + TempRow.Txt);
    end;

    local procedure AddRow(No: Integer; Txt: Text[30])
    begin
        TempRow."No." := No;
        TempRow.Txt := Txt;
        TempRow.Insert();
    end;
}

// singleinstance-shared-on-purpose: the probe is what the login leaves for every later test codeunit of the session.
codeunit 81786 "ML F Self"
{
    SingleInstance = true;

    var
        ActiveCache: Interface "ML G Face";
        Names: Dictionary of [Text, Text];
        TempRow: Record "ML G Row" temporary;
        IsSet: Boolean;

    procedure Fill()
    var
        Impl: Codeunit "ML F Cache";
    begin
        if IsSet then
            exit;
        ActiveCache := Impl;
        Names.Add('k', 'login');
        TempRow."No." := 1;
        TempRow.Txt := 'one';
        TempRow.Insert();
        IsSet := true;
    end;

    procedure Dump(): Text
    begin
        if not IsSet then
            exit('not set');
        exit('count=' + Format(ActiveCache.Count()) + ' dict=' + Format(Names.Count()) + '/' + Names.Get('k') + ' temp=' + Format(TempRow.Count()) + '/' + TempRow.Txt);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Log: Codeunit "ML F Log";
    begin
        if TableId = Database::"ML F Fresh" then
            Log.Note('self', Dump());
    end;
}

// singleinstance-shared-on-purpose: the probe is what the asks and the login leave for every later test codeunit of the session.
codeunit 81787 "ML F Lazy"
{
    SingleInstance = true;

    var
        Names: Dictionary of [Text, Text];
        TempRow: Record "ML G Row" temporary;

    procedure Load(From: Text)
    begin
        if Names.Count() > 0 then
            exit;
        Names.Add('k', From);
        TempRow."No." := 1;
        TempRow.Txt := CopyStr(From, 1, 30);
        TempRow.Insert();
    end;

    procedure Dump(): Text
    begin
        exit('dict=' + Format(Names.Count()) + '/' + Names.Get('k') + ' temp=' + Format(TempRow.Count()) + '/' + TempRow.Txt);
    end;
}

// singleinstance-shared-on-purpose: the probe is what the asks and the login leave for every later test codeunit of the session.
codeunit 81788 "ML F Lazy Self"
{
    SingleInstance = true;

    var
        Names: Dictionary of [Text, Text];
        TempRow: Record "ML G Row" temporary;

    procedure Load(From: Text)
    begin
        if Names.Count() > 0 then
            exit;
        Names.Add('k', From);
        TempRow."No." := 1;
        TempRow.Txt := CopyStr(From, 1, 30);
        TempRow.Insert();
    end;

    procedure Dump(): Text
    begin
        exit('dict=' + Format(Names.Count()) + '/' + Names.Get('k') + ' temp=' + Format(TempRow.Count()) + '/' + TempRow.Txt);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Load('ask');
    end;
}

// Boolean, Integer, Text and List of [Text] globals only.
// singleinstance-shared-on-purpose: the probe is what the asks and the login leave for every later test codeunit of the session.
codeunit 81789 "ML F Lazy Four"
{
    SingleInstance = true;

    var
        Loaded: Boolean;
        N: Integer;
        From: Text;
        Names: List of [Text];

    procedure Load(Who: Text; Number: Integer)
    begin
        if Loaded then
            exit;
        Loaded := true;
        N := Number;
        From := Who;
        Names.Add(Who);
    end;

    procedure Dump(): Text
    begin
        if not Loaded then
            exit('not loaded');
        exit('loaded=' + Format(Loaded) + ' n=' + Format(N) + ' from=' + From + ' list=' + Format(Names.Count()) + '/' + Names.Get(1));
    end;
}

// singleinstance-shared-on-purpose: the probe is what the asks and the login leave for every later test codeunit of the session.
codeunit 81790 "ML F Lazy Four Self"
{
    SingleInstance = true;

    var
        Loaded: Boolean;
        N: Integer;
        From: Text;
        Names: List of [Text];

    procedure Load(Who: Text; Number: Integer)
    begin
        if Loaded then
            exit;
        Loaded := true;
        N := Number;
        From := Who;
        Names.Add(Who);
    end;

    procedure Dump(): Text
    begin
        if not Loaded then
            exit('not loaded');
        exit('loaded=' + Format(Loaded) + ' n=' + Format(N) + ' from=' + From + ' list=' + Format(Names.Count()) + '/' + Names.Get(1));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Load('ask', 2);
    end;
}

// The login writes it; every ask made afterwards overwrites what the login wrote.
// singleinstance-shared-on-purpose: the probe is what the asks and the login leave for every later test codeunit of the session.
codeunit 81791 "ML F Overwritten Four"
{
    SingleInstance = true;

    var
        Written: Boolean;
        N: Integer;
        From: Text;
        Names: List of [Text];

    procedure Write()
    begin
        Written := true;
        N := 1;
        From := 'login';
        Names.Add('login');
    end;

    procedure Overwrite()
    begin
        if not Written or (N <> 1) then
            exit;
        N := 2;
        From := 'ask';
        Names.Add('ask');
    end;

    procedure Dump(): Text
    begin
        if not Written then
            exit('not written');
        exit('written=' + Format(Written) + ' n=' + Format(N) + ' from=' + From + ' list=' + Format(Names.Count()) + '/' + Names.Get(Names.Count()));
    end;
}

codeunit 81792 "ML F Asks"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Held: Codeunit "ML F Held";
        Lazy: Codeunit "ML F Lazy";
        LazyFour: Codeunit "ML F Lazy Four";
        Overwritten: Codeunit "ML F Overwritten Four";
        Log: Codeunit "ML F Log";
    begin
        if TableId = Database::"ML F Fresh" then
            Log.Note('other', Held.Dump());
        Lazy.Load('ask');
        LazyFour.Load('ask', 2);
        Overwritten.Overwrite();
    end;
}

codeunit 81793 "ML F Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Held: Codeunit "ML F Held";
        Own: Codeunit "ML F Self";
        Lazy: Codeunit "ML F Lazy";
        LazySelf: Codeunit "ML F Lazy Self";
        LazyFour: Codeunit "ML F Lazy Four";
        LazyFourSelf: Codeunit "ML F Lazy Four Self";
        Overwritten: Codeunit "ML F Overwritten Four";
    begin
        Held.Fill();
        Own.Fill();
        Lazy.Load('login');
        LazySelf.Load('login');
        LazyFour.Load('login', 1);
        LazyFourSelf.Load('login', 1);
        Overwritten.Write();
    end;
}

// What the asks made by a test read. One test codeunit uses it.
codeunit 81794 "ML F Log"
{
    SingleInstance = true;

    var
        Texts: Dictionary of [Text, Text];

    procedure Note(Who: Text; Dump: Text)
    begin
        Texts.Set(Who, Dump);
    end;

    procedure Get(Who: Text): Text
    var
        Dump: Text;
    begin
        if Texts.Get(Who, Dump) then;
        exit(Dump);
    end;
}
