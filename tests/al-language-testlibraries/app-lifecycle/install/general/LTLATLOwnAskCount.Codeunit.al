// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160) and the reader "LT LA Reader" (75901) of the corpus app
//   (tests/al-language/events/platform-triggers/LmLoginAskCacheTests.al); XApp A tests/al-language-xapp-a/LmXaLoginAskCaches.al.
// Probe (al-runner 9028, partner login caches): the cells of LmLoginAskCacheTests.al when the test app has no install codeunit
//   (this app has none), in the job that installs Tests-TestLibraries (its codeunit 130011 "Backup Management" sets all four flags of
//   every table's trigger setup).
// BC result (local BC 27.5, 28.5, 29.0): the values of cell A1 of the corpus app; the ask order is the same.
// BC versions: 27 - 29

// singleinstance-shared-on-purpose: written at login, read by the test below; the same shape as the corpus app's "LT LA Own Ask Count".
codeunit 81655 "LT LA TL Own Ask Count"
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

codeunit 81649 "LT LA TL Ask Cache Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // C1: the first test of the test codeunit, no install codeunit in the test app.
    [Test]
    procedure AskCaches_NoInstall_FirstTest()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LA Reader";
        Own: Codeunit "LT LA TL Own Ask Count";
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
    procedure AskCaches_NoInstall_FirstTestOrder()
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
