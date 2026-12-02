// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Probe (al-runner issue 9977, probe A; tests: tests/al-language/events/platform-triggers/DlnLoginNestedTests.al): SingleInstance
//   codeunits of a higher dependency app (XApp B, depends on XApp A) changed during the login, before the first test:
//   - nested: "LT DLN XB Subs".FillOnLoginRelay subscribes to XApp A's OnLoginRelay, which XApp A's OnAfterLogin subscriber raises
//     (tests/al-language-xapp-a/DlnXaLoginRelay.al). It fills "LT DLN XB Nested Bool Memo" (two Booleans and an Integer),
//     "LT DLN XB Nested Dict Memo" (a Dictionary of [Integer, Boolean] and an Integer, the shape of the reporter's license cache),
//     "LT DLN XB Typed Memo" (Dictionary of [Code[20], Decimal], [Text, Text] and [Guid, Integer]) and XApp A's
//     "LT DLN XA Nested Dict Memo".
//   - direct: "LT DLN XB Subs".FillOnAfterLogin subscribes to "System Initialization".OnAfterLogin itself and fills
//     "LT DLN XB Direct Bool Memo" and "LT DLN XB Direct Dict Memo" (the same shapes, memos of the subscriber's own app).
//   - "LT DLN XB Subs".ReadOnTriggerSetup subscribes to Base Application's GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup
//     (as the reporter's app does) and notes in "LT DLN XB GTM Seen" the fill counts of the four XApp B memos at every ask, without
//     filling them.
//   - the same subscriber hands every ask (table id and the state of the four memos) to "LT DLN XA Seq" of XApp A, which numbers it
//     in one sequence with the marks of the login and of the two fills.
//   Every fill counts itself (Fills), so a test tells a fill kept from the login (1 before its own call) from a fill of its own.
//   The subscribers never fail and write no table.
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29
// singleinstance-shared-on-purpose: the probe is what a SingleInstance codeunit of a dependency app carries from the login into
// the test session and from one test codeunit to the next (two test codeunits read the same instances).

codeunit 54310 "LT DLN XB Nested Bool Memo"
{
    SingleInstance = true;

    var
        Initialized: Boolean;
        Value: Boolean;
        Fills: Integer;

    procedure IsOn(): Boolean
    begin
        if not Initialized then begin
            Value := true;
            Initialized := true;
            Fills += 1;
        end;
        exit(Value);
    end;

    procedure RawInitialized(): Boolean
    begin
        exit(Initialized);
    end;

    procedure RawValue(): Boolean
    begin
        exit(Value);
    end;

    procedure RawFills(): Integer
    begin
        exit(Fills);
    end;
}

codeunit 54311 "LT DLN XB Nested Dict Memo"
{
    SingleInstance = true;

    var
        Cache: Dictionary of [Integer, Boolean];
        Fills: Integer;

    procedure HasAccess(): Boolean
    var
        Cached: Boolean;
    begin
        if Cache.Get(Codeunit::"LT DLN XB Nested Dict Memo", Cached) then
            exit(Cached);
        Cached := true;
        Cache.Add(Codeunit::"LT DLN XB Nested Dict Memo", Cached);
        Fills += 1;
        exit(Cached);
    end;

    procedure AddKey(NewKey: Integer)
    begin
        Cache.Set(NewKey, false);
    end;

    procedure RawCount(): Integer
    begin
        exit(Cache.Count());
    end;

    procedure RawGet(): Text
    var
        Cached: Boolean;
    begin
        if Cache.Get(Codeunit::"LT DLN XB Nested Dict Memo", Cached) then
            exit(Format(Cached));
        exit('none');
    end;

    procedure RawFills(): Integer
    begin
        exit(Fills);
    end;
}

codeunit 54312 "LT DLN XB Direct Bool Memo"
{
    SingleInstance = true;

    var
        Initialized: Boolean;
        Value: Boolean;
        Fills: Integer;

    procedure IsOn(): Boolean
    begin
        if not Initialized then begin
            Value := true;
            Initialized := true;
            Fills += 1;
        end;
        exit(Value);
    end;

    procedure RawInitialized(): Boolean
    begin
        exit(Initialized);
    end;

    procedure RawValue(): Boolean
    begin
        exit(Value);
    end;

    procedure RawFills(): Integer
    begin
        exit(Fills);
    end;
}

codeunit 54313 "LT DLN XB Direct Dict Memo"
{
    SingleInstance = true;

    var
        Cache: Dictionary of [Integer, Boolean];
        Fills: Integer;

    procedure HasAccess(): Boolean
    var
        Cached: Boolean;
    begin
        if Cache.Get(Codeunit::"LT DLN XB Direct Dict Memo", Cached) then
            exit(Cached);
        Cached := true;
        Cache.Add(Codeunit::"LT DLN XB Direct Dict Memo", Cached);
        Fills += 1;
        exit(Cached);
    end;

    procedure AddKey(NewKey: Integer)
    begin
        Cache.Set(NewKey, false);
    end;

    procedure RawCount(): Integer
    begin
        exit(Cache.Count());
    end;

    procedure RawGet(): Text
    var
        Cached: Boolean;
    begin
        if Cache.Get(Codeunit::"LT DLN XB Direct Dict Memo", Cached) then
            exit(Format(Cached));
        exit('none');
    end;

    procedure RawFills(): Integer
    begin
        exit(Fills);
    end;
}

codeunit 54314 "LT DLN XB Typed Memo"
{
    SingleInstance = true;

    var
        ByCode: Dictionary of [Code[20], Decimal];
        ByText: Dictionary of [Text, Text];
        ByGuid: Dictionary of [Guid, Integer];
        Fills: Integer;

    procedure Fill()
    begin
        if Fills > 0 then
            exit;
        ByCode.Add('LOGIN', 1.5);
        ByText.Add('who', 'login');
        ByGuid.Add(GuidKey(), 7);
        Fills += 1;
    end;

    local procedure GuidKey(): Guid
    begin
        exit('{8B9C3B52-5B7A-4C51-9E0B-0A6F3B1C2D3E}');
    end;

    procedure RawCode(): Text
    var
        D: Decimal;
    begin
        if ByCode.Get('LOGIN', D) then
            exit(Format(ByCode.Count()) + ':' + Format(D, 0, 9));
        exit(Format(ByCode.Count()) + ':none');
    end;

    procedure RawText(): Text
    var
        T: Text;
    begin
        if ByText.Get('who', T) then
            exit(Format(ByText.Count()) + ':' + T);
        exit(Format(ByText.Count()) + ':none');
    end;

    procedure RawGuid(): Text
    var
        I: Integer;
    begin
        if ByGuid.Get(GuidKey(), I) then
            exit(Format(ByGuid.Count()) + ':' + Format(I));
        exit(Format(ByGuid.Count()) + ':none');
    end;

    procedure RawFills(): Integer
    begin
        exit(Fills);
    end;
}

codeunit 54315 "LT DLN XB GTM Seen"
{
    SingleInstance = true;

    var
        Calls: Integer;
        First: Text;
        Last: Text;

    procedure Note(State: Text)
    begin
        Calls += 1;
        if Calls = 1 then
            First := State;
        Last := State;
    end;

    procedure RawCalls(): Integer
    begin
        exit(Calls);
    end;

    procedure RawFirst(): Text
    begin
        exit(First);
    end;

    procedure RawLast(): Text
    begin
        exit(Last);
    end;
}

codeunit 54316 "LT DLN XB Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT DLN XA Login Raiser", 'OnLoginRelay', '', true, true)]
    local procedure FillOnLoginRelay()
    var
        NestedBool: Codeunit "LT DLN XB Nested Bool Memo";
        NestedDict: Codeunit "LT DLN XB Nested Dict Memo";
        Typed: Codeunit "LT DLN XB Typed Memo";
        LowerDict: Codeunit "LT DLN XA Nested Dict Memo";
        Seq: Codeunit "LT DLN XA Seq";
    begin
        Seq.Mark('fill nested');
        NestedBool.IsOn();
        NestedDict.HasAccess();
        Typed.Fill();
        LowerDict.HasAccess();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', true, true)]
    local procedure FillOnAfterLogin()
    var
        DirectBool: Codeunit "LT DLN XB Direct Bool Memo";
        DirectDict: Codeunit "LT DLN XB Direct Dict Memo";
        Seq: Codeunit "LT DLN XA Seq";
    begin
        Seq.Mark('fill direct');
        DirectBool.IsOn();
        DirectDict.HasAccess();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', true, false)]
    local procedure ReadOnTriggerSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Seen: Codeunit "LT DLN XB GTM Seen";
        Seq: Codeunit "LT DLN XA Seq";
    begin
        Seq.Ask(TableId, State());
        Seen.Note(State());
    end;

    // The fill counts of the four XApp B memos: nb (nested Boolean), nd (nested Dictionary), db (direct Boolean), dd (direct Dictionary).
    procedure State(): Text
    var
        NestedBool: Codeunit "LT DLN XB Nested Bool Memo";
        NestedDict: Codeunit "LT DLN XB Nested Dict Memo";
        DirectBool: Codeunit "LT DLN XB Direct Bool Memo";
        DirectDict: Codeunit "LT DLN XB Direct Dict Memo";
    begin
        exit('nb' + Format(NestedBool.RawFills()) + ' nd' + Format(NestedDict.RawFills()) + ' db' + Format(DirectBool.RawFills()) +
            ' dd' + Format(DirectDict.RawFills()));
    end;
}
