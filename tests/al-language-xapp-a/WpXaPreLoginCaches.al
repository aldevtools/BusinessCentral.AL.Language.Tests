table 54340 "LT WP Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Table Id"; Integer) { }
        field(2; Note; Text[30]) { }
    }

    keys { key(PK; "Table Id") { Clustered = true; } }
}

table 54341 "LT WP Write"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 54342 "LT WP Wrapper"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        OnWpSetup(TableId, OnDatabaseInsert, OnDatabaseModify, OnDatabaseDelete, OnDatabaseRename);
    end;

    [IntegrationEvent(false, false)]
    procedure OnWpSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
    end;
}

// singleinstance-shared-on-purpose: the marks are what the session did before the test; both test codeunits read them.
codeunit 54343 "LT WP Seq"
{
    SingleInstance = true;

    var
        Counter: Integer;
        Names: List of [Text];
        Seqs: List of [Integer];

    procedure Next(): Integer
    begin
        Counter += 1;
        exit(Counter);
    end;

    procedure Mark(Name: Text)
    begin
        Names.Add(Name);
        Seqs.Add(Next());
    end;

    // Sequence number of the first mark with this name; 0 when not made.
    procedure MarkSeq(Name: Text): Integer
    var
        Index: Integer;
    begin
        Index := Names.IndexOf(Name);
        if Index = 0 then
            exit(0);
        exit(Seqs.Get(Index));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure NoteOpen()
    begin
        Mark('open');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure NoteOpenCompleted()
    begin
        Mark('open completed');
    end;
}

codeunit 54344 "LT WP Login Writer"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure WriteCaches()
    var
        Seq: Codeunit "LT WP Seq";
        CWSL: Codeunit "LT WP Cache WSL";
        CWEL: Codeunit "LT WP Cache WEL";
        CDSL: Codeunit "LT WP Cache DSL";
        CDEL: Codeunit "LT WP Cache DEL";
    begin
        Seq.Mark('login');
        CWSL.LoginWrite();
        CWEL.LoginWrite();
        CDSL.LoginWrite();
        CDEL.LoginWrite();
    end;
}

// singleinstance-shared-on-purpose: the cache is what the login left for the test session; both test codeunits read it.
codeunit 54345 "LT WP Cache WSN"
{
    SingleInstance = true;

    var
        TempSetup: Record "LT WP Setup" temporary;
        Loaded: Boolean;
        Loads: Integer;
        Asks: Integer;
        FirstAsk: Integer;
        LoadTable: Integer;
        LoadCompany: Boolean;
        LoadNormal: Boolean;
        LoadSeq: Integer;
        LoginSeq: Integer;
        LoginSawLoaded: Boolean;
        LoginWrites: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT WP Wrapper", 'OnWpSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Ask(TableId);
    end;

    local procedure Ask(TableId: Integer)
    begin
        Asks += 1;
        if FirstAsk = 0 then
            FirstAsk := TableId;
        if not Loaded then
            Load(TableId);
    end;

    local procedure Load(TableId: Integer)
    var
        Seq: Codeunit "LT WP Seq";
        AllObj: Record AllObj;
    begin
        Loaded := true;
        Loads += 1;
        LoadTable := TableId;
        LoadCompany := CompanyName() <> '';
        LoadNormal := GetExecutionContext() = ExecutionContext::Normal;
        LoadSeq := Seq.Next();
        AllObj.SetRange("Object Type", AllObj."Object Type"::Table);
        AllObj.SetRange("Object ID", 54340, 54341);
        if AllObj.FindSet() then
            repeat
                TempSetup.Init();
                TempSetup."Table Id" := AllObj."Object ID";
                TempSetup.Note := 'seeded';
                TempSetup.Insert();
            until AllObj.Next() = 0;
    end;

    procedure LoginWrite()
    var
        Seq: Codeunit "LT WP Seq";
    begin
        LoginSeq := Seq.Next();
        LoginSawLoaded := Loaded;
        LoginWrites += 1;
        TempSetup.Init();
        TempSetup."Table Id" := -1;
        TempSetup.Note := 'login';
        TempSetup.Insert();
    end;

    procedure TestWrite()
    begin
        TempSetup.Init();
        TempSetup."Table Id" := -2;
        TempSetup.Note := 'test';
        TempSetup.Insert();
    end;

    procedure Value(Name: Text): Text
    var
        Seq: Codeunit "LT WP Seq";
    begin
        case Name of
            'loaded':
                exit(Format(Loaded));
            'loads':
                exit(Format(Loads));
            'asked':
                exit(Format(Asks > 0));
            'first ask is 2000000073':
                exit(Format(FirstAsk = 2000000073));
            'filled by the first ask':
                exit(Format(LoadTable = FirstAsk));
            'load saw a company':
                exit(Format(LoadCompany));
            'load in Normal context':
                exit(Format(LoadNormal));
            'load before company open':
                exit(Format(LoadSeq < Seq.MarkSeq('open')));
            'load before login':
                exit(Format(LoadSeq < Seq.MarkSeq('login')));
            'rows':
                exit(Format(TempSetup.Count()));
            'setup row':
                exit(Format(TempSetup.Get(54340)));
            'write row':
                exit(Format(TempSetup.Get(54341)));
            'login row':
                exit(Format(TempSetup.Get(-1)));
            'test row':
                exit(Format(TempSetup.Get(-2)));
            'login saw loaded':
                exit(Format(LoginSawLoaded));
            'login writes':
                exit(Format(LoginWrites));
            'login after load':
                exit(Format(LoginSeq > LoadSeq));
            'asks':
                exit(Format(Asks));
            'first ask':
                exit(Format(FirstAsk));
            'load table':
                exit(Format(LoadTable));
        end;
    end;
}

// singleinstance-shared-on-purpose: the cache is what the login left for the test session; both test codeunits read it.
codeunit 54346 "LT WP Cache WEN"
{
    SingleInstance = true;

    var
        TempSetup: Record "LT WP Setup" temporary;
        Loaded: Boolean;
        Loads: Integer;
        Asks: Integer;
        FirstAsk: Integer;
        LoadTable: Integer;
        LoadCompany: Boolean;
        LoadNormal: Boolean;
        LoadSeq: Integer;
        LoginSeq: Integer;
        LoginSawLoaded: Boolean;
        LoginWrites: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT WP Wrapper", 'OnWpSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Ask(TableId);
    end;

    local procedure Ask(TableId: Integer)
    begin
        Asks += 1;
        if FirstAsk = 0 then
            FirstAsk := TableId;
        if not Loaded then
            Load(TableId);
    end;

    local procedure Load(TableId: Integer)
    var
        Seq: Codeunit "LT WP Seq";
        Setup: Record "LT WP Setup";
    begin
        Loaded := true;
        Loads += 1;
        LoadTable := TableId;
        LoadCompany := CompanyName() <> '';
        LoadNormal := GetExecutionContext() = ExecutionContext::Normal;
        LoadSeq := Seq.Next();
        if Setup.FindSet() then
            repeat
                TempSetup := Setup;
                TempSetup.Insert();
            until Setup.Next() = 0;
    end;

    procedure LoginWrite()
    var
        Seq: Codeunit "LT WP Seq";
    begin
        LoginSeq := Seq.Next();
        LoginSawLoaded := Loaded;
        LoginWrites += 1;
        TempSetup.Init();
        TempSetup."Table Id" := -1;
        TempSetup.Note := 'login';
        TempSetup.Insert();
    end;

    procedure TestWrite()
    begin
        TempSetup.Init();
        TempSetup."Table Id" := -2;
        TempSetup.Note := 'test';
        TempSetup.Insert();
    end;

    procedure Value(Name: Text): Text
    var
        Seq: Codeunit "LT WP Seq";
    begin
        case Name of
            'loaded':
                exit(Format(Loaded));
            'loads':
                exit(Format(Loads));
            'asked':
                exit(Format(Asks > 0));
            'first ask is 2000000073':
                exit(Format(FirstAsk = 2000000073));
            'filled by the first ask':
                exit(Format(LoadTable = FirstAsk));
            'load saw a company':
                exit(Format(LoadCompany));
            'load in Normal context':
                exit(Format(LoadNormal));
            'load before company open':
                exit(Format(LoadSeq < Seq.MarkSeq('open')));
            'load before login':
                exit(Format(LoadSeq < Seq.MarkSeq('login')));
            'rows':
                exit(Format(TempSetup.Count()));
            'setup row':
                exit(Format(TempSetup.Get(54340)));
            'write row':
                exit(Format(TempSetup.Get(54341)));
            'login row':
                exit(Format(TempSetup.Get(-1)));
            'test row':
                exit(Format(TempSetup.Get(-2)));
            'login saw loaded':
                exit(Format(LoginSawLoaded));
            'login writes':
                exit(Format(LoginWrites));
            'login after load':
                exit(Format(LoginSeq > LoadSeq));
            'asks':
                exit(Format(Asks));
            'first ask':
                exit(Format(FirstAsk));
            'load table':
                exit(Format(LoadTable));
        end;
    end;
}

// singleinstance-shared-on-purpose: the cache is what the login left for the test session; both test codeunits read it.
codeunit 54347 "LT WP Cache DSN"
{
    SingleInstance = true;

    var
        TempSetup: Record "LT WP Setup" temporary;
        Loaded: Boolean;
        Loads: Integer;
        Asks: Integer;
        FirstAsk: Integer;
        LoadTable: Integer;
        LoadCompany: Boolean;
        LoadNormal: Boolean;
        LoadSeq: Integer;
        LoginSeq: Integer;
        LoginSawLoaded: Boolean;
        LoginWrites: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Ask(TableId);
    end;

    local procedure Ask(TableId: Integer)
    begin
        Asks += 1;
        if FirstAsk = 0 then
            FirstAsk := TableId;
        if not Loaded then
            Load(TableId);
    end;

    local procedure Load(TableId: Integer)
    var
        Seq: Codeunit "LT WP Seq";
        AllObj: Record AllObj;
    begin
        Loaded := true;
        Loads += 1;
        LoadTable := TableId;
        LoadCompany := CompanyName() <> '';
        LoadNormal := GetExecutionContext() = ExecutionContext::Normal;
        LoadSeq := Seq.Next();
        AllObj.SetRange("Object Type", AllObj."Object Type"::Table);
        AllObj.SetRange("Object ID", 54340, 54341);
        if AllObj.FindSet() then
            repeat
                TempSetup.Init();
                TempSetup."Table Id" := AllObj."Object ID";
                TempSetup.Note := 'seeded';
                TempSetup.Insert();
            until AllObj.Next() = 0;
    end;

    procedure LoginWrite()
    var
        Seq: Codeunit "LT WP Seq";
    begin
        LoginSeq := Seq.Next();
        LoginSawLoaded := Loaded;
        LoginWrites += 1;
        TempSetup.Init();
        TempSetup."Table Id" := -1;
        TempSetup.Note := 'login';
        TempSetup.Insert();
    end;

    procedure TestWrite()
    begin
        TempSetup.Init();
        TempSetup."Table Id" := -2;
        TempSetup.Note := 'test';
        TempSetup.Insert();
    end;

    procedure Value(Name: Text): Text
    var
        Seq: Codeunit "LT WP Seq";
    begin
        case Name of
            'loaded':
                exit(Format(Loaded));
            'loads':
                exit(Format(Loads));
            'asked':
                exit(Format(Asks > 0));
            'first ask is 2000000073':
                exit(Format(FirstAsk = 2000000073));
            'filled by the first ask':
                exit(Format(LoadTable = FirstAsk));
            'load saw a company':
                exit(Format(LoadCompany));
            'load in Normal context':
                exit(Format(LoadNormal));
            'load before company open':
                exit(Format(LoadSeq < Seq.MarkSeq('open')));
            'load before login':
                exit(Format(LoadSeq < Seq.MarkSeq('login')));
            'rows':
                exit(Format(TempSetup.Count()));
            'setup row':
                exit(Format(TempSetup.Get(54340)));
            'write row':
                exit(Format(TempSetup.Get(54341)));
            'login row':
                exit(Format(TempSetup.Get(-1)));
            'test row':
                exit(Format(TempSetup.Get(-2)));
            'login saw loaded':
                exit(Format(LoginSawLoaded));
            'login writes':
                exit(Format(LoginWrites));
            'login after load':
                exit(Format(LoginSeq > LoadSeq));
            'asks':
                exit(Format(Asks));
            'first ask':
                exit(Format(FirstAsk));
            'load table':
                exit(Format(LoadTable));
        end;
    end;
}

// singleinstance-shared-on-purpose: the cache is what the login left for the test session; both test codeunits read it.
codeunit 54348 "LT WP Cache DEN"
{
    SingleInstance = true;

    var
        TempSetup: Record "LT WP Setup" temporary;
        Loaded: Boolean;
        Loads: Integer;
        Asks: Integer;
        FirstAsk: Integer;
        LoadTable: Integer;
        LoadCompany: Boolean;
        LoadNormal: Boolean;
        LoadSeq: Integer;
        LoginSeq: Integer;
        LoginSawLoaded: Boolean;
        LoginWrites: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Ask(TableId);
    end;

    local procedure Ask(TableId: Integer)
    begin
        Asks += 1;
        if FirstAsk = 0 then
            FirstAsk := TableId;
        if not Loaded then
            Load(TableId);
    end;

    local procedure Load(TableId: Integer)
    var
        Seq: Codeunit "LT WP Seq";
        Setup: Record "LT WP Setup";
    begin
        Loaded := true;
        Loads += 1;
        LoadTable := TableId;
        LoadCompany := CompanyName() <> '';
        LoadNormal := GetExecutionContext() = ExecutionContext::Normal;
        LoadSeq := Seq.Next();
        if Setup.FindSet() then
            repeat
                TempSetup := Setup;
                TempSetup.Insert();
            until Setup.Next() = 0;
    end;

    procedure LoginWrite()
    var
        Seq: Codeunit "LT WP Seq";
    begin
        LoginSeq := Seq.Next();
        LoginSawLoaded := Loaded;
        LoginWrites += 1;
        TempSetup.Init();
        TempSetup."Table Id" := -1;
        TempSetup.Note := 'login';
        TempSetup.Insert();
    end;

    procedure TestWrite()
    begin
        TempSetup.Init();
        TempSetup."Table Id" := -2;
        TempSetup.Note := 'test';
        TempSetup.Insert();
    end;

    procedure Value(Name: Text): Text
    var
        Seq: Codeunit "LT WP Seq";
    begin
        case Name of
            'loaded':
                exit(Format(Loaded));
            'loads':
                exit(Format(Loads));
            'asked':
                exit(Format(Asks > 0));
            'first ask is 2000000073':
                exit(Format(FirstAsk = 2000000073));
            'filled by the first ask':
                exit(Format(LoadTable = FirstAsk));
            'load saw a company':
                exit(Format(LoadCompany));
            'load in Normal context':
                exit(Format(LoadNormal));
            'load before company open':
                exit(Format(LoadSeq < Seq.MarkSeq('open')));
            'load before login':
                exit(Format(LoadSeq < Seq.MarkSeq('login')));
            'rows':
                exit(Format(TempSetup.Count()));
            'setup row':
                exit(Format(TempSetup.Get(54340)));
            'write row':
                exit(Format(TempSetup.Get(54341)));
            'login row':
                exit(Format(TempSetup.Get(-1)));
            'test row':
                exit(Format(TempSetup.Get(-2)));
            'login saw loaded':
                exit(Format(LoginSawLoaded));
            'login writes':
                exit(Format(LoginWrites));
            'login after load':
                exit(Format(LoginSeq > LoadSeq));
            'asks':
                exit(Format(Asks));
            'first ask':
                exit(Format(FirstAsk));
            'load table':
                exit(Format(LoadTable));
        end;
    end;
}

// singleinstance-shared-on-purpose: the cache is what the login left for the test session; both test codeunits read it.
codeunit 54349 "LT WP Cache WSL"
{
    SingleInstance = true;

    var
        TempSetup: Record "LT WP Setup" temporary;
        Loaded: Boolean;
        Loads: Integer;
        Asks: Integer;
        FirstAsk: Integer;
        LoadTable: Integer;
        LoadCompany: Boolean;
        LoadNormal: Boolean;
        LoadSeq: Integer;
        LoginSeq: Integer;
        LoginSawLoaded: Boolean;
        LoginWrites: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT WP Wrapper", 'OnWpSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Ask(TableId);
    end;

    local procedure Ask(TableId: Integer)
    begin
        Asks += 1;
        if FirstAsk = 0 then
            FirstAsk := TableId;
        if not Loaded then
            Load(TableId);
    end;

    local procedure Load(TableId: Integer)
    var
        Seq: Codeunit "LT WP Seq";
        AllObj: Record AllObj;
    begin
        Loaded := true;
        Loads += 1;
        LoadTable := TableId;
        LoadCompany := CompanyName() <> '';
        LoadNormal := GetExecutionContext() = ExecutionContext::Normal;
        LoadSeq := Seq.Next();
        AllObj.SetRange("Object Type", AllObj."Object Type"::Table);
        AllObj.SetRange("Object ID", 54340, 54341);
        if AllObj.FindSet() then
            repeat
                TempSetup.Init();
                TempSetup."Table Id" := AllObj."Object ID";
                TempSetup.Note := 'seeded';
                TempSetup.Insert();
            until AllObj.Next() = 0;
    end;

    procedure LoginWrite()
    var
        Seq: Codeunit "LT WP Seq";
    begin
        LoginSeq := Seq.Next();
        LoginSawLoaded := Loaded;
        LoginWrites += 1;
        TempSetup.Init();
        TempSetup."Table Id" := -1;
        TempSetup.Note := 'login';
        TempSetup.Insert();
    end;

    procedure TestWrite()
    begin
        TempSetup.Init();
        TempSetup."Table Id" := -2;
        TempSetup.Note := 'test';
        TempSetup.Insert();
    end;

    procedure Value(Name: Text): Text
    var
        Seq: Codeunit "LT WP Seq";
    begin
        case Name of
            'loaded':
                exit(Format(Loaded));
            'loads':
                exit(Format(Loads));
            'asked':
                exit(Format(Asks > 0));
            'first ask is 2000000073':
                exit(Format(FirstAsk = 2000000073));
            'filled by the first ask':
                exit(Format(LoadTable = FirstAsk));
            'load saw a company':
                exit(Format(LoadCompany));
            'load in Normal context':
                exit(Format(LoadNormal));
            'load before company open':
                exit(Format(LoadSeq < Seq.MarkSeq('open')));
            'load before login':
                exit(Format(LoadSeq < Seq.MarkSeq('login')));
            'rows':
                exit(Format(TempSetup.Count()));
            'setup row':
                exit(Format(TempSetup.Get(54340)));
            'write row':
                exit(Format(TempSetup.Get(54341)));
            'login row':
                exit(Format(TempSetup.Get(-1)));
            'test row':
                exit(Format(TempSetup.Get(-2)));
            'login saw loaded':
                exit(Format(LoginSawLoaded));
            'login writes':
                exit(Format(LoginWrites));
            'login after load':
                exit(Format(LoginSeq > LoadSeq));
            'asks':
                exit(Format(Asks));
            'first ask':
                exit(Format(FirstAsk));
            'load table':
                exit(Format(LoadTable));
        end;
    end;
}

// singleinstance-shared-on-purpose: the cache is what the login left for the test session; both test codeunits read it.
codeunit 54350 "LT WP Cache WEL"
{
    SingleInstance = true;

    var
        TempSetup: Record "LT WP Setup" temporary;
        Loaded: Boolean;
        Loads: Integer;
        Asks: Integer;
        FirstAsk: Integer;
        LoadTable: Integer;
        LoadCompany: Boolean;
        LoadNormal: Boolean;
        LoadSeq: Integer;
        LoginSeq: Integer;
        LoginSawLoaded: Boolean;
        LoginWrites: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT WP Wrapper", 'OnWpSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Ask(TableId);
    end;

    local procedure Ask(TableId: Integer)
    begin
        Asks += 1;
        if FirstAsk = 0 then
            FirstAsk := TableId;
        if not Loaded then
            Load(TableId);
    end;

    local procedure Load(TableId: Integer)
    var
        Seq: Codeunit "LT WP Seq";
        Setup: Record "LT WP Setup";
    begin
        Loaded := true;
        Loads += 1;
        LoadTable := TableId;
        LoadCompany := CompanyName() <> '';
        LoadNormal := GetExecutionContext() = ExecutionContext::Normal;
        LoadSeq := Seq.Next();
        if Setup.FindSet() then
            repeat
                TempSetup := Setup;
                TempSetup.Insert();
            until Setup.Next() = 0;
    end;

    procedure LoginWrite()
    var
        Seq: Codeunit "LT WP Seq";
    begin
        LoginSeq := Seq.Next();
        LoginSawLoaded := Loaded;
        LoginWrites += 1;
        TempSetup.Init();
        TempSetup."Table Id" := -1;
        TempSetup.Note := 'login';
        TempSetup.Insert();
    end;

    procedure TestWrite()
    begin
        TempSetup.Init();
        TempSetup."Table Id" := -2;
        TempSetup.Note := 'test';
        TempSetup.Insert();
    end;

    procedure Value(Name: Text): Text
    var
        Seq: Codeunit "LT WP Seq";
    begin
        case Name of
            'loaded':
                exit(Format(Loaded));
            'loads':
                exit(Format(Loads));
            'asked':
                exit(Format(Asks > 0));
            'first ask is 2000000073':
                exit(Format(FirstAsk = 2000000073));
            'filled by the first ask':
                exit(Format(LoadTable = FirstAsk));
            'load saw a company':
                exit(Format(LoadCompany));
            'load in Normal context':
                exit(Format(LoadNormal));
            'load before company open':
                exit(Format(LoadSeq < Seq.MarkSeq('open')));
            'load before login':
                exit(Format(LoadSeq < Seq.MarkSeq('login')));
            'rows':
                exit(Format(TempSetup.Count()));
            'setup row':
                exit(Format(TempSetup.Get(54340)));
            'write row':
                exit(Format(TempSetup.Get(54341)));
            'login row':
                exit(Format(TempSetup.Get(-1)));
            'test row':
                exit(Format(TempSetup.Get(-2)));
            'login saw loaded':
                exit(Format(LoginSawLoaded));
            'login writes':
                exit(Format(LoginWrites));
            'login after load':
                exit(Format(LoginSeq > LoadSeq));
            'asks':
                exit(Format(Asks));
            'first ask':
                exit(Format(FirstAsk));
            'load table':
                exit(Format(LoadTable));
        end;
    end;
}

// singleinstance-shared-on-purpose: the cache is what the login left for the test session; both test codeunits read it.
codeunit 54351 "LT WP Cache DSL"
{
    SingleInstance = true;

    var
        TempSetup: Record "LT WP Setup" temporary;
        Loaded: Boolean;
        Loads: Integer;
        Asks: Integer;
        FirstAsk: Integer;
        LoadTable: Integer;
        LoadCompany: Boolean;
        LoadNormal: Boolean;
        LoadSeq: Integer;
        LoginSeq: Integer;
        LoginSawLoaded: Boolean;
        LoginWrites: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Ask(TableId);
    end;

    local procedure Ask(TableId: Integer)
    begin
        Asks += 1;
        if FirstAsk = 0 then
            FirstAsk := TableId;
        if not Loaded then
            Load(TableId);
    end;

    local procedure Load(TableId: Integer)
    var
        Seq: Codeunit "LT WP Seq";
        AllObj: Record AllObj;
    begin
        Loaded := true;
        Loads += 1;
        LoadTable := TableId;
        LoadCompany := CompanyName() <> '';
        LoadNormal := GetExecutionContext() = ExecutionContext::Normal;
        LoadSeq := Seq.Next();
        AllObj.SetRange("Object Type", AllObj."Object Type"::Table);
        AllObj.SetRange("Object ID", 54340, 54341);
        if AllObj.FindSet() then
            repeat
                TempSetup.Init();
                TempSetup."Table Id" := AllObj."Object ID";
                TempSetup.Note := 'seeded';
                TempSetup.Insert();
            until AllObj.Next() = 0;
    end;

    procedure LoginWrite()
    var
        Seq: Codeunit "LT WP Seq";
    begin
        LoginSeq := Seq.Next();
        LoginSawLoaded := Loaded;
        LoginWrites += 1;
        TempSetup.Init();
        TempSetup."Table Id" := -1;
        TempSetup.Note := 'login';
        TempSetup.Insert();
    end;

    procedure TestWrite()
    begin
        TempSetup.Init();
        TempSetup."Table Id" := -2;
        TempSetup.Note := 'test';
        TempSetup.Insert();
    end;

    procedure Value(Name: Text): Text
    var
        Seq: Codeunit "LT WP Seq";
    begin
        case Name of
            'loaded':
                exit(Format(Loaded));
            'loads':
                exit(Format(Loads));
            'asked':
                exit(Format(Asks > 0));
            'first ask is 2000000073':
                exit(Format(FirstAsk = 2000000073));
            'filled by the first ask':
                exit(Format(LoadTable = FirstAsk));
            'load saw a company':
                exit(Format(LoadCompany));
            'load in Normal context':
                exit(Format(LoadNormal));
            'load before company open':
                exit(Format(LoadSeq < Seq.MarkSeq('open')));
            'load before login':
                exit(Format(LoadSeq < Seq.MarkSeq('login')));
            'rows':
                exit(Format(TempSetup.Count()));
            'setup row':
                exit(Format(TempSetup.Get(54340)));
            'write row':
                exit(Format(TempSetup.Get(54341)));
            'login row':
                exit(Format(TempSetup.Get(-1)));
            'test row':
                exit(Format(TempSetup.Get(-2)));
            'login saw loaded':
                exit(Format(LoginSawLoaded));
            'login writes':
                exit(Format(LoginWrites));
            'login after load':
                exit(Format(LoginSeq > LoadSeq));
            'asks':
                exit(Format(Asks));
            'first ask':
                exit(Format(FirstAsk));
            'load table':
                exit(Format(LoadTable));
        end;
    end;
}

// singleinstance-shared-on-purpose: the cache is what the login left for the test session; both test codeunits read it.
codeunit 54352 "LT WP Cache DEL"
{
    SingleInstance = true;

    var
        TempSetup: Record "LT WP Setup" temporary;
        Loaded: Boolean;
        Loads: Integer;
        Asks: Integer;
        FirstAsk: Integer;
        LoadTable: Integer;
        LoadCompany: Boolean;
        LoadNormal: Boolean;
        LoadSeq: Integer;
        LoginSeq: Integer;
        LoginSawLoaded: Boolean;
        LoginWrites: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        Ask(TableId);
    end;

    local procedure Ask(TableId: Integer)
    begin
        Asks += 1;
        if FirstAsk = 0 then
            FirstAsk := TableId;
        if not Loaded then
            Load(TableId);
    end;

    local procedure Load(TableId: Integer)
    var
        Seq: Codeunit "LT WP Seq";
        Setup: Record "LT WP Setup";
    begin
        Loaded := true;
        Loads += 1;
        LoadTable := TableId;
        LoadCompany := CompanyName() <> '';
        LoadNormal := GetExecutionContext() = ExecutionContext::Normal;
        LoadSeq := Seq.Next();
        if Setup.FindSet() then
            repeat
                TempSetup := Setup;
                TempSetup.Insert();
            until Setup.Next() = 0;
    end;

    procedure LoginWrite()
    var
        Seq: Codeunit "LT WP Seq";
    begin
        LoginSeq := Seq.Next();
        LoginSawLoaded := Loaded;
        LoginWrites += 1;
        TempSetup.Init();
        TempSetup."Table Id" := -1;
        TempSetup.Note := 'login';
        TempSetup.Insert();
    end;

    procedure TestWrite()
    begin
        TempSetup.Init();
        TempSetup."Table Id" := -2;
        TempSetup.Note := 'test';
        TempSetup.Insert();
    end;

    procedure Value(Name: Text): Text
    var
        Seq: Codeunit "LT WP Seq";
    begin
        case Name of
            'loaded':
                exit(Format(Loaded));
            'loads':
                exit(Format(Loads));
            'asked':
                exit(Format(Asks > 0));
            'first ask is 2000000073':
                exit(Format(FirstAsk = 2000000073));
            'filled by the first ask':
                exit(Format(LoadTable = FirstAsk));
            'load saw a company':
                exit(Format(LoadCompany));
            'load in Normal context':
                exit(Format(LoadNormal));
            'load before company open':
                exit(Format(LoadSeq < Seq.MarkSeq('open')));
            'load before login':
                exit(Format(LoadSeq < Seq.MarkSeq('login')));
            'rows':
                exit(Format(TempSetup.Count()));
            'setup row':
                exit(Format(TempSetup.Get(54340)));
            'write row':
                exit(Format(TempSetup.Get(54341)));
            'login row':
                exit(Format(TempSetup.Get(-1)));
            'test row':
                exit(Format(TempSetup.Get(-2)));
            'login saw loaded':
                exit(Format(LoginSawLoaded));
            'login writes':
                exit(Format(LoginWrites));
            'login after load':
                exit(Format(LoginSeq > LoadSeq));
            'asks':
                exit(Format(Asks));
            'first ask':
                exit(Format(FirstAsk));
            'load table':
                exit(Format(LoadTable));
        end;
    end;
}

