// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/LwXaLoginWrapper.al (tables 98900-98903, wrappers
//   98904-98907, kept holder 98908, ask log 98909, caches 98910, 98911, 98913, loader 98912, OnAfterLogin subscribers 98915, 98916);
//   tables 70890, 70891 and codeunits 70892-70894 of this app (below).
// Probe (al-runner issue 9699): what the test session sees of SingleInstance caches of a dependency app that the app's login
//   subscribers fill only through the app's own wrapper of the Global Triggers events (no direct call). Cells:
//   W1. wrapper bound automatically, setup table EMPTY: five Booleans (Checked, Activated, Loaded, MonLoaded, Disabled), the table
//       that loaded the cache, and three temporary Records: TempMon (no filter), TempSub (Clear() then a filter on "Company Name",
//       no rows) and TempUnused (never touched): rows, rows in the current view, GetFilters and current key.
//   W2. wrapper bound automatically, setup SEEDED (activation read always true): the same globals, TempMon with two rows and no
//       filter, TempSub with a filter and three rows of which two match it; the insert and modify events of the watched tables from
//       one login subscriber (one insert) and from a second one (one insert and one modify).
//   W3. the same cache shape behind manual wrappers: never bound; bound by the first login subscriber through a local variable;
//       bound through a global of a SingleInstance codeunit.
//   W4. which of the probe's tables and of the test runner's tables (130450 "Test Method Line", 130451 "AL Test Suite") the session
//       asks through the wrapper, and inside which login subscriber.
//   W5. a test's writes after the login: inserts and a modify on a table the seeded cache watches (70890), an insert on a table no
//       cache watches (70891); what each cache notes.
//   Each cell is read in the first tests of codeunit A, after the test writes in codeunit A, and in codeunit B.
// Measured on local BC on Linux legs 27.5, 28.5 and 29.0 (the CI leg setup, fresh stack per leg, the hub test runner); same values on
//   all three. The first leg's sessions were of the kind where Microsoft's login code writes "User Login" (9008) first. A second
//   local leg on the same three majors (2026-11-29, runner issue 9699: the test codeunits run three times in a row, the empty
//   cache's load table ignored and named by a local-only test) also measured the other kind: in the first run the cache loaded on
//   9008, in the second and third runs (new sessions seconds after the last login) on 98456 "LT LM XA Write", the first partner
//   write of the login (LmXaMemoShapes.al), inside a login subscriber. Every other W1 value was the same in both kinds; the
//   assertions do not depend on the kind of session.
// BC result:
//   W1. Checked Yes, Activated No, Loaded Yes, MonLoaded Yes, Disabled No. The cache was loaded by an insert or modify event of a table
//       that is not this probe's (9008 in the measured sessions: other XApp A probes answer true for 9008 and for their own tables), so
//       a wrapper cache also loads on events caused by other apps' and Microsoft's writes. TempMon: 0 rows, no filter, key 0. TempSub:
//       0 rows, filter "Company Name: ''", empty key. TempUnused: 0 rows, no filter, key 0. Nothing written. The same after the test's
//       writes and in codeunit B (the load ran once).
//   W2. Checked, Activated, Loaded and InsertSeen Yes, Disabled No. TempMon: 2 rows (70890, 98902), no filter, current key 98902 (the
//       last successful Get) after the login and 70890 after the test's writes. TempSub: 3 rows, 2 in the view, filter
//       "Company Name: ''", current key S3|X (the last inserted row, outside the filter). TempUnused: 0 rows. Events: I98902 (first
//       login subscriber), I98902 and M98902 (second login subscriber); the row of 98903 raises nothing for this cache.
//   W3. Never bound: nothing loaded, never asked, nothing written. Bound through a local variable of the first login subscriber: asked
//       only for 98902 and noted only that subscriber's insert (the binding ends when the subscriber returns); the test's writes ask
//       it nothing (0 asks). Bound through a SingleInstance global: stays bound into the test session (Bound Yes), asked for 98902,
//       98903, then in the test 70890 and 70891 (2 asks by the test's writes), noted every insert and modify of 98902 and 70890.
//   W4. The markers come in subscriber order (L1, L2, end). 98902 is asked inside the first login subscriber, 98903 inside the second,
//       70890 and 70891 only in the test. 130450 and 130451 are not asked before the login and at most once after it, through the
//       wrapper (corpus probe LsLoginSubscriberTests.al cell D: the count depends on the test runner).
//   W5. The test's two inserts and its modify on 70890 reach the seeded and the kept cache (I70890;I70890;M70890); the insert on 70891
//       (no cache answers true) reaches no cache; the empty cache stays as it was. Codeunit B sees the same values.
//   Not measured: a session whose first write event comes from this probe's own tables (98902); the
//   websocket runner's 130450 ask reaching a cache that answers true for 130450 (not asked here on purpose: such an answer raises the
//   database events of the runner's rows for every subscriber in the corpus run).
// BC versions: 27 - 29

table 70890 "LT LW Watched"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 70891 "LT LW Fresh"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: both test codeunits read the XApp A caches; what the second one sees of the first one's writes is the probe.
codeunit 70892 "LT LW Reader"
{
    procedure ObserveEmpty(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        Cache: Codeunit "LT LW XA Cache Empty";
    begin
        Observer.Observe(Prefix + 'empty flags', Cache.RawFlags());
        // The first insert or modify event the wrapper passes on loads it. Which table that is depends on the kind of session
        // (Microsoft's login code writes "User Login" 9008 first in some sessions) and on the other login subscribers of XApp A that
        // write watched tables before this probe's subscribers: only whether a table of this probe loaded it is asserted.
        Observer.Observe(Prefix + 'empty loaded', Format(Cache.RawLoadTable() <> 0));
        Observer.Observe(Prefix + 'empty loaded by a table of this probe', Format(Cache.RawLoadTable() in [98902, 98903, 70890, 70891]));
        Observer.Observe(Prefix + 'empty mon', Cache.RawMon());
        Observer.Observe(Prefix + 'empty sub', Cache.RawSub());
        Observer.Observe(Prefix + 'empty unused', Cache.RawUnused());
        Observer.Observe(Prefix + 'empty written', Cache.RawWritten());
    end;

    procedure ObserveSeeded(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        Cache: Codeunit "LT LW XA Cache Seeded";
    begin
        Observer.Observe(Prefix + 'seeded flags', Cache.RawFlags());
        Observer.Observe(Prefix + 'seeded mon', Cache.RawMon());
        Observer.Observe(Prefix + 'seeded sub', Cache.RawSub());
        Observer.Observe(Prefix + 'seeded unused', Cache.RawUnused());
        Observer.Observe(Prefix + 'seeded written', Cache.RawWritten());
    end;

    procedure ObserveManual(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        Cache: Codeunit "LT LW XA Cache Manual";
        Holder: Codeunit "LT LW XA Kept Holder";
    begin
        Observer.Observe(Prefix + 'never', Cache.RawNever());
        Observer.Observe(Prefix + 'local', Cache.RawLocal());
        Observer.Observe(Prefix + 'kept', Cache.RawKept());
        Observer.Observe(Prefix + 'kept bound', Holder.RawBound());
    end;

    procedure ObserveAsks(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    begin
        Observer.Observe(Prefix + 'marks', Marks());
        Observer.Observe(Prefix + 'windows', Windows());
        ObserveRunnerTable(Observer, Prefix, 130450);
        ObserveRunnerTable(Observer, Prefix, 130451);
    end;

    local procedure ObserveRunnerTable(var Observer: Codeunit "Probe Observer"; Prefix: Text; TableId: Integer)
    var
        AskLog: Codeunit "LT LW XA Ask Log";
        Entry: Text;
        I: Integer;
        Before: Integer;
        After: Integer;
        First: Integer;
        Last: Integer;
    begin
        Entry := 'T' + Format(TableId);
        First := MarkIndex('L1');
        Last := MarkIndex('E');
        for I := 1 to AskLog.EntryCount() do
            if AskLog.EntryAt(I) = Entry then
                if (First = 0) or (I < First) then
                    Before += 1
                else
                    if I > Last then
                        After += 1;
        Observer.Observe(Prefix + Format(TableId) + ' asked before login', Format(Before));
        // How often depends on the test runner (with the hub runner no ask in the test session, with the websocket runner 130450 once,
        // corpus probe LsLoginSubscriberTests.al cell D): only the bound is asserted.
        Observer.Observe(Prefix + Format(TableId) + ' asked after login at most once', Format(After <= 1));
    end;

    local procedure Marks(): Text
    var
        AskLog: Codeunit "LT LW XA Ask Log";
        I: Integer;
        Entry: Text;
        Result: Text;
    begin
        for I := 1 to AskLog.EntryCount() do begin
            Entry := AskLog.EntryAt(I);
            if Entry.StartsWith('M') then
                Result += Entry.Substring(2) + ';';
        end;
        exit(Result);
    end;

    // From the first marker on: each marker, then the asks of the probe's own tables (98902, 98903, 70890, 70891) up to the next marker.
    procedure Windows(): Text
    var
        AskLog: Codeunit "LT LW XA Ask Log";
        I: Integer;
        Entry: Text;
        Result: Text;
    begin
        for I := 1 to AskLog.EntryCount() do begin
            Entry := AskLog.EntryAt(I);
            if Entry.StartsWith('M') then
                Result += '|' + Entry.Substring(2) + ':'
            else
                if Entry in ['T98902', 'T98903', 'T70890', 'T70891'] then
                    Result += Entry + ',';
        end;
        exit(Result);
    end;

    local procedure MarkIndex(Tag: Text): Integer
    var
        AskLog: Codeunit "LT LW XA Ask Log";
        I: Integer;
    begin
        for I := 1 to AskLog.EntryCount() do
            if AskLog.EntryAt(I) = 'M' + Tag then
                exit(I);
        exit(0);
    end;

    procedure LocalAskCount(): Integer
    var
        Cache: Codeunit "LT LW XA Cache Manual";
    begin
        exit(Cache.LocalAskCount());
    end;

    procedure KeptAskCount(): Integer
    var
        Cache: Codeunit "LT LW XA Cache Manual";
    begin
        exit(Cache.KeptAskCount());
    end;
}

codeunit 70893 "LT LW Login Wrapper A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WrapperEmptySetup_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveEmpty(Observer, '');
        Observer.Expect('empty flags', 'Yes,No,Yes,Yes,No');
        Observer.Expect('empty loaded', 'Yes');
        Observer.Expect('empty loaded by a table of this probe', 'No');
        Observer.Expect('empty mon', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('empty sub', 'rows 0, in view 0, filters Company Name: '''', key |');
        Observer.Expect('empty unused', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('empty written', '');
        Observer.Verify();
    end;

    [Test]
    procedure WrapperSeededSetup_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveSeeded(Observer, '');
        Observer.Expect('seeded flags', 'Yes,Yes,Yes,Yes,No');
        Observer.Expect('seeded mon', 'rows 2, in view 2, filters , key 98902, ids 70890;98902;');
        Observer.Expect('seeded sub', 'rows 3, in view 2, filters Company Name: '''', key S3|X');
        Observer.Expect('seeded unused', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('seeded written', 'I98902;I98902;M98902;');
        Observer.Verify();
    end;

    [Test]
    procedure ManualWrappers_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveManual(Observer, '');
        Observer.Expect('never', 'loaded No, asked No, rows 0, written ');
        Observer.Expect('local', 'loaded Yes, asked 98902;, rows 2, written I98902;');
        Observer.Expect('kept', 'loaded Yes, asked 98902;98903;, rows 2, written I98902;I98902;M98902;');
        Observer.Expect('kept bound', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WrapperAsks_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveAsks(Observer, '');
        Observer.Expect('marks', 'L1;L2;E;');
        Observer.Expect('windows', '|L1:T98902,|L2:T98903,|E:');
        Observer.Expect('130450 asked before login', '0');
        Observer.Expect('130450 asked after login at most once', 'Yes');
        Observer.Expect('130451 asked before login', '0');
        Observer.Expect('130451 asked after login at most once', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WrapperEmptySetup_SecondTest()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveEmpty(Observer, '');
        Observer.Expect('empty flags', 'Yes,No,Yes,Yes,No');
        Observer.Expect('empty loaded', 'Yes');
        Observer.Expect('empty loaded by a table of this probe', 'No');
        Observer.Expect('empty mon', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('empty sub', 'rows 0, in view 0, filters Company Name: '''', key |');
        Observer.Expect('empty unused', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('empty written', '');
        Observer.Verify();
    end;

    [Test]
    procedure TestWrites_WatchedAndFresh()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
        Watched: Record "LT LW Watched";
        Fresh: Record "LT LW Fresh";
        LocalBefore: Integer;
        KeptBefore: Integer;
    begin
        LocalBefore := Reader.LocalAskCount();
        KeptBefore := Reader.KeptAskCount();
        Watched.DeleteAll();
        Fresh.DeleteAll();
        Watched.Init();
        Watched."Entry No." := 0;
        Watched.Tag := 'W1';
        Watched.Insert();
        Watched.Init();
        Watched."Entry No." := 0;
        Watched.Tag := 'W2';
        Watched.Insert();
        Watched.Tag := 'W2m';
        Watched.Modify();
        Fresh.Init();
        Fresh."Entry No." := 0;
        Fresh.Tag := 'F1';
        Fresh.Insert();
        Observer.Observe('local asks by the test writes', Format(Reader.LocalAskCount() - LocalBefore));
        Observer.Observe('kept asks by the test writes', Format(Reader.KeptAskCount() - KeptBefore));
        Reader.ObserveEmpty(Observer, 'after writes: ');
        Reader.ObserveSeeded(Observer, 'after writes: ');
        Reader.ObserveManual(Observer, 'after writes: ');
        Observer.Observe('after writes: windows', Reader.Windows());
        Watched.DeleteAll();
        Fresh.DeleteAll();
        Observer.Expect('local asks by the test writes', '0');
        Observer.Expect('kept asks by the test writes', '2');
        Observer.Expect('after writes: empty flags', 'Yes,No,Yes,Yes,No');
        Observer.Expect('after writes: empty loaded', 'Yes');
        Observer.Expect('after writes: empty loaded by a table of this probe', 'No');
        Observer.Expect('after writes: empty mon', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('after writes: empty sub', 'rows 0, in view 0, filters Company Name: '''', key |');
        Observer.Expect('after writes: empty unused', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('after writes: empty written', '');
        Observer.Expect('after writes: seeded flags', 'Yes,Yes,Yes,Yes,No');
        Observer.Expect('after writes: seeded mon', 'rows 2, in view 2, filters , key 70890, ids 70890;98902;');
        Observer.Expect('after writes: seeded sub', 'rows 3, in view 2, filters Company Name: '''', key S3|X');
        Observer.Expect('after writes: seeded unused', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('after writes: seeded written', 'I98902;I98902;M98902;I70890;I70890;M70890;');
        Observer.Expect('after writes: never', 'loaded No, asked No, rows 0, written ');
        Observer.Expect('after writes: local', 'loaded Yes, asked 98902;, rows 2, written I98902;');
        Observer.Expect('after writes: kept', 'loaded Yes, asked 98902;98903;70890;70891;, rows 2, written I98902;I98902;M98902;I70890;I70890;M70890;');
        Observer.Expect('after writes: kept bound', 'Yes');
        Observer.Expect('after writes: windows', '|L1:T98902,|L2:T98903,|E:T70890,T70891,');
        Observer.Verify();
    end;
}

codeunit 70894 "LT LW Login Wrapper B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WrapperCaches_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveEmpty(Observer, 'B ');
        Reader.ObserveSeeded(Observer, 'B ');
        Observer.Expect('B empty flags', 'Yes,No,Yes,Yes,No');
        Observer.Expect('B empty loaded', 'Yes');
        Observer.Expect('B empty loaded by a table of this probe', 'No');
        Observer.Expect('B empty mon', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('B empty sub', 'rows 0, in view 0, filters Company Name: '''', key |');
        Observer.Expect('B empty unused', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('B empty written', '');
        Observer.Expect('B seeded flags', 'Yes,Yes,Yes,Yes,No');
        Observer.Expect('B seeded mon', 'rows 2, in view 2, filters , key 70890, ids 70890;98902;');
        Observer.Expect('B seeded sub', 'rows 3, in view 2, filters Company Name: '''', key S3|X');
        Observer.Expect('B seeded unused', 'rows 0, in view 0, filters , key 0');
        Observer.Expect('B seeded written', 'I98902;I98902;M98902;I70890;I70890;M70890;');
        Observer.Verify();
    end;

    [Test]
    procedure WrapperManualAndAsks_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveManual(Observer, 'B ');
        Reader.ObserveAsks(Observer, 'B ');
        Observer.Expect('B never', 'loaded No, asked No, rows 0, written ');
        Observer.Expect('B local', 'loaded Yes, asked 98902;, rows 2, written I98902;');
        Observer.Expect('B kept', 'loaded Yes, asked 98902;98903;70890;70891;, rows 2, written I98902;I98902;M98902;I70890;I70890;M70890;');
        Observer.Expect('B kept bound', 'Yes');
        Observer.Expect('B marks', 'L1;L2;E;');
        Observer.Expect('B windows', '|L1:T98902,|L2:T98903,|E:T70890,T70891,');
        Observer.Expect('B 130450 asked before login', '0');
        Observer.Expect('B 130450 asked after login at most once', 'Yes');
        Observer.Expect('B 130451 asked before login', '0');
        Observer.Expect('B 130451 asked after login at most once', 'Yes');
        Observer.Verify();
    end;
}
