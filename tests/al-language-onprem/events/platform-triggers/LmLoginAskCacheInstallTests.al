// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160) and the reader "LT LA Reader" (75901) of the corpus app
//   (tests/al-language/events/platform-triggers/LmLoginAskCacheTests.al); XApp A tests/al-language-xapp-a/LmXaLoginAskCaches.al.
// Probe (al-runner 9028, partner login caches): the cells of LmLoginAskCacheTests.al when the test app has an install codeunit
//   that writes the table the first partner login subscriber writes ("LT LA XA T1", row 7 through the reader, `if Insert() then;`
//   into a DataPerCompany = false table, from OnInstallAppPerCompany).
// BC result (local BC 27.5, 28.5, 29.0): the values of cell A1 in both test codeunits (B1 = B2), except the current key of the
//   Record global InstallRows of "LT LA XA Ask Cache" (filtered to key 7): 7, the install's row, found by its FindFirst in the
//   ask (0 in the corpus app). The Record global Rows is filtered to the keys 1-6, so it reads as in A1.
// BC versions: 27 - 29

// The install codeunit of this probe (allowed in .github/scripts/check-install-triggers.py): one `if Insert() then;` into a
// DataPerCompany = false table of XApp A, through the reader of the corpus app; nothing else.
codeunit 98560 "LT LA OP Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Reader: Codeunit "LT LA Reader";
    begin
        Reader.InstallWriteT1();
    end;
}

// singleinstance-shared-on-purpose: both test codeunits of this file read the login's count; what the second one reads is the probe.
codeunit 98561 "LT LA OP Own Ask Count"
{
    SingleInstance = true;

    var
        Asks: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Reader: Codeunit "LT LA Reader";
    begin
        if TableId = Reader.T1Id() then
            Asks += 1;
    end;

    procedure Get(): Integer
    begin
        exit(Asks);
    end;
}

codeunit 98562 "LT LA OP Ask Cache Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // B1: the first test of the first test codeunit.
    [Test]
    procedure AskCaches_InstallWrote_FirstTest()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
        Own: Codeunit "LT LA OP Own Ask Count";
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
        Observer.Expect('ask install rows current key', '7');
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
    procedure AskCaches_InstallWrote_FirstTestOrder()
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

codeunit 98563 "LT LA OP Ask Cache Tests 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // B2: the first test of a second test codeunit.
    [Test]
    procedure AskCaches_InstallWrote_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
        Own: Codeunit "LT LA OP Own Ask Count";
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
        Observer.Expect('ask install rows current key', '7');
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
