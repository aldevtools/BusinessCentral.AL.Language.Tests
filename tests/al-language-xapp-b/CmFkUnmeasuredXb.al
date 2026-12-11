// A test codeunit of app B whose CodeUnit Metadata row the install probe of fixture A's hub (96292, tests/al-language-xapp-a/CmFkInstallXa.al,
// procedure Unmeasured) reads in every install session (al-runner issue 6924, the shape of "Test Suite Mgt." SelectTestMethodsByRange in a
// test app's install). Its TestType, RequiredTestIsolation, InherentPermissions and InherentEntitlements are set to values other than the defaults, so the columns the
// probe compares with the test session carry a value. CI runs no test of this app; the [Test] procedure only makes it a test codeunit.
// local object: the test asserts what CodeUnit Metadata shows of this codeunit of B in the install sessions of A, B and D.

codeunit 96296 "LT CMFK XB Tests"
{
    Subtype = Test;
    TestType = IntegrationTest;
    RequiredTestIsolation = Function;
    InherentPermissions = X;
    InherentEntitlements = X;

    [Test]
    procedure NothingToRun()
    begin
    end;
}
