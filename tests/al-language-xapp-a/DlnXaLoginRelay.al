// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Probe (al-runner issue 9977, probe A; tests: tests/al-language/events/platform-triggers/DlnLoginNestedTests.al): a "System
//   Initialization".OnAfterLogin subscriber of a dependency app (XApp A, the lowest app) raises an integration event of its own
//   codeunit, and a subscriber of a higher app (XApp B, which depends on A) changes SingleInstance codeunits in that event
//   (tests/al-language-xapp-b/DlnXbLoginMemos.al). The shape of a partner app's login code that refreshes the state of the apps
//   built on it.
//   - "LT DLN XA Login Raiser": the login subscriber; it counts the login in "LT DLN XA Login Witness", then raises OnLoginRelay.
//   - "LT DLN XA Login Witness": counts the logins (memo of the subscriber's own app, as P2LoginMemoTests.al pins: kept).
//   - "LT DLN XA Nested Dict Memo": a Dictionary of [Integer, Boolean] cache of this app (the lower app), filled by XApp B's
//     subscriber of OnLoginRelay.
//   - "LT DLN XA Seq": a sequence number shared by the subscribers of XApp A and XApp B (marks of the login, the fills and every ask of
//     GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup that XApp B's subscriber sees), for the order cells of the test
//     codeunit "LT DLN Ask Order" in DlnLoginNestedTests.al.
//   The subscribers never fail and write no table.
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29
// singleinstance-shared-on-purpose: the probe is what a SingleInstance codeunit of a dependency app carries from the login into
// the test session and from one test codeunit to the next (two test codeunits read the same instances).

codeunit 54500 "LT DLN XA Login Raiser"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', true, true)]
    local procedure RefreshOnAfterLogin()
    var
        Witness: Codeunit "LT DLN XA Login Witness";
        Seq: Codeunit "LT DLN XA Seq";
    begin
        Seq.Mark('login start');
        Witness.Bump();
        OnLoginRelay();
        Seq.Mark('login end');
    end;

    [IntegrationEvent(false, false)]
    local procedure OnLoginRelay()
    begin
    end;
}

codeunit 54501 "LT DLN XA Login Witness"
{
    SingleInstance = true;

    var
        Raised: Integer;

    procedure Bump()
    begin
        Raised += 1;
    end;

    procedure RawRaised(): Integer
    begin
        exit(Raised);
    end;
}

codeunit 54502 "LT DLN XA Nested Dict Memo"
{
    SingleInstance = true;

    var
        Cache: Dictionary of [Integer, Boolean];
        Fills: Integer;

    procedure HasAccess(): Boolean
    var
        Cached: Boolean;
    begin
        if Cache.Get(Codeunit::"LT DLN XA Nested Dict Memo", Cached) then
            exit(Cached);
        Cached := true;
        Cache.Add(Codeunit::"LT DLN XA Nested Dict Memo", Cached);
        Fills += 1;
        exit(Cached);
    end;

    procedure RawCount(): Integer
    begin
        exit(Cache.Count());
    end;

    procedure RawGet(): Text
    var
        Cached: Boolean;
    begin
        if Cache.Get(Codeunit::"LT DLN XA Nested Dict Memo", Cached) then
            exit(Format(Cached));
        exit('none');
    end;

    procedure RawFills(): Integer
    begin
        exit(Fills);
    end;
}

codeunit 54509 "LT DLN XA Seq"
{
    SingleInstance = true;

    var
        Counter: Integer;
        MarkNames: List of [Text];
        MarkSeqs: List of [Integer];
        AskSeqs: List of [Integer];
        AskTables: List of [Integer];
        AskStates: List of [Text];

    procedure Mark(Name: Text)
    begin
        Counter += 1;
        MarkNames.Add(Name);
        MarkSeqs.Add(Counter);
    end;

    procedure Ask(TableId: Integer; State: Text)
    begin
        Counter += 1;
        AskSeqs.Add(Counter);
        AskTables.Add(TableId);
        AskStates.Add(State);
    end;

    local procedure MarkSeq(Name: Text): Integer
    var
        Index: Integer;
    begin
        Index := MarkNames.IndexOf(Name);
        if Index = 0 then
            exit(0);
        exit(MarkSeqs.Get(Index));
    end;

    // The marks in the order they were made, joined by '<'.
    procedure MarkOrder(): Text
    var
        Result: Text;
        Index: Integer;
    begin
        for Index := 1 to MarkNames.Count() do begin
            if Result <> '' then
                Result += ' < ';
            Result += MarkNames.Get(Index);
        end;
        exit(Result);
    end;

    // How many asks came before the mark (0 when the mark was not made).
    procedure AsksBefore(Name: Text): Integer
    var
        At: Integer;
        Index: Integer;
        N: Integer;
    begin
        At := MarkSeq(Name);
        if At = 0 then
            exit(0);
        for Index := 1 to AskSeqs.Count() do
            if AskSeqs.Get(Index) < At then
                N += 1;
        exit(N);
    end;

    // How many asks came after the mark.
    procedure AsksAfter(Name: Text): Integer
    var
        At: Integer;
        Index: Integer;
        N: Integer;
    begin
        At := MarkSeq(Name);
        for Index := 1 to AskSeqs.Count() do
            if AskSeqs.Get(Index) > At then
                N += 1;
        exit(N);
    end;

    procedure AsksFor(TableId: Integer): Integer
    var
        Index: Integer;
        N: Integer;
    begin
        for Index := 1 to AskTables.Count() do
            if AskTables.Get(Index) = TableId then
                N += 1;
        exit(N);
    end;

    // Where the first ask for the table came: 'none', 'before <mark>' for the first mark it came before, or 'after <last mark>'.
    procedure FirstAskFor(TableId: Integer): Text
    var
        Index: Integer;
        Mark: Integer;
    begin
        Index := AskTables.IndexOf(TableId);
        if Index = 0 then
            exit('none');
        for Mark := 1 to MarkNames.Count() do
            if AskSeqs.Get(Index) < MarkSeqs.Get(Mark) then
                exit('before ' + MarkNames.Get(Mark));
        exit('after ' + MarkNames.Get(MarkNames.Count()));
    end;

    procedure StateAtFirstAskFor(TableId: Integer): Text
    var
        Index: Integer;
    begin
        Index := AskTables.IndexOf(TableId);
        if Index = 0 then
            exit('none');
        exit(AskStates.Get(Index));
    end;

    // The distinct states of the asks that came before the mark, joined by ','.
    procedure StatesBefore(Name: Text): Text
    var
        At: Integer;
        Index: Integer;
        Seen: List of [Text];
        Result: Text;
    begin
        At := MarkSeq(Name);
        for Index := 1 to AskSeqs.Count() do
            if (AskSeqs.Get(Index) < At) and not Seen.Contains(AskStates.Get(Index)) then begin
                Seen.Add(AskStates.Get(Index));
                if Result <> '' then
                    Result += ',';
                Result += AskStates.Get(Index);
            end;
        exit(Result);
    end;

    procedure AsksTotal(): Integer
    begin
        exit(AskSeqs.Count());
    end;
}
