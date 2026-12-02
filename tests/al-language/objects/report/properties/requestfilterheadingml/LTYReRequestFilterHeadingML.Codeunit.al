// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), reports of YReports.al (75501-75519)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YReports.al. GlobalLanguage is set back to the language the test started with.
// BC versions: 27-29

codeunit 56736 "LT Y Re RequestFilterHeadingML"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT Y Helper";

    // A data item filter tab has no caption member in TestRequestPage and the request page parameters text does not carry the heading, so the heading
    // itself is not observable from AL; the data item rows (Request Filter Fields) of the report with RequestFilterHeadingML are.
    [Test]
    procedure RequestFilterHeadingML_DataItem_CompilesAndListsFilterFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('data_items', Helper.DataItemRows(Report::"LT Y Rep Heading"));
        Observer.Expect('data_items', '[Rw filter_fields=1 view=][Rw3 filter_fields=1 view=][Rw2 filter_fields=1 view=]');
        Observer.Verify();
    end;
}
