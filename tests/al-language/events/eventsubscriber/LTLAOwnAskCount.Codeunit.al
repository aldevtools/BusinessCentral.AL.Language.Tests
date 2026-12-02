// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/LmXaLoginAskCaches.al (tables 98540-98542, codeunits
//   98543-98549, 98551-98557); codeunits 75898-75903 of this app (below). The reader 75901 also serves the OnPrem test app
//   (tests/al-language-onprem/events/platform-triggers/LmLoginAskCacheInstallTests.al) and the Tests-TestLibraries test app
//   (tests/al-language-testlibraries/test-framework/login-caches/LmLoginAskCacheTlTests.al).
// Probe (al-runner 9028, partner login caches): SingleInstance codeunits that a "Global Triggers".GetDatabaseTableTriggerSetup
//   subscriber changes while the session's login subscribers write, and what the tests read afterwards. Cells:
//   A. "LT LA XA Ask Cache" (Code[20], Boolean, Integer, Dictionary, temporary Record and Record globals), changed only by its own
//      setup ask subscriber for T1 (L1's write) and T2 (L2's write); "LT LA XA Side Cache", changed for T1 by the ask subscriber of
//      another codeunit of XApp A; "LT LA Own Ask Count" of this app (the app under test), changed by its own ask subscriber for T1.
//      Read in the first test (A1) and a later test (A2) of the first test codeunit, and in the first test of a second test codeunit
//      (A3, default TestIsolation). This app has install codeunits; none of them writes T1.
//   B. The same in the OnPrem test app, whose install codeunit writes row 7 of T1 (LmLoginAskCacheInstallTests.al).
//   C. The same in the Tests-TestLibraries test app, which has no install codeunit (LmLoginAskCacheTlTests.al).
//   D1. A cache filled by a subscriber of Base Application's GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup.
//   D2. +1 in the ask of T1, then +10 by L2 directly. D3. +1 in the ask of T1, +10 by a login subscriber of this app.
//   E1. +1 in the ask of T1, +10 by L1 itself before its write. E2. +1 by a subscriber of an integration event raised inside the
//      ask. E3. +1 by a setup ask subscriber of this app. E4. A Boolean set in the ask of T3, which an OnDatabaseInsert subscriber
//      of XApp A writes during L1's insert into T1.
// Measured on local BC 27.5, 28.5 and 29.0 (BC on Linux, the CI leg setup, hybrid runner); the same values on all three and in all
//   three test apps, except the Record global's current key (cell B). The split into Rows and InstallRows (review round 1b) was
//   measured on local BC 29.0 and by the corpus CI on 27.5, 28.5 and 29.0.
// BC result:
//   A1 = A2 = A3: LastAsk 'ASKED-98541' (T2, the last table asked), Asked Yes, AskCount 2, the Dictionary holds both tables, the
//      temporary Record both rows with the current key 98541, Side Cache 1, own count 1. Nothing resets the caches between test
//      codeunits. That the login does not run again for the second test codeunit is pinned by PlLoginSingleTests.al and
//      LsLoginSubscriberTests.al:36; A3 alone does not tell it apart from a new session that logs in again.
//      The Record global Rows (filtered to the keys 1-6): its current key right after its FindFirst in the ask of T1 (observed
//      as 'ask rows key in the ask of T1') and after both asks. The second Record global InstallRows (filtered to key 7, the row
//      the install codeunit of the OnPrem test app writes): its current key after both asks. With the filter, Rows in A1-A3 and
//      C1 does not depend on whether that app is installed in the same database (the Windows nightly installs both). InstallRows
//      does, so A1-A3 and C1 observe it but do not assert it (0 on the CI legs, where that app is not installed).
//   B1 = B2: the same values, except InstallRows: its FindFirst in the ask found the install's row 7.
//   C1: the same values as A1.
//   D1 1, D2 11, D3 11, E1 11, E2 1, E3 1, E4 Yes, in every cell.
//   Each ask runs inside the login subscriber whose write caused it; the ask of T3 runs inside the OnDatabaseInsert of T1, inside L1.
//   Order of the notes (the same on 27.5, 28.5 and 29.0, not asserted as a whole):
//   L1-start;gtm-T1;ask-T1;relay-T1;main-setup-T1;ins-T1-start;ask-T3;ins-T1-end;L1-end;L2-start;ask-T2;L2-end;main-login;
//   (Base Application's GlobalTriggerManagement subscriber before the XApp A subscribers, this app's ask subscriber after them,
//   this app's login subscriber after the login subscribers of XApp A.)
// Not measured: a login subscriber of the app under test that runs before the partner subscribers (the app under test's login
//   subscribers run after its dependencies', LsLoginSubscriberTests.al).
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
        Observer.Observe('ask rows key in the ask of T1', AskCache.GetRowsKeyInAskT1());
        Observer.Observe('ask install rows current key', Format(AskCache.GetInstallRowsCurrentKey()));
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
        Observer.Expect('ask last', 'ASKED-98541');
        Observer.Expect('ask asked', 'Yes');
        Observer.Expect('ask count', '2');
        Observer.Expect('ask seen count', '2');
        Observer.Expect('ask seen', '98540=asked;98541=asked;');
        Observer.Expect('ask buf', '98540=asked;98541=asked;');
        Observer.Expect('ask buf current key', '98541');
        Observer.Expect('ask rows current key', '0');
        Observer.Expect('ask rows key in the ask of T1', '0');
        Observer.Ignore('ask install rows current key'); // 0 here, 7 when the OnPrem test app is installed in the same database (header of LmLoginAskCacheTests.al)
        Observer.Expect('side notes', '1');
        Observer.Expect('own asks', '1');
        Observer.Expect('gtm count', '1');
        Observer.Expect('later', '11');
        Observer.Expect('bumped', '11');
        Observer.Expect('mixed', '11');
        Observer.Expect('event', '1');
        Observer.Expect('foreign', '1');
        Observer.Expect('nested', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure AskCaches_FirstTestOrder()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
    begin
        Reader.ObserveOrder(Observer);
        Observer.Ignore('notes'); // the raw order is in the header of LmLoginAskCacheTests.al
        Observer.Expect('T1 asked once, inside L1', 'Yes');
        Observer.Expect('T2 asked once, inside L2', 'Yes');
        Observer.Expect('T3 asked once, inside the insert event of T1', 'Yes');
        Observer.Expect('insert event of T1 inside L1', 'Yes');
        Observer.Expect('L1 ends before L2 starts', 'Yes');
        Observer.Expect('L2 ends before the login subscriber of the corpus app', 'Yes');
        Observer.Verify();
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
        Observer.Expect('ask last', 'ASKED-98541');
        Observer.Expect('ask asked', 'Yes');
        Observer.Expect('ask count', '2');
        Observer.Expect('ask seen count', '2');
        Observer.Expect('ask seen', '98540=asked;98541=asked;');
        Observer.Expect('ask buf', '98540=asked;98541=asked;');
        Observer.Expect('ask buf current key', '98541');
        Observer.Expect('ask rows current key', '0');
        Observer.Expect('ask rows key in the ask of T1', '0');
        Observer.Ignore('ask install rows current key'); // 0 here, 7 when the OnPrem test app is installed in the same database (header of LmLoginAskCacheTests.al)
        Observer.Expect('side notes', '1');
        Observer.Expect('own asks', '1');
        Observer.Expect('gtm count', '1');
        Observer.Expect('later', '11');
        Observer.Expect('bumped', '11');
        Observer.Expect('mixed', '11');
        Observer.Expect('event', '1');
        Observer.Expect('foreign', '1');
        Observer.Expect('nested', 'Yes');
        Observer.Verify();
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
        Observer.Expect('ask last', 'ASKED-98541');
        Observer.Expect('ask asked', 'Yes');
        Observer.Expect('ask count', '2');
        Observer.Expect('ask seen count', '2');
        Observer.Expect('ask seen', '98540=asked;98541=asked;');
        Observer.Expect('ask buf', '98540=asked;98541=asked;');
        Observer.Expect('ask buf current key', '98541');
        Observer.Expect('ask rows current key', '0');
        Observer.Expect('ask rows key in the ask of T1', '0');
        Observer.Ignore('ask install rows current key'); // 0 here, 7 when the OnPrem test app is installed in the same database (header of LmLoginAskCacheTests.al)
        Observer.Expect('side notes', '1');
        Observer.Expect('own asks', '1');
        Observer.Expect('gtm count', '1');
        Observer.Expect('later', '11');
        Observer.Expect('bumped', '11');
        Observer.Expect('mixed', '11');
        Observer.Expect('event', '1');
        Observer.Expect('foreign', '1');
        Observer.Expect('nested', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure AskCaches_SecondCodeunitOrder()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
    begin
        Reader.ObserveOrder(Observer);
        Observer.Ignore('notes'); // the raw order is in the header of LmLoginAskCacheTests.al
        Observer.Expect('T1 asked once, inside L1', 'Yes');
        Observer.Expect('T2 asked once, inside L2', 'Yes');
        Observer.Expect('T3 asked once, inside the insert event of T1', 'Yes');
        Observer.Expect('insert event of T1 inside L1', 'Yes');
        Observer.Expect('L1 ends before L2 starts', 'Yes');
        Observer.Expect('L2 ends before the login subscriber of the corpus app', 'Yes');
        Observer.Verify();
    end;
}
