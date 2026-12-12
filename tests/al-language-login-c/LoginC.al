// Fixture app of the login and setup-ask probe (al-runner issue 9977, corpus tests/al-language-login-session).
// Role: login app 3, depends on B; its relay subscriber changes a holder of B; a license-shaped Dictionary filled by its setup ask and by its login.
// Published only by the CI job test-login-session: its login and setup-ask subscribers change every session of that job (rows
//   keyed by session, WorkDate, IsolatedStorage), so no other job may publish it.
// singleinstance-shared-on-purpose: the subject is the state the login and setup-ask subscribers leave for every test codeunit of
//   the session; the read codeunits of tests/al-language-login-session only read it and ML T Change, which runs last, changes it.
// Generated from the standalone probe (one SingleInstance holder per cell); each Dump() prints the holder's state as key=value pairs.
table 80885 "ML C Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
        field(3; SessionNo; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

enum 80886 "ML C Enum"
{
    Extensible = false;
    value(0; One) { }
    value(1; Two) { }
}

codeunit 80887 "ML C Help"
{
    var
        L: List of [Text];

    procedure Add(T: Text)
    begin
        L.Add(T);
    end;

    procedure Count(): Integer
    begin
        exit(L.Count());
    end;
}

// The login's holder: every state kind a login subscriber can change.
codeunit 80888 "ML C Hold"
{
    SingleInstance = true;

    var
        Int: Integer;
        Big: BigInteger;
        Dec: Decimal;
        Bool: Boolean;
        Txt: Text;
        Txt20: Text[20];
        Cod: Code[10];
        Dat: Date;
        Tim: Time;
        Dtm: DateTime;
        Gd: Guid;
        Opt: Option A,B,C;
        En: Enum "ML C Enum";
        Dur: Duration;
        Dict: Dictionary of [Integer, Boolean];
        DictT: Dictionary of [Text, Text];
        DictC: Dictionary of [Code[20], Decimal];
        Lst: List of [Integer];
        LstT: List of [Text];
        TmpRec: Record "ML C Row" temporary;
        PermRec: Record "ML C Row";
        Json: JsonObject;
        Help: Codeunit "ML C Help";
        Calls: Integer;
        ROCalls: Integer;
        Started: Boolean;
        Ended: Boolean;
        RV: BigInteger;
        PreAsksSeen: Integer;

    procedure Start()
    begin
        Started := true;
        Calls += 1;
    end;

    procedure Finish()
    begin
        Ended := true;
    end;

    procedure NoteRO()
    begin
        ROCalls += 1;
    end;

    procedure NotePreAsks(N: Integer)
    begin
        PreAsksSeen := N;
    end;

    procedure Phase(): Integer
    begin
        if not Started then
            exit(0);
        if not Ended then
            exit(1);
        exit(2);
    end;

    procedure Write()
    begin
        Int := 11;
        Big := 12;
        Dec := 1.5;
        Bool := true;
        Txt := 'login';
        Txt20 := 'twenty';
        Cod := 'CODE1';
        Dat := DMY2Date(2, 1, 2020);
        Tim := 120000T;
        Dtm := CreateDateTime(Dat, Tim);
        Evaluate(Gd, '{00000000-0000-0000-0000-000000000007}');
        Opt := Opt::B;
        En := "ML C Enum"::Two;
        Dur := 5000;
        Dict.Add(1, true);
        DictT.Add('k', 'v');
        DictC.Add('C1', 2.5);
        Lst.Add(7);
        LstT.Add('x');
        TmpRec.Init();
        TmpRec."No." := 5;
        TmpRec.Insert();
        PermRec.Init();
        PermRec.Txt := 'login';
        PermRec.SessionNo := SessionId();
        if CompanyName() <> '' then
            PermRec.Insert();
        PermRec.SetRange(SessionNo, SessionId());
        Json.Add('k', 1);
        Help.Add('h');
        RV := Database.LastUsedRowVersion();
    end;

    procedure Touch()
    begin
        Int += 100;
        Dict.Add(900 + Int, false);
        Lst.Add(900 + Int);
        TmpRec.Init();
        TmpRec."No." := 900 + Int;
        TmpRec.Insert();
        Help.Add('t');
    end;

    procedure RowVersion(): BigInteger
    begin
        exit(RV);
    end;

    procedure Dump(): Text
    var
        R: Text;
        K: Integer;
        T: Text;
        C: Code[20];
        Keys: Text;
    begin
        Kv(R, 'calls', Format(Calls));
        Kv(R, 'ro', Format(ROCalls));
        Kv(R, 'phase', Format(Phase()));
        Kv(R, 'preAsksSeen', Format(PreAsksSeen));
        Kv(R, 'int', Format(Int));
        Kv(R, 'big', Format(Big));
        Kv(R, 'dec', Format(Dec));
        Kv(R, 'bool', Format(Bool));
        Kv(R, 'txt', Txt);
        Kv(R, 'txt20', Txt20);
        Kv(R, 'cod', Cod);
        Kv(R, 'dat', Format(Dat, 0, 9));
        Kv(R, 'tim', Format(Tim, 0, 9));
        Kv(R, 'dtm', Format(Dtm, 0, 9));
        Kv(R, 'gd', Format(Gd));
        Kv(R, 'opt', Format(Opt));
        Kv(R, 'en', Format(En));
        Kv(R, 'dur', Format(Dur));
        foreach K in Dict.Keys() do
            Keys += Format(K) + ',';
        Kv(R, 'dict', Format(Dict.Count()) + '[' + Keys + ']');
        Keys := '';
        foreach T in DictT.Keys() do
            Keys += T + ',';
        Kv(R, 'dictT', Format(DictT.Count()) + '[' + Keys + ']');
        Keys := '';
        foreach C in DictC.Keys() do
            Keys += C + ',';
        Kv(R, 'dictC', Format(DictC.Count()) + '[' + Keys + ']');
        Kv(R, 'lst', Format(Lst.Count()));
        Kv(R, 'lstT', Format(LstT.Count()));
        Kv(R, 'tmp', Format(TmpRec.Count()));
        Kv(R, 'perm', Format(PermRec.GetFilters() <> '') + '|cur=' + Format(PermRec.SessionNo = SessionId()) + '|mine=' + Format(PermRec.Count()));
        Kv(R, 'json', Format(Json.Contains('k')));
        Kv(R, 'help', Format(Help.Count()));
        exit(R);
    end;

    local procedure Kv(var R: Text; K: Text; V: Text)
    begin
        if R <> '' then
            R += ';';
        R += K + '=' + V;
    end;

}

// Reads only: the login reads this holder and never changes it.
codeunit 80889 "ML C RO"
{
    SingleInstance = true;

    var
        Dict: Dictionary of [Integer, Boolean];
        Lst: List of [Integer];
        TmpRec: Record "ML C Row" temporary;
        Int: Integer;
        Json: JsonObject;

    procedure ReadAll()
    var
        B: Boolean;
        Sink: Boolean;
        N: Integer;
    begin
        Sink := Dict.ContainsKey(1);
        Sink := Dict.Get(1, B);
        N := Dict.Count();
        Sink := Lst.Contains(1);
        N := Lst.Count();
        Sink := TmpRec.FindFirst();
        Sink := TmpRec.IsEmpty();
        N := Int;
        Sink := Json.Contains('k');
    end;

    procedure Dump(): Text
    begin
        exit('dict=' + Format(Dict.Count()) + ';lst=' + Format(Lst.Count()) + ';tmp=' + Format(TmpRec.Count()) + ';int=' + Format(Int) + ';json=' + Format(Json.Contains('k')));
    end;
}

codeunit 80890 "ML C Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    var
        Hold: Codeunit "ML C Hold";
        Shared: Codeunit "ML Shared";
    begin
        Hold.Start();
        Hold.Write();
        Shared.Touch('C');
        Hold.Finish();
    end;
}

codeunit 80891 "ML C Login RO"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLoginReadOnly()
    var
        RO: Codeunit "ML C RO";
        Hold: Codeunit "ML C Hold";
    begin
        RO.ReadAll();
        Hold.NoteRO();
    end;
}

// The Continia shape: one license-shaped Dictionary cache, filled by the ask and by the login relay.
codeunit 80892 "ML C License"
{
    SingleInstance = true;

    var
        Cache: Dictionary of [Integer, Boolean];
        Fills: Integer;
        AskFills: Integer;
        LoginFills: Integer;
        AskCalls: Integer;
        Order: Text;

    procedure HasAccess(Who: Text): Boolean
    var
        Cached: Boolean;
    begin
        if Who = 'ask' then
            AskCalls += 1;
        if Cache.Get(Codeunit::"ML C License", Cached) then
            exit(Cached);
        Cached := true;
        Cache.Add(Codeunit::"ML C License", Cached);
        Fills += 1;
        if Who = 'ask' then
            AskFills += 1
        else
            LoginFills += 1;
        Order += Who + ';';
        exit(Cached);
    end;

    procedure Dump(): Text
    begin
        exit('cache=' + Format(Cache.Count()) + ';fills=' + Format(Fills) + ';askFills=' + Format(AskFills) + ';loginFills=' + Format(LoginFills) + ';askCalls=' + Format(AskCalls) + ';order=' + Order);
    end;
}

codeunit 80893 "ML C Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"ML B Relay", 'OnRelay', '', false, false)]
    local procedure OnRelay()
    var
        Lic: Codeunit "ML C License";
        Lower: Codeunit "ML B Lower";
        Shared: Codeunit "ML Shared";
    begin
        Lic.HasAccess('login');
        Lower.Bump('C');
        Shared.Touch('Crelay');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, OnAfterGetDatabaseTableTriggerSetup, '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Lic: Codeunit "ML C License";
    begin
        Lic.HasAccess('ask');
    end;
}
