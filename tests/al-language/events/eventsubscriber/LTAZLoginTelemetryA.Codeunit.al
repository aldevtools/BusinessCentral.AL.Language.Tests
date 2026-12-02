// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-instrumenting-application-for-telemetry-feature-telemetry
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XApp A tests/al-language-xapp-a/AzXaLoginTelemetry.al (subscriber 97821 of
//   "System Initialization".OnAfterLogin, which logs feature telemetry).
// Probe (al-runner issue 9699): the login subscriber of XApp A logged feature telemetry. The set-up is meant to make System Application's
//   SingleInstance codeunit "Azure AD User Subscribers" fill its cache in the login (not observable here). A test logs feature telemetry again: with and without custom
//   dimensions, twice in a row, in test 1 and test 2 of codeunit A and in codeunit B. Read: what the login subscriber of XApp A noted
//   (started, returned, execution context) and the last error text after the three logs. Measured on BC 27.5, 28.5 and 29.0 (local
//   observation, same on all three): the subscriber ran once in the test session, started and returned with execution context Normal. A log that raises fails its test, so
//   "the call returned" is the green test itself.
// BC versions: 27 - 29

codeunit 69957 "LT AZ Login Telemetry A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure AzA_T1_LogUsageAfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reporter: Codeunit "LT AZ Reporter";
    begin
        Reporter.Report(Observer);
        Observer.Expect('login subscriber noted', 'start|Normal;returned|Normal;');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure AzA_T2_LogUsageSecondTest()
    var
        Observer: Codeunit "Probe Observer";
        Reporter: Codeunit "LT AZ Reporter";
    begin
        Reporter.Report(Observer);
        Observer.Expect('login subscriber noted', 'start|Normal;returned|Normal;');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;
}

codeunit 69958 "LT AZ Login Telemetry B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure AzB_T1_LogUsageSecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Reporter: Codeunit "LT AZ Reporter";
    begin
        Reporter.Report(Observer);
        Observer.Expect('login subscriber noted', 'start|Normal;returned|Normal;');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;
}

codeunit 69959 "LT AZ Reporter"
{
    procedure Report(Observer: Codeunit "Probe Observer")
    var
        FeatureTelemetry: Codeunit "Feature Telemetry";
        Noted: Codeunit "LT AZ XA Login Noted";
        Dimensions: Dictionary of [Text, Text];
    begin
        ClearLastError();
        FeatureTelemetry.LogUsage('LT-AZ-0002', 'LT AZ Login Telemetry', 'Plain');
        Dimensions.Add('LT AZ Step', 'Dimensions');
        FeatureTelemetry.LogUsage('LT-AZ-0003', 'LT AZ Login Telemetry', 'Dimensions', Dimensions);
        FeatureTelemetry.LogUsage('LT-AZ-0004', 'LT AZ Login Telemetry', 'Again');
        Observer.Observe('login subscriber noted', Noted.AsText());
        Observer.Observe('last error', GetLastErrorText());
    end;
}
