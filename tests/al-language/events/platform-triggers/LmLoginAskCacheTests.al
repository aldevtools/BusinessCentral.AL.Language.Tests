// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/LmXaLoginAskCaches.al (tables 98540-98542, codeunits
//   98543-98549, 98551-98557); codeunits 75898-75903 of this app (below). The reader 75901 also serves the OnPrem test app
//   (tests/al-language-onprem/events/platform-triggers/LmLoginAskCacheInstallTests.al) and the Tests-TestLibraries test app
//   (tests/al-language-testlibraries/test-framework/login-caches/LmLoginAskCacheTlTests.al).
// Probe (al-runner 9028, partner login caches): SingleInstance codeunits that a "Global Triggers".GetDatabaseTableTriggerSetup
//   subscriber changes while the session's login subscribers write, and what the tests read afterwards.
// BC versions: 27 - 29

// singleinstance-shared-on-purpose: both test codeunits of this file read the login's count; what the second one reads is the probe.
codeunit 75898 "LT LA Own Ask Count"
{
    SingleInstance = true;

    var
        Asks: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LT LA XA T1" then
            Asks += 1;
    end;

    procedure Get(): Integer
    begin
        exit(Asks);
    end;
}

// E3: a setup ask subscriber of this app that changes a SingleInstance codeunit of XApp A.
codeunit 75899 "LT LA Main Foreign Ask"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Foreign: Codeunit "LT LA XA Foreign Cache";
        Notes: Codeunit "LT LA XA Notes";
    begin
        if TableId <> Database::"LT LA XA T1" then
            exit;
        Notes.Add('main-setup-T1');
        Foreign.Bump();
    end;
}

// D3: a login subscriber of this app that adds 10 to a cache of XApp A that its own ask subscriber also changes.
codeunit 75900 "LT LA Main Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Bumped: Codeunit "LT LA XA Bumped Cache";
        Notes: Codeunit "LT LA XA Notes";
    begin
        Notes.Add('main-login');
        Bumped.Add10();
    end;
}

// Reads every cache of the probe into the observer; also used by the OnPrem and Tests-TestLibraries test apps.
codeunit 75901 "LT LA Reader"
{
    procedure ObserveCaches(var Observer: Codeunit "Probe Observer"; OwnAsks: Integer)
    var
        AskCache: Codeunit "LT LA XA Ask Cache";
        SideCache: Codeunit "LT LA XA Side Cache";
        GtmCache: Codeunit "LT LA XA GTM Cache";
        Later: Codeunit "LT LA XA Later Cache";
        Bumped: Codeunit "LT LA XA Bumped Cache";
        Mixed: Codeunit "LT LA XA Mixed Cache";
        EventCache: Codeunit "LT LA XA Event Cache";
        Foreign: Codeunit "LT LA XA Foreign Cache";
        Nested: Codeunit "LT LA XA Nested Cache";
    begin
        Observer.Observe('ask last', AskCache.GetLastAsk());
        Observer.Observe('ask asked', Format(AskCache.GetAsked()));
        Observer.Observe('ask count', Format(AskCache.GetAskCount()));
        Observer.Observe('ask seen count', Format(AskCache.GetSeenCount()));
        Observer.Observe('ask seen', AskCache.GetSeen());
        Observer.Observe('ask buf', AskCache.GetBuf());
        Observer.Observe('ask buf current key', Format(AskCache.GetBufCurrentKey()));
        Observer.Observe('ask rows current key', Format(AskCache.GetRowsCurrentKey()));
        Observer.Observe('side notes', Format(SideCache.Get()));
        Observer.Observe('own asks', Format(OwnAsks));
        Observer.Observe('gtm count', Format(GtmCache.Get()));
        Observer.Observe('later', Format(Later.Get()));
        Observer.Observe('bumped', Format(Bumped.Get()));
        Observer.Observe('mixed', Format(Mixed.Get()));
        Observer.Observe('event', Format(EventCache.Get()));
        Observer.Observe('foreign', Format(Foreign.Get()));
        Observer.Observe('nested', Format(Nested.Get()));
    end;

    // The order of the notes: each ask inside the login subscriber whose write caused it.
    procedure ObserveOrder(var Observer: Codeunit "Probe Observer")
    var
        Notes: Codeunit "LT LA XA Notes";
        Text: Text;
    begin
        Text := Notes.Get();
        Observer.Observe('notes', Text);
        Observer.Observe('T1 asked once, inside L1', Format(Inside(Text, 'L1-start;', 'ask-T1;', 'L1-end;')));
        Observer.Observe('T2 asked once, inside L2', Format(Inside(Text, 'L2-start;', 'ask-T2;', 'L2-end;')));
        Observer.Observe('T3 asked once, inside the insert event of T1', Format(Inside(Text, 'ins-T1-start;', 'ask-T3;', 'ins-T1-end;')));
        Observer.Observe('insert event of T1 inside L1', Format(Inside(Text, 'L1-start;', 'ins-T1-start;', 'L1-end;')));
        Observer.Observe('L1 ends before L2 starts', Format(Before(Text, 'L1-end;', 'L2-start;')));
        Observer.Observe('L2 ends before the login subscriber of the corpus app', Format(Before(Text, 'L2-end;', 'main-login;')));
    end;

    procedure T1Id(): Integer
    begin
        exit(Database::"LT LA XA T1");
    end;

    // Called by the install codeunit of the OnPrem test app: one row of T1 that stays.
    procedure InstallWriteT1()
    var
        Row: Record "LT LA XA T1";
    begin
        Row.Init();
        Row."No." := 7;
        Row.Tag := 'install';
        if Row.Insert() then;
    end;

    local procedure Inside(Text: Text; Start: Text; Middle: Text; Stop: Text): Boolean
    begin
        if (Occurrences(Text, Start) <> 1) or (Occurrences(Text, Middle) <> 1) or (Occurrences(Text, Stop) <> 1) then
            exit(false);
        exit((StrPos(Text, Start) < StrPos(Text, Middle)) and (StrPos(Text, Middle) < StrPos(Text, Stop)));
    end;

    local procedure Before(Text: Text; First: Text; Second: Text): Boolean
    begin
        if (Occurrences(Text, First) <> 1) or (Occurrences(Text, Second) <> 1) then
            exit(false);
        exit(StrPos(Text, First) < StrPos(Text, Second));
    end;

    local procedure Occurrences(Text: Text; Part: Text): Integer
    var
        Rest: Text;
        Count: Integer;
        Pos: Integer;
    begin
        Rest := Text;
        Pos := StrPos(Rest, Part);
        while Pos > 0 do begin
            Count += 1;
            Rest := CopyStr(Rest, Pos + StrLen(Part));
            Pos := StrPos(Rest, Part);
        end;
        exit(Count);
    end;
}

codeunit 75902 "LT LA Ask Cache Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // A1, D1-D3, E1-E4: the first test of the first test codeunit.
    [Test]
    procedure AskCaches_FirstTest()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
        Own: Codeunit "LT LA Own Ask Count";
    begin
        Reader.ObserveCaches(Observer, Own.Get());
        Observer.Finish();
    end;

    [Test]
    procedure AskCaches_FirstTestOrder()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
    begin
        Reader.ObserveOrder(Observer);
        Observer.Finish();
    end;

    // A2: a later test of the same test codeunit.
    [Test]
    procedure AskCaches_LaterTest()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
        Own: Codeunit "LT LA Own Ask Count";
    begin
        Reader.ObserveCaches(Observer, Own.Get());
        Observer.Finish();
    end;
}

codeunit 75903 "LT LA Ask Cache Tests 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // A3: the first test of a second test codeunit (default TestIsolation).
    [Test]
    procedure AskCaches_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
        Own: Codeunit "LT LA Own Ask Count";
    begin
        Reader.ObserveCaches(Observer, Own.Get());
        Observer.Finish();
    end;

    [Test]
    procedure AskCaches_SecondCodeunitOrder()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
    begin
        Reader.ObserveOrder(Observer);
        Observer.Finish();
    end;
}
