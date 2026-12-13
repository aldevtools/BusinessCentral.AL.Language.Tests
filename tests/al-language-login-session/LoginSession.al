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
//   RequiredTestIsolation Function and Disabled. On 27.5 the hub is not available, so every codeunit runs on the websocket runner and
//   the "Hub" codeunits (80919, 80920) are a hub cell only on 28.5 and 29.0. They only read; ML T Change (last) changes holders and writes a fresh table.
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

    procedure Get(Dump: Text; KeyName: Text): Text
    var
        Part: Text;
    begin
        foreach Part in Dump.Split(';') do
            if Part.StartsWith(KeyName + '=') then
                exit(CopyStr(Part, StrLen(KeyName) + 2));
        exit('');
    end;

    procedure Int(Dump: Text; KeyName: Text) N: Integer
    begin
        Evaluate(N, Get(Dump, KeyName));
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

    procedure Before(Ord: Text; A: Text; B: Text): Boolean
    var
        L: List of [Text];
    begin
        L := Ord.Split(',');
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Expect('asks before the login', 'Yes');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '2');
        Observer.Expect('peekHit', 'Yes');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '2');
        Observer.Expect('companyInfoRead', 'Yes');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('A dict', '0');
        Observer.Expect('A lst', '0');
        Observer.Expect('A tmp', '0');
        Observer.Expect('A int', '0');
        Observer.Expect('A json', 'No');
        Observer.Expect('B dict', '0');
        Observer.Expect('B lst', '0');
        Observer.Expect('B tmp', '0');
        Observer.Expect('B int', '0');
        Observer.Expect('B json', 'No');
        Observer.Expect('C dict', '0');
        Observer.Expect('C lst', '0');
        Observer.Expect('C tmp', '0');
        Observer.Expect('C int', '0');
        Observer.Expect('C json', 'No');
        Observer.Expect('D dict', '0');
        Observer.Expect('D lst', '0');
        Observer.Expect('D tmp', '0');
        Observer.Expect('D int', '0');
        Observer.Expect('D json', 'No');
        Observer.Expect('E dict', '0');
        Observer.Expect('E lst', '0');
        Observer.Expect('E tmp', '0');
        Observer.Expect('E int', '0');
        Observer.Expect('E json', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure T07_SharedRelayLicense()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Shared: Codeunit "ML Shared";
        Lower: Codeunit "ML B Lower";
        Lic: Codeunit "ML C License";
        Ord: Text;
    begin
        // One holder of app A changed by the logins of A, B, C and E; C's relay subscriber inside B's event; C's license Dictionary.
        Kv.Kv(Observer, 'shared ', Shared.Dump(), ',order,');
        Ord := Kv.Get(Shared.Dump(), 'order');
        Observer.Observe('A before B', Format(Kv.Before(Ord, 'A', 'B')));
        Observer.Observe('A before E', Format(Kv.Before(Ord, 'A', 'E')));
        Observer.Observe('B before C relay', Format(Kv.Before(Ord, 'B', 'Crelay')));
        Observer.Observe('C relay before C', Format(Kv.Before(Ord, 'Crelay', 'C')));
        Observer.Observe('entries', Format(Ord.Split(',').Count()));
        Kv.Kv(Observer, 'lower ', Lower.Dump(), '');
        Kv.Kv(Observer, 'license ', Lic.Dump(), ',askCalls,');
        Observer.Observe('license askCalls positive', Format(Kv.Int(Lic.Dump(), 'askCalls') > 0));
        Observer.Expect('shared lic', '1');
        Observer.Expect('shared fills', '1');
        Observer.Expect('shared peeks', '1');
        Observer.Expect('A before B', 'Yes');
        Observer.Expect('A before E', 'Yes');
        Observer.Expect('B before C relay', 'Yes');
        Observer.Expect('C relay before C', 'Yes');
        Observer.Expect('entries', '5');
        Observer.Expect('lower int', '1');
        Observer.Expect('lower dict', '1');
        Observer.Expect('lower lst', '1');
        Observer.Expect('license cache', '1');
        Observer.Expect('license fills', '1');
        Observer.Expect('license askFills', '1');
        Observer.Expect('license loginFills', '0');
        Observer.Expect('license order', 'ask');
        Observer.Expect('license askCalls positive', 'Yes');
        Observer.Verify();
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
        Observer.Expect('pre noCompany', '0');
        Observer.Expect('pre tmp', '1');
        Observer.Expect('pre istore', 'vPre');
        Observer.Expect('pre g0', 'No.: 11');
        Observer.Expect('pre asks positive', 'Yes');
        Observer.Expect('in asks', '1');
        Observer.Expect('in noCompany', '0');
        Observer.Expect('in first', '80861');
        Observer.Expect('in last', '80861');
        Observer.Expect('in actedAt', '80861');
        Observer.Expect('in tables', '1[80861]');
        Observer.Expect('in tmp', '1');
        Observer.Expect('in istore', 'vIn');
        Observer.Expect('in g0', 'No.: 12');
        Observer.Expect('in asked A row table', 'Yes');
        Observer.Expect('post noCompany', '0');
        Observer.Expect('post tmp', '1');
        Observer.Expect('post wdBefore', '2021-01-12');
        Observer.Expect('post istore', 'vPost');
        Observer.Expect('post g0', 'No.: 13');
        Observer.Expect('post asks positive', 'Yes');
        Observer.Expect('ask row table asked', 'No');
        Observer.Verify();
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
        Observer.Expect('D noCompany', '0');
        Observer.Expect('D tmp', '1');
        Observer.Expect('E noCompany', '0');
        Observer.Expect('E tmp', '1');
        Observer.Expect('F noCompany', '0');
        Observer.Expect('F tmp', '1');
        Observer.Expect('D asks positive', 'Yes');
        Observer.Expect('D E F same ask count', 'Yes');
        Observer.Expect('D asked A row table', 'Yes');
        Observer.Expect('F asked ask row table', 'No');
        Observer.Expect('workdate', '2021-01-13');
        Observer.Expect('ask rows of this session positive', 'Yes');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Expect('asks before the login', 'Yes');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '2');
        Observer.Expect('peekHit', 'Yes');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '2');
        Observer.Expect('companyInfoRead', 'Yes');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('A dict', '0');
        Observer.Expect('A lst', '0');
        Observer.Expect('A tmp', '0');
        Observer.Expect('A int', '0');
        Observer.Expect('A json', 'No');
        Observer.Expect('B dict', '0');
        Observer.Expect('B lst', '0');
        Observer.Expect('B tmp', '0');
        Observer.Expect('B int', '0');
        Observer.Expect('B json', 'No');
        Observer.Expect('C dict', '0');
        Observer.Expect('C lst', '0');
        Observer.Expect('C tmp', '0');
        Observer.Expect('C int', '0');
        Observer.Expect('C json', 'No');
        Observer.Expect('D dict', '0');
        Observer.Expect('D lst', '0');
        Observer.Expect('D tmp', '0');
        Observer.Expect('D int', '0');
        Observer.Expect('D json', 'No');
        Observer.Expect('E dict', '0');
        Observer.Expect('E lst', '0');
        Observer.Expect('E tmp', '0');
        Observer.Expect('E int', '0');
        Observer.Expect('E json', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure T07_SharedRelayLicense()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Shared: Codeunit "ML Shared";
        Lower: Codeunit "ML B Lower";
        Lic: Codeunit "ML C License";
        Ord: Text;
    begin
        // One holder of app A changed by the logins of A, B, C and E; C's relay subscriber inside B's event; C's license Dictionary.
        Kv.Kv(Observer, 'shared ', Shared.Dump(), ',order,');
        Ord := Kv.Get(Shared.Dump(), 'order');
        Observer.Observe('A before B', Format(Kv.Before(Ord, 'A', 'B')));
        Observer.Observe('A before E', Format(Kv.Before(Ord, 'A', 'E')));
        Observer.Observe('B before C relay', Format(Kv.Before(Ord, 'B', 'Crelay')));
        Observer.Observe('C relay before C', Format(Kv.Before(Ord, 'Crelay', 'C')));
        Observer.Observe('entries', Format(Ord.Split(',').Count()));
        Kv.Kv(Observer, 'lower ', Lower.Dump(), '');
        Kv.Kv(Observer, 'license ', Lic.Dump(), ',askCalls,');
        Observer.Observe('license askCalls positive', Format(Kv.Int(Lic.Dump(), 'askCalls') > 0));
        Observer.Expect('shared lic', '1');
        Observer.Expect('shared fills', '1');
        Observer.Expect('shared peeks', '1');
        Observer.Expect('A before B', 'Yes');
        Observer.Expect('A before E', 'Yes');
        Observer.Expect('B before C relay', 'Yes');
        Observer.Expect('C relay before C', 'Yes');
        Observer.Expect('entries', '5');
        Observer.Expect('lower int', '1');
        Observer.Expect('lower dict', '1');
        Observer.Expect('lower lst', '1');
        Observer.Expect('license cache', '1');
        Observer.Expect('license fills', '1');
        Observer.Expect('license askFills', '1');
        Observer.Expect('license loginFills', '0');
        Observer.Expect('license order', 'ask');
        Observer.Expect('license askCalls positive', 'Yes');
        Observer.Verify();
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
        Observer.Expect('pre noCompany', '0');
        Observer.Expect('pre tmp', '1');
        Observer.Expect('pre istore', 'vPre');
        Observer.Expect('pre g0', 'No.: 11');
        Observer.Expect('pre asks positive', 'Yes');
        Observer.Expect('in asks', '1');
        Observer.Expect('in noCompany', '0');
        Observer.Expect('in first', '80861');
        Observer.Expect('in last', '80861');
        Observer.Expect('in actedAt', '80861');
        Observer.Expect('in tables', '1[80861]');
        Observer.Expect('in tmp', '1');
        Observer.Expect('in istore', 'vIn');
        Observer.Expect('in g0', 'No.: 12');
        Observer.Expect('in asked A row table', 'Yes');
        Observer.Expect('post noCompany', '0');
        Observer.Expect('post tmp', '1');
        Observer.Expect('post wdBefore', '2021-01-12');
        Observer.Expect('post istore', 'vPost');
        Observer.Expect('post g0', 'No.: 13');
        Observer.Expect('post asks positive', 'Yes');
        Observer.Expect('ask row table asked', 'No');
        Observer.Verify();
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
        Observer.Expect('D noCompany', '0');
        Observer.Expect('D tmp', '1');
        Observer.Expect('E noCompany', '0');
        Observer.Expect('E tmp', '1');
        Observer.Expect('F noCompany', '0');
        Observer.Expect('F tmp', '1');
        Observer.Expect('D asks positive', 'Yes');
        Observer.Expect('D E F same ask count', 'Yes');
        Observer.Expect('D asked A row table', 'Yes');
        Observer.Expect('F asked ask row table', 'No');
        Observer.Expect('workdate', '2021-01-13');
        Observer.Expect('ask rows of this session positive', 'Yes');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Expect('asks before the login', 'Yes');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '2');
        Observer.Expect('peekHit', 'Yes');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '2');
        Observer.Expect('companyInfoRead', 'Yes');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('A dict', '0');
        Observer.Expect('A lst', '0');
        Observer.Expect('A tmp', '0');
        Observer.Expect('A int', '0');
        Observer.Expect('A json', 'No');
        Observer.Expect('B dict', '0');
        Observer.Expect('B lst', '0');
        Observer.Expect('B tmp', '0');
        Observer.Expect('B int', '0');
        Observer.Expect('B json', 'No');
        Observer.Expect('C dict', '0');
        Observer.Expect('C lst', '0');
        Observer.Expect('C tmp', '0');
        Observer.Expect('C int', '0');
        Observer.Expect('C json', 'No');
        Observer.Expect('D dict', '0');
        Observer.Expect('D lst', '0');
        Observer.Expect('D tmp', '0');
        Observer.Expect('D int', '0');
        Observer.Expect('D json', 'No');
        Observer.Expect('E dict', '0');
        Observer.Expect('E lst', '0');
        Observer.Expect('E tmp', '0');
        Observer.Expect('E int', '0');
        Observer.Expect('E json', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure T07_SharedRelayLicense()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Shared: Codeunit "ML Shared";
        Lower: Codeunit "ML B Lower";
        Lic: Codeunit "ML C License";
        Ord: Text;
    begin
        // One holder of app A changed by the logins of A, B, C and E; C's relay subscriber inside B's event; C's license Dictionary.
        Kv.Kv(Observer, 'shared ', Shared.Dump(), ',order,');
        Ord := Kv.Get(Shared.Dump(), 'order');
        Observer.Observe('A before B', Format(Kv.Before(Ord, 'A', 'B')));
        Observer.Observe('A before E', Format(Kv.Before(Ord, 'A', 'E')));
        Observer.Observe('B before C relay', Format(Kv.Before(Ord, 'B', 'Crelay')));
        Observer.Observe('C relay before C', Format(Kv.Before(Ord, 'Crelay', 'C')));
        Observer.Observe('entries', Format(Ord.Split(',').Count()));
        Kv.Kv(Observer, 'lower ', Lower.Dump(), '');
        Kv.Kv(Observer, 'license ', Lic.Dump(), ',askCalls,');
        Observer.Observe('license askCalls positive', Format(Kv.Int(Lic.Dump(), 'askCalls') > 0));
        Observer.Expect('shared lic', '1');
        Observer.Expect('shared fills', '1');
        Observer.Expect('shared peeks', '1');
        Observer.Expect('A before B', 'Yes');
        Observer.Expect('A before E', 'Yes');
        Observer.Expect('B before C relay', 'Yes');
        Observer.Expect('C relay before C', 'Yes');
        Observer.Expect('entries', '5');
        Observer.Expect('lower int', '1');
        Observer.Expect('lower dict', '1');
        Observer.Expect('lower lst', '1');
        Observer.Expect('license cache', '1');
        Observer.Expect('license fills', '1');
        Observer.Expect('license askFills', '1');
        Observer.Expect('license loginFills', '0');
        Observer.Expect('license order', 'ask');
        Observer.Expect('license askCalls positive', 'Yes');
        Observer.Verify();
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
        Observer.Expect('pre noCompany', '0');
        Observer.Expect('pre tmp', '1');
        Observer.Expect('pre istore', 'vPre');
        Observer.Expect('pre g0', 'No.: 11');
        Observer.Expect('pre asks positive', 'Yes');
        Observer.Expect('in asks', '1');
        Observer.Expect('in noCompany', '0');
        Observer.Expect('in first', '80861');
        Observer.Expect('in last', '80861');
        Observer.Expect('in actedAt', '80861');
        Observer.Expect('in tables', '1[80861]');
        Observer.Expect('in tmp', '1');
        Observer.Expect('in istore', 'vIn');
        Observer.Expect('in g0', 'No.: 12');
        Observer.Expect('in asked A row table', 'Yes');
        Observer.Expect('post noCompany', '0');
        Observer.Expect('post tmp', '1');
        Observer.Expect('post wdBefore', '2021-01-12');
        Observer.Expect('post istore', 'vPost');
        Observer.Expect('post g0', 'No.: 13');
        Observer.Expect('post asks positive', 'Yes');
        Observer.Expect('ask row table asked', 'No');
        Observer.Verify();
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
        Observer.Expect('D noCompany', '0');
        Observer.Expect('D tmp', '1');
        Observer.Expect('E noCompany', '0');
        Observer.Expect('E tmp', '1');
        Observer.Expect('F noCompany', '0');
        Observer.Expect('F tmp', '1');
        Observer.Expect('D asks positive', 'Yes');
        Observer.Expect('D E F same ask count', 'Yes');
        Observer.Expect('D asked A row table', 'Yes');
        Observer.Expect('F asked ask row table', 'No');
        Observer.Expect('workdate', '2021-01-13');
        Observer.Expect('ask rows of this session positive', 'Yes');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Expect('asks before the login', 'Yes');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '2');
        Observer.Expect('peekHit', 'Yes');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '1');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('calls', '1');
        Observer.Expect('ro', '2');
        Observer.Expect('companyInfoRead', 'Yes');
        Observer.Expect('phase', '2');
        Observer.Expect('int', '11');
        Observer.Expect('big', '12');
        Observer.Expect('dec', '1.5');
        Observer.Expect('bool', 'Yes');
        Observer.Expect('txt', 'login');
        Observer.Expect('txt20', 'twenty');
        Observer.Expect('cod', 'CODE1');
        Observer.Expect('dat', '2020-01-02');
        Observer.Expect('tim', '12:00:00');
        Observer.Expect('dtm', '2020-01-02T12:00:00Z');
        Observer.Expect('gd', '{00000000-0000-0000-0000-000000000007}');
        Observer.Expect('opt', 'B');
        Observer.Expect('en', 'Two');
        Observer.Expect('dur', '5 seconds');
        Observer.Expect('dict', '1[1,]');
        Observer.Expect('dictT', '1[k,]');
        Observer.Expect('dictC', '1[C1,]');
        Observer.Expect('lst', '1');
        Observer.Expect('lstT', '1');
        Observer.Expect('tmp', '1');
        Observer.Expect('perm', 'Yes|cur=Yes|mine=1');
        Observer.Expect('json', 'Yes');
        Observer.Expect('help', '1');
        Observer.Expect('login rows of this session', '1');
        Observer.Verify();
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
        Observer.Expect('A dict', '0');
        Observer.Expect('A lst', '0');
        Observer.Expect('A tmp', '0');
        Observer.Expect('A int', '0');
        Observer.Expect('A json', 'No');
        Observer.Expect('B dict', '0');
        Observer.Expect('B lst', '0');
        Observer.Expect('B tmp', '0');
        Observer.Expect('B int', '0');
        Observer.Expect('B json', 'No');
        Observer.Expect('C dict', '0');
        Observer.Expect('C lst', '0');
        Observer.Expect('C tmp', '0');
        Observer.Expect('C int', '0');
        Observer.Expect('C json', 'No');
        Observer.Expect('D dict', '0');
        Observer.Expect('D lst', '0');
        Observer.Expect('D tmp', '0');
        Observer.Expect('D int', '0');
        Observer.Expect('D json', 'No');
        Observer.Expect('E dict', '0');
        Observer.Expect('E lst', '0');
        Observer.Expect('E tmp', '0');
        Observer.Expect('E int', '0');
        Observer.Expect('E json', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure T07_SharedRelayLicense()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Shared: Codeunit "ML Shared";
        Lower: Codeunit "ML B Lower";
        Lic: Codeunit "ML C License";
        Ord: Text;
    begin
        // One holder of app A changed by the logins of A, B, C and E; C's relay subscriber inside B's event; C's license Dictionary.
        Kv.Kv(Observer, 'shared ', Shared.Dump(), ',order,');
        Ord := Kv.Get(Shared.Dump(), 'order');
        Observer.Observe('A before B', Format(Kv.Before(Ord, 'A', 'B')));
        Observer.Observe('A before E', Format(Kv.Before(Ord, 'A', 'E')));
        Observer.Observe('B before C relay', Format(Kv.Before(Ord, 'B', 'Crelay')));
        Observer.Observe('C relay before C', Format(Kv.Before(Ord, 'Crelay', 'C')));
        Observer.Observe('entries', Format(Ord.Split(',').Count()));
        Kv.Kv(Observer, 'lower ', Lower.Dump(), '');
        Kv.Kv(Observer, 'license ', Lic.Dump(), ',askCalls,');
        Observer.Observe('license askCalls positive', Format(Kv.Int(Lic.Dump(), 'askCalls') > 0));
        Observer.Expect('shared lic', '1');
        Observer.Expect('shared fills', '1');
        Observer.Expect('shared peeks', '1');
        Observer.Expect('A before B', 'Yes');
        Observer.Expect('A before E', 'Yes');
        Observer.Expect('B before C relay', 'Yes');
        Observer.Expect('C relay before C', 'Yes');
        Observer.Expect('entries', '5');
        Observer.Expect('lower int', '1');
        Observer.Expect('lower dict', '1');
        Observer.Expect('lower lst', '1');
        Observer.Expect('license cache', '1');
        Observer.Expect('license fills', '1');
        Observer.Expect('license askFills', '1');
        Observer.Expect('license loginFills', '0');
        Observer.Expect('license order', 'ask');
        Observer.Expect('license askCalls positive', 'Yes');
        Observer.Verify();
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
        Observer.Expect('pre noCompany', '0');
        Observer.Expect('pre tmp', '1');
        Observer.Expect('pre istore', 'vPre');
        Observer.Expect('pre g0', 'No.: 11');
        Observer.Expect('pre asks positive', 'Yes');
        Observer.Expect('in asks', '1');
        Observer.Expect('in noCompany', '0');
        Observer.Expect('in first', '80861');
        Observer.Expect('in last', '80861');
        Observer.Expect('in actedAt', '80861');
        Observer.Expect('in tables', '1[80861]');
        Observer.Expect('in tmp', '1');
        Observer.Expect('in istore', 'vIn');
        Observer.Expect('in g0', 'No.: 12');
        Observer.Expect('in asked A row table', 'Yes');
        Observer.Expect('post noCompany', '0');
        Observer.Expect('post tmp', '1');
        Observer.Expect('post wdBefore', '2021-01-12');
        Observer.Expect('post istore', 'vPost');
        Observer.Expect('post g0', 'No.: 13');
        Observer.Expect('post asks positive', 'Yes');
        Observer.Expect('ask row table asked', 'No');
        Observer.Verify();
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
        Observer.Expect('D noCompany', '0');
        Observer.Expect('D tmp', '1');
        Observer.Expect('E noCompany', '0');
        Observer.Expect('E tmp', '1');
        Observer.Expect('F noCompany', '0');
        Observer.Expect('F tmp', '1');
        Observer.Expect('D asks positive', 'Yes');
        Observer.Expect('D E F same ask count', 'Yes');
        Observer.Expect('D asked A row table', 'Yes');
        Observer.Expect('F asked ask row table', 'No');
        Observer.Expect('workdate', '2021-01-13');
        Observer.Expect('ask rows of this session positive', 'Yes');
        Observer.Verify();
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
        Observer.Expect('first insert|text', 'ML F ask failed for ML F Boom');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks added by the first insert', '1');
        Observer.Expect('second insert', 'no error');
        Observer.Expect('asks added by both inserts', '1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;
}

// The only codeunit that changes state; NonRestrictive and the highest id, so it runs after the read codeunits on both routes.
// T1 ends with its two ML Fresh rows in place (no DeleteAll), so T2's 'fresh rows' is the cell for what RequiredTestIsolation = Function
// does between two tests of this codeunit on the web-service runner: BC 28.5 and 29.0 kept both rows (27.5: see the PR). A kept local database
// therefore fails T1's first insert on a second run; every CI job and every observe leg starts from a fresh database.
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
        Observer.Observe('fresh rows at the end of the test', Format(Fresh.Count()));
        Observer.Observe('D asks added by all writes', Format(Kv.Int(DA.Dump(), 'asks') - D0));
        HA.Touch();
        HB.Touch();
        HC.Touch();
        HD.Touch();
        HE.Touch();
        Kv.Kv(Observer, 'A ', HA.Dump(), ',calls,ro,phase,preAsksSeen,big,dec,bool,txt,txt20,cod,dat,tim,dtm,gd,opt,en,dur,dictT,dictC,lstT,perm,json,');
        Kv.Kv(Observer, 'E ', HE.Dump(), ',calls,ro,companyInfoRead,phase,preAsksSeen,big,dec,bool,txt,txt20,cod,dat,tim,dtm,gd,opt,en,dur,dictT,dictC,lstT,perm,json,');
        Observer.Expect('fresh asked before', 'No');
        Observer.Expect('D asks added by the first insert', '1');
        Observer.Expect('license asks added by the first insert', '1');
        Observer.Expect('post asks added by the first insert', '1');
        Observer.Expect('fresh asked after', 'Yes');
        Observer.Expect('fresh rows at the end of the test', '2');
        Observer.Expect('D asks added by all writes', '1');
        Observer.Expect('A int', '111');
        Observer.Expect('A dict', '2[1,1011,]');
        Observer.Expect('A lst', '2');
        Observer.Expect('A tmp', '2');
        Observer.Expect('A help', '2');
        Observer.Expect('E int', '111');
        Observer.Expect('E dict', '2[1,1011,]');
        Observer.Expect('E lst', '2');
        Observer.Expect('E tmp', '2');
        Observer.Expect('E help', '2');
        Observer.Verify();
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
        Kv.Kv(Observer, 'E ', HE.Dump(), ',calls,ro,companyInfoRead,phase,preAsksSeen,big,dec,bool,txt,txt20,cod,dat,tim,dtm,gd,opt,en,dur,dictT,dictC,lstT,perm,json,');
        Observer.Observe('fresh rows', Format(Fresh.Count()));
        Observer.Expect('A int', '111');
        Observer.Expect('A dict', '2[1,1011,]');
        Observer.Expect('A lst', '2');
        Observer.Expect('A tmp', '2');
        Observer.Expect('A help', '2');
        Observer.Expect('E int', '111');
        Observer.Expect('E dict', '2[1,1011,]');
        Observer.Expect('E lst', '2');
        Observer.Expect('E tmp', '2');
        Observer.Expect('E help', '2');
        Observer.Expect('fresh rows', '2');
        Observer.Verify();
    end;
}
