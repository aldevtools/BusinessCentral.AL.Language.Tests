// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Fixtures used: tables and helper of P105Fix.al; self-contained report 72230 and test codeunit 72231
// Facts: TestRequestPage First, Last, Next, Previous, New, GoToKey, GoToRecord on a request page (no repeater); one request page handler per test, each started by Report.Run (a fatal error drops only its own test)

codeunit 56704 "LT P105 RpNav Tests New"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT P105 Helper";
        Observer: Codeunit "Probe Observer";

    local procedure Failed(): Text
    begin
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryNav(var RP: TestRequestPage "LT P105 RpNav"; Op: Integer; var R: Text)
    var
        Row: Record "LT P105 Row";
    begin
        case Op of
            1:
                R := Format(RP.First());
            2:
                R := Format(RP.Last());
            3:
                R := Format(RP.Next());
            4:
                R := Format(RP.Previous());
            5:
                RP.New();
            6:
                R := Format(RP.GoToKey(1));
            7:
                R := Format(RP.GoToRecord(Row));
            8:
                R := Format(RP.GoToKey());
        end;
    end;

    local procedure Nav(var RP: TestRequestPage "LT P105 RpNav"; Op: Integer): Text
    var
        R: Text;
    begin
        if TryNav(RP, Op, R) then
            exit('ok ' + R);
        exit(Failed());
    end;

    [Test]
    [HandlerFunctions('NewHandler')]
    procedure P105_New()
    begin
        Helper.Seed();
        Report.Run(Report::"LT P105 RpNav");
        Observer.Expect('New', 'error:New method failed because Insert is not allowed. Page = LT P105 RpNav, Id = 0.|DB:ClientInsertDenied');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure NewHandler(var RP: TestRequestPage "LT P105 RpNav")
    begin
        Observer.Observe('New', Nav(RP, 5));
        RP.Cancel().Invoke();
    end;
}
