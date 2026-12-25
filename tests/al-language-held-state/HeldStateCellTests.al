// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner PR 11666, the login held across test codeunits): what later test codeunits read after the one login of a session.
// Harness: as HeldStateTests.al. BC 28+ legs run 89611 to 89615 through the TestRunnerHub in one session, then 89616 to 89620
//   through runner 130450 in one other session, each leg in object id order. The order matters.
// Measured on BC 28.5 (standalone app on a local BC on Linux, 2026-12-25):
//   - BC asks for the database triggers of a table once per session, also across test codeunits of every isolation.
//   - Runner 130450 rolls back what a codeunit's OnRun wrote when the codeunit ends, with or without Commit(): inserts, a modify, a
//     delete, a rename, isolated storage and a new number sequence. The next value taken from an existing number sequence and the
//     SingleInstance globals stay.
//   - Rows that a Disabled hub codeunit renamed, deleted and inserted again, or modified are read as changed by later hub codeunits.
//   - The login runs once per session: the time and GUID it kept in a SingleInstance codeunit are those of its one row.
//   - From runner 130450, the hub session is not active and StopSession of its id returns false without an error.
//   - An unfiltered read of the Session table lists only the session's own row, in the hub session and under runner 130450.
// Not asserted: the rows of Active Session in the hub session (it listed one more session of the Web Service client type).
// Object ids 89610-89620.
// BC versions: 27.5, 28.5, 29.0

#if BC28PLUS
codeunit 89610 "HLS Cell Probe"
{
    procedure Rows(TableId: Integer) Result: Text
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableId);
        if RecRef.FindSet() then
            repeat
                Result += Format(RecRef.Field(1).Value, 0, 9) + '=' + Format(RecRef.Field(2).Value, 0, 9) + ';';
            until RecRef.Next() = 0;
    end;

    procedure HubId(): Integer
    var
        Hub: Record "HLS Cell Hub";
    begin
        if Hub.Get(1) then
            exit(Hub."Session No.");
    end;

    procedure RecordHubSession()
    var
        Hub: Record "HLS Cell Hub";
    begin
        Hub."Entry No." := 1;
        Hub."Session No." := SessionId();
        if not Hub.Insert() then
            Hub.Modify();
    end;

    procedure ObserveState(var Observer: Codeunit "Probe Observer")
    var
        Seen: Record "HLS Cell Seen";
        State: Codeunit "HLS Cell State";
        Store: Codeunit "HLS Cell Store";
    begin
        Observer.Observe('logins of the session', Format(State.GetLogins(), 0, 9));
        if Seen.Get(SessionId(), 'STAMP') then;
        Observer.Observe('single instance stamp equals the login row', Format(State.GetStamp() = Seen.Value, 0, 9));
        Observer.Observe('rows', Rows(Database::"HLS Cell Row"));
        Observer.Observe('emptied', Rows(Database::"HLS Cell Emptied"));
        Observer.Observe('other', Rows(Database::"HLS Cell Other"));
        Observer.Observe('counter', Format(State.GetCounter(), 0, 9));
        Observer.Observe('isolated A', Store.Get('HLSCA'));
        Observer.Observe('isolated B', Store.Get('HLSCB'));
        Observer.Observe('isolated C', Store.Get('HLSCC'));
        Observer.Observe('sequence current', Format(NumberSequence.Current('HLSCELLSEQ'), 0, 9));
        Observer.Observe('new sequence exists', Format(NumberSequence.Exists('HLSCELLNEW'), 0, 9));
    end;

    procedure ObserveAsks(var Observer: Codeunit "Probe Observer")
    var
        State: Codeunit "HLS Cell State";
    begin
        Observer.Observe('asks for the table the login wrote', Format(State.GetAsks(Database::"HLS Cell Asked"), 0, 9));
        Observer.Observe('asks for the table the login did not write', Format(State.GetAsks(Database::"HLS Cell Late"), 0, 9));
    end;

    procedure WriteAsked(No: Integer)
    var
        Asked: Record "HLS Cell Asked";
        Late: Record "HLS Cell Late";
    begin
        Asked."No." := No;
        Asked.Insert(true);
        Late."No." := No;
        Late.Insert(true);
    end;

    // Only what does not depend on what else runs on the server: the session's own row and the hub session's.
    procedure ObserveSessions(var Observer: Codeunit "Probe Observer")
    var
        Active: Record "Active Session";
    begin
        Observer.Observe('own session is the hub session', Format(HubId() = SessionId(), 0, 9));
        Active.SetRange("Session ID", SessionId());
        Observer.Observe('active sessions, own rows', Format(Active.Count(), 0, 9));
        Active.SetRange("Session ID", HubId());
        Observer.Observe('active sessions of the hub id', Format(Active.Count(), 0, 9));
    end;

    procedure ObserveSessionTable(var Observer: Codeunit "Probe Observer")
    var
        SessionRow: Record Session;
        Total: Integer;
        Mine: Integer;
    begin
        if SessionRow.FindSet() then
            repeat
                Total += 1;
                if SessionRow."Connection ID" = SessionId() then
                    Mine += 1;
            until SessionRow.Next() = 0;
        Observer.Observe('session table rows', Format(Total, 0, 9));
        Observer.Observe('session table own connection rows', Format(Mine, 0, 9));
        if SessionRow.FindFirst() then;
        Observer.Observe('session table first row is mine', Format(SessionRow."My Session", 0, 9));
    end;

    procedure ObserveStop(var Observer: Codeunit "Probe Observer"; Id: Integer; What: Text)
    var
        Result: Boolean;
    begin
        ClearLastError();
        Observer.Observe(What + ' active before', Format(IsSessionActive(Id), 0, 9));
        Result := StopSession(Id);
        Observer.Observe(What + ' stop returns', Format(Result, 0, 9));
        Observer.Observe(What + ' last error', GetLastErrorText());
        Observer.Observe(What + ' active after', Format(IsSessionActive(Id), 0, 9));
    end;
}

codeunit 89611 "HLS Cell Hub Anchor"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    [Test]
    procedure HLSC_Anchor_AsksAtStart()
    begin
        Probe.RecordHubSession();
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '0');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Anchor_State()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '1=10;2=20;3=30;4=40;5=50;');
        Observer.Expect('emptied', '1=10;2=20;');
        Observer.Expect('other', '');
        Observer.Expect('counter', '0');
        Observer.Expect('isolated A', 'login');
        Observer.Expect('isolated B', 'login');
        Observer.Expect('isolated C', '');
        Observer.Expect('sequence current', '100');
        Observer.Expect('new sequence exists', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Anchor_Asks()
    begin
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '0');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Anchor_AskWrite()
    begin
        Probe.WriteAsked(2);
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Anchor_SessionTable()
    begin
        Probe.ObserveSessionTable(Observer);
        Observer.Expect('session table rows', '1');
        Observer.Expect('session table own connection rows', '1');
        Observer.Expect('session table first row is mine', 'true');
        Observer.Verify();
    end;
}

codeunit 89612 "HLS Cell Hub Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    [Test]
    procedure HLSC_Writer_ChangeRows()
    var
        Row: Record "HLS Cell Row";
        Emptied: Record "HLS Cell Emptied";
    begin
        Row.Get(1);
        Row.Rename(11);
        Row.Get(2);
        Row.Delete();
        Row."No." := 2;
        Row.Val := 222;
        Row.Insert();
        Row.Get(3);
        Row.Val := 333;
        Row.Modify();
        Emptied.DeleteAll();
        Emptied."No." := 1;
        Emptied.Val := 1001;
        Emptied.Insert();
        Emptied."No." := 2;
        Emptied.Val := 1002;
        Emptied.Insert();
        Commit();
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '2=222;3=333;4=40;5=50;11=10;');
        Observer.Expect('emptied', '1=1001;2=1002;');
        Observer.Expect('other', '');
        Observer.Expect('counter', '0');
        Observer.Expect('isolated A', 'login');
        Observer.Expect('isolated B', 'login');
        Observer.Expect('isolated C', '');
        Observer.Expect('sequence current', '100');
        Observer.Expect('new sequence exists', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Writer_AskWrite()
    begin
        Probe.WriteAsked(3);
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;
}

codeunit 89613 "HLS Cell Hub Read Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    [Test]
    procedure HLSC_Disabled_State()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '2=222;3=333;4=40;5=50;11=10;');
        Observer.Expect('emptied', '1=1001;2=1002;');
        Observer.Expect('other', '');
        Observer.Expect('counter', '0');
        Observer.Expect('isolated A', 'login');
        Observer.Expect('isolated B', 'login');
        Observer.Expect('isolated C', '');
        Observer.Expect('sequence current', '100');
        Observer.Expect('new sequence exists', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Disabled_Asks()
    begin
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Disabled_AskWrite()
    begin
        Probe.WriteAsked(4);
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;
}

codeunit 89614 "HLS Cell Hub Read Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    [Test]
    procedure HLSC_Codeunit_State()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '2=222;3=333;4=40;5=50;11=10;');
        Observer.Expect('emptied', '1=1001;2=1002;');
        Observer.Expect('other', '');
        Observer.Expect('counter', '0');
        Observer.Expect('isolated A', 'login');
        Observer.Expect('isolated B', 'login');
        Observer.Expect('isolated C', '');
        Observer.Expect('sequence current', '100');
        Observer.Expect('new sequence exists', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Codeunit_Asks()
    begin
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Codeunit_AskWrite()
    begin
        Probe.WriteAsked(5);
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;
}

codeunit 89615 "HLS Cell Hub Read Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    [Test]
    procedure HLSC_Function_State()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '2=222;3=333;4=40;5=50;11=10;');
        Observer.Expect('emptied', '1=1001;2=1002;');
        Observer.Expect('other', '');
        Observer.Expect('counter', '0');
        Observer.Expect('isolated A', 'login');
        Observer.Expect('isolated B', 'login');
        Observer.Expect('isolated C', '');
        Observer.Expect('sequence current', '100');
        Observer.Expect('new sequence exists', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Function_Asks()
    begin
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Function_AskWrite()
    begin
        Probe.WriteAsked(6);
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_Function_Stop()
    begin
        Probe.ObserveStop(Observer, 999999, 'unknown id');
        Observer.Expect('unknown id active before', 'false');
        Observer.Expect('unknown id stop returns', 'false');
        Observer.Expect('unknown id last error', '');
        Observer.Expect('unknown id active after', 'false');
        Observer.Verify();
    end;
}

codeunit 89616 "HLS Cell Run First"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    [Test]
    procedure HLSC_RunFirst_State()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '1=10;2=20;3=30;4=40;5=50;');
        Observer.Expect('emptied', '1=10;2=20;');
        Observer.Expect('other', '');
        Observer.Expect('counter', '0');
        Observer.Expect('isolated A', 'login');
        Observer.Expect('isolated B', 'login');
        Observer.Expect('isolated C', '');
        Observer.Expect('sequence current', '100');
        Observer.Expect('new sequence exists', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunFirst_Asks()
    begin
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '0');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunFirst_Sessions()
    begin
        Probe.ObserveSessions(Observer);
        Observer.Expect('own session is the hub session', 'false');
        Observer.Expect('active sessions, own rows', '1');
        Observer.Expect('active sessions of the hub id', '0');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunFirst_AskWrite()
    begin
        Probe.WriteAsked(7);
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunFirst_Stop()
    begin
        Probe.ObserveStop(Observer, Probe.HubId(), 'hub id');
        Probe.ObserveStop(Observer, 999999, 'unknown id');
        Observer.Expect('hub id active before', 'false');
        Observer.Expect('hub id stop returns', 'false');
        Observer.Expect('hub id last error', '');
        Observer.Expect('hub id active after', 'false');
        Observer.Expect('unknown id active before', 'false');
        Observer.Expect('unknown id stop returns', 'false');
        Observer.Expect('unknown id last error', '');
        Observer.Expect('unknown id active after', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunFirst_SessionTable()
    begin
        Probe.ObserveSessionTable(Observer);
        Observer.Expect('session table rows', '1');
        Observer.Expect('session table own connection rows', '1');
        Observer.Expect('session table first row is mine', 'true');
        Observer.Verify();
    end;
}

codeunit 89617 "HLS Cell Run Writer"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    trigger OnRun()
    var
        Row: Record "HLS Cell Row";
        Other: Record "HLS Cell Other";
        State: Codeunit "HLS Cell State";
        Store: Codeunit "HLS Cell Store";
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        Row.Get(3);
        Row.Val := 999;
        Row.Modify();
        Row.Get(4);
        Row.Delete();
        Row.Get(5);
        Row.Rename(55);
        Row."No." := 101;
        Row.Val := 1;
        Row.Insert();
        Row."No." := 102;
        Row.Insert();
        Other."No." := 1;
        Other.Val := 1;
        Other.Insert();
        Store.Set('HLSCA', 'onrun');
        Other."No." := 2;
        Other.Val := 2;
        Other.Insert();
        State.AddCount();
        Store.Remove('HLSCB');
        Store.Set('HLSCC', 'onrun');
        if NumberSequence.Next('HLSCELLSEQ') = 0 then;
        if not NumberSequence.Exists('HLSCELLNEW') then
            NumberSequence.Insert('HLSCELLNEW');
    end;

    [Test]
    procedure HLSC_RunWriter_State()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '1=10;2=20;3=999;55=50;101=1;102=1;');
        Observer.Expect('emptied', '1=10;2=20;');
        Observer.Expect('other', '1=1;2=2;');
        Observer.Expect('counter', '1');
        Observer.Expect('isolated A', 'onrun');
        Observer.Expect('isolated B', '');
        Observer.Expect('isolated C', 'onrun');
        Observer.Expect('sequence current', '101');
        Observer.Expect('new sequence exists', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunWriter_Asks()
    begin
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunWriter_AskWrite()
    begin
        Probe.WriteAsked(8);
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;
}

codeunit 89618 "HLS Cell Run Reader"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    [Test]
    procedure HLSC_RunReader_State()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '1=10;2=20;3=30;4=40;5=50;');
        Observer.Expect('emptied', '1=10;2=20;');
        Observer.Expect('other', '');
        Observer.Expect('counter', '1');
        Observer.Expect('isolated A', 'login');
        Observer.Expect('isolated B', 'login');
        Observer.Expect('isolated C', '');
        Observer.Expect('sequence current', '101');
        Observer.Expect('new sequence exists', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunReader_Asks()
    begin
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunReader_AskWrite()
    begin
        Probe.WriteAsked(9);
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;
}

codeunit 89619 "HLS Cell Run Writer Commit"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    trigger OnRun()
    var
        Row: Record "HLS Cell Row";
        Other: Record "HLS Cell Other";
        State: Codeunit "HLS Cell State";
        Store: Codeunit "HLS Cell Store";
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        Row.Get(3);
        Row.Val := 999;
        Row.Modify();
        Row.Get(4);
        Row.Delete();
        Row.Get(5);
        Row.Rename(55);
        Row."No." := 101;
        Row.Val := 1;
        Row.Insert();
        Row."No." := 102;
        Row.Insert();
        Other."No." := 1;
        Other.Val := 1;
        Other.Insert();
        Store.Set('HLSCA', 'onrun');
        Commit();
        Other."No." := 2;
        Other.Val := 2;
        Other.Insert();
        State.AddCount();
        Store.Remove('HLSCB');
        Store.Set('HLSCC', 'onrun');
        if NumberSequence.Next('HLSCELLSEQ') = 0 then;
        if not NumberSequence.Exists('HLSCELLNEW') then
            NumberSequence.Insert('HLSCELLNEW');
    end;

    [Test]
    procedure HLSC_RunCommit_State()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '1=10;2=20;3=999;55=50;101=1;102=1;');
        Observer.Expect('emptied', '1=10;2=20;');
        Observer.Expect('other', '1=1;2=2;');
        Observer.Expect('counter', '2');
        Observer.Expect('isolated A', 'onrun');
        Observer.Expect('isolated B', '');
        Observer.Expect('isolated C', 'onrun');
        Observer.Expect('sequence current', '102');
        Observer.Expect('new sequence exists', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunCommit_Asks()
    begin
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;
}

codeunit 89620 "HLS Cell Run Reader Two"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Cell Probe";

    [Test]
    procedure HLSC_RunReaderTwo_State()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance stamp equals the login row', 'true');
        Observer.Expect('rows', '1=10;2=20;3=30;4=40;5=50;');
        Observer.Expect('emptied', '1=10;2=20;');
        Observer.Expect('other', '');
        Observer.Expect('counter', '2');
        Observer.Expect('isolated A', 'login');
        Observer.Expect('isolated B', 'login');
        Observer.Expect('isolated C', '');
        Observer.Expect('sequence current', '102');
        Observer.Expect('new sequence exists', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunReaderTwo_Asks()
    begin
        Probe.ObserveAsks(Observer);
        Observer.Expect('asks for the table the login wrote', '1');
        Observer.Expect('asks for the table the login did not write', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunReaderTwo_Sessions()
    begin
        Probe.ObserveSessions(Observer);
        Observer.Expect('own session is the hub session', 'false');
        Observer.Expect('active sessions, own rows', '1');
        Observer.Expect('active sessions of the hub id', '0');
        Observer.Verify();
    end;

    [Test]
    procedure HLSC_RunReaderTwo_Stop()
    begin
        Probe.ObserveStop(Observer, Probe.HubId(), 'hub id');
        Observer.Expect('hub id active before', 'false');
        Observer.Expect('hub id stop returns', 'false');
        Observer.Expect('hub id last error', '');
        Observer.Expect('hub id active after', 'false');
        Observer.Verify();
    end;
}
#endif
