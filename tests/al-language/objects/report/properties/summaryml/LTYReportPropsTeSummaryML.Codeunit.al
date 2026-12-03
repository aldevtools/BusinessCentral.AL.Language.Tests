// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), reports of YReports.al (75501-75519)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YReports.al. GlobalLanguage is set back to the language the test started with.
// BC versions: 27-29

codeunit 56734 "LT Y Report Props Te SummaryML"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT Y Helper";

    local procedure LayoutsFor(LanguageId: Integer): Text
    var
        Original: Integer;
        Result: Text;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(LanguageId);
        Result := Helper.LayoutSummaries(Report::"LT Y Rep Summary");
        GlobalLanguage(Original);
        exit(Result);
    end;

    [Test]
    procedure SummaryML_English()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('layouts', LayoutsFor(1033));
        Observer.Expect('layouts', 'PlainLayout=Plain summary;SumLayout=English summary;');
        Observer.Verify();
    end;

    [Test]
    procedure SummaryML_German()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('layouts', LayoutsFor(1031));
        Observer.Expect('layouts', 'PlainLayout=Plain summary;SumLayout=Deutsche Zusammenfassung;');
        Observer.Verify();
    end;

    [Test]
    procedure SummaryML_FrenchFallsBack()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('layouts', LayoutsFor(1036));
        Observer.Expect('layouts', 'PlainLayout=Plain summary;SumLayout=English summary;');
        Observer.Verify();
    end;
}
