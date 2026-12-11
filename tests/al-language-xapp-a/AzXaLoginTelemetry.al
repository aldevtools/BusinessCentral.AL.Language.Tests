// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-instrumenting-application-for-telemetry-feature-telemetry
// Scope: in-scope
// Probe (al-runner issue 9699; tests: tests/al-language/events/platform-triggers/AzLoginTelemetryTests.al): a "System Initialization"
//   OnAfterLogin subscriber of a dependency app (XApp A) logs feature telemetry, called directly (no "Global Triggers" raise). The log
//   asks the common custom dimensions of System Application. The set-up is meant to make its SingleInstance codeunit "Azure AD User
//   Subscribers" fill its cache in the login (that codeunit is System Application and its cache is not observable here). Does a later
//   feature telemetry log in the test session run to its end?
//   Codeunit 97822 notes when this subscriber started and returned, with the execution context, so the tests can read whether it ran in
//   the session that runs the tests. The subscriber writes no table and changes no codeunit of this app.
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29

// singleinstance-shared-on-purpose: the probe reads, in each test codeunit, what the login of the one test session noted; the state carried from the login into the tests is the subject
codeunit 97821 "LT AZ XA Login Telemetry"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        FeatureTelemetry: Codeunit "Feature Telemetry";
        Noted: Codeunit "LT AZ XA Login Noted";
    begin
        Noted.Note('start');
        FeatureTelemetry.LogUsage('LT-AZ-0001', 'LT AZ Login Telemetry', 'Login');
        Noted.Note('returned');
    end;
}

codeunit 97822 "LT AZ XA Login Noted"
{
    SingleInstance = true;

    var
        Calls: Text;

    procedure Note(What: Text)
    begin
        Calls += What + '|' + Format(Session.GetExecutionContext()) + ';';
    end;

    procedure AsText(): Text
    begin
        exit(Calls);
    end;
}
