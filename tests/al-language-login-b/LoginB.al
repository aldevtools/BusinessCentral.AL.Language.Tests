// Fixture app of the login and setup-ask probe (al-runner issue 9977, corpus tests/al-language-login-session).
// Role: login app 2, depends on A; raises a relay event inside its login.
// Published only by the CI job test-login-session: its login and setup-ask subscribers change every session of that job (rows
//   keyed by session, WorkDate, IsolatedStorage), so no other job may publish it.
// singleinstance-shared-on-purpose: the subject is the state the login and setup-ask subscribers leave for every test codeunit of
//   the session; the read codeunits of tests/al-language-login-session only read it and ML T Change, which runs last, changes it.
// Generated from the standalone probe (one SingleInstance holder per cell); each Dump() prints the holder's state as key=value pairs.
table 80875 "ML B Row"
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

enum 80876 "ML B Enum"
{
    Extensible = false;
    value(0; One) { }
    value(1; Two) { }
}

codeunit 80877 "ML B Help"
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
codeunit 80878 "ML B Hold"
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
        En: Enum "ML B Enum";
        Dur: Duration;
        Dict: Dictionary of [Integer, Boolean];
        DictT: Dictionary of [Text, Text];
        DictC: Dictionary of [Code[20], Decimal];
        Lst: List of [Integer];
        LstT: List of [Text];
        TmpRec: Record "ML B Row" temporary;
        PermRec: Record "ML B Row";
        Json: JsonObject;
        Help: Codeunit "ML B Help";
        Calls: Integer;
        ROCalls: Integer;
        PeekHit: Boolean;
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

    procedure NotePeek(Hit: Boolean)
    begin
        PeekHit := Hit;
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
        En := "ML B Enum"::Two;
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
        Kv(R, 'peekHit', Format(PeekHit));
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
codeunit 80879 "ML B RO"
{
    SingleInstance = true;

    var
        Dict: Dictionary of [Integer, Boolean];
        Lst: List of [Integer];
        TmpRec: Record "ML B Row" temporary;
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

codeunit 80880 "ML B Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    var
        Hold: Codeunit "ML B Hold";
        Shared: Codeunit "ML Shared";
        Rel: Codeunit "ML B Relay";
    begin
        Hold.Start();
        Hold.Write();
        Shared.Touch('B');
        Rel.RaiseRelay();
        Hold.Finish();
    end;
}

codeunit 80881 "ML B Login RO"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLoginReadOnly()
    var
        RO: Codeunit "ML B RO";
        Hold: Codeunit "ML B Hold";
    begin
        RO.ReadAll();
        Hold.NoteRO();
    end;
}

codeunit 80882 "ML B Relay"
{
    procedure RaiseRelay()
    begin
        OnRelay();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRelay()
    begin
    end;
}

// Lower app holder changed by the higher app's subscriber inside B's event.
codeunit 80883 "ML B Lower"
{
    SingleInstance = true;

    var
        Int: Integer;
        Dict: Dictionary of [Integer, Boolean];
        Lst: List of [Text];

    procedure Bump(Who: Text)
    begin
        Int += 1;
        if not Dict.ContainsKey(Int) then
            Dict.Add(Int, true);
        Lst.Add(Who);
    end;

    procedure Dump(): Text
    begin
        exit('int=' + Format(Int) + ';dict=' + Format(Dict.Count()) + ';lst=' + Format(Lst.Count()));
    end;
}

codeunit 80884 "ML B Peek"
{
    // reads A's shared cache: a hit when A's login ran first
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLoginPeek()
    var
        Shared: Codeunit "ML Shared";
        Hold: Codeunit "ML B Hold";
        Hit: Boolean;
    begin
        Hit := Shared.Peek();
        Hold.NotePeek(Hit);
        Hold.NoteRO();
    end;
}
