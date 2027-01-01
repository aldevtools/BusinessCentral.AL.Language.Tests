// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 54530 and 54534, log 54531 and subscribers 54532 below.
// Probe (al-runner issue 9977, pre-login asks): which Global Triggers asks (Global Triggers.GetDatabaseTableTriggerSetup, one per
//   table and session) a test session makes from its start until Company Triggers.OnCompanyOpenCompleted, and where they fall
//   against OnCompanyOpen, System Initialization.OnAfterLogin and OnCompanyOpenCompleted. Cells:
//   - every ask in that window: was a company open, was the execution context Normal (Change Log Management fills its
//     setup cache at the first ask with a company in Normal context);
//   - the ask for User Login (9008), which Microsoft's System Initialization writes in its OnAfterLogin subscriber for
//     interactive client types only (Web, Windows, Desktop, Tablet, Phone): asked iff the session's client type is interactive
//     (a relation; the client type itself is not asserted), and where it falls;
//   - the test runner's tables 130450 and 130451: asked before the login or not;
//   - a login subscriber that writes its own table: when that table is asked, and how often;
//   - a test that writes a table twice: asked once.
// BC result (corpus CI route, a fresh database as on a CI container; measured on 27.5, 28.5 and 29.0, 28.5 and 29.0 identical):
//   Every ask until OnCompanyOpenCompleted sees a company and the Normal execution context, so Microsoft's lazy caches that the ask
//   subscribers fill (Change Log Management) fill at the first ask, before the login. Each table is asked once. Tables 130450 and 130451
//   are not asked before the login. A login subscriber's write to its own table is asked once, inside that subscriber. A test that
//   writes a fresh table asks once (at its DeleteAll), and two inserts add no ask. The marks come in the order company open, login
//   start, login end, company open completed.
//   27.5: one ask comes before OnCompanyOpen (a platform write, User Personalization 2000000073 in the standalone measurement), and
//   User Login (9008) is asked once in the window, between OnCompanyOpen and OnCompanyOpenCompleted (inside System Initialization's own
//   OnAfterLogin subscriber), which Microsoft's subscriber does for interactive client types only.
//   28.5 and 29.0: no ask comes before OnCompanyOpen, and User Login is asked once in the window (inside System Initialization's own
//   OnAfterLogin subscriber, as on 27.5). This count was first asserted as 0; no CI run had ever read 0. The corpus CI route (altool)
//   read 1 in all six jobs that reached the cell (28.5 and 29.0 in three runs on three days). The relation "asked iff the client type is
//   interactive" is asserted on 27.5 only: on 28.5 and 29.0 the client type of the route is not pinned, so only the count is asserted
//   there, and the count is a CI-route fact. The asks of the standalone measurement below were taken on another test route (page
//   130455 and 130450 of BcContainerHelper); the session start differs between routes and versions, so these cells describe the corpus CI route (websocket runner on
//   27.5, altool on 28.5 and 29.0) and are guarded by version.
// Measured outside CI (standalone apps, same versions): on the BcContainerHelper route (page 130455, 130450, client type Web,
//   fresh database) the asks before the test app's OnAfterLogin are 2000000073, then 9008, 9150, 9152, 9151, 9153, 472,
//   2000000175, 2000000184, 2000000185, 1990, 3712, 1997, 1991, 1992, 1996; after the login only 130450 is asked before the
//   first test. On a long-lived database (Web client) only 9008 is asked before the login. In an API session (client type Api)
//   no table is asked before the login. The asks of the fresh database come from first-login writes, so their set depends on the
//   database state; these counts are not asserted here.
// Not measured: a background session, a login subscriber that fails, other non-interactive client types (SOAP, OData).
// BC versions: 27 - 29

table 54530 "LT PLA Login Row"
{
    DataClassification = SystemMetadata;
    InherentEntitlements = RIMDX;
    InherentPermissions = RIMDX;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 54534 "LT PLA Test Row"
{
    DataClassification = SystemMetadata;
    InherentEntitlements = RIMDX;
    InherentPermissions = RIMDX;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 54531 "LT PLA Log"
{
    SingleInstance = true;

    var
        Counter: Integer;
        MarkNames: List of [Text];
        MarkSeqs: List of [Integer];
        AskSeqs: List of [Integer];
        AskTables: List of [Integer];
        AskCompany: List of [Boolean];
        AskNormal: List of [Boolean];

    procedure Mark(Name: Text)
    begin
        Counter += 1;
        MarkNames.Add(Name);
        MarkSeqs.Add(Counter);
    end;

    procedure Ask(TableId: Integer)
    begin
        Counter += 1;
        AskSeqs.Add(Counter);
        AskTables.Add(TableId);
        AskCompany.Add(CompanyName() <> '');
        AskNormal.Add(GetExecutionContext() = ExecutionContext::Normal);
    end;

    // Sequence number of the first mark with this name; 0 when not made.
    procedure MarkSeq(Name: Text): Integer
    var
        Index: Integer;
    begin
        Index := MarkNames.IndexOf(Name);
        if Index = 0 then
            exit(0);
        exit(MarkSeqs.Get(Index));
    end;

    // The first marks of each name, in the order they were made, joined by '<'.
    procedure MarkOrder(): Text
    var
        Seen: List of [Text];
        Result: Text;
        Index: Integer;
    begin
        for Index := 1 to MarkNames.Count() do
            if not Seen.Contains(MarkNames.Get(Index)) then begin
                Seen.Add(MarkNames.Get(Index));
                if Result <> '' then
                    Result += ' < ';
                Result += MarkNames.Get(Index);
            end;
        exit(Result);
    end;

    procedure AsksBefore(Seq: Integer): Integer
    var
        Index, Total : Integer;
    begin
        for Index := 1 to AskSeqs.Count() do
            if AskSeqs.Get(Index) < Seq then
                Total += 1;
        exit(Total);
    end;

    procedure AsksForBefore(TableId: Integer; Seq: Integer): Integer
    var
        Index, Total : Integer;
    begin
        for Index := 1 to AskSeqs.Count() do
            if (AskTables.Get(Index) = TableId) and (AskSeqs.Get(Index) < Seq) then
                Total += 1;
        exit(Total);
    end;

    procedure AsksFor(TableId: Integer): Integer
    begin
        exit(AsksForBefore(TableId, Counter + 1));
    end;

    // Sequence number of the first ask for the table; 0 when not asked.
    procedure FirstAskSeq(TableId: Integer): Integer
    var
        Index: Integer;
    begin
        Index := AskTables.IndexOf(TableId);
        if Index = 0 then
            exit(0);
        exit(AskSeqs.Get(Index));
    end;

    procedure AllBeforeSawCompany(Seq: Integer): Boolean
    var
        Index: Integer;
    begin
        for Index := 1 to AskSeqs.Count() do
            if (AskSeqs.Get(Index) < Seq) and not AskCompany.Get(Index) then
                exit(false);
        exit(true);
    end;

    procedure AllBeforeNormal(Seq: Integer): Boolean
    var
        Index: Integer;
    begin
        for Index := 1 to AskSeqs.Count() do
            if (AskSeqs.Get(Index) < Seq) and not AskNormal.Get(Index) then
                exit(false);
        exit(true);
    end;

    procedure EachTableOnceBefore(Seq: Integer): Boolean
    var
        Index: Integer;
    begin
        for Index := 1 to AskSeqs.Count() do
            if AskSeqs.Get(Index) < Seq then
                if AsksForBefore(AskTables.Get(Index), Seq) <> 1 then
                    exit(false);
        exit(true);
    end;

    procedure IsCompanyOf(TableId: Integer): Boolean
    var
        Index: Integer;
    begin
        Index := AskTables.IndexOf(TableId);
        exit(AskCompany.Get(Index));
    end;
}

codeunit 54532 "LT PLA Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure NoteAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Log: Codeunit "LT PLA Log";
    begin
        Log.Ask(TableId);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure NoteCompanyOpen()
    var
        Log: Codeunit "LT PLA Log";
    begin
        Log.Mark('company open');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure NoteCompanyOpenCompleted()
    var
        Log: Codeunit "LT PLA Log";
    begin
        Log.Mark('company open completed');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure WriteOnAfterLogin()
    var
        Log: Codeunit "LT PLA Log";
        Row: Record "LT PLA Login Row";
    begin
        // Only the test session's login is probed. The worker of a page background task (client type ChildSession, see
        // BjNoClientRecords.al) and a StartSession session (Background) log in too; the write to the row failed there (permissions,
        // read-only session) and its error stayed the worker's last error, which TestSessionHoldsLastError_* of "LEW Tests" and
        // "LWO Tests" (BgTaskWorkerLastError.al) read.
        if CurrentClientType() in [ClientType::ChildSession, ClientType::Background] then
            exit;
        Log.Mark('login start');
        if Row.Get(1) then
            Row.Delete();
        Row.Init();
        Row."No." := 1;
        Row.Insert();
        Log.Mark('login end');
    end;
}

codeunit 54533 "LT PLA PreLogin Ask"
{
    Subtype = Test;

#if not BC28PLUS
    local procedure IsInteractive(): Boolean
    begin
        exit(CurrentClientType() in [ClientType::Web, ClientType::Windows, ClientType::Desktop, ClientType::Tablet, ClientType::Phone]);
    end;
#endif

    [Test]
    procedure PLA_01_AsksUntilCompanyOpenCompleted()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PLA Log";
        Opened, Done, LoginStart, LoginEnd, UserLoginAsk, OwnAsk : Integer;
    begin
        Opened := Log.MarkSeq('company open');
        Done := Log.MarkSeq('company open completed');
        LoginStart := Log.MarkSeq('login start');
        LoginEnd := Log.MarkSeq('login end');
        UserLoginAsk := Log.FirstAskSeq(9008);
        OwnAsk := Log.FirstAskSeq(Database::"LT PLA Login Row");
        Observer.Observe('marks in order', Log.MarkOrder());
        Observer.Observe('asks before company open', Format(Log.AsksBefore(Opened)));
        Observer.Observe('every ask until open completed saw a company', Format(Log.AllBeforeSawCompany(Done)));
        Observer.Observe('every ask until open completed in Normal context', Format(Log.AllBeforeNormal(Done)));
        Observer.Observe('each table asked once until open completed', Format(Log.EachTableOnceBefore(Done)));
#if not BC28PLUS
        Observer.Observe('User Login asked until open completed = interactive client', Format((Log.AsksForBefore(9008, Done) = 1) = IsInteractive()));
#endif
        Observer.Observe('asks for User Login until open completed', Format(Log.AsksForBefore(9008, Done)));
        Observer.Observe('User Login ask, when made, between company open and open completed', Format((UserLoginAsk = 0) or ((UserLoginAsk > Opened) and (UserLoginAsk < Done))));
        Observer.Observe('asks for 130450 before login start', Format(Log.AsksForBefore(130450, LoginStart)));
        Observer.Observe('asks for 130451 before login start', Format(Log.AsksForBefore(130451, LoginStart)));
        Observer.Observe('asks for own login table', Format(Log.AsksFor(Database::"LT PLA Login Row")));
        Observer.Observe('own login table asked inside own login subscriber', Format((OwnAsk > LoginStart) and (OwnAsk < LoginEnd)));
        Observer.Expect('marks in order', 'company open < login start < login end < company open completed');
#if BC28PLUS
        Observer.Expect('asks before company open', '0');
#else
        Observer.Expect('asks before company open', '1');
#endif
        Observer.Expect('every ask until open completed saw a company', 'Yes');
        Observer.Expect('every ask until open completed in Normal context', 'Yes');
        Observer.Expect('each table asked once until open completed', 'Yes');
#if BC28PLUS
        Observer.Expect('asks for User Login until open completed', '1');
#else
        Observer.Expect('User Login asked until open completed = interactive client', 'Yes');
        Observer.Expect('asks for User Login until open completed', '1');
#endif
        Observer.Expect('User Login ask, when made, between company open and open completed', 'Yes');
        Observer.Expect('asks for 130450 before login start', '0');
        Observer.Expect('asks for 130451 before login start', '0');
        Observer.Expect('asks for own login table', '1');
        Observer.Expect('own login table asked inside own login subscriber', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PLA_02_TestWritesATableTwice()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PLA Log";
        Row: Record "LT PLA Test Row";
        Before: Integer;
    begin
        Row.DeleteAll();
        Before := Log.AsksFor(Database::"LT PLA Test Row");
        Row.Init();
        Row."No." := 1;
        Row.Insert();
        Row.Init();
        Row."No." := 2;
        Row.Insert();
        Observer.Observe('asks for the table before the inserts', Format(Before));
        Observer.Observe('asks for the table after two inserts', Format(Log.AsksFor(Database::"LT PLA Test Row")));
        Observer.Observe('that ask saw a company', Format(Log.IsCompanyOf(Database::"LT PLA Test Row")));
        Observer.Expect('asks for the table before the inserts', '1');
        Observer.Expect('asks for the table after two inserts', '1');
        Observer.Expect('that ask saw a company', 'Yes');
        Observer.Verify();
    end;
}
