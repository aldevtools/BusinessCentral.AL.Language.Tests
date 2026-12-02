// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/library
//   (OnAfterLogin of codeunit "System Initialization"; GetDatabaseTableTriggerSetup of codeunit "Global Triggers")
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the six login-matrix apps tests/al-language-login-a to -f (holders ML A Hold ... ML F AskOnly).
// Probe: al-runner issue 9977. What a test sees of dependency apps' login subscribers (OnAfterLogin) and setup-ask subscribers
//   (GetDatabaseTableTriggerSetup): each cell is one SingleInstance holder (scalars of 14 types, Dictionary, List, temporary and
//   permanent Record, JsonObject, a held helper codeunit, a row written in the login), the order of the logins, a relay subscriber
//   of a higher app inside a lower app's event, a license-shaped Dictionary filled by an ask and by a login, and the effects of the
//   asks before, inside and after the login of app A (rows, WorkDate, IsolatedStorage, a filter on a global Record). Four test
//   codeunits read the same state: hub and web-service route (TestPermissions Disabled / NonRestrictive), each with
//   RequiredTestIsolation Function and Disabled. They only read; ML T Change (last) changes holders and writes a fresh table.
//   Counts of asks, the list of tables asked before the login and the order of independent apps differ per route and per
//   environment: only relations are asserted.
// Measured on BC 27.5, 28.5 and 29.0 (standalone apps, local observe), 2026-12-02/03: same cells on all three.
// BC versions: 27 - 29

// Splits a holder's Dump() text (key=value;key=value) into observations; keys listed in Skip (",k1,k2,") are not observed.
codeunit 80918 "ML T Kv"
{
    procedure Kv(var Observer: Codeunit "Probe Observer"; Prefix: Text; Dump: Text; Skip: Text)
    var
        Part: Text;
        K: Text;
        P: Integer;
    begin
        foreach Part in Dump.Split(';') do begin
            P := StrPos(Part, '=');
            if P > 0 then begin
                K := CopyStr(Part, 1, P - 1);
                if StrPos(Skip, ',' + K + ',') = 0 then
                    Observer.Observe(Prefix + K, CopyStr(Part, P + 1));
            end;
        end;
    end;

    procedure Get(Dump: Text; Key: Text): Text
    var
        Part: Text;
    begin
        foreach Part in Dump.Split(';') do
            if Part.StartsWith(Key + '=') then
                exit(CopyStr(Part, StrLen(Key) + 2));
        exit('');
    end;

    procedure Int(Dump: Text; Key: Text) N: Integer
    begin
        Evaluate(N, Get(Dump, Key));
    end;

    // Whether table TableId is among the tables a holder saw asked (its tables=... or ASK list).
    procedure Asked(Dump: Text; TableId: Integer): Boolean
    var
        T: Text;
    begin
        T := Get(Dump, 'tables');
        exit((StrPos(T, '[' + Format(TableId) + ',') > 0) or (StrPos(T, ',' + Format(TableId) + ',') > 0) or (StrPos(T, '[' + Format(TableId) + ':') > 0)
            or (StrPos(T, ',' + Format(TableId) + ':') > 0) or (StrPos(T, ',' + Format(TableId) + ']') > 0) or (StrPos(T, '[' + Format(TableId) + ']') > 0));
    end;

    procedure Before(Order: Text; A: Text; B: Text): Boolean
    var
        L: List of [Text];
    begin
        L := Order.Split(',');
        exit((L.IndexOf(A) > 0) and (L.IndexOf(A) < L.IndexOf(B)));
    end;
}

codeunit 80919 "ML T Hub Function"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = Disabled;

    [Test]
    procedure T01_LoginAHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML A Hold";
        Row: Record "ML A Row";
    begin
        // The holder's state as the login subscriber of app A left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Observe('asks before the login', Format(Kv.Int(H.Dump(), 'preAsksSeen') > 0));
        Observer.Finish();
    end;

    [Test]
    procedure T02_LoginBHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML B Hold";
        Row: Record "ML B Row";
    begin
        // The holder's state as the login subscriber of app B left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T03_LoginCHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML C Hold";
        Row: Record "ML C Row";
    begin
        // The holder's state as the login subscriber of app C left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T04_LoginDHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML D Hold";
        Row: Record "ML D Row";
    begin
        // The holder's state as the login subscriber of app D left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T05_LoginEHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML E Hold";
        Row: Record "ML E Row";
    begin
        // The holder's state as the login subscriber of app E left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T06_ReadOnlySubscribers()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        RA: Codeunit "ML A RO";
        RB: Codeunit "ML B RO";
        RC: Codeunit "ML C RO";
        RD: Codeunit "ML D RO";
        RE: Codeunit "ML E RO";
    begin
        // Holders that login subscribers only read (Dictionary miss, List Contains, temporary Record FindFirst, scalar, Json Contains).
        Kv.Kv(Observer, 'A ', RA.Dump(), '');
        Kv.Kv(Observer, 'B ', RB.Dump(), '');
        Kv.Kv(Observer, 'C ', RC.Dump(), '');
        Kv.Kv(Observer, 'D ', RD.Dump(), '');
        Kv.Kv(Observer, 'E ', RE.Dump(), '');
        Observer.Finish();
    end;

    [Test]
    procedure T07_SharedRelayLicense()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Shared: Codeunit "ML Shared";
        Lower: Codeunit "ML B Lower";
        Lic: Codeunit "ML C License";
        Order: Text;
    begin
        // One holder of app A changed by the logins of A, B, C and E; C's relay subscriber inside B's event; C's license Dictionary.
        Kv.Kv(Observer, 'shared ', Shared.Dump(), ',order,');
        Order := Kv.Get(Shared.Dump(), 'order');
        Observer.Observe('A before B', Format(Kv.Before(Order, 'A', 'B')));
        Observer.Observe('A before E', Format(Kv.Before(Order, 'A', 'E')));
        Observer.Observe('B before C relay', Format(Kv.Before(Order, 'B', 'Crelay')));
        Observer.Observe('C relay before C', Format(Kv.Before(Order, 'Crelay', 'C')));
        Observer.Observe('entries', Format(Order.Split(',').Count()));
        Kv.Kv(Observer, 'lower ', Lower.Dump(), '');
        Kv.Kv(Observer, 'license ', Lic.Dump(), ',askCalls,');
        Observer.Observe('license askCalls positive', Format(Kv.Int(Lic.Dump(), 'askCalls') > 0));
        Observer.Finish();
    end;

    [Test]
    procedure T08_AskPhasesOfA()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Pre: Codeunit "ML A AskH Pre";
        InPh: Codeunit "ML A AskH In";
        Post: Codeunit "ML A AskH Post";
    begin
        // App A's ask subscriber before its login (Pre), inside it (In: the first write of its own row table) and after it (Post).
        Kv.Kv(Observer, 'pre ', Pre.Dump(), ',asks,first,last,actedAt,tables,wdBefore,');
        Observer.Observe('pre asks positive', Format(Pre.Asks() > 0));
        Kv.Kv(Observer, 'in ', InPh.Dump(), ',wdBefore,');
        Observer.Observe('in asked A row table', Format(Kv.Asked(InPh.Dump(), Database::"ML A Row")));
        Kv.Kv(Observer, 'post ', Post.Dump(), ',asks,first,last,actedAt,tables,');
        Observer.Observe('post asks positive', Format(Post.Asks() > 0));
        Observer.Observe('ask row table asked', Format(Kv.Asked(Pre.Dump(), Database::"ML A Ask Row") or Kv.Asked(InPh.Dump(), Database::"ML A Ask Row") or Kv.Asked(Post.Dump(), Database::"ML A Ask Row")));
        Observer.Finish();
    end;

    [Test]
    procedure T09_AskOnlyAndSession()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        DA: Codeunit "ML D AskOnly";
        EA: Codeunit "ML E AskOnly";
        FA: Codeunit "ML F AskOnly";
        AskRow: Record "ML A Ask Row";
    begin
        // Ask-only holders in app D (with a login), E (Base App dependent) and F (no login); session state the asks left.
        Kv.Kv(Observer, 'D ', DA.Dump(), ',asks,first,tables,');
        Kv.Kv(Observer, 'E ', EA.Dump(), ',asks,first,tables,');
        Kv.Kv(Observer, 'F ', FA.Dump(), ',asks,first,tables,');
        Observer.Observe('D asks positive', Format(Kv.Int(DA.Dump(), 'asks') > 0));
        Observer.Observe('D E F same ask count', Format((Kv.Get(DA.Dump(), 'asks') = Kv.Get(EA.Dump(), 'asks')) and (Kv.Get(DA.Dump(), 'asks') = Kv.Get(FA.Dump(), 'asks'))));
        Observer.Observe('D asked A row table', Format(Kv.Asked(DA.Dump(), Database::"ML A Row")));
        Observer.Observe('F asked ask row table', Format(Kv.Asked(FA.Dump(), Database::"ML A Ask Row")));
        Observer.Observe('workdate', Format(WorkDate(), 0, 9));
        AskRow.SetRange(SessionNo, SessionId());
        Observer.Observe('ask rows of this session positive', Format(AskRow.Count() > 0));
        Observer.Finish();
    end;
}

codeunit 80920 "ML T Hub Disabled"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;
    TestPermissions = Disabled;

    [Test]
    procedure T01_LoginAHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML A Hold";
        Row: Record "ML A Row";
    begin
        // The holder's state as the login subscriber of app A left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Observe('asks before the login', Format(Kv.Int(H.Dump(), 'preAsksSeen') > 0));
        Observer.Finish();
    end;

    [Test]
    procedure T02_LoginBHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML B Hold";
        Row: Record "ML B Row";
    begin
        // The holder's state as the login subscriber of app B left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T03_LoginCHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML C Hold";
        Row: Record "ML C Row";
    begin
        // The holder's state as the login subscriber of app C left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T04_LoginDHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML D Hold";
        Row: Record "ML D Row";
    begin
        // The holder's state as the login subscriber of app D left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T05_LoginEHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML E Hold";
        Row: Record "ML E Row";
    begin
        // The holder's state as the login subscriber of app E left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T06_ReadOnlySubscribers()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        RA: Codeunit "ML A RO";
        RB: Codeunit "ML B RO";
        RC: Codeunit "ML C RO";
        RD: Codeunit "ML D RO";
        RE: Codeunit "ML E RO";
    begin
        // Holders that login subscribers only read (Dictionary miss, List Contains, temporary Record FindFirst, scalar, Json Contains).
        Kv.Kv(Observer, 'A ', RA.Dump(), '');
        Kv.Kv(Observer, 'B ', RB.Dump(), '');
        Kv.Kv(Observer, 'C ', RC.Dump(), '');
        Kv.Kv(Observer, 'D ', RD.Dump(), '');
        Kv.Kv(Observer, 'E ', RE.Dump(), '');
        Observer.Finish();
    end;

    [Test]
    procedure T07_SharedRelayLicense()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Shared: Codeunit "ML Shared";
        Lower: Codeunit "ML B Lower";
        Lic: Codeunit "ML C License";
        Order: Text;
    begin
        // One holder of app A changed by the logins of A, B, C and E; C's relay subscriber inside B's event; C's license Dictionary.
        Kv.Kv(Observer, 'shared ', Shared.Dump(), ',order,');
        Order := Kv.Get(Shared.Dump(), 'order');
        Observer.Observe('A before B', Format(Kv.Before(Order, 'A', 'B')));
        Observer.Observe('A before E', Format(Kv.Before(Order, 'A', 'E')));
        Observer.Observe('B before C relay', Format(Kv.Before(Order, 'B', 'Crelay')));
        Observer.Observe('C relay before C', Format(Kv.Before(Order, 'Crelay', 'C')));
        Observer.Observe('entries', Format(Order.Split(',').Count()));
        Kv.Kv(Observer, 'lower ', Lower.Dump(), '');
        Kv.Kv(Observer, 'license ', Lic.Dump(), ',askCalls,');
        Observer.Observe('license askCalls positive', Format(Kv.Int(Lic.Dump(), 'askCalls') > 0));
        Observer.Finish();
    end;

    [Test]
    procedure T08_AskPhasesOfA()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Pre: Codeunit "ML A AskH Pre";
        InPh: Codeunit "ML A AskH In";
        Post: Codeunit "ML A AskH Post";
    begin
        // App A's ask subscriber before its login (Pre), inside it (In: the first write of its own row table) and after it (Post).
        Kv.Kv(Observer, 'pre ', Pre.Dump(), ',asks,first,last,actedAt,tables,wdBefore,');
        Observer.Observe('pre asks positive', Format(Pre.Asks() > 0));
        Kv.Kv(Observer, 'in ', InPh.Dump(), ',wdBefore,');
        Observer.Observe('in asked A row table', Format(Kv.Asked(InPh.Dump(), Database::"ML A Row")));
        Kv.Kv(Observer, 'post ', Post.Dump(), ',asks,first,last,actedAt,tables,');
        Observer.Observe('post asks positive', Format(Post.Asks() > 0));
        Observer.Observe('ask row table asked', Format(Kv.Asked(Pre.Dump(), Database::"ML A Ask Row") or Kv.Asked(InPh.Dump(), Database::"ML A Ask Row") or Kv.Asked(Post.Dump(), Database::"ML A Ask Row")));
        Observer.Finish();
    end;

    [Test]
    procedure T09_AskOnlyAndSession()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        DA: Codeunit "ML D AskOnly";
        EA: Codeunit "ML E AskOnly";
        FA: Codeunit "ML F AskOnly";
        AskRow: Record "ML A Ask Row";
    begin
        // Ask-only holders in app D (with a login), E (Base App dependent) and F (no login); session state the asks left.
        Kv.Kv(Observer, 'D ', DA.Dump(), ',asks,first,tables,');
        Kv.Kv(Observer, 'E ', EA.Dump(), ',asks,first,tables,');
        Kv.Kv(Observer, 'F ', FA.Dump(), ',asks,first,tables,');
        Observer.Observe('D asks positive', Format(Kv.Int(DA.Dump(), 'asks') > 0));
        Observer.Observe('D E F same ask count', Format((Kv.Get(DA.Dump(), 'asks') = Kv.Get(EA.Dump(), 'asks')) and (Kv.Get(DA.Dump(), 'asks') = Kv.Get(FA.Dump(), 'asks'))));
        Observer.Observe('D asked A row table', Format(Kv.Asked(DA.Dump(), Database::"ML A Row")));
        Observer.Observe('F asked ask row table', Format(Kv.Asked(FA.Dump(), Database::"ML A Ask Row")));
        Observer.Observe('workdate', Format(WorkDate(), 0, 9));
        AskRow.SetRange(SessionNo, SessionId());
        Observer.Observe('ask rows of this session positive', Format(AskRow.Count() > 0));
        Observer.Finish();
    end;
}

codeunit 80921 "ML T WS Function"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_LoginAHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML A Hold";
        Row: Record "ML A Row";
    begin
        // The holder's state as the login subscriber of app A left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Observe('asks before the login', Format(Kv.Int(H.Dump(), 'preAsksSeen') > 0));
        Observer.Finish();
    end;

    [Test]
    procedure T02_LoginBHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML B Hold";
        Row: Record "ML B Row";
    begin
        // The holder's state as the login subscriber of app B left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T03_LoginCHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML C Hold";
        Row: Record "ML C Row";
    begin
        // The holder's state as the login subscriber of app C left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T04_LoginDHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML D Hold";
        Row: Record "ML D Row";
    begin
        // The holder's state as the login subscriber of app D left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T05_LoginEHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML E Hold";
        Row: Record "ML E Row";
    begin
        // The holder's state as the login subscriber of app E left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T06_ReadOnlySubscribers()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        RA: Codeunit "ML A RO";
        RB: Codeunit "ML B RO";
        RC: Codeunit "ML C RO";
        RD: Codeunit "ML D RO";
        RE: Codeunit "ML E RO";
    begin
        // Holders that login subscribers only read (Dictionary miss, List Contains, temporary Record FindFirst, scalar, Json Contains).
        Kv.Kv(Observer, 'A ', RA.Dump(), '');
        Kv.Kv(Observer, 'B ', RB.Dump(), '');
        Kv.Kv(Observer, 'C ', RC.Dump(), '');
        Kv.Kv(Observer, 'D ', RD.Dump(), '');
        Kv.Kv(Observer, 'E ', RE.Dump(), '');
        Observer.Finish();
    end;

    [Test]
    procedure T07_SharedRelayLicense()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Shared: Codeunit "ML Shared";
        Lower: Codeunit "ML B Lower";
        Lic: Codeunit "ML C License";
        Order: Text;
    begin
        // One holder of app A changed by the logins of A, B, C and E; C's relay subscriber inside B's event; C's license Dictionary.
        Kv.Kv(Observer, 'shared ', Shared.Dump(), ',order,');
        Order := Kv.Get(Shared.Dump(), 'order');
        Observer.Observe('A before B', Format(Kv.Before(Order, 'A', 'B')));
        Observer.Observe('A before E', Format(Kv.Before(Order, 'A', 'E')));
        Observer.Observe('B before C relay', Format(Kv.Before(Order, 'B', 'Crelay')));
        Observer.Observe('C relay before C', Format(Kv.Before(Order, 'Crelay', 'C')));
        Observer.Observe('entries', Format(Order.Split(',').Count()));
        Kv.Kv(Observer, 'lower ', Lower.Dump(), '');
        Kv.Kv(Observer, 'license ', Lic.Dump(), ',askCalls,');
        Observer.Observe('license askCalls positive', Format(Kv.Int(Lic.Dump(), 'askCalls') > 0));
        Observer.Finish();
    end;

    [Test]
    procedure T08_AskPhasesOfA()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Pre: Codeunit "ML A AskH Pre";
        InPh: Codeunit "ML A AskH In";
        Post: Codeunit "ML A AskH Post";
    begin
        // App A's ask subscriber before its login (Pre), inside it (In: the first write of its own row table) and after it (Post).
        Kv.Kv(Observer, 'pre ', Pre.Dump(), ',asks,first,last,actedAt,tables,wdBefore,');
        Observer.Observe('pre asks positive', Format(Pre.Asks() > 0));
        Kv.Kv(Observer, 'in ', InPh.Dump(), ',wdBefore,');
        Observer.Observe('in asked A row table', Format(Kv.Asked(InPh.Dump(), Database::"ML A Row")));
        Kv.Kv(Observer, 'post ', Post.Dump(), ',asks,first,last,actedAt,tables,');
        Observer.Observe('post asks positive', Format(Post.Asks() > 0));
        Observer.Observe('ask row table asked', Format(Kv.Asked(Pre.Dump(), Database::"ML A Ask Row") or Kv.Asked(InPh.Dump(), Database::"ML A Ask Row") or Kv.Asked(Post.Dump(), Database::"ML A Ask Row")));
        Observer.Finish();
    end;

    [Test]
    procedure T09_AskOnlyAndSession()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        DA: Codeunit "ML D AskOnly";
        EA: Codeunit "ML E AskOnly";
        FA: Codeunit "ML F AskOnly";
        AskRow: Record "ML A Ask Row";
    begin
        // Ask-only holders in app D (with a login), E (Base App dependent) and F (no login); session state the asks left.
        Kv.Kv(Observer, 'D ', DA.Dump(), ',asks,first,tables,');
        Kv.Kv(Observer, 'E ', EA.Dump(), ',asks,first,tables,');
        Kv.Kv(Observer, 'F ', FA.Dump(), ',asks,first,tables,');
        Observer.Observe('D asks positive', Format(Kv.Int(DA.Dump(), 'asks') > 0));
        Observer.Observe('D E F same ask count', Format((Kv.Get(DA.Dump(), 'asks') = Kv.Get(EA.Dump(), 'asks')) and (Kv.Get(DA.Dump(), 'asks') = Kv.Get(FA.Dump(), 'asks'))));
        Observer.Observe('D asked A row table', Format(Kv.Asked(DA.Dump(), Database::"ML A Row")));
        Observer.Observe('F asked ask row table', Format(Kv.Asked(FA.Dump(), Database::"ML A Ask Row")));
        Observer.Observe('workdate', Format(WorkDate(), 0, 9));
        AskRow.SetRange(SessionNo, SessionId());
        Observer.Observe('ask rows of this session positive', Format(AskRow.Count() > 0));
        Observer.Finish();
    end;
}

codeunit 80922 "ML T WS Disabled"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_LoginAHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML A Hold";
        Row: Record "ML A Row";
    begin
        // The holder's state as the login subscriber of app A left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Observe('asks before the login', Format(Kv.Int(H.Dump(), 'preAsksSeen') > 0));
        Observer.Finish();
    end;

    [Test]
    procedure T02_LoginBHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML B Hold";
        Row: Record "ML B Row";
    begin
        // The holder's state as the login subscriber of app B left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T03_LoginCHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML C Hold";
        Row: Record "ML C Row";
    begin
        // The holder's state as the login subscriber of app C left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T04_LoginDHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML D Hold";
        Row: Record "ML D Row";
    begin
        // The holder's state as the login subscriber of app D left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T05_LoginEHolder()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        H: Codeunit "ML E Hold";
        Row: Record "ML E Row";
    begin
        // The holder's state as the login subscriber of app E left it; the login row of this session.
        Kv.Kv(Observer, '', H.Dump(), ',preAsksSeen,');
        Row.SetRange(SessionNo, SessionId());
        Observer.Observe('login rows of this session', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure T06_ReadOnlySubscribers()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        RA: Codeunit "ML A RO";
        RB: Codeunit "ML B RO";
        RC: Codeunit "ML C RO";
        RD: Codeunit "ML D RO";
        RE: Codeunit "ML E RO";
    begin
        // Holders that login subscribers only read (Dictionary miss, List Contains, temporary Record FindFirst, scalar, Json Contains).
        Kv.Kv(Observer, 'A ', RA.Dump(), '');
        Kv.Kv(Observer, 'B ', RB.Dump(), '');
        Kv.Kv(Observer, 'C ', RC.Dump(), '');
        Kv.Kv(Observer, 'D ', RD.Dump(), '');
        Kv.Kv(Observer, 'E ', RE.Dump(), '');
        Observer.Finish();
    end;

    [Test]
    procedure T07_SharedRelayLicense()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Shared: Codeunit "ML Shared";
        Lower: Codeunit "ML B Lower";
        Lic: Codeunit "ML C License";
        Order: Text;
    begin
        // One holder of app A changed by the logins of A, B, C and E; C's relay subscriber inside B's event; C's license Dictionary.
        Kv.Kv(Observer, 'shared ', Shared.Dump(), ',order,');
        Order := Kv.Get(Shared.Dump(), 'order');
        Observer.Observe('A before B', Format(Kv.Before(Order, 'A', 'B')));
        Observer.Observe('A before E', Format(Kv.Before(Order, 'A', 'E')));
        Observer.Observe('B before C relay', Format(Kv.Before(Order, 'B', 'Crelay')));
        Observer.Observe('C relay before C', Format(Kv.Before(Order, 'Crelay', 'C')));
        Observer.Observe('entries', Format(Order.Split(',').Count()));
        Kv.Kv(Observer, 'lower ', Lower.Dump(), '');
        Kv.Kv(Observer, 'license ', Lic.Dump(), ',askCalls,');
        Observer.Observe('license askCalls positive', Format(Kv.Int(Lic.Dump(), 'askCalls') > 0));
        Observer.Finish();
    end;

    [Test]
    procedure T08_AskPhasesOfA()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Pre: Codeunit "ML A AskH Pre";
        InPh: Codeunit "ML A AskH In";
        Post: Codeunit "ML A AskH Post";
    begin
        // App A's ask subscriber before its login (Pre), inside it (In: the first write of its own row table) and after it (Post).
        Kv.Kv(Observer, 'pre ', Pre.Dump(), ',asks,first,last,actedAt,tables,wdBefore,');
        Observer.Observe('pre asks positive', Format(Pre.Asks() > 0));
        Kv.Kv(Observer, 'in ', InPh.Dump(), ',wdBefore,');
        Observer.Observe('in asked A row table', Format(Kv.Asked(InPh.Dump(), Database::"ML A Row")));
        Kv.Kv(Observer, 'post ', Post.Dump(), ',asks,first,last,actedAt,tables,');
        Observer.Observe('post asks positive', Format(Post.Asks() > 0));
        Observer.Observe('ask row table asked', Format(Kv.Asked(Pre.Dump(), Database::"ML A Ask Row") or Kv.Asked(InPh.Dump(), Database::"ML A Ask Row") or Kv.Asked(Post.Dump(), Database::"ML A Ask Row")));
        Observer.Finish();
    end;

    [Test]
    procedure T09_AskOnlyAndSession()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        DA: Codeunit "ML D AskOnly";
        EA: Codeunit "ML E AskOnly";
        FA: Codeunit "ML F AskOnly";
        AskRow: Record "ML A Ask Row";
    begin
        // Ask-only holders in app D (with a login), E (Base App dependent) and F (no login); session state the asks left.
        Kv.Kv(Observer, 'D ', DA.Dump(), ',asks,first,tables,');
        Kv.Kv(Observer, 'E ', EA.Dump(), ',asks,first,tables,');
        Kv.Kv(Observer, 'F ', FA.Dump(), ',asks,first,tables,');
        Observer.Observe('D asks positive', Format(Kv.Int(DA.Dump(), 'asks') > 0));
        Observer.Observe('D E F same ask count', Format((Kv.Get(DA.Dump(), 'asks') = Kv.Get(EA.Dump(), 'asks')) and (Kv.Get(DA.Dump(), 'asks') = Kv.Get(FA.Dump(), 'asks'))));
        Observer.Observe('D asked A row table', Format(Kv.Asked(DA.Dump(), Database::"ML A Row")));
        Observer.Observe('F asked ask row table', Format(Kv.Asked(FA.Dump(), Database::"ML A Ask Row")));
        Observer.Observe('workdate', Format(WorkDate(), 0, 9));
        AskRow.SetRange(SessionNo, SessionId());
        Observer.Observe('ask rows of this session positive', Format(AskRow.Count() > 0));
        Observer.Finish();
    end;
}

// App F's ask subscriber raises for its own table ML F Boom: what the first and the next write of that table do.
codeunit 80923 "ML T Boom"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = Disabled;

    [Test]
    procedure FailingAskAtFirstWrite()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        FA: Codeunit "ML F AskOnly";
        Boom: Record "ML F Boom";
        AsksBefore: Integer;
    begin
        AsksBefore := Kv.Int(FA.Dump(), 'asks');
        Boom."No." := 1;
        asserterror Boom.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('asks added by the first insert', Format(Kv.Int(FA.Dump(), 'asks') - AsksBefore));
        Boom."No." := 2;
        Boom.Insert();
        Observer.Observe('second insert', 'no error');
        Observer.Observe('asks added by both inserts', Format(Kv.Int(FA.Dump(), 'asks') - AsksBefore));
        Observer.Observe('rows', Format(Boom.Count()));
        Observer.Finish();
    end;
}

// The only codeunit that changes state; NonRestrictive and the highest id, so it runs after the read codeunits on both routes.
codeunit 80924 "ML T Change"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T1_WriteFreshTableAndTouch()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        DA: Codeunit "ML D AskOnly";
        Lic: Codeunit "ML C License";
        Post: Codeunit "ML A AskH Post";
        HA: Codeunit "ML A Hold";
        HB: Codeunit "ML B Hold";
        HC: Codeunit "ML C Hold";
        HD: Codeunit "ML D Hold";
        HE: Codeunit "ML E Hold";
        Fresh: Record "ML Fresh";
        D0: Integer;
        L0: Integer;
        P0: Integer;
    begin
        D0 := Kv.Int(DA.Dump(), 'asks');
        L0 := Kv.Int(Lic.Dump(), 'askCalls');
        P0 := Post.Asks();
        Observer.Observe('fresh asked before', Format(Kv.Asked(DA.Dump(), Database::"ML Fresh")));
        Fresh."No." := 1;
        Fresh.Insert();
        Observer.Observe('D asks added by the first insert', Format(Kv.Int(DA.Dump(), 'asks') - D0));
        Observer.Observe('license asks added by the first insert', Format(Kv.Int(Lic.Dump(), 'askCalls') - L0));
        Observer.Observe('post asks added by the first insert', Format(Post.Asks() - P0));
        Observer.Observe('fresh asked after', Format(Kv.Asked(DA.Dump(), Database::"ML Fresh")));
        Fresh."No." := 2;
        Fresh.Insert();
        Fresh.DeleteAll();
        Observer.Observe('D asks added by all writes', Format(Kv.Int(DA.Dump(), 'asks') - D0));
        HA.Touch();
        HB.Touch();
        HC.Touch();
        HD.Touch();
        HE.Touch();
        Kv.Kv(Observer, 'A ', HA.Dump(), ',calls,ro,phase,preAsksSeen,big,dec,bool,txt,txt20,cod,dat,tim,dtm,gd,opt,en,dur,dictT,dictC,lstT,perm,json,');
        Kv.Kv(Observer, 'E ', HE.Dump(), ',calls,ro,phase,preAsksSeen,big,dec,bool,txt,txt20,cod,dat,tim,dtm,gd,opt,en,dur,dictT,dictC,lstT,perm,json,');
        Observer.Finish();
    end;

    [Test]
    procedure T2_NextTestSeesTheChange()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        HA: Codeunit "ML A Hold";
        HE: Codeunit "ML E Hold";
        Fresh: Record "ML Fresh";
    begin
        Kv.Kv(Observer, 'A ', HA.Dump(), ',calls,ro,phase,preAsksSeen,big,dec,bool,txt,txt20,cod,dat,tim,dtm,gd,opt,en,dur,dictT,dictC,lstT,perm,json,');
        Kv.Kv(Observer, 'E ', HE.Dump(), ',calls,ro,phase,preAsksSeen,big,dec,bool,txt,txt20,cod,dat,tim,dtm,gd,opt,en,dur,dictT,dictC,lstT,perm,json,');
        Observer.Observe('fresh rows', Format(Fresh.Count()));
        Observer.Finish();
    end;
}
