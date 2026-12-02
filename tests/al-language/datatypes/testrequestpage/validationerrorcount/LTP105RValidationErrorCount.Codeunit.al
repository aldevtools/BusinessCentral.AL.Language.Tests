// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Fixtures used: tables and helper of P105Fix.al; self-contained report 72234 and test codeunit 72235
// Facts: TestRequestPage.ValidationErrorCount and GetValidationError (index 0, 1, -1, out of range) before and after a field OnValidate raised an error through SetValue; one handler per test

codeunit 56706 "LT P105 R ValidationErrorCount"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT P105 Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    [HandlerFunctions('CountInitialHandler')]
    procedure P105_ValidationErrorCount_Initial()
    begin
        Helper.Seed();
        Report.Run(Report::"LT P105 RpValid");
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure CountInitialHandler(var RP: TestRequestPage "LT P105 RpValid")
    begin
        Observer.Observe('count', Format(RP.ValidationErrorCount()));
        RP.Cancel().Invoke();
    end;
}
