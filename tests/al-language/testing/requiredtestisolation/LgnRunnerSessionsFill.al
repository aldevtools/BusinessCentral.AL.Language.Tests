// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-sessionid-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issue 9538, follow-up of corpus PR 1657 / LgnRunnerSessions.al): what a runner codeunit (130450) sees of the rows
//   that the OnRun of earlier codeunits wrote.
// Harness (see testing/requiredtestisolation/RqIsolationModes.al and LgnRunnerSessions.al): a Disabled codeunit without handlers runs through the
//   TestRunnerHub first; every other codeunit runs afterwards under 130450 through Test Suite Mgt. (page 130455 RunNextTest), after
//   a discovery pass that runs each OnRun once in ANOTHER session (corpus issue 1817: the route decides what a later codeunit sees; the
//   route of the other kinds, discovery in the same session and the plain hub for every codeunit, is not measured here).
// Fixture: the login subscriber (87626) writes one LOGIN row per login of a Web client session into table 87621 (AutoIncrement key),
//   87623 (the writer 87636 deletes its session's row in OnRun) and 87624 (the writer 87637 renames it in OnRun; the key is the session
//   id). The writers insert in OnRun, with SessionId() and "Web Client" = (CurrentClientType() = Web): 87631 (FIRST) and 87633 (INSERT)
//   into 87621, 87634 (CHCO) into 87621 through ChangeCompany (the other company of the database), 87635 (GLOB) into 87622
//   (DataPerCompany = false). A SingleInstance memo (87627) keeps the login calls, the writers that ran (in id order on the
//   websocket runner) and what each writer saw right after its change. 87632 reads before the writers (after 87631), 87638 and 87639
//   (a MessageHandler, TestPermissions = Disabled) read after all of them; 87630 is the Disabled hub codeunit.
// Measured (27.5, 28.5 and 29.0, local BC on Linux, a standalone extension run through the CI harness, 2026-12-02), same values on all:
//   - Fill rows: every writer's OnRun also ran once during the discovery pass, and its row stays: a runner codeunit reads 1 row of
//     the kind from another session (INSERT, FIRST, GLOB; CHCO 1 in the other company), also in 87632 that runs before the writers
//     (except FIRST: 87631 itself, which has the lowest id, reads 1 own and 1 fill row). That session is not a Web client session (the
//     row's Web Client = No) and is not active now. The hub codeunit, which runs before the discovery, reads 0 of every kind.
//   - The row the OnRun of a runner codeunit inserts is seen by its own test (own session 1, fill row 1, so 2 of the kind) and not by
//     any later runner codeunit (own session 0, only the fill row 1 left); with ChangeCompany the same in the other company (own test 2,
//     later 1, nothing in this company); with DataPerCompany = false the same. 87631, the first runner codeunit of this run, behaves like
//     the others (the login ran before its OnRun: login calls 1).
//   - The OnRun that deletes the session's LOGIN row sees 0 right after the delete, its own test reads 0, and every later runner
//     codeunit reads 1 again (rolled back). The OnRun that renames it sees the new key (1 at the new key), its own test reads 0 at the
//     old key and 1 at the new key, and every later codeunit reads 1 at the old key and 0 at the new key.
//   - AutoIncrement after the rollback: a later runner codeunit that inserts a row gets an Entry No. 3 above the highest it can see (2 above
//     for the DataPerCompany = false table): the numbers the rolled back rows of 87631 and 87633 (and 87635) took are not given back.
// Not asserted: the position of each codeunit beyond the memo count (it ran in id order on every local leg), the unfiltered row counts
//   of the other company (environment). Not measured: a second company that exists in CI only; discovery in the same session; the
//   plain hub route for the runner codeunits; Commit() in OnRun (LgnRunnerSessions.al); which codeunit of a full run ran the login (87631 is
//   first only when no other file's codeunit runs before it).
// Object ids 87621-87639.
// BC versions: 27.5, 28.5, 29.0 (same values); the hub codeunit 87630 only on 28.5 and 29.0 (#if BC28PLUS: the 27.5 legs have no TestRunnerHub, so it runs
//   under 130450 after the discovery pass; CI 2026-12-02, 27.5: INSERT rows 1 where the hub route reads 0; the other 27.5 cells are not measured)

// local object: the rows the login of a test session writes and the rows the OnRun of the writer codeunits insert
table 87621 "LGN RF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Session Id"; Integer) { }
        field(3; Kind; Code[10]) { }
        field(4; "Web Client"; Boolean) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: the same shape, but one table for all companies
table 87622 "LGN RF Global Row"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Session Id"; Integer) { }
        field(3; Kind; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: the login row that the delete writer removes
table 87623 "LGN RF Delete Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Session Id"; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: the login row that the rename writer renames
table 87624 "LGN RF Rename Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Session Id"; Integer) { }
        field(2; Note; Code[10]) { }
    }

    keys
    {
        key(PK; "Session Id") { Clustered = true; }
    }
}

// local object: the subscriber exists to be run by the login of a test session; the rows it leaves are the subject. It writes
// only in Web client sessions and never fails.
codeunit 87626 "LGN RF Login Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        Row: Record "LGN RF Row";
        DelRow: Record "LGN RF Delete Row";
        RenRow: Record "LGN RF Rename Row";
        Memo: Codeunit "LGN RF Memo";
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        Memo.NoteLogin();
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Kind := 'LOGIN';
        Row."Web Client" := true;
        Row.Insert();
        DelRow.Init();
        DelRow."Session Id" := SessionId();
        DelRow.Insert();
        RenRow.Init();
        RenRow."Session Id" := SessionId();
        RenRow.Insert();
    end;
}

// singleinstance-shared-on-purpose: the subject is the session state that every runner codeunit of one session shares; filled
// by the login subscriber and by the runner codeunits of this file, never reset.
codeunit 87627 "LGN RF Memo"
{
    SingleInstance = true;

    var
        LoginCalls: Integer;
        Kinds: List of [Text];
        NotesList: List of [Text];

    // What a writer saw right after its change in OnRun.
    procedure AddNote(Note: Text)
    begin
        NotesList.Add(Note);
    end;

    procedure Notes(): Text
    var
        N: Text;
        Result: Text;
    begin
        foreach N in NotesList do
            Result += N + ';';
        exit(Result);
    end;

    procedure NoteLogin()
    begin
        LoginCalls += 1;
    end;

    procedure LoginCount(): Integer
    begin
        exit(LoginCalls);
    end;

    // Called by each runner codeunit of this file in its OnRun.
    procedure AddKind(Kind: Text)
    begin
        Kinds.Add(Kind);
    end;

    procedure HasKind(Kind: Text): Boolean
    begin
        exit(Kinds.Contains(Kind));
    end;

    procedure KindCount(): Integer
    begin
        exit(Kinds.Count());
    end;
}

// The reads every test codeunit of this file shares.
codeunit 87628 "LGN RF Probe"
{
    procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            exit(Company.Name);
        exit('');
    end;

    procedure KindRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RF Row";
    begin
        Row.SetRange(Kind, Kind);
        exit(Row.Count());
    end;

    procedure OwnKindRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RF Row";
    begin
        Row.SetRange(Kind, Kind);
        Row.SetRange("Session Id", SessionId());
        exit(Row.Count());
    end;

    procedure OtherKindRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RF Row";
    begin
        Row.SetRange(Kind, Kind);
        Row.SetFilter("Session Id", '<>%1', SessionId());
        exit(Row.Count());
    end;

    // Rows of the kind written by another session in a Web client session / whose session is active now.
    procedure OtherWebKindRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RF Row";
    begin
        Row.SetRange(Kind, Kind);
        Row.SetFilter("Session Id", '<>%1', SessionId());
        Row.SetRange("Web Client", true);
        exit(Row.Count());
    end;

    procedure OtherActiveKindRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RF Row";
        N: Integer;
    begin
        Row.SetRange(Kind, Kind);
        Row.SetFilter("Session Id", '<>%1', SessionId());
        if Row.FindSet() then
            repeat
                if Session.IsSessionActive(Row."Session Id") then
                    N += 1;
            until Row.Next() = 0;
        exit(N);
    end;

    // Rows of the kind in the other company, read through ChangeCompany; -1 when the database has no other company.
    procedure OtherCompanyKindRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RF Row";
        Other: Text[30];
    begin
        Other := OtherCompany();
        if Other = '' then
            exit(-1);
        Row.ChangeCompany(Other);
        Row.SetRange(Kind, Kind);
        exit(Row.Count());
    end;

    procedure GlobalRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RF Global Row";
    begin
        Row.SetRange(Kind, Kind);
        exit(Row.Count());
    end;

    procedure OwnGlobalRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RF Global Row";
    begin
        Row.SetRange(Kind, Kind);
        Row.SetRange("Session Id", SessionId());
        exit(Row.Count());
    end;

    procedure OtherGlobalRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RF Global Row";
    begin
        Row.SetRange(Kind, Kind);
        Row.SetFilter("Session Id", '<>%1', SessionId());
        exit(Row.Count());
    end;

    procedure OwnDeleteRows(): Integer
    var
        Row: Record "LGN RF Delete Row";
    begin
        Row.SetRange("Session Id", SessionId());
        exit(Row.Count());
    end;

    procedure OwnRenameRows(): Integer
    var
        Row: Record "LGN RF Rename Row";
    begin
        Row.SetRange("Session Id", SessionId());
        exit(Row.Count());
    end;

    procedure RenamedRows(): Integer
    var
        Row: Record "LGN RF Rename Row";
    begin
        Row.SetFilter("Session Id", '>=%1', 1000000);
        exit(Row.Count());
    end;

    procedure MaxEntry(): Integer
    var
        Row: Record "LGN RF Row";
    begin
        if Row.FindLast() then
            exit(Row."Entry No.");
        exit(0);
    end;

    procedure MaxGlobalEntry(): Integer
    var
        Row: Record "LGN RF Global Row";
    begin
        if Row.FindLast() then
            exit(Row."Entry No.");
        exit(0);
    end;

    // What a codeunit sees of the rows and of the memo. Own: the kind this codeunit noted in OnRun.
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Own: Text)
    var
        Memo: Codeunit "LGN RF Memo";
    begin
        Observer.Observe('this codeunit in the memo', Format(Memo.HasKind(Own)));
        Observer.Observe('what the writers saw right after their change in OnRun', Memo.Notes());
        Observer.Observe('codeunits in the memo', Format(Memo.KindCount()));
        Observer.Observe('OnAfterLogin calls in this session', Format(Memo.LoginCount()));
        Observer.Observe('LOGIN rows of this session', Format(OwnKindRows('LOGIN')));
        Observer.Observe('INSERT rows', Format(KindRows('INSERT')));
        Observer.Observe('INSERT rows of this session', Format(OwnKindRows('INSERT')));
        Observer.Observe('INSERT rows of another session', Format(OtherKindRows('INSERT')));
        Observer.Observe('INSERT rows of another session written in a Web client session', Format(OtherWebKindRows('INSERT')));
        Observer.Observe('INSERT rows of another session whose session is active now', Format(OtherActiveKindRows('INSERT')));
        Observer.Observe('FIRST rows', Format(KindRows('FIRST')));
        Observer.Observe('FIRST rows of this session', Format(OwnKindRows('FIRST')));
        Observer.Observe('FIRST rows of another session', Format(OtherKindRows('FIRST')));
        Observer.Observe('CHCO rows in this company', Format(KindRows('CHCO')));
        Observer.Observe('CHCO rows of this session in this company', Format(OwnKindRows('CHCO')));
        Observer.Observe('CHCO rows of another session in this company', Format(OtherKindRows('CHCO')));
        Observer.Observe('CHCO rows in the other company', Format(OtherCompanyKindRows('CHCO')));
        Observer.Observe('GLOB rows', Format(GlobalRows('GLOB')));
        Observer.Observe('GLOB rows of this session', Format(OwnGlobalRows('GLOB')));
        Observer.Observe('GLOB rows of another session', Format(OtherGlobalRows('GLOB')));
        Observer.Observe('Delete table: rows of this session', Format(OwnDeleteRows()));
        Observer.Observe('Rename table: rows of this session', Format(OwnRenameRows()));
        Observer.Observe('Rename table: rows with the renamed key', Format(RenamedRows()));
    end;
}

#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450, after the discovery): not measured. CI 2026-12-02, 27.5 shard 4: the hub codeunit read 1 INSERT row there
// A hub codeunit: TestPermissions = Disabled and no handler functions. It reads before any runner codeunit of this file ran.
codeunit 87630 "LGN RF Hub"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGN RF Probe";

    [Test]
    procedure RF_Hub_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'NONE');
        Observer.Expect('this codeunit in the memo', 'No');
        Observer.Expect('what the writers saw right after their change in OnRun', '');
        Observer.Expect('codeunits in the memo', '0');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '0');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('INSERT rows of another session', '0');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '0');
        Observer.Expect('FIRST rows of this session', '0');
        Observer.Expect('FIRST rows of another session', '0');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '0');
        Observer.Expect('GLOB rows', '0');
        Observer.Expect('GLOB rows of this session', '0');
        Observer.Expect('GLOB rows of another session', '0');
        Observer.Expect('Delete table: rows of this session', '1');
        Observer.Expect('Rename table: rows of this session', '1');
        Observer.Expect('Rename table: rows with the renamed key', '0');
        Observer.Verify();
    end;
}
#endif

// A 130450 codeunit with the lowest id of this file: the first runner codeunit that runs after the hub codeunit
codeunit 87631 "LGN RF W First"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RF Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RF Memo";
        Row: Record "LGN RF Row";
    begin
        Memo.AddKind('FIRST');
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Kind := 'FIRST';
        Row."Web Client" := CurrentClientType() = ClientType::Web;
        Row.Insert();
    end;

    [Test]
    procedure RF_First_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'FIRST');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('what the writers saw right after their change in OnRun', '');
        Observer.Expect('codeunits in the memo', '1');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('INSERT rows of another session', '1');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '2');
        Observer.Expect('FIRST rows of this session', '1');
        Observer.Expect('FIRST rows of another session', '1');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '1');
        Observer.Expect('GLOB rows', '1');
        Observer.Expect('GLOB rows of this session', '0');
        Observer.Expect('GLOB rows of another session', '1');
        Observer.Expect('Delete table: rows of this session', '1');
        Observer.Expect('Rename table: rows of this session', '1');
        Observer.Expect('Rename table: rows with the renamed key', '0');
        Observer.Verify();
    end;

}

// A 130450 codeunit that only reads and runs before every writer except the first
codeunit 87632 "LGN RF R Before"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RF Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RF Memo";

    begin
        Memo.AddKind('READB');

    end;

    [Test]
    procedure RF_ReadBefore_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'READB');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('what the writers saw right after their change in OnRun', '');
        Observer.Expect('codeunits in the memo', '2');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('INSERT rows of another session', '1');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '1');
        Observer.Expect('FIRST rows of this session', '0');
        Observer.Expect('FIRST rows of another session', '1');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '1');
        Observer.Expect('GLOB rows', '1');
        Observer.Expect('GLOB rows of this session', '0');
        Observer.Expect('GLOB rows of another session', '1');
        Observer.Expect('Delete table: rows of this session', '1');
        Observer.Expect('Rename table: rows of this session', '1');
        Observer.Expect('Rename table: rows with the renamed key', '0');
        Observer.Verify();
    end;

}

// A 130450 codeunit whose OnRun inserts a row into the table the session login writes, without Commit()
codeunit 87633 "LGN RF W Insert"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RF Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RF Memo";
        Row: Record "LGN RF Row";
    begin
        Memo.AddKind('INSERT');
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Kind := 'INSERT';
        Row."Web Client" := CurrentClientType() = ClientType::Web;
        Row.Insert();
    end;

    [Test]
    procedure RF_Insert_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'INSERT');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('what the writers saw right after their change in OnRun', '');
        Observer.Expect('codeunits in the memo', '3');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '2');
        Observer.Expect('INSERT rows of this session', '1');
        Observer.Expect('INSERT rows of another session', '1');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '1');
        Observer.Expect('FIRST rows of this session', '0');
        Observer.Expect('FIRST rows of another session', '1');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '1');
        Observer.Expect('GLOB rows', '1');
        Observer.Expect('GLOB rows of this session', '0');
        Observer.Expect('GLOB rows of another session', '1');
        Observer.Expect('Delete table: rows of this session', '1');
        Observer.Expect('Rename table: rows of this session', '1');
        Observer.Expect('Rename table: rows with the renamed key', '0');
        Observer.Verify();
    end;

}

// A 130450 codeunit whose OnRun inserts a row through ChangeCompany (the other company when the database has one, else this one)
codeunit 87634 "LGN RF W ChangeCompany"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RF Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RF Memo";
        Row: Record "LGN RF Row";
        Probe: Codeunit "LGN RF Probe";
        Other: Text[30];
    begin
        Memo.AddKind('CHCO');
        Other := Probe.OtherCompany();
        if Other = '' then
            Other := CompanyName();
        Row.ChangeCompany(Other);
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Kind := 'CHCO';
        Row."Web Client" := CurrentClientType() = ClientType::Web;
        Row.Insert();
    end;

    [Test]
    procedure RF_ChangeCompany_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'CHCO');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('what the writers saw right after their change in OnRun', '');
        Observer.Expect('codeunits in the memo', '4');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('INSERT rows of another session', '1');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '1');
        Observer.Expect('FIRST rows of this session', '0');
        Observer.Expect('FIRST rows of another session', '1');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '2');
        Observer.Expect('GLOB rows', '1');
        Observer.Expect('GLOB rows of this session', '0');
        Observer.Expect('GLOB rows of another session', '1');
        Observer.Expect('Delete table: rows of this session', '1');
        Observer.Expect('Rename table: rows of this session', '1');
        Observer.Expect('Rename table: rows with the renamed key', '0');
        Observer.Verify();
    end;

}

// A 130450 codeunit whose OnRun inserts a row into a table with DataPerCompany = false
codeunit 87635 "LGN RF W Global"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RF Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RF Memo";
        Row: Record "LGN RF Global Row";
    begin
        Memo.AddKind('GLOB');
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Kind := 'GLOB';
        Row.Insert();
    end;

    [Test]
    procedure RF_Global_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'GLOB');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('what the writers saw right after their change in OnRun', '');
        Observer.Expect('codeunits in the memo', '5');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('INSERT rows of another session', '1');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '1');
        Observer.Expect('FIRST rows of this session', '0');
        Observer.Expect('FIRST rows of another session', '1');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '1');
        Observer.Expect('GLOB rows', '2');
        Observer.Expect('GLOB rows of this session', '1');
        Observer.Expect('GLOB rows of another session', '1');
        Observer.Expect('Delete table: rows of this session', '1');
        Observer.Expect('Rename table: rows of this session', '1');
        Observer.Expect('Rename table: rows with the renamed key', '0');
        Observer.Verify();
    end;

}

// A 130450 codeunit whose OnRun deletes the login row of its own session
codeunit 87636 "LGN RF W Delete"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RF Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RF Memo";
        Row: Record "LGN RF Delete Row";
    begin
        Memo.AddKind('DELETE');
        Row.SetRange("Session Id", SessionId());
        Row.DeleteAll();
        Memo.AddNote('delete: ' + Format(Row.Count()));
    end;

    [Test]
    procedure RF_Delete_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'DELETE');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('what the writers saw right after their change in OnRun', 'delete: 0;');
        Observer.Expect('codeunits in the memo', '6');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('INSERT rows of another session', '1');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '1');
        Observer.Expect('FIRST rows of this session', '0');
        Observer.Expect('FIRST rows of another session', '1');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '1');
        Observer.Expect('GLOB rows', '1');
        Observer.Expect('GLOB rows of this session', '0');
        Observer.Expect('GLOB rows of another session', '1');
        Observer.Expect('Delete table: rows of this session', '0');
        Observer.Expect('Rename table: rows of this session', '1');
        Observer.Expect('Rename table: rows with the renamed key', '0');
        Observer.Verify();
    end;

}

// A 130450 codeunit whose OnRun renames the login row of its own session (session id + 1000000 as the new key)
codeunit 87637 "LGN RF W Rename"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RF Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RF Memo";
        Row: Record "LGN RF Rename Row";
    begin
        Memo.AddKind('RENAME');
        Row.SetRange("Session Id", SessionId());
        if Row.FindFirst() then
            Row.Rename(Row."Session Id" + 1000000);
        Row.SetRange("Session Id");
        Row.SetFilter("Session Id", '>=%1', 1000000);
        Memo.AddNote('rename: ' + Format(Row.Count()));
    end;

    [Test]
    procedure RF_Rename_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'RENAME');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('what the writers saw right after their change in OnRun', 'delete: 0;rename: 1;');
        Observer.Expect('codeunits in the memo', '7');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('INSERT rows of another session', '1');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '1');
        Observer.Expect('FIRST rows of this session', '0');
        Observer.Expect('FIRST rows of another session', '1');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '1');
        Observer.Expect('GLOB rows', '1');
        Observer.Expect('GLOB rows of this session', '0');
        Observer.Expect('GLOB rows of another session', '1');
        Observer.Expect('Delete table: rows of this session', '1');
        Observer.Expect('Rename table: rows of this session', '0');
        Observer.Expect('Rename table: rows with the renamed key', '1');
        Observer.Verify();
    end;

}

// A 130450 codeunit that only reads (plus an insert in its AutoIncrement test): no handler functions, TestPermissions = NonRestrictive
codeunit 87638 "LGN RF R After"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RF Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RF Memo";

    begin
        Memo.AddKind('READN');

    end;

    [Test]
    procedure RF_ReadAfter_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'READN');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('what the writers saw right after their change in OnRun', 'delete: 0;rename: 1;');
        Observer.Expect('codeunits in the memo', '8');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('INSERT rows of another session', '1');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '1');
        Observer.Expect('FIRST rows of this session', '0');
        Observer.Expect('FIRST rows of another session', '1');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '1');
        Observer.Expect('GLOB rows', '1');
        Observer.Expect('GLOB rows of this session', '0');
        Observer.Expect('GLOB rows of another session', '1');
        Observer.Expect('Delete table: rows of this session', '1');
        Observer.Expect('Rename table: rows of this session', '1');
        Observer.Expect('Rename table: rows with the renamed key', '0');
        Observer.Verify();
    end;

    // AutoIncrement after the rollback: the entry numbers the earlier codeunits took are not given back.
    [Test]
    procedure RF_ReadAfter_AutoIncrement()
    var
        Observer: Codeunit "Probe Observer";
        Memo: Codeunit "LGN RF Memo";
        Row: Record "LGN RF Row";
        Glob: Record "LGN RF Global Row";
        MaxBefore: Integer;
        GlobBefore: Integer;
    begin
        MaxBefore := Probe.MaxEntry();
        GlobBefore := Probe.MaxGlobalEntry();
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Kind := 'AUTO';
        Row.Insert();
        Glob.Init();
        Glob."Session Id" := SessionId();
        Glob.Kind := 'AUTO';
        Glob.Insert();
        Observer.Observe('writers ran before this codeunit in the session', Format(Memo.KindCount()));
        Observer.Observe('new Entry No. minus the highest Entry No. before', Format(Row."Entry No." - MaxBefore));
        Observer.Observe('new global Entry No. minus the highest global Entry No. before', Format(Glob."Entry No." - GlobBefore));
        Observer.Expect('writers ran before this codeunit in the session', '8');
        Observer.Expect('new Entry No. minus the highest Entry No. before', '3');
        Observer.Expect('new global Entry No. minus the highest global Entry No. before', '2');
        Observer.Verify();
    end;

}

// A 130450 codeunit that only reads: a MessageHandler, TestPermissions = Disabled
codeunit 87639 "LGN RF R After Handler"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LGN RF Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RF Memo";

    begin
        Memo.AddKind('READH');

    end;

    [Test]
    [HandlerFunctions('RfMessageHandler')]
    procedure RF_ReadHandler_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('RF probe');
        Probe.ObserveCell(Observer, 'READH');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('what the writers saw right after their change in OnRun', 'delete: 0;rename: 1;');
        Observer.Expect('codeunits in the memo', '9');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('INSERT rows', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('INSERT rows of another session', '1');
        Observer.Expect('INSERT rows of another session written in a Web client session', '0');
        Observer.Expect('INSERT rows of another session whose session is active now', '0');
        Observer.Expect('FIRST rows', '1');
        Observer.Expect('FIRST rows of this session', '0');
        Observer.Expect('FIRST rows of another session', '1');
        Observer.Expect('CHCO rows in this company', '0');
        Observer.Expect('CHCO rows of this session in this company', '0');
        Observer.Expect('CHCO rows of another session in this company', '0');
        Observer.Expect('CHCO rows in the other company', '1');
        Observer.Expect('GLOB rows', '1');
        Observer.Expect('GLOB rows of this session', '0');
        Observer.Expect('GLOB rows of another session', '1');
        Observer.Expect('Delete table: rows of this session', '1');
        Observer.Expect('Rename table: rows of this session', '1');
        Observer.Expect('Rename table: rows with the renamed key', '0');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure RfMessageHandler(Msg: Text[1024])
    begin
    end;

}
