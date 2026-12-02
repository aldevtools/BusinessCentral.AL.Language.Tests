// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/WpXaPreLoginCaches.al (tables 54370, 54371, wrapper 54372,
//   marks 54373, login writer 54374, eight caches 54375-54382); table 54383 of this app (below).
// Probe (al-runner issue 9977, runner session 6): SingleInstance caches of a dependency app that are filled by the first Global
//   Triggers setup ask of the session (the ask for table 2000000073 that the platform makes before OnCompanyOpen and before the
//   login, see PreLoginAskTests.al), and what the tests read after the login. Eight caches, named by three letters:
//   - fill: W = through the app's own wrapper ("LT WP Wrapper" subscribes to GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup
//     and raises its own integration event, the shape of LwLoginWrapperTests.al W1); D = the cache subscribes to
//     GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup itself (the own-ask shape of LmLoginAskCacheTests.al).
//   - setup: S = the first ask copies the AllObj rows of tables 54370 and 54371 into a temporary Record (two rows);
//     E = it copies the rows of the EMPTY setup table 54370 (no row; the cache is loaded and empty).
//   - login: L = a login subscriber of XApp A (System Initialization.OnAfterLogin, "LT WP Login Writer") also writes the cache
//     (one row with key -1, notes whether the cache was loaded at that time); N = no login subscriber touches the cache.
//   Each cache notes: loaded, number of loads, whether it was asked, whether its first ask was for 2000000073, whether the load ran
//   in the first ask, whether a company was open and the execution context Normal at the load, the load before OnCompanyOpen and before
//   the login (sequence marks), the rows of its temporary Record and which keys they have. Read in the first tests of codeunit A
//   (WP_01 to WP_08, one per cache), after WP_09 (which asks for a fresh table, DeleteAll of 54383, and adds a row with key -2 to every
//   cache; WP_10 to WP_17), and in the first tests of codeunit B (WP_01 to WP_08 of "LT WP Cache B").
// Measured on local BC on Linux legs 27.5, 28.5 and 29.0 (the CI leg setup, fresh stack per leg, the hub test runner) and, as
//   standalone apps, on the Windows 27.5, 28.5 and 29.0 hosts through the observe tool; the same values everywhere.
// BC result:
//   Every cache, wrapper or direct, seeded or empty, with or without a login subscriber: loaded once (loads 1) by the first ask of the
//   session, which is for table 2000000073; the load saw a company and the Normal context and ran before OnCompanyOpen and before the
//   login. The pre-login fill is still there when the tests run: S caches hold their two rows (setup row and write row Yes), E caches
//   none. A login subscriber that writes the cache runs after the load (login saw loaded Yes, login after load Yes), adds its row
//   (login row Yes, login writes 1; rows 3 for S, 1 for E before the test's writes) and does not undo the fill. Without a login
//   subscriber the cache has no login row and the login never saw it (login saw loaded No: no subscriber ran). The test's own row (-2)
//   is added by WP_09 only; it is not there in the first tests (test row No) and is there after WP_09 and in codeunit B (rows 3 or 4 for S
//   caches, 1 or 2 for E). Nothing resets the caches between tests or test codeunits, and a later ask (WP_09's DeleteAll) does not load
//   them again (loads stay 1).
//   Wrapper and direct caches read the same in every cell.
// The number of asks of the session and the table of the first ask depend on the database state (first-login writes of a fresh
//   database, PreLoginAskTests.al); the asserted first ask is the one of the CI legs' fresh database.
// Not measured: a login subscriber of the app under test (not of the dependency); an ask that comes after OnCompanyOpen first; a
//   cache whose fill raises; a background session.
// BC versions: 27 - 29

table 54383 "LT WP Fresh"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 54384 "LT WP Cache A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WP_01_WSN()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSN";
    begin
        Observer.Observe('WSN loaded', Cache.Value('loaded'));
        Observer.Observe('WSN loads', Cache.Value('loads'));
        Observer.Observe('WSN asked', Cache.Value('asked'));
        Observer.Observe('WSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSN load before login', Cache.Value('load before login'));
        Observer.Observe('WSN rows', Cache.Value('rows'));
        Observer.Observe('WSN setup row', Cache.Value('setup row'));
        Observer.Observe('WSN write row', Cache.Value('write row'));
        Observer.Observe('WSN login row', Cache.Value('login row'));
        Observer.Observe('WSN test row', Cache.Value('test row'));
        Observer.Observe('WSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSN login writes', Cache.Value('login writes'));
        Observer.Observe('WSN login after load', Cache.Value('login after load'));
        Observer.Expect('WSN loaded', 'Yes');
        Observer.Expect('WSN loads', '1');
        Observer.Expect('WSN asked', 'Yes');
        Observer.Expect('WSN first ask is 2000000073', 'Yes');
        Observer.Expect('WSN filled by the first ask', 'Yes');
        Observer.Expect('WSN load saw a company', 'Yes');
        Observer.Expect('WSN load in Normal context', 'Yes');
        Observer.Expect('WSN load before company open', 'Yes');
        Observer.Expect('WSN load before login', 'Yes');
        Observer.Expect('WSN rows', '2');
        Observer.Expect('WSN setup row', 'Yes');
        Observer.Expect('WSN write row', 'Yes');
        Observer.Expect('WSN login row', 'No');
        Observer.Expect('WSN test row', 'No');
        Observer.Expect('WSN login saw loaded', 'No');
        Observer.Expect('WSN login writes', '0');
        Observer.Expect('WSN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_02_WEN()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEN";
    begin
        Observer.Observe('WEN loaded', Cache.Value('loaded'));
        Observer.Observe('WEN loads', Cache.Value('loads'));
        Observer.Observe('WEN asked', Cache.Value('asked'));
        Observer.Observe('WEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEN load before login', Cache.Value('load before login'));
        Observer.Observe('WEN rows', Cache.Value('rows'));
        Observer.Observe('WEN setup row', Cache.Value('setup row'));
        Observer.Observe('WEN write row', Cache.Value('write row'));
        Observer.Observe('WEN login row', Cache.Value('login row'));
        Observer.Observe('WEN test row', Cache.Value('test row'));
        Observer.Observe('WEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEN login writes', Cache.Value('login writes'));
        Observer.Observe('WEN login after load', Cache.Value('login after load'));
        Observer.Expect('WEN loaded', 'Yes');
        Observer.Expect('WEN loads', '1');
        Observer.Expect('WEN asked', 'Yes');
        Observer.Expect('WEN first ask is 2000000073', 'Yes');
        Observer.Expect('WEN filled by the first ask', 'Yes');
        Observer.Expect('WEN load saw a company', 'Yes');
        Observer.Expect('WEN load in Normal context', 'Yes');
        Observer.Expect('WEN load before company open', 'Yes');
        Observer.Expect('WEN load before login', 'Yes');
        Observer.Expect('WEN rows', '0');
        Observer.Expect('WEN setup row', 'No');
        Observer.Expect('WEN write row', 'No');
        Observer.Expect('WEN login row', 'No');
        Observer.Expect('WEN test row', 'No');
        Observer.Expect('WEN login saw loaded', 'No');
        Observer.Expect('WEN login writes', '0');
        Observer.Expect('WEN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_03_DSN()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSN";
    begin
        Observer.Observe('DSN loaded', Cache.Value('loaded'));
        Observer.Observe('DSN loads', Cache.Value('loads'));
        Observer.Observe('DSN asked', Cache.Value('asked'));
        Observer.Observe('DSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSN load before login', Cache.Value('load before login'));
        Observer.Observe('DSN rows', Cache.Value('rows'));
        Observer.Observe('DSN setup row', Cache.Value('setup row'));
        Observer.Observe('DSN write row', Cache.Value('write row'));
        Observer.Observe('DSN login row', Cache.Value('login row'));
        Observer.Observe('DSN test row', Cache.Value('test row'));
        Observer.Observe('DSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSN login writes', Cache.Value('login writes'));
        Observer.Observe('DSN login after load', Cache.Value('login after load'));
        Observer.Expect('DSN loaded', 'Yes');
        Observer.Expect('DSN loads', '1');
        Observer.Expect('DSN asked', 'Yes');
        Observer.Expect('DSN first ask is 2000000073', 'Yes');
        Observer.Expect('DSN filled by the first ask', 'Yes');
        Observer.Expect('DSN load saw a company', 'Yes');
        Observer.Expect('DSN load in Normal context', 'Yes');
        Observer.Expect('DSN load before company open', 'Yes');
        Observer.Expect('DSN load before login', 'Yes');
        Observer.Expect('DSN rows', '2');
        Observer.Expect('DSN setup row', 'Yes');
        Observer.Expect('DSN write row', 'Yes');
        Observer.Expect('DSN login row', 'No');
        Observer.Expect('DSN test row', 'No');
        Observer.Expect('DSN login saw loaded', 'No');
        Observer.Expect('DSN login writes', '0');
        Observer.Expect('DSN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_04_DEN()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEN";
    begin
        Observer.Observe('DEN loaded', Cache.Value('loaded'));
        Observer.Observe('DEN loads', Cache.Value('loads'));
        Observer.Observe('DEN asked', Cache.Value('asked'));
        Observer.Observe('DEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEN load before login', Cache.Value('load before login'));
        Observer.Observe('DEN rows', Cache.Value('rows'));
        Observer.Observe('DEN setup row', Cache.Value('setup row'));
        Observer.Observe('DEN write row', Cache.Value('write row'));
        Observer.Observe('DEN login row', Cache.Value('login row'));
        Observer.Observe('DEN test row', Cache.Value('test row'));
        Observer.Observe('DEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEN login writes', Cache.Value('login writes'));
        Observer.Observe('DEN login after load', Cache.Value('login after load'));
        Observer.Expect('DEN loaded', 'Yes');
        Observer.Expect('DEN loads', '1');
        Observer.Expect('DEN asked', 'Yes');
        Observer.Expect('DEN first ask is 2000000073', 'Yes');
        Observer.Expect('DEN filled by the first ask', 'Yes');
        Observer.Expect('DEN load saw a company', 'Yes');
        Observer.Expect('DEN load in Normal context', 'Yes');
        Observer.Expect('DEN load before company open', 'Yes');
        Observer.Expect('DEN load before login', 'Yes');
        Observer.Expect('DEN rows', '0');
        Observer.Expect('DEN setup row', 'No');
        Observer.Expect('DEN write row', 'No');
        Observer.Expect('DEN login row', 'No');
        Observer.Expect('DEN test row', 'No');
        Observer.Expect('DEN login saw loaded', 'No');
        Observer.Expect('DEN login writes', '0');
        Observer.Expect('DEN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_05_WSL()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSL";
    begin
        Observer.Observe('WSL loaded', Cache.Value('loaded'));
        Observer.Observe('WSL loads', Cache.Value('loads'));
        Observer.Observe('WSL asked', Cache.Value('asked'));
        Observer.Observe('WSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSL load before login', Cache.Value('load before login'));
        Observer.Observe('WSL rows', Cache.Value('rows'));
        Observer.Observe('WSL setup row', Cache.Value('setup row'));
        Observer.Observe('WSL write row', Cache.Value('write row'));
        Observer.Observe('WSL login row', Cache.Value('login row'));
        Observer.Observe('WSL test row', Cache.Value('test row'));
        Observer.Observe('WSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSL login writes', Cache.Value('login writes'));
        Observer.Observe('WSL login after load', Cache.Value('login after load'));
        Observer.Expect('WSL loaded', 'Yes');
        Observer.Expect('WSL loads', '1');
        Observer.Expect('WSL asked', 'Yes');
        Observer.Expect('WSL first ask is 2000000073', 'Yes');
        Observer.Expect('WSL filled by the first ask', 'Yes');
        Observer.Expect('WSL load saw a company', 'Yes');
        Observer.Expect('WSL load in Normal context', 'Yes');
        Observer.Expect('WSL load before company open', 'Yes');
        Observer.Expect('WSL load before login', 'Yes');
        Observer.Expect('WSL rows', '3');
        Observer.Expect('WSL setup row', 'Yes');
        Observer.Expect('WSL write row', 'Yes');
        Observer.Expect('WSL login row', 'Yes');
        Observer.Expect('WSL test row', 'No');
        Observer.Expect('WSL login saw loaded', 'Yes');
        Observer.Expect('WSL login writes', '1');
        Observer.Expect('WSL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_06_WEL()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEL";
    begin
        Observer.Observe('WEL loaded', Cache.Value('loaded'));
        Observer.Observe('WEL loads', Cache.Value('loads'));
        Observer.Observe('WEL asked', Cache.Value('asked'));
        Observer.Observe('WEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEL load before login', Cache.Value('load before login'));
        Observer.Observe('WEL rows', Cache.Value('rows'));
        Observer.Observe('WEL setup row', Cache.Value('setup row'));
        Observer.Observe('WEL write row', Cache.Value('write row'));
        Observer.Observe('WEL login row', Cache.Value('login row'));
        Observer.Observe('WEL test row', Cache.Value('test row'));
        Observer.Observe('WEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEL login writes', Cache.Value('login writes'));
        Observer.Observe('WEL login after load', Cache.Value('login after load'));
        Observer.Expect('WEL loaded', 'Yes');
        Observer.Expect('WEL loads', '1');
        Observer.Expect('WEL asked', 'Yes');
        Observer.Expect('WEL first ask is 2000000073', 'Yes');
        Observer.Expect('WEL filled by the first ask', 'Yes');
        Observer.Expect('WEL load saw a company', 'Yes');
        Observer.Expect('WEL load in Normal context', 'Yes');
        Observer.Expect('WEL load before company open', 'Yes');
        Observer.Expect('WEL load before login', 'Yes');
        Observer.Expect('WEL rows', '1');
        Observer.Expect('WEL setup row', 'No');
        Observer.Expect('WEL write row', 'No');
        Observer.Expect('WEL login row', 'Yes');
        Observer.Expect('WEL test row', 'No');
        Observer.Expect('WEL login saw loaded', 'Yes');
        Observer.Expect('WEL login writes', '1');
        Observer.Expect('WEL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_07_DSL()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSL";
    begin
        Observer.Observe('DSL loaded', Cache.Value('loaded'));
        Observer.Observe('DSL loads', Cache.Value('loads'));
        Observer.Observe('DSL asked', Cache.Value('asked'));
        Observer.Observe('DSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSL load before login', Cache.Value('load before login'));
        Observer.Observe('DSL rows', Cache.Value('rows'));
        Observer.Observe('DSL setup row', Cache.Value('setup row'));
        Observer.Observe('DSL write row', Cache.Value('write row'));
        Observer.Observe('DSL login row', Cache.Value('login row'));
        Observer.Observe('DSL test row', Cache.Value('test row'));
        Observer.Observe('DSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSL login writes', Cache.Value('login writes'));
        Observer.Observe('DSL login after load', Cache.Value('login after load'));
        Observer.Expect('DSL loaded', 'Yes');
        Observer.Expect('DSL loads', '1');
        Observer.Expect('DSL asked', 'Yes');
        Observer.Expect('DSL first ask is 2000000073', 'Yes');
        Observer.Expect('DSL filled by the first ask', 'Yes');
        Observer.Expect('DSL load saw a company', 'Yes');
        Observer.Expect('DSL load in Normal context', 'Yes');
        Observer.Expect('DSL load before company open', 'Yes');
        Observer.Expect('DSL load before login', 'Yes');
        Observer.Expect('DSL rows', '3');
        Observer.Expect('DSL setup row', 'Yes');
        Observer.Expect('DSL write row', 'Yes');
        Observer.Expect('DSL login row', 'Yes');
        Observer.Expect('DSL test row', 'No');
        Observer.Expect('DSL login saw loaded', 'Yes');
        Observer.Expect('DSL login writes', '1');
        Observer.Expect('DSL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_08_DEL()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEL";
    begin
        Observer.Observe('DEL loaded', Cache.Value('loaded'));
        Observer.Observe('DEL loads', Cache.Value('loads'));
        Observer.Observe('DEL asked', Cache.Value('asked'));
        Observer.Observe('DEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEL load before login', Cache.Value('load before login'));
        Observer.Observe('DEL rows', Cache.Value('rows'));
        Observer.Observe('DEL setup row', Cache.Value('setup row'));
        Observer.Observe('DEL write row', Cache.Value('write row'));
        Observer.Observe('DEL login row', Cache.Value('login row'));
        Observer.Observe('DEL test row', Cache.Value('test row'));
        Observer.Observe('DEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEL login writes', Cache.Value('login writes'));
        Observer.Observe('DEL login after load', Cache.Value('login after load'));
        Observer.Expect('DEL loaded', 'Yes');
        Observer.Expect('DEL loads', '1');
        Observer.Expect('DEL asked', 'Yes');
        Observer.Expect('DEL first ask is 2000000073', 'Yes');
        Observer.Expect('DEL filled by the first ask', 'Yes');
        Observer.Expect('DEL load saw a company', 'Yes');
        Observer.Expect('DEL load in Normal context', 'Yes');
        Observer.Expect('DEL load before company open', 'Yes');
        Observer.Expect('DEL load before login', 'Yes');
        Observer.Expect('DEL rows', '1');
        Observer.Expect('DEL setup row', 'No');
        Observer.Expect('DEL write row', 'No');
        Observer.Expect('DEL login row', 'Yes');
        Observer.Expect('DEL test row', 'No');
        Observer.Expect('DEL login saw loaded', 'Yes');
        Observer.Expect('DEL login writes', '1');
        Observer.Expect('DEL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_09_TestWrites()
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "LT WP Fresh";
        CWSN: Codeunit "LT WP Cache WSN";
        CWEN: Codeunit "LT WP Cache WEN";
        CDSN: Codeunit "LT WP Cache DSN";
        CDEN: Codeunit "LT WP Cache DEN";
        CWSL: Codeunit "LT WP Cache WSL";
        CWEL: Codeunit "LT WP Cache WEL";
        CDSL: Codeunit "LT WP Cache DSL";
        CDEL: Codeunit "LT WP Cache DEL";
    begin
        Fresh.DeleteAll();
        CWSN.TestWrite();
        CWEN.TestWrite();
        CDSN.TestWrite();
        CDEN.TestWrite();
        CWSL.TestWrite();
        CWEL.TestWrite();
        CDSL.TestWrite();
        CDEL.TestWrite();
        Observer.Observe('writes done', 'Yes');
        Observer.Expect('writes done', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_10_WSN_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSN";
    begin
        Observer.Observe('WSN loaded', Cache.Value('loaded'));
        Observer.Observe('WSN loads', Cache.Value('loads'));
        Observer.Observe('WSN asked', Cache.Value('asked'));
        Observer.Observe('WSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSN load before login', Cache.Value('load before login'));
        Observer.Observe('WSN rows', Cache.Value('rows'));
        Observer.Observe('WSN setup row', Cache.Value('setup row'));
        Observer.Observe('WSN write row', Cache.Value('write row'));
        Observer.Observe('WSN login row', Cache.Value('login row'));
        Observer.Observe('WSN test row', Cache.Value('test row'));
        Observer.Observe('WSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSN login writes', Cache.Value('login writes'));
        Observer.Observe('WSN login after load', Cache.Value('login after load'));
        Observer.Expect('WSN loaded', 'Yes');
        Observer.Expect('WSN loads', '1');
        Observer.Expect('WSN asked', 'Yes');
        Observer.Expect('WSN first ask is 2000000073', 'Yes');
        Observer.Expect('WSN filled by the first ask', 'Yes');
        Observer.Expect('WSN load saw a company', 'Yes');
        Observer.Expect('WSN load in Normal context', 'Yes');
        Observer.Expect('WSN load before company open', 'Yes');
        Observer.Expect('WSN load before login', 'Yes');
        Observer.Expect('WSN rows', '3');
        Observer.Expect('WSN setup row', 'Yes');
        Observer.Expect('WSN write row', 'Yes');
        Observer.Expect('WSN login row', 'No');
        Observer.Expect('WSN test row', 'Yes');
        Observer.Expect('WSN login saw loaded', 'No');
        Observer.Expect('WSN login writes', '0');
        Observer.Expect('WSN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_11_WEN_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEN";
    begin
        Observer.Observe('WEN loaded', Cache.Value('loaded'));
        Observer.Observe('WEN loads', Cache.Value('loads'));
        Observer.Observe('WEN asked', Cache.Value('asked'));
        Observer.Observe('WEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEN load before login', Cache.Value('load before login'));
        Observer.Observe('WEN rows', Cache.Value('rows'));
        Observer.Observe('WEN setup row', Cache.Value('setup row'));
        Observer.Observe('WEN write row', Cache.Value('write row'));
        Observer.Observe('WEN login row', Cache.Value('login row'));
        Observer.Observe('WEN test row', Cache.Value('test row'));
        Observer.Observe('WEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEN login writes', Cache.Value('login writes'));
        Observer.Observe('WEN login after load', Cache.Value('login after load'));
        Observer.Expect('WEN loaded', 'Yes');
        Observer.Expect('WEN loads', '1');
        Observer.Expect('WEN asked', 'Yes');
        Observer.Expect('WEN first ask is 2000000073', 'Yes');
        Observer.Expect('WEN filled by the first ask', 'Yes');
        Observer.Expect('WEN load saw a company', 'Yes');
        Observer.Expect('WEN load in Normal context', 'Yes');
        Observer.Expect('WEN load before company open', 'Yes');
        Observer.Expect('WEN load before login', 'Yes');
        Observer.Expect('WEN rows', '1');
        Observer.Expect('WEN setup row', 'No');
        Observer.Expect('WEN write row', 'No');
        Observer.Expect('WEN login row', 'No');
        Observer.Expect('WEN test row', 'Yes');
        Observer.Expect('WEN login saw loaded', 'No');
        Observer.Expect('WEN login writes', '0');
        Observer.Expect('WEN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_12_DSN_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSN";
    begin
        Observer.Observe('DSN loaded', Cache.Value('loaded'));
        Observer.Observe('DSN loads', Cache.Value('loads'));
        Observer.Observe('DSN asked', Cache.Value('asked'));
        Observer.Observe('DSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSN load before login', Cache.Value('load before login'));
        Observer.Observe('DSN rows', Cache.Value('rows'));
        Observer.Observe('DSN setup row', Cache.Value('setup row'));
        Observer.Observe('DSN write row', Cache.Value('write row'));
        Observer.Observe('DSN login row', Cache.Value('login row'));
        Observer.Observe('DSN test row', Cache.Value('test row'));
        Observer.Observe('DSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSN login writes', Cache.Value('login writes'));
        Observer.Observe('DSN login after load', Cache.Value('login after load'));
        Observer.Expect('DSN loaded', 'Yes');
        Observer.Expect('DSN loads', '1');
        Observer.Expect('DSN asked', 'Yes');
        Observer.Expect('DSN first ask is 2000000073', 'Yes');
        Observer.Expect('DSN filled by the first ask', 'Yes');
        Observer.Expect('DSN load saw a company', 'Yes');
        Observer.Expect('DSN load in Normal context', 'Yes');
        Observer.Expect('DSN load before company open', 'Yes');
        Observer.Expect('DSN load before login', 'Yes');
        Observer.Expect('DSN rows', '3');
        Observer.Expect('DSN setup row', 'Yes');
        Observer.Expect('DSN write row', 'Yes');
        Observer.Expect('DSN login row', 'No');
        Observer.Expect('DSN test row', 'Yes');
        Observer.Expect('DSN login saw loaded', 'No');
        Observer.Expect('DSN login writes', '0');
        Observer.Expect('DSN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_13_DEN_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEN";
    begin
        Observer.Observe('DEN loaded', Cache.Value('loaded'));
        Observer.Observe('DEN loads', Cache.Value('loads'));
        Observer.Observe('DEN asked', Cache.Value('asked'));
        Observer.Observe('DEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEN load before login', Cache.Value('load before login'));
        Observer.Observe('DEN rows', Cache.Value('rows'));
        Observer.Observe('DEN setup row', Cache.Value('setup row'));
        Observer.Observe('DEN write row', Cache.Value('write row'));
        Observer.Observe('DEN login row', Cache.Value('login row'));
        Observer.Observe('DEN test row', Cache.Value('test row'));
        Observer.Observe('DEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEN login writes', Cache.Value('login writes'));
        Observer.Observe('DEN login after load', Cache.Value('login after load'));
        Observer.Expect('DEN loaded', 'Yes');
        Observer.Expect('DEN loads', '1');
        Observer.Expect('DEN asked', 'Yes');
        Observer.Expect('DEN first ask is 2000000073', 'Yes');
        Observer.Expect('DEN filled by the first ask', 'Yes');
        Observer.Expect('DEN load saw a company', 'Yes');
        Observer.Expect('DEN load in Normal context', 'Yes');
        Observer.Expect('DEN load before company open', 'Yes');
        Observer.Expect('DEN load before login', 'Yes');
        Observer.Expect('DEN rows', '1');
        Observer.Expect('DEN setup row', 'No');
        Observer.Expect('DEN write row', 'No');
        Observer.Expect('DEN login row', 'No');
        Observer.Expect('DEN test row', 'Yes');
        Observer.Expect('DEN login saw loaded', 'No');
        Observer.Expect('DEN login writes', '0');
        Observer.Expect('DEN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_14_WSL_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSL";
    begin
        Observer.Observe('WSL loaded', Cache.Value('loaded'));
        Observer.Observe('WSL loads', Cache.Value('loads'));
        Observer.Observe('WSL asked', Cache.Value('asked'));
        Observer.Observe('WSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSL load before login', Cache.Value('load before login'));
        Observer.Observe('WSL rows', Cache.Value('rows'));
        Observer.Observe('WSL setup row', Cache.Value('setup row'));
        Observer.Observe('WSL write row', Cache.Value('write row'));
        Observer.Observe('WSL login row', Cache.Value('login row'));
        Observer.Observe('WSL test row', Cache.Value('test row'));
        Observer.Observe('WSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSL login writes', Cache.Value('login writes'));
        Observer.Observe('WSL login after load', Cache.Value('login after load'));
        Observer.Expect('WSL loaded', 'Yes');
        Observer.Expect('WSL loads', '1');
        Observer.Expect('WSL asked', 'Yes');
        Observer.Expect('WSL first ask is 2000000073', 'Yes');
        Observer.Expect('WSL filled by the first ask', 'Yes');
        Observer.Expect('WSL load saw a company', 'Yes');
        Observer.Expect('WSL load in Normal context', 'Yes');
        Observer.Expect('WSL load before company open', 'Yes');
        Observer.Expect('WSL load before login', 'Yes');
        Observer.Expect('WSL rows', '4');
        Observer.Expect('WSL setup row', 'Yes');
        Observer.Expect('WSL write row', 'Yes');
        Observer.Expect('WSL login row', 'Yes');
        Observer.Expect('WSL test row', 'Yes');
        Observer.Expect('WSL login saw loaded', 'Yes');
        Observer.Expect('WSL login writes', '1');
        Observer.Expect('WSL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_15_WEL_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEL";
    begin
        Observer.Observe('WEL loaded', Cache.Value('loaded'));
        Observer.Observe('WEL loads', Cache.Value('loads'));
        Observer.Observe('WEL asked', Cache.Value('asked'));
        Observer.Observe('WEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEL load before login', Cache.Value('load before login'));
        Observer.Observe('WEL rows', Cache.Value('rows'));
        Observer.Observe('WEL setup row', Cache.Value('setup row'));
        Observer.Observe('WEL write row', Cache.Value('write row'));
        Observer.Observe('WEL login row', Cache.Value('login row'));
        Observer.Observe('WEL test row', Cache.Value('test row'));
        Observer.Observe('WEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEL login writes', Cache.Value('login writes'));
        Observer.Observe('WEL login after load', Cache.Value('login after load'));
        Observer.Expect('WEL loaded', 'Yes');
        Observer.Expect('WEL loads', '1');
        Observer.Expect('WEL asked', 'Yes');
        Observer.Expect('WEL first ask is 2000000073', 'Yes');
        Observer.Expect('WEL filled by the first ask', 'Yes');
        Observer.Expect('WEL load saw a company', 'Yes');
        Observer.Expect('WEL load in Normal context', 'Yes');
        Observer.Expect('WEL load before company open', 'Yes');
        Observer.Expect('WEL load before login', 'Yes');
        Observer.Expect('WEL rows', '2');
        Observer.Expect('WEL setup row', 'No');
        Observer.Expect('WEL write row', 'No');
        Observer.Expect('WEL login row', 'Yes');
        Observer.Expect('WEL test row', 'Yes');
        Observer.Expect('WEL login saw loaded', 'Yes');
        Observer.Expect('WEL login writes', '1');
        Observer.Expect('WEL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_16_DSL_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSL";
    begin
        Observer.Observe('DSL loaded', Cache.Value('loaded'));
        Observer.Observe('DSL loads', Cache.Value('loads'));
        Observer.Observe('DSL asked', Cache.Value('asked'));
        Observer.Observe('DSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSL load before login', Cache.Value('load before login'));
        Observer.Observe('DSL rows', Cache.Value('rows'));
        Observer.Observe('DSL setup row', Cache.Value('setup row'));
        Observer.Observe('DSL write row', Cache.Value('write row'));
        Observer.Observe('DSL login row', Cache.Value('login row'));
        Observer.Observe('DSL test row', Cache.Value('test row'));
        Observer.Observe('DSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSL login writes', Cache.Value('login writes'));
        Observer.Observe('DSL login after load', Cache.Value('login after load'));
        Observer.Expect('DSL loaded', 'Yes');
        Observer.Expect('DSL loads', '1');
        Observer.Expect('DSL asked', 'Yes');
        Observer.Expect('DSL first ask is 2000000073', 'Yes');
        Observer.Expect('DSL filled by the first ask', 'Yes');
        Observer.Expect('DSL load saw a company', 'Yes');
        Observer.Expect('DSL load in Normal context', 'Yes');
        Observer.Expect('DSL load before company open', 'Yes');
        Observer.Expect('DSL load before login', 'Yes');
        Observer.Expect('DSL rows', '4');
        Observer.Expect('DSL setup row', 'Yes');
        Observer.Expect('DSL write row', 'Yes');
        Observer.Expect('DSL login row', 'Yes');
        Observer.Expect('DSL test row', 'Yes');
        Observer.Expect('DSL login saw loaded', 'Yes');
        Observer.Expect('DSL login writes', '1');
        Observer.Expect('DSL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_17_DEL_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEL";
    begin
        Observer.Observe('DEL loaded', Cache.Value('loaded'));
        Observer.Observe('DEL loads', Cache.Value('loads'));
        Observer.Observe('DEL asked', Cache.Value('asked'));
        Observer.Observe('DEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEL load before login', Cache.Value('load before login'));
        Observer.Observe('DEL rows', Cache.Value('rows'));
        Observer.Observe('DEL setup row', Cache.Value('setup row'));
        Observer.Observe('DEL write row', Cache.Value('write row'));
        Observer.Observe('DEL login row', Cache.Value('login row'));
        Observer.Observe('DEL test row', Cache.Value('test row'));
        Observer.Observe('DEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEL login writes', Cache.Value('login writes'));
        Observer.Observe('DEL login after load', Cache.Value('login after load'));
        Observer.Expect('DEL loaded', 'Yes');
        Observer.Expect('DEL loads', '1');
        Observer.Expect('DEL asked', 'Yes');
        Observer.Expect('DEL first ask is 2000000073', 'Yes');
        Observer.Expect('DEL filled by the first ask', 'Yes');
        Observer.Expect('DEL load saw a company', 'Yes');
        Observer.Expect('DEL load in Normal context', 'Yes');
        Observer.Expect('DEL load before company open', 'Yes');
        Observer.Expect('DEL load before login', 'Yes');
        Observer.Expect('DEL rows', '2');
        Observer.Expect('DEL setup row', 'No');
        Observer.Expect('DEL write row', 'No');
        Observer.Expect('DEL login row', 'Yes');
        Observer.Expect('DEL test row', 'Yes');
        Observer.Expect('DEL login saw loaded', 'Yes');
        Observer.Expect('DEL login writes', '1');
        Observer.Expect('DEL login after load', 'Yes');
        Observer.Verify();
    end;

}

codeunit 54385 "LT WP Cache B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WP_01_WSN_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSN";
    begin
        Observer.Observe('WSN loaded', Cache.Value('loaded'));
        Observer.Observe('WSN loads', Cache.Value('loads'));
        Observer.Observe('WSN asked', Cache.Value('asked'));
        Observer.Observe('WSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSN load before login', Cache.Value('load before login'));
        Observer.Observe('WSN rows', Cache.Value('rows'));
        Observer.Observe('WSN setup row', Cache.Value('setup row'));
        Observer.Observe('WSN write row', Cache.Value('write row'));
        Observer.Observe('WSN login row', Cache.Value('login row'));
        Observer.Observe('WSN test row', Cache.Value('test row'));
        Observer.Observe('WSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSN login writes', Cache.Value('login writes'));
        Observer.Observe('WSN login after load', Cache.Value('login after load'));
        Observer.Expect('WSN loaded', 'Yes');
        Observer.Expect('WSN loads', '1');
        Observer.Expect('WSN asked', 'Yes');
        Observer.Expect('WSN first ask is 2000000073', 'Yes');
        Observer.Expect('WSN filled by the first ask', 'Yes');
        Observer.Expect('WSN load saw a company', 'Yes');
        Observer.Expect('WSN load in Normal context', 'Yes');
        Observer.Expect('WSN load before company open', 'Yes');
        Observer.Expect('WSN load before login', 'Yes');
        Observer.Expect('WSN rows', '3');
        Observer.Expect('WSN setup row', 'Yes');
        Observer.Expect('WSN write row', 'Yes');
        Observer.Expect('WSN login row', 'No');
        Observer.Expect('WSN test row', 'Yes');
        Observer.Expect('WSN login saw loaded', 'No');
        Observer.Expect('WSN login writes', '0');
        Observer.Expect('WSN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_02_WEN_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEN";
    begin
        Observer.Observe('WEN loaded', Cache.Value('loaded'));
        Observer.Observe('WEN loads', Cache.Value('loads'));
        Observer.Observe('WEN asked', Cache.Value('asked'));
        Observer.Observe('WEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEN load before login', Cache.Value('load before login'));
        Observer.Observe('WEN rows', Cache.Value('rows'));
        Observer.Observe('WEN setup row', Cache.Value('setup row'));
        Observer.Observe('WEN write row', Cache.Value('write row'));
        Observer.Observe('WEN login row', Cache.Value('login row'));
        Observer.Observe('WEN test row', Cache.Value('test row'));
        Observer.Observe('WEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEN login writes', Cache.Value('login writes'));
        Observer.Observe('WEN login after load', Cache.Value('login after load'));
        Observer.Expect('WEN loaded', 'Yes');
        Observer.Expect('WEN loads', '1');
        Observer.Expect('WEN asked', 'Yes');
        Observer.Expect('WEN first ask is 2000000073', 'Yes');
        Observer.Expect('WEN filled by the first ask', 'Yes');
        Observer.Expect('WEN load saw a company', 'Yes');
        Observer.Expect('WEN load in Normal context', 'Yes');
        Observer.Expect('WEN load before company open', 'Yes');
        Observer.Expect('WEN load before login', 'Yes');
        Observer.Expect('WEN rows', '1');
        Observer.Expect('WEN setup row', 'No');
        Observer.Expect('WEN write row', 'No');
        Observer.Expect('WEN login row', 'No');
        Observer.Expect('WEN test row', 'Yes');
        Observer.Expect('WEN login saw loaded', 'No');
        Observer.Expect('WEN login writes', '0');
        Observer.Expect('WEN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_03_DSN_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSN";
    begin
        Observer.Observe('DSN loaded', Cache.Value('loaded'));
        Observer.Observe('DSN loads', Cache.Value('loads'));
        Observer.Observe('DSN asked', Cache.Value('asked'));
        Observer.Observe('DSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSN load before login', Cache.Value('load before login'));
        Observer.Observe('DSN rows', Cache.Value('rows'));
        Observer.Observe('DSN setup row', Cache.Value('setup row'));
        Observer.Observe('DSN write row', Cache.Value('write row'));
        Observer.Observe('DSN login row', Cache.Value('login row'));
        Observer.Observe('DSN test row', Cache.Value('test row'));
        Observer.Observe('DSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSN login writes', Cache.Value('login writes'));
        Observer.Observe('DSN login after load', Cache.Value('login after load'));
        Observer.Expect('DSN loaded', 'Yes');
        Observer.Expect('DSN loads', '1');
        Observer.Expect('DSN asked', 'Yes');
        Observer.Expect('DSN first ask is 2000000073', 'Yes');
        Observer.Expect('DSN filled by the first ask', 'Yes');
        Observer.Expect('DSN load saw a company', 'Yes');
        Observer.Expect('DSN load in Normal context', 'Yes');
        Observer.Expect('DSN load before company open', 'Yes');
        Observer.Expect('DSN load before login', 'Yes');
        Observer.Expect('DSN rows', '3');
        Observer.Expect('DSN setup row', 'Yes');
        Observer.Expect('DSN write row', 'Yes');
        Observer.Expect('DSN login row', 'No');
        Observer.Expect('DSN test row', 'Yes');
        Observer.Expect('DSN login saw loaded', 'No');
        Observer.Expect('DSN login writes', '0');
        Observer.Expect('DSN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_04_DEN_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEN";
    begin
        Observer.Observe('DEN loaded', Cache.Value('loaded'));
        Observer.Observe('DEN loads', Cache.Value('loads'));
        Observer.Observe('DEN asked', Cache.Value('asked'));
        Observer.Observe('DEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEN load before login', Cache.Value('load before login'));
        Observer.Observe('DEN rows', Cache.Value('rows'));
        Observer.Observe('DEN setup row', Cache.Value('setup row'));
        Observer.Observe('DEN write row', Cache.Value('write row'));
        Observer.Observe('DEN login row', Cache.Value('login row'));
        Observer.Observe('DEN test row', Cache.Value('test row'));
        Observer.Observe('DEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEN login writes', Cache.Value('login writes'));
        Observer.Observe('DEN login after load', Cache.Value('login after load'));
        Observer.Expect('DEN loaded', 'Yes');
        Observer.Expect('DEN loads', '1');
        Observer.Expect('DEN asked', 'Yes');
        Observer.Expect('DEN first ask is 2000000073', 'Yes');
        Observer.Expect('DEN filled by the first ask', 'Yes');
        Observer.Expect('DEN load saw a company', 'Yes');
        Observer.Expect('DEN load in Normal context', 'Yes');
        Observer.Expect('DEN load before company open', 'Yes');
        Observer.Expect('DEN load before login', 'Yes');
        Observer.Expect('DEN rows', '1');
        Observer.Expect('DEN setup row', 'No');
        Observer.Expect('DEN write row', 'No');
        Observer.Expect('DEN login row', 'No');
        Observer.Expect('DEN test row', 'Yes');
        Observer.Expect('DEN login saw loaded', 'No');
        Observer.Expect('DEN login writes', '0');
        Observer.Expect('DEN login after load', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WP_05_WSL_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSL";
    begin
        Observer.Observe('WSL loaded', Cache.Value('loaded'));
        Observer.Observe('WSL loads', Cache.Value('loads'));
        Observer.Observe('WSL asked', Cache.Value('asked'));
        Observer.Observe('WSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSL load before login', Cache.Value('load before login'));
        Observer.Observe('WSL rows', Cache.Value('rows'));
        Observer.Observe('WSL setup row', Cache.Value('setup row'));
        Observer.Observe('WSL write row', Cache.Value('write row'));
        Observer.Observe('WSL login row', Cache.Value('login row'));
        Observer.Observe('WSL test row', Cache.Value('test row'));
        Observer.Observe('WSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSL login writes', Cache.Value('login writes'));
        Observer.Observe('WSL login after load', Cache.Value('login after load'));
        Observer.Expect('WSL loaded', 'Yes');
        Observer.Expect('WSL loads', '1');
        Observer.Expect('WSL asked', 'Yes');
        Observer.Expect('WSL first ask is 2000000073', 'Yes');
        Observer.Expect('WSL filled by the first ask', 'Yes');
        Observer.Expect('WSL load saw a company', 'Yes');
        Observer.Expect('WSL load in Normal context', 'Yes');
        Observer.Expect('WSL load before company open', 'Yes');
        Observer.Expect('WSL load before login', 'Yes');
        Observer.Expect('WSL rows', '4');
        Observer.Expect('WSL setup row', 'Yes');
        Observer.Expect('WSL write row', 'Yes');
        Observer.Expect('WSL login row', 'Yes');
        Observer.Expect('WSL test row', 'Yes');
        Observer.Expect('WSL login saw loaded', 'Yes');
        Observer.Expect('WSL login writes', '1');
        Observer.Expect('WSL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_06_WEL_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEL";
    begin
        Observer.Observe('WEL loaded', Cache.Value('loaded'));
        Observer.Observe('WEL loads', Cache.Value('loads'));
        Observer.Observe('WEL asked', Cache.Value('asked'));
        Observer.Observe('WEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEL load before login', Cache.Value('load before login'));
        Observer.Observe('WEL rows', Cache.Value('rows'));
        Observer.Observe('WEL setup row', Cache.Value('setup row'));
        Observer.Observe('WEL write row', Cache.Value('write row'));
        Observer.Observe('WEL login row', Cache.Value('login row'));
        Observer.Observe('WEL test row', Cache.Value('test row'));
        Observer.Observe('WEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEL login writes', Cache.Value('login writes'));
        Observer.Observe('WEL login after load', Cache.Value('login after load'));
        Observer.Expect('WEL loaded', 'Yes');
        Observer.Expect('WEL loads', '1');
        Observer.Expect('WEL asked', 'Yes');
        Observer.Expect('WEL first ask is 2000000073', 'Yes');
        Observer.Expect('WEL filled by the first ask', 'Yes');
        Observer.Expect('WEL load saw a company', 'Yes');
        Observer.Expect('WEL load in Normal context', 'Yes');
        Observer.Expect('WEL load before company open', 'Yes');
        Observer.Expect('WEL load before login', 'Yes');
        Observer.Expect('WEL rows', '2');
        Observer.Expect('WEL setup row', 'No');
        Observer.Expect('WEL write row', 'No');
        Observer.Expect('WEL login row', 'Yes');
        Observer.Expect('WEL test row', 'Yes');
        Observer.Expect('WEL login saw loaded', 'Yes');
        Observer.Expect('WEL login writes', '1');
        Observer.Expect('WEL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_07_DSL_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSL";
    begin
        Observer.Observe('DSL loaded', Cache.Value('loaded'));
        Observer.Observe('DSL loads', Cache.Value('loads'));
        Observer.Observe('DSL asked', Cache.Value('asked'));
        Observer.Observe('DSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSL load before login', Cache.Value('load before login'));
        Observer.Observe('DSL rows', Cache.Value('rows'));
        Observer.Observe('DSL setup row', Cache.Value('setup row'));
        Observer.Observe('DSL write row', Cache.Value('write row'));
        Observer.Observe('DSL login row', Cache.Value('login row'));
        Observer.Observe('DSL test row', Cache.Value('test row'));
        Observer.Observe('DSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSL login writes', Cache.Value('login writes'));
        Observer.Observe('DSL login after load', Cache.Value('login after load'));
        Observer.Expect('DSL loaded', 'Yes');
        Observer.Expect('DSL loads', '1');
        Observer.Expect('DSL asked', 'Yes');
        Observer.Expect('DSL first ask is 2000000073', 'Yes');
        Observer.Expect('DSL filled by the first ask', 'Yes');
        Observer.Expect('DSL load saw a company', 'Yes');
        Observer.Expect('DSL load in Normal context', 'Yes');
        Observer.Expect('DSL load before company open', 'Yes');
        Observer.Expect('DSL load before login', 'Yes');
        Observer.Expect('DSL rows', '4');
        Observer.Expect('DSL setup row', 'Yes');
        Observer.Expect('DSL write row', 'Yes');
        Observer.Expect('DSL login row', 'Yes');
        Observer.Expect('DSL test row', 'Yes');
        Observer.Expect('DSL login saw loaded', 'Yes');
        Observer.Expect('DSL login writes', '1');
        Observer.Expect('DSL login after load', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WP_08_DEL_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEL";
    begin
        Observer.Observe('DEL loaded', Cache.Value('loaded'));
        Observer.Observe('DEL loads', Cache.Value('loads'));
        Observer.Observe('DEL asked', Cache.Value('asked'));
        Observer.Observe('DEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEL load before login', Cache.Value('load before login'));
        Observer.Observe('DEL rows', Cache.Value('rows'));
        Observer.Observe('DEL setup row', Cache.Value('setup row'));
        Observer.Observe('DEL write row', Cache.Value('write row'));
        Observer.Observe('DEL login row', Cache.Value('login row'));
        Observer.Observe('DEL test row', Cache.Value('test row'));
        Observer.Observe('DEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEL login writes', Cache.Value('login writes'));
        Observer.Observe('DEL login after load', Cache.Value('login after load'));
        Observer.Expect('DEL loaded', 'Yes');
        Observer.Expect('DEL loads', '1');
        Observer.Expect('DEL asked', 'Yes');
        Observer.Expect('DEL first ask is 2000000073', 'Yes');
        Observer.Expect('DEL filled by the first ask', 'Yes');
        Observer.Expect('DEL load saw a company', 'Yes');
        Observer.Expect('DEL load in Normal context', 'Yes');
        Observer.Expect('DEL load before company open', 'Yes');
        Observer.Expect('DEL load before login', 'Yes');
        Observer.Expect('DEL rows', '2');
        Observer.Expect('DEL setup row', 'No');
        Observer.Expect('DEL write row', 'No');
        Observer.Expect('DEL login row', 'Yes');
        Observer.Expect('DEL test row', 'Yes');
        Observer.Expect('DEL login saw loaded', 'Yes');
        Observer.Expect('DEL login writes', '1');
        Observer.Expect('DEL login after load', 'Yes');
        Observer.Verify();
    end;

}

