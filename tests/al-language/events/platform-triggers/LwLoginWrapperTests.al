// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/LwXaLoginWrapper.al (tables 98900-98903, wrappers
//   98904-98907, kept holder 98908, ask log 98909, caches 98910, 98911, 98913, loader 98912, OnAfterLogin subscribers 98915, 98916);
//   tables 70890, 70891 and codeunits 70892-70894 of this app (below).
// Probe (al-runner issue 9512): what the test session sees of SingleInstance caches of a dependency app that the app's login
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
        Observer.Observe(Prefix + 'empty load table (local only)', Format(Cache.RawLoadTable()));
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
        Observer.Finish();
    end;

    [Test]
    procedure WrapperSeededSetup_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveSeeded(Observer, '');
        Observer.Finish();
    end;

    [Test]
    procedure ManualWrappers_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveManual(Observer, '');
        Observer.Finish();
    end;

    [Test]
    procedure WrapperAsks_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveAsks(Observer, '');
        Observer.Finish();
    end;

    [Test]
    procedure WrapperEmptySetup_SecondTest()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveEmpty(Observer, '');
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;

    [Test]
    procedure WrapperManualAndAsks_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LW Reader";
    begin
        Reader.ObserveManual(Observer, 'B ');
        Reader.ObserveAsks(Observer, 'B ');
        Observer.Finish();
    end;
}
