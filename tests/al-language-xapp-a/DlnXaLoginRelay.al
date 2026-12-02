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
//   The subscribers never fail and write no table.
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29
// singleinstance-shared-on-purpose: the probe is what a SingleInstance codeunit of a dependency app carries from the login into
// the test session and from one test codeunit to the next (two test codeunits read the same instances).

codeunit 54300 "LT DLN XA Login Raiser"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', true, true)]
    local procedure RefreshOnAfterLogin()
    var
        Witness: Codeunit "LT DLN XA Login Witness";
    begin
        Witness.Bump();
        OnLoginRelay();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnLoginRelay()
    begin
    end;
}

codeunit 54301 "LT DLN XA Login Witness"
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

codeunit 54302 "LT DLN XA Nested Dict Memo"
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
