// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/library
//   (OnAfterLogin of codeunit "System Initialization"; GetDatabaseTableTriggerSetup, GetGlobalTableTriggerMask, OnGlobalInsert
//   and OnDatabaseInsert of codeunit "Global Triggers")
// Scope: in-scope
// Objects of the second login and setup-ask probe (al-runner PR 10124, issue 9977): own tables (one per cell), the log
// "LN Log", the setup-ask subscribers (one raises for every "LN Boom" table and for "LN Ev G"; the ask of "LN Outer",
// "LN LoginOuter" and "LN Ev Outer" inserts into a fresh table), the mask and database-event subscribers, and the login holder
// "LN Hold" that the OnAfterLogin subscriber fills (Integer, Text, JsonObject, JsonArray, List, Dictionary, temporary Record,
// an IsolatedStorage key).
// singleinstance-shared-on-purpose: the subject is the state the login and the setup asks leave for every test codeunit of the
//   app ("LN Hold", "LN Log"); the test codeunits run in one session, in id order.
// BC versions: 27 - 29

table 80426 "LN Boom R"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80427 "LN Boom T"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80428 "LN Boom V"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80429 "LN Boom M"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80430 "LN Boom D"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80431 "LN Boom N"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80432 "LN Boom M2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80433 "LN Boom D2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80434 "LN Boom N2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80435 "LN Boom P"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80436 "LN Boom P2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80437 "LN Boom P3"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80438 "LN Boom Y"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80439 "LN Boom C"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80440 "LN Outer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80441 "LN Inner1"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80442 "LN Inner2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80443 "LN Inner3"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80444 "LN Inner4"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "LN Log";
    begin
        Log.Note('Inner4 OnInsert');
    end;
}

table 80445 "LN LoginOuter"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80446 "LN Inner5"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80447 "LN Ev A"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80448 "LN Ev Outer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80449 "LN Ev Inner"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80450 "LN Ev M"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80451 "LN Ev R"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80452 "LN Ev G"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80453 "LN Hold Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80454 "LN Boom P4"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 80455 "LN Ev G2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 80456 "LN Log"
{
    SingleInstance = true;

    var
        Counts: Dictionary of [Text, Integer];
        Notes: Text;

    procedure Bump(K: Text)
    begin
        if Counts.ContainsKey(K) then
            Counts.Set(K, Counts.Get(K) + 1)
        else
            Counts.Add(K, 1);
    end;

    procedure Get(K: Text): Text
    begin
        if not Counts.ContainsKey(K) then
            exit('0');
        exit(Format(Counts.Get(K)));
    end;

    procedure Note(T: Text)
    begin
        if Notes <> '' then
            Notes += ',';
        Notes += T;
    end;

    procedure TakeNotes() R: Text
    begin
        R := Notes;
        Notes := '';
    end;

    procedure Name(TableId: Integer): Text
    begin
        case TableId of
            Database::"LN Boom R":
                exit('Boom R');
            Database::"LN Boom T":
                exit('Boom T');
            Database::"LN Boom V":
                exit('Boom V');
            Database::"LN Boom M":
                exit('Boom M');
            Database::"LN Boom D":
                exit('Boom D');
            Database::"LN Boom N":
                exit('Boom N');
            Database::"LN Boom M2":
                exit('Boom M2');
            Database::"LN Boom D2":
                exit('Boom D2');
            Database::"LN Boom N2":
                exit('Boom N2');
            Database::"LN Boom P":
                exit('Boom P');
            Database::"LN Boom P2":
                exit('Boom P2');
            Database::"LN Boom P3":
                exit('Boom P3');
            Database::"LN Boom Y":
                exit('Boom Y');
            Database::"LN Boom C":
                exit('Boom C');
            Database::"LN Outer":
                exit('Outer');
            Database::"LN Inner1":
                exit('Inner1');
            Database::"LN Inner2":
                exit('Inner2');
            Database::"LN Inner3":
                exit('Inner3');
            Database::"LN Inner4":
                exit('Inner4');
            Database::"LN LoginOuter":
                exit('LoginOuter');
            Database::"LN Inner5":
                exit('Inner5');
            Database::"LN Ev A":
                exit('Ev A');
            Database::"LN Ev Outer":
                exit('Ev Outer');
            Database::"LN Ev Inner":
                exit('Ev Inner');
            Database::"LN Ev M":
                exit('Ev M');
            Database::"LN Ev R":
                exit('Ev R');
            Database::"LN Ev G":
                exit('Ev G');
            Database::"LN Hold Row":
                exit('Hold Row');
            Database::"LN Boom P4":
                exit('Boom P4');
            Database::"LN Ev G2":
                exit('Ev G2');
        end;
        exit('');
    end;
}

codeunit 80457 "LN Ask Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Log: Codeunit "LN Log";
        Inner1: Record "LN Inner1";
        Inner3: Record "LN Inner3";
        Inner4: Record "LN Inner4";
        Inner5: Record "LN Inner5";
        EvInner: Record "LN Ev Inner";
        RR: RecordRef;
        Nm: Text;
    begin
        Nm := Log.Name(TableId);
        if Nm = '' then
            exit;
        Log.Bump('ask ' + Nm);
        case TableId of
            Database::"LN Boom R", Database::"LN Boom T", Database::"LN Boom V", Database::"LN Boom M", Database::"LN Boom D",
            Database::"LN Boom N", Database::"LN Boom M2", Database::"LN Boom D2", Database::"LN Boom N2", Database::"LN Boom P",
            Database::"LN Boom P2", Database::"LN Boom P3", Database::"LN Boom Y", Database::"LN Boom C", Database::"LN Ev G", Database::"LN Boom P4":
                Error('LN ask failed: %1', Nm);
            Database::"LN Outer":
                begin
                    Inner1.Init();
                    Inner1.Insert();
                    RR.Open(Database::"LN Inner2");
                    RR.Init();
                    RR.Insert();
                    RR.Close();
                    Inner3.Init();
                    if Inner3.Insert() then
                        Log.Note('Inner3 inserted');
                    Inner4.Init();
                    Inner4.Insert(true);
                end;
            Database::"LN LoginOuter":
                begin
                    Inner5.Init();
                    Inner5.Insert();
                end;
            Database::"LN Ev Outer":
                begin
                    EvInner.Init();
                    EvInner.Insert();
                end;
        end;
    end;
}

codeunit 80458 "LN Ev Sub1"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAskOn(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Log: Codeunit "LN Log";
    begin
        case TableId of
            Database::"LN Ev A":
                begin
                    Log.Note('S1 on');
                    OnDatabaseInsert := true;
                end;
            Database::"LN Ev Inner", Database::"LN Ev R":
                OnDatabaseInsert := true;
        end;
    end;
}

codeunit 80459 "LN Ev Sub2"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAskFail(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Log: Codeunit "LN Log";
    begin
        if TableId <> Database::"LN Ev A" then
            exit;
        Log.Note('S2 raises');
        Error('LN ask failed: Ev A');
    end;
}

codeunit 80460 "LN Mask Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetGlobalTableTriggerMask', '', false, false)]
    local procedure OnMask(TableId: Integer; var TableTriggerMask: Integer)
    var
        Log: Codeunit "LN Log";
        Nm: Text;
    begin
        Nm := Log.Name(TableId);
        if Nm = '' then
            exit;
        Log.Bump('mask ' + Nm);
        case TableId of
            Database::"LN Ev M":
                Error('LN mask failed: %1', Nm);
            Database::"LN Ev G", Database::"LN Ev G2":
                TableTriggerMask := 15;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalInsert', '', false, false)]
    local procedure OnGlobalIns(RecRef: RecordRef)
    var
        Log: Codeunit "LN Log";
        Nm: Text;
    begin
        Nm := Log.Name(RecRef.Number());
        if Nm <> '' then
            Log.Bump('global ' + Nm);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnDbIns(RecRef: RecordRef)
    var
        Log: Codeunit "LN Log";
        Nm: Text;
    begin
        Nm := Log.Name(RecRef.Number());
        if Nm = '' then
            exit;
        Log.Bump('dbins ' + Nm);
        if RecRef.Number() = Database::"LN Ev R" then
            Error('LN database insert failed: %1', Nm);
    end;
}

codeunit 80461 "LN Hold"
{
    SingleInstance = true;

    var
        Int: Integer;
        Txt: Text;
        J: JsonObject;
        Arr: JsonArray;
        L: List of [Text];
        D: Dictionary of [Text, Integer];
        Tmp: Record "LN Hold Row" temporary;
        Fills: Integer;

    procedure Fill()
    begin
        Fills += 1;
        Int := 1;
        Txt := 'login';
        Clear(J);
        J.ReadFrom('{"a":1,"arr":["x"]}');
        Clear(Arr);
        Arr.Add('p');
        Clear(L);
        L.Add('login');
        Clear(D);
        D.Add('login', 1);
        Tmp.Reset();
        Tmp.DeleteAll();
        Tmp.Init();
        Tmp."No." := 1;
        Tmp.Txt := 'login';
        Tmp.Insert();
        IsolatedStorage.Set('LN key', 'login', DataScope::Module);
    end;

    procedure Change(Tag: Text; N: Integer)
    var
        Tok: JsonToken;
    begin
        Int := N;
        Txt := Tag;
        J.Add(Tag, N);
        J.Get('arr', Tok);
        Tok.AsArray().Add(Tag);
        Arr.Add(Tag);
        L.Add(Tag);
        D.Add(Tag, N);
        Tmp.Init();
        Tmp."No." := N;
        Tmp.Txt := CopyStr(Tag, 1, 30);
        Tmp.Insert();
        IsolatedStorage.Set('LN key', Tag, DataScope::Module);
    end;

    procedure JsonRef(): JsonObject
    begin
        exit(J);
    end;

    procedure ArrRef(): JsonArray
    begin
        exit(Arr);
    end;

    procedure Observe(var Observer: Codeunit "Probe Observer")
    var
        S: Text;
        K: Text;
        V: Text;
    begin
        Observer.Observe('fills', Format(Fills));
        Observer.Observe('int', Format(Int));
        Observer.Observe('txt', Txt);
        J.WriteTo(S);
        Observer.Observe('json', S);
        Arr.WriteTo(S);
        Observer.Observe('array', S);
        S := '';
        foreach K in L do
            S += K + ';';
        Observer.Observe('list', S);
        S := '';
        foreach K in D.Keys() do
            S += K + '=' + Format(D.Get(K)) + ';';
        Observer.Observe('dict', S);
        S := '';
        Tmp.Reset();
        if Tmp.FindSet() then
            repeat
                S += Format(Tmp."No.") + ':' + Tmp.Txt + ';';
            until Tmp.Next() = 0;
        Observer.Observe('temp rows', S);
        if not IsolatedStorage.Get('LN key', DataScope::Module, V) then
            V := '<none>';
        Observer.Observe('isolated', V);
    end;
}

codeunit 80462 "LN Login Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    var
        Hold: Codeunit "LN Hold";
        Outer: Record "LN LoginOuter";
    begin
        Hold.Fill();
        Outer.Init();
        Outer.Insert();
    end;
}

codeunit 80463 "LN Run Ins"
{
    trigger OnRun()
    var
        Boom: Record "LN Boom C";
    begin
        Boom.Init();
        Boom.Insert();
    end;
}
