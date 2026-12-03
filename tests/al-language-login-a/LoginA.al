// Fixture app of the login and setup-ask probe (al-runner issue 9977, corpus tests/al-language-login-session).
// Role: login app 1 (lowest): login holders, the holder shared by the logins of A, B, C and E, and the setup-ask subscriber with three phase holders (before, inside and after its own login).
// Published only by the CI job test-login-session: its login and setup-ask subscribers change every session of that job (rows
//   keyed by session, WorkDate, IsolatedStorage), so no other job may publish it.
// singleinstance-shared-on-purpose: the subject is the state the login and setup-ask subscribers leave for every test codeunit of
//   the session; the read codeunits of tests/al-language-login-session only read it and ML T Change, which runs last, changes it.
// Generated from the standalone probe (one SingleInstance holder per cell); each Dump() prints the holder's state as key=value pairs.
table 80861 "ML A Row"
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

enum 80862 "ML A Enum"
{
    Extensible = false;
    value(0; One) { }
    value(1; Two) { }
}

codeunit 80863 "ML A Help"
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
codeunit 80864 "ML A Hold"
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
        En: Enum "ML A Enum";
        Dur: Duration;
        Dict: Dictionary of [Integer, Boolean];
        DictT: Dictionary of [Text, Text];
        DictC: Dictionary of [Code[20], Decimal];
        Lst: List of [Integer];
        LstT: List of [Text];
        TmpRec: Record "ML A Row" temporary;
        PermRec: Record "ML A Row";
        Json: JsonObject;
        Help: Codeunit "ML A Help";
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
        En := "ML A Enum"::Two;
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
codeunit 80865 "ML A RO"
{
    SingleInstance = true;

    var
        Dict: Dictionary of [Integer, Boolean];
        Lst: List of [Integer];
        TmpRec: Record "ML A Row" temporary;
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

codeunit 80866 "ML A Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    var
        Hold: Codeunit "ML A Hold";
        Shared: Codeunit "ML Shared";
        AskPre: Codeunit "ML A AskH Pre";
    begin
        Hold.Start();
        Hold.NotePreAsks(AskPre.Asks());
        Hold.Write();
        Shared.Touch('A');
        Hold.Finish();
    end;
}

codeunit 80867 "ML A Login RO"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLoginReadOnly()
    var
        RO: Codeunit "ML A RO";
        Hold: Codeunit "ML A Hold";
    begin
        RO.ReadAll();
        Hold.NoteRO();
    end;
}

// Shared by the logins of a, b, c, e: the order they run in and a license-shaped Dictionary cache.
codeunit 80868 "ML Shared"
{
    SingleInstance = true;

    var
        Order: List of [Text];
        Lic: Dictionary of [Integer, Boolean];
        Fills: Integer;
        Peeks: Integer;

    procedure Touch(App: Text)
    begin
        Order.Add(App);
        HasAccess();
    end;

    procedure HasAccess(): Boolean
    var
        C: Boolean;
    begin
        if Lic.Get(Codeunit::"ML Shared", C) then
            exit(C);
        C := true;
        Lic.Add(Codeunit::"ML Shared", C);
        Fills += 1;
        exit(C);
    end;

    procedure Peek(): Boolean
    var
        C: Boolean;
    begin
        Peeks += 1;
        exit(Lic.Get(Codeunit::"ML Shared", C));
    end;

    procedure Dump(): Text
    var
        T: Text;
        O: Text;
    begin
        foreach T in Order do begin
            if O <> '' then
                O += ',';
            O += T;
        end;
        exit('order=' + O + ';lic=' + Format(Lic.Count()) + ';fills=' + Format(Fills) + ';peeks=' + Format(Peeks));
    end;
}

table 80869 "ML A Ask Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Phase; Code[10]) { }
        field(3; RV; BigInteger) { }
        field(4; SessionNo; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

// Ask effects in phase Pre (relative to the A login): state, rows, WorkDate, IsolatedStorage, a filter on a global Record.
codeunit 80870 "ML A AskH Pre"
{
    SingleInstance = true;

    var
        AskCount: Integer;
        NoCompany: Integer;
        LastTable: Integer;
        Seen: Dictionary of [Integer, Boolean];
        Lst: List of [Integer];
        Tmp: Record "ML A Row" temporary;
        Fil: Record "ML A Row";
        Acted: Boolean;
        InAsk: Boolean;
        ActedTable: Integer;
        WdBefore: Date;
        RowRV: BigInteger;

    procedure Asks(): Integer
    begin
        exit(AskCount);
    end;

    procedure Ask(TableId: Integer)
    var
        AskRow: Record "ML A Ask Row";
    begin
        AskCount += 1;
        LastTable := TableId;
        if not Seen.ContainsKey(TableId) then
            Seen.Add(TableId, true);
        Lst.Add(TableId);
        if CompanyName() = '' then begin
            NoCompany += 1;
            exit;
        end;
        if Acted or InAsk then
            exit;
        InAsk := true;
        Acted := true;
        ActedTable := TableId;
        WdBefore := WorkDate();
        Tmp.Init();
        Tmp."No." := 1;
        Tmp.Insert();
        AskRow.Init();
        AskRow.Phase := 'Pre';
        AskRow.SessionNo := SessionId();
        AskRow.RV := Database.LastUsedRowVersion();
        AskRow.Insert();
        RowRV := Database.LastUsedRowVersion();
        WorkDate(DMY2Date(11, 1, 2021));
        IsolatedStorage.Set('mlPre', 'vPre', DataScope::Module);
        Fil.SetRange("No.", 11, 11);
        InAsk := false;
    end;

    procedure Dump(): Text
    var
        K: Integer;
        Keys: Text;
        V: Text;
        G0: Text;
        First: Text;
    begin
        foreach K in Seen.Keys() do begin
            if Keys <> '' then
                Keys += ',';
            Keys += Format(K);
        end;
        if not IsolatedStorage.Get('mlPre', DataScope::Module, V) then
            V := 'none';
        G0 := Fil.GetFilters();
        if Lst.Count() > 0 then
            First := Format(Lst.Get(1));
        exit('asks=' + Format(AskCount) + ';noCompany=' + Format(NoCompany) + ';first=' + First + ';last=' + Format(LastTable) + ';actedAt=' + Format(ActedTable) + ';tables=' + Format(Seen.Count()) + '[' + Keys + ']' + ';tmp=' + Format(Tmp.Count()) + ';wdBefore=' + Format(WdBefore, 0, 9) + ';istore=' + V + ';g0=' + G0);
    end;
}

// Ask effects in phase In (relative to the A login): state, rows, WorkDate, IsolatedStorage, a filter on a global Record.
codeunit 80871 "ML A AskH In"
{
    SingleInstance = true;

    var
        AskCount: Integer;
        NoCompany: Integer;
        LastTable: Integer;
        Seen: Dictionary of [Integer, Boolean];
        Lst: List of [Integer];
        Tmp: Record "ML A Row" temporary;
        Fil: Record "ML A Row";
        Acted: Boolean;
        InAsk: Boolean;
        ActedTable: Integer;
        WdBefore: Date;
        RowRV: BigInteger;

    procedure Asks(): Integer
    begin
        exit(AskCount);
    end;

    procedure Ask(TableId: Integer)
    var
        AskRow: Record "ML A Ask Row";
    begin
        AskCount += 1;
        LastTable := TableId;
        if not Seen.ContainsKey(TableId) then
            Seen.Add(TableId, true);
        Lst.Add(TableId);
        if CompanyName() = '' then begin
            NoCompany += 1;
            exit;
        end;
        if Acted or InAsk then
            exit;
        InAsk := true;
        Acted := true;
        ActedTable := TableId;
        WdBefore := WorkDate();
        Tmp.Init();
        Tmp."No." := 1;
        Tmp.Insert();
        AskRow.Init();
        AskRow.Phase := 'In';
        AskRow.SessionNo := SessionId();
        AskRow.RV := Database.LastUsedRowVersion();
        AskRow.Insert();
        RowRV := Database.LastUsedRowVersion();
        WorkDate(DMY2Date(12, 1, 2021));
        IsolatedStorage.Set('mlIn', 'vIn', DataScope::Module);
        Fil.SetRange("No.", 12, 12);
        InAsk := false;
    end;

    procedure Dump(): Text
    var
        K: Integer;
        Keys: Text;
        V: Text;
        G0: Text;
        First: Text;
    begin
        foreach K in Seen.Keys() do begin
            if Keys <> '' then
                Keys += ',';
            Keys += Format(K);
        end;
        if not IsolatedStorage.Get('mlIn', DataScope::Module, V) then
            V := 'none';
        G0 := Fil.GetFilters();
        if Lst.Count() > 0 then
            First := Format(Lst.Get(1));
        exit('asks=' + Format(AskCount) + ';noCompany=' + Format(NoCompany) + ';first=' + First + ';last=' + Format(LastTable) + ';actedAt=' + Format(ActedTable) + ';tables=' + Format(Seen.Count()) + '[' + Keys + ']' + ';tmp=' + Format(Tmp.Count()) + ';wdBefore=' + Format(WdBefore, 0, 9) + ';istore=' + V + ';g0=' + G0);
    end;
}

// Ask effects in phase Post (relative to the A login): state, rows, WorkDate, IsolatedStorage, a filter on a global Record.
codeunit 80872 "ML A AskH Post"
{
    SingleInstance = true;

    var
        AskCount: Integer;
        NoCompany: Integer;
        LastTable: Integer;
        Seen: Dictionary of [Integer, Boolean];
        Lst: List of [Integer];
        Tmp: Record "ML A Row" temporary;
        Fil: Record "ML A Row";
        Acted: Boolean;
        InAsk: Boolean;
        ActedTable: Integer;
        WdBefore: Date;
        RowRV: BigInteger;

    procedure Asks(): Integer
    begin
        exit(AskCount);
    end;

    procedure Ask(TableId: Integer)
    var
        AskRow: Record "ML A Ask Row";
    begin
        AskCount += 1;
        LastTable := TableId;
        if not Seen.ContainsKey(TableId) then
            Seen.Add(TableId, true);
        Lst.Add(TableId);
        if CompanyName() = '' then begin
            NoCompany += 1;
            exit;
        end;
        if Acted or InAsk then
            exit;
        InAsk := true;
        Acted := true;
        ActedTable := TableId;
        WdBefore := WorkDate();
        Tmp.Init();
        Tmp."No." := 1;
        Tmp.Insert();
        AskRow.Init();
        AskRow.Phase := 'Post';
        AskRow.SessionNo := SessionId();
        AskRow.RV := Database.LastUsedRowVersion();
        AskRow.Insert();
        RowRV := Database.LastUsedRowVersion();
        WorkDate(DMY2Date(13, 1, 2021));
        IsolatedStorage.Set('mlPost', 'vPost', DataScope::Module);
        Fil.SetRange("No.", 13, 13);
        InAsk := false;
    end;

    procedure Dump(): Text
    var
        K: Integer;
        Keys: Text;
        V: Text;
        G0: Text;
        First: Text;
    begin
        foreach K in Seen.Keys() do begin
            if Keys <> '' then
                Keys += ',';
            Keys += Format(K);
        end;
        if not IsolatedStorage.Get('mlPost', DataScope::Module, V) then
            V := 'none';
        G0 := Fil.GetFilters();
        if Lst.Count() > 0 then
            First := Format(Lst.Get(1));
        exit('asks=' + Format(AskCount) + ';noCompany=' + Format(NoCompany) + ';first=' + First + ';last=' + Format(LastTable) + ';actedAt=' + Format(ActedTable) + ';tables=' + Format(Seen.Count()) + '[' + Keys + ']' + ';tmp=' + Format(Tmp.Count()) + ';wdBefore=' + Format(WdBefore, 0, 9) + ';istore=' + V + ';g0=' + G0);
    end;
}

codeunit 80873 "ML A Asks"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Hold: Codeunit "ML A Hold";
        Pre: Codeunit "ML A AskH Pre";
        InPh: Codeunit "ML A AskH In";
        Post: Codeunit "ML A AskH Post";
    begin
        case Hold.Phase() of
            0:
                Pre.Ask(TableId);
            1:
                InPh.Ask(TableId);
            2:
                Post.Ask(TableId);
        end;
    end;
}

table 80874 "ML Fresh"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}
