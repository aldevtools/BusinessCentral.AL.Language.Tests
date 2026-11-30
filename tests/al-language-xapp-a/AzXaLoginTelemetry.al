// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-instrumenting-application-for-telemetry-feature-telemetry
// Scope: in-scope
// Probe (al-runner issue 9699; tests: tests/al-language/events/platform-triggers/AzLoginTelemetryTests.al): a "System Initialization"
//   OnAfterLogin subscriber of a dependency app (XApp A) logs feature telemetry, called directly (no "Global Triggers" raise). The log
//   asks the common custom dimensions of System Application, so its SingleInstance codeunit "Azure AD User Subscribers" fills its cache
//   in the login. Does a later feature telemetry log in the test session run to its end?
//   The subscriber writes no table and changes no codeunit of this app.
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29

codeunit 97821 "LT AZ XA Login Telemetry"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        FeatureTelemetry: Codeunit "Feature Telemetry";
    begin
        FeatureTelemetry.LogUsage('LT-AZ-0001', 'LT AZ Login Telemetry', 'Login');
    end;
}
