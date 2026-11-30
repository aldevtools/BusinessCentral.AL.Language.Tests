// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-instrumenting-application-for-telemetry-feature-telemetry
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XApp A tests/al-language-xapp-a/AzXaLoginTelemetry.al (subscriber 97821 of
//   "System Initialization".OnAfterLogin, which logs feature telemetry).
// Probe (al-runner issue 9699): the login subscriber of XApp A logged feature telemetry, so System Application's SingleInstance codeunit
//   "Azure AD User Subscribers" filled its cache in the login. A test logs feature telemetry again: with and without custom
//   dimensions, twice in a row, in test 1 and test 2 of codeunit A and in codeunit B. Read: whether each log returns, and the last
//   error text after it.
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
        Observer.Expect('plain returned', 'Yes');
        Observer.Expect('dimensions returned', 'Yes');
        Observer.Expect('again returned', 'Yes');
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
        Observer.Expect('plain returned', 'Yes');
        Observer.Expect('dimensions returned', 'Yes');
        Observer.Expect('again returned', 'Yes');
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
        Observer.Expect('plain returned', 'Yes');
        Observer.Expect('dimensions returned', 'Yes');
        Observer.Expect('again returned', 'Yes');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;
}

codeunit 69959 "LT AZ Reporter"
{
    procedure Report(Observer: Codeunit "Probe Observer")
    var
        FeatureTelemetry: Codeunit "Feature Telemetry";
        Dimensions: Dictionary of [Text, Text];
        Returned: Boolean;
    begin
        ClearLastError();
        FeatureTelemetry.LogUsage('LT-AZ-0002', 'LT AZ Login Telemetry', 'Plain');
        Returned := true;
        Observer.Observe('plain returned', Format(Returned));
        Returned := false;
        Dimensions.Add('LT AZ Step', 'Dimensions');
        FeatureTelemetry.LogUsage('LT-AZ-0003', 'LT AZ Login Telemetry', 'Dimensions', Dimensions);
        Returned := true;
        Observer.Observe('dimensions returned', Format(Returned));
        Returned := false;
        FeatureTelemetry.LogUsage('LT-AZ-0004', 'LT AZ Login Telemetry', 'Again');
        Returned := true;
        Observer.Observe('again returned', Format(Returned));
        Observer.Observe('last error', GetLastErrorText());
    end;
}
