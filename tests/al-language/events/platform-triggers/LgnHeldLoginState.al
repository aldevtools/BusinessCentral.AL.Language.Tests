// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner PR on the login held across test codeunits): which state of the session's one login later test codeunits see.
//   Complements LgnHeldLoginAfterChange.al (rows and setups on the hub) and LgnRunnerSessions.al (the session of runner 130450).
// Harness: as LgnDisabledLoginWrites.al. BC 28+ legs run 85650 to 85654 through the TestRunnerHub in one session, and 85655 and 85656
//   (TestPermissions = NonRestrictive) through runner 130450 in one other session; the test codeunits exist only on BC 28+.
// Fixture: this file's login subscriber ("System Initialization".OnAfterLogin, Web session only) sets a SingleInstance global, binds a
//   manual subscriber, draws from a number sequence, writes IsolatedStorage, fills two tables and inserts into "LHS Asked". What it
//   sets carries the number of rows in "LHS Source": 0 for the hub's login, 1 for a login after the changer.
// Cells: 85650 anchor; 85651 Disabled changer (inserts into "LHS Source", modifies a row of each login table, commits); 85652, 85653,
//   85654 read under Disabled, Codeunit and Function isolation; 85655 and 85656 read in the session of runner 130450.
// Measured on BC 28.5 (standalone app on a local BC on Linux, 2026-12-25):
//   - Hub: one login, and every later codeunit sees what it set under all three isolations, in both tests of a codeunit.
//   - Runner 130450: one login for both codeunits, on the rows the changer committed. It fills the emptied table again and leaves the
//     table it fills only once as the changer left it.
//   - The setup is asked once in each session, by its login. 85655 then makes a new ask answer "no"; no later insert asks, in 85655 or
//     in 85656, and the trigger runs.
// Not measured here, because a login that sets them would change every test of this app: WorkDate (see tests/al-language-login-session),
//   the language and the application area.
// BC 27.5: not measured. The test codeunits exist only on BC 28+; the CI 27 legs have no TestRunnerHub.
// Object ids 85640-85656.
// BC versions: 27.5, 28.5, 29.0

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85640 "LHS Mark"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Value; Integer) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85641 "LHS Fill"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85642 "LHS Keep"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85643 "LHS Asked"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85644 "LHS Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: the login subscriber of this file, Web session only. What it sets names the rows of "LHS Source" it found, so a second
// login after the changer would show.
codeunit 85645 "LHS Login Subs"
{
    local procedure FillTable(TableNo: Integer; Again: Boolean)
    var
        RecRef: RecordRef;
        i: Integer;
    begin
        RecRef.Open(TableNo);
        if Again then
            RecRef.DeleteAll()
        else
            if not RecRef.IsEmpty() then
                exit;
        for i := 1 to 2 do begin
            RecRef.Init();
            RecRef.Field(1).Value := i;
            RecRef.Field(2).Value := 'login-r' + Format(i);
            RecRef.Insert();
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        Asked: Record "LHS Asked";
        Source: Record "LHS Source";
        State: Codeunit "LHS State";
        V: Integer;
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        V := Source.Count();
        State.Add('LOGIN');
        State.SetTag('tag-' + Format(V));
        State.BindManual('bound-' + Format(V));
        FillTable(Database::"LHS Fill", true);
        FillTable(Database::"LHS Keep", false);
        if not NumberSequence.Exists('LHSSeq') then
            NumberSequence.Insert('LHSSeq', 100);
        if NumberSequence.Next('LHSSeq') = 0 then;
        IsolatedStorage.Set('LHS', 'stored-' + Format(V), DataScope::Module);
        Asked.Val := 'login';
        Asked.Insert(true);
    end;
}

// singleinstance-shared-on-purpose: the subject is what a session keeps of its one login. Only this file writes it, and the setup
// subscriber below answers for this file's table only.
codeunit 85646 "LHS State"
{
    SingleInstance = true;

    var
        Manual: Codeunit "LHS Manual";
        Counts: Dictionary of [Text, Integer];
        Tag: Text;
        Off: Boolean;

    procedure Add(Name: Text)
    begin
        Counts.Set(Name, Get(Name) + 1);
    end;

    procedure Get(Name: Text): Integer
    var
        Result: Integer;
    begin
        if Counts.Get(Name, Result) then
            exit(Result);
        exit(0);
    end;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    procedure GetTag(): Text
    begin
        exit(Tag);
    end;

    procedure SetOff()
    begin
        Off := true;
    end;

    procedure IsOff(): Boolean
    begin
        exit(Off);
    end;

    procedure BindManual(NewTag: Text)
    begin
        Manual.SetTag(NewTag);
        BindSubscription(Manual);
    end;
}

// local object: the manual subscriber the login binds; it answers this file's event only.
codeunit 85647 "LHS Manual"
{
    EventSubscriberInstance = Manual;

    var
        Tag: Text;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LHS Probe", 'OnTell', '', false, false)]
    local procedure Tell(var Answers: Text)
    begin
        Answers += Tag + ';';
    end;
}

// local object: answers the setup ask for "LHS Asked" only and counts the asks and the trigger runs.
codeunit 85648 "LHS Setup Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        State: Codeunit "LHS State";
    begin
        if TableId <> Database::"LHS Asked" then
            exit;
        State.Add('ASK');
        OnDatabaseInsert := not State.IsOff();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure Ran(RecRef: RecordRef)
    var
        State: Codeunit "LHS State";
    begin
        if RecRef.Number() = Database::"LHS Asked" then
            State.Add('RAN');
    end;
}

// The reads the test codeunits of this file share.
codeunit 85649 "LHS Probe"
{
    [IntegrationEvent(false, false)]
    local procedure OnTell(var Answers: Text)
    begin
    end;

    procedure Put(MarkKey: Code[30]; NewValue: Integer)
    var
        Mark: Record "LHS Mark";
    begin
        if Mark.Get(MarkKey) then
            Mark.Delete();
        Mark."Key" := MarkKey;
        Mark.Value := NewValue;
        Mark.Insert();
    end;

    procedure Get(MarkKey: Code[30]): Integer
    var
        Mark: Record "LHS Mark";
    begin
        if Mark.Get(MarkKey) then
            exit(Mark.Value);
        exit(-1);
    end;

    local procedure Digest(TableNo: Integer): Text
    var
        RecRef: RecordRef;
        Result: Text;
    begin
        RecRef.Open(TableNo);
        Result := Format(RecRef.Count()) + ':';
        if RecRef.FindSet() then
            repeat
                Result += Format(RecRef.Field(1).Value) + '=' + Format(RecRef.Field(2).Value) + ';';
            until RecRef.Next() = 0;
        exit(Result);
    end;

    procedure ObserveState(var Observer: Codeunit "Probe Observer")
    var
        State: Codeunit "LHS State";
        Answers: Text;
        Stored: Text;
    begin
        Observer.Observe('same session as the anchor', Format(SessionId() = Get('SESSION')));
        Observer.Observe('logins of the session', Format(State.Get('LOGIN')));
        Observer.Observe('single instance', State.GetTag());
        OnTell(Answers);
        Observer.Observe('bound subscribers', Answers);
        Observer.Observe('a login drew from the sequence since the anchor', Format(NumberSequence.Current('LHSSeq') > Get('SEQUENCE')));
        Observer.Observe('sequence still at the anchor value', Format(NumberSequence.Current('LHSSeq') = Get('SEQUENCE')));
        if IsolatedStorage.Get('LHS', DataScope::Module, Stored) then;
        Observer.Observe('isolated storage', Stored);
        Observer.Observe('table every login fills', Digest(Database::"LHS Fill"));
        Observer.Observe('table a login fills once', Digest(Database::"LHS Keep"));
    end;

    procedure ObserveInsert(var Observer: Codeunit "Probe Observer")
    var
        Asked: Record "LHS Asked";
        State: Codeunit "LHS State";
        Asks: Integer;
        Runs: Integer;
    begin
        Asks := State.Get('ASK');
        Runs := State.Get('RAN');
        Observer.Observe('a new ask would answer no', Format(State.IsOff()));
        Observer.Observe('asks before the insert', Format(Asks));
        Asked.Insert(true);
        Observer.Observe('asks added by the insert', Format(State.Get('ASK') - Asks));
        Observer.Observe('trigger runs added by the insert', Format(State.Get('RAN') - Runs));
    end;
}

#if BC28PLUS
codeunit 85650 "LHS Anchor"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure LHS_Anchor_State()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.Put('SESSION', SessionId());
        Probe.Put('SEQUENCE', NumberSequence.Current('LHSSeq'));
        Commit();
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-0');
        Observer.Expect('bound subscribers', 'bound-0;');
        Observer.Expect('a login drew from the sequence since the anchor', 'No');
        Observer.Expect('sequence still at the anchor value', 'Yes');
        Observer.Expect('isolated storage', 'stored-0');
        Observer.Expect('table every login fills', '2:1=login-r1;2=login-r2;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=login-r2;');
        Observer.Verify();
    end;

    [Test]
    procedure LHS_Anchor_Insert()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveInsert(Observer);
        Observer.Expect('a new ask would answer no', 'No');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '1');
        Observer.Verify();
    end;
}

codeunit 85651 "LHS Changer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure LHS_Change_State()
    var
        Fill: Record "LHS Fill";
        Keep: Record "LHS Keep";
        Source: Record "LHS Source";
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Source."No." := 1;
        Source.Insert();
        Fill.Get(2);
        Fill.Val := 'changed';
        Fill.Modify();
        Keep.Get(2);
        Keep.Val := 'changed';
        Keep.Modify();
        Commit();
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-0');
        Observer.Expect('bound subscribers', 'bound-0;');
        Observer.Expect('a login drew from the sequence since the anchor', 'No');
        Observer.Expect('sequence still at the anchor value', 'Yes');
        Observer.Expect('isolated storage', 'stored-0');
        Observer.Expect('table every login fills', '2:1=login-r1;2=changed;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=changed;');
        Observer.Verify();
    end;
}

codeunit 85652 "LHS Read Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure LHS_Disabled_State()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-0');
        Observer.Expect('bound subscribers', 'bound-0;');
        Observer.Expect('a login drew from the sequence since the anchor', 'No');
        Observer.Expect('sequence still at the anchor value', 'Yes');
        Observer.Expect('isolated storage', 'stored-0');
        Observer.Expect('table every login fills', '2:1=login-r1;2=changed;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=changed;');
        Observer.Verify();
    end;

    [Test]
    procedure LHS_Disabled_NextTest()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-0');
        Observer.Expect('bound subscribers', 'bound-0;');
        Observer.Expect('a login drew from the sequence since the anchor', 'No');
        Observer.Expect('sequence still at the anchor value', 'Yes');
        Observer.Expect('isolated storage', 'stored-0');
        Observer.Expect('table every login fills', '2:1=login-r1;2=changed;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=changed;');
        Observer.Verify();
    end;
}

codeunit 85653 "LHS Read Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    [Test]
    procedure LHS_Codeunit_State()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-0');
        Observer.Expect('bound subscribers', 'bound-0;');
        Observer.Expect('a login drew from the sequence since the anchor', 'No');
        Observer.Expect('sequence still at the anchor value', 'Yes');
        Observer.Expect('isolated storage', 'stored-0');
        Observer.Expect('table every login fills', '2:1=login-r1;2=changed;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=changed;');
        Observer.Verify();
    end;

    [Test]
    procedure LHS_Codeunit_NextTest()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-0');
        Observer.Expect('bound subscribers', 'bound-0;');
        Observer.Expect('a login drew from the sequence since the anchor', 'No');
        Observer.Expect('sequence still at the anchor value', 'Yes');
        Observer.Expect('isolated storage', 'stored-0');
        Observer.Expect('table every login fills', '2:1=login-r1;2=changed;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=changed;');
        Observer.Verify();
    end;
}

codeunit 85654 "LHS Read Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure LHS_Function_State()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-0');
        Observer.Expect('bound subscribers', 'bound-0;');
        Observer.Expect('a login drew from the sequence since the anchor', 'No');
        Observer.Expect('sequence still at the anchor value', 'Yes');
        Observer.Expect('isolated storage', 'stored-0');
        Observer.Expect('table every login fills', '2:1=login-r1;2=changed;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=changed;');
        Observer.Verify();
    end;

    [Test]
    procedure LHS_Function_NextTest()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-0');
        Observer.Expect('bound subscribers', 'bound-0;');
        Observer.Expect('a login drew from the sequence since the anchor', 'No');
        Observer.Expect('sequence still at the anchor value', 'Yes');
        Observer.Expect('isolated storage', 'stored-0');
        Observer.Expect('table every login fills', '2:1=login-r1;2=changed;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=changed;');
        Observer.Verify();
    end;
}

// Runner 130450 on BC 28+ (TestPermissions other than Disabled): its own session, with a login of its own on the committed rows.
codeunit 85655 "LHS Runner A"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    [Test]
    procedure LHS_RunnerA_State()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'No');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-1');
        Observer.Expect('bound subscribers', 'bound-1;');
        Observer.Expect('a login drew from the sequence since the anchor', 'Yes');
        Observer.Expect('sequence still at the anchor value', 'No');
        Observer.Expect('isolated storage', 'stored-1');
        Observer.Expect('table every login fills', '2:1=login-r1;2=login-r2;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=changed;');
        Observer.Verify();
    end;

    [Test]
    procedure LHS_RunnerA_Insert()
    var
        State: Codeunit "LHS State";
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        State.SetOff();
        Probe.ObserveInsert(Observer);
        Observer.Expect('a new ask would answer no', 'Yes');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '1');
        Observer.Verify();
    end;
}

codeunit 85656 "LHS Runner B"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    [Test]
    procedure LHS_RunnerB_State()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('same session as the anchor', 'No');
        Observer.Expect('logins of the session', '1');
        Observer.Expect('single instance', 'tag-1');
        Observer.Expect('bound subscribers', 'bound-1;');
        Observer.Expect('a login drew from the sequence since the anchor', 'Yes');
        Observer.Expect('sequence still at the anchor value', 'No');
        Observer.Expect('isolated storage', 'stored-1');
        Observer.Expect('table every login fills', '2:1=login-r1;2=login-r2;');
        Observer.Expect('table a login fills once', '2:1=login-r1;2=changed;');
        Observer.Verify();
    end;

    [Test]
    procedure LHS_RunnerB_Insert()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LHS Probe";
    begin
        Probe.ObserveInsert(Observer);
        Observer.Expect('a new ask would answer no', 'Yes');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '1');
        Observer.Verify();
    end;
}
#endif
