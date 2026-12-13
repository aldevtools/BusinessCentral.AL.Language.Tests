// A test codeunit of app D, in a namespace, whose CodeUnit Metadata row the install probe of fixture A's hub (96292,
// tests/al-language-xapp-a/CmFkInstallXa.al, procedure Unmeasured) reads in every install session (al-runner issue 6924). B and D have no
// dependency path, so each one's install reads the other's test codeunit with the install order unknown to the runner. Its TestType,
// RequiredTestIsolation and SingleInstance are set to values other than the defaults (and other than B's), so the columns the probe compares
// with the test session carry a value. CI runs no test of this app; the [Test] procedure only makes it a test codeunit.
// local object: the test asserts what CodeUnit Metadata shows of this codeunit of D in the install sessions of A, B and D.
namespace ALLanguage.Coverage.CmFkUnmeasured;

codeunit 96306 "LT CMFK XD Tests"
{
    Subtype = Test;
    TestType = UnitTest;
    RequiredTestIsolation = Codeunit;
    SingleInstance = true;

    [Test]
    procedure NothingToRun()
    begin
    end;
}
