// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Fixtures used: tables and helper of P105Fix.al; self-contained report 72234 and test codeunit 72235
// Facts: TestRequestPage.ValidationErrorCount and GetValidationError (index 0, 1, -1, out of range) before and after a field OnValidate raised an error through SetValue; one handler per test

codeunit 56707 "LT P105 RpV GetValidationError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT P105 Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    [HandlerFunctions('ErrorInitialHandler')]
    procedure P105_GetValidationError_Initial()
    begin
        Helper.Seed();
        Report.Run(Report::"LT P105 RpValid");
        Observer.Expect('index default', 'ok ');
        Observer.Expect('index 1', 'error:Index out of bounds.|IndexOutOfBounds');
        Observer.Expect('index 0', 'error:Index out of bounds.|IndexOutOfBounds');
        Observer.Expect('index -1', 'error:Index out of bounds.|IndexOutOfBounds');
        Observer.Expect('index 100', 'error:Index out of bounds.|IndexOutOfBounds');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ErrorInitialHandler(var RP: TestRequestPage "LT P105 RpValid")
    begin
        Observer.Observe('index default', GetErr(RP, 99));
        Observer.Observe('index 1', GetErr(RP, 1));
        Observer.Observe('index 0', GetErr(RP, 0));
        Observer.Observe('index -1', GetErr(RP, -1));
        Observer.Observe('index 100', GetErr(RP, 100));
        RP.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryErr(var RP: TestRequestPage "LT P105 RpValid"; Index: Integer; var R: Text)
    begin
        if Index = 99 then
            R := RP.GetValidationError()
        else
            R := RP.GetValidationError(Index);
    end;

    local procedure GetErr(var RP: TestRequestPage "LT P105 RpValid"; Index: Integer): Text
    var
        R: Text;
    begin
        if TryErr(RP, Index, R) then
            exit('ok ' + R);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;
}
