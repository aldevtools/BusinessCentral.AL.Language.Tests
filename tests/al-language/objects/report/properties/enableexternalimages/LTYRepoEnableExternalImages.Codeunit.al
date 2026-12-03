// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), reports of YReports.al (75501-75519)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YReports.al. GlobalLanguage is set back to the language the test started with.
// BC versions: 27-29

codeunit 56737 "LT Y Repo EnableExternalImages"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT Y Helper";

    // Writer P6924 (al-runtime-rs triage of issue 6924, row 2.18): EnableExternalImages = true and Report.SaveAs Xml. Reports 95270 (set)
    // and 95271 (not set) have the same dataset (ExternalImagesReports.al). The DataItems part of the SaveAs Xml text is compared.
    [Test]
    procedure EnableExternalImages_SaveAsXml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
        WithImages: Text;
        Without: Text;
    begin
        WithImages := Helper.DataItemsXml(Report::"REP ExtImages On");
        Without := Helper.DataItemsXml(Report::"REP ExtImages Off");
        Observer.Observe('flag on', Helper.Facts(2000000139, 1, Report::"REP ExtImages On", 'EnableExternalImages'));
        Observer.Observe('flag off', Helper.Facts(2000000139, 1, Report::"REP ExtImages Off", 'EnableExternalImages'));
        Observer.Observe('same xml', Format(WithImages = Without));
        Observer.Observe('xml with the property', Helper.AsciiOnly(WithImages));
        // Observed on BC 27.5, 28.5 and 29.0: the property is in Report Metadata, and the SaveAs Xml dataset is the same with and without it.
        Observer.Expect('flag on', 'EnableExternalImages=Yes;');
        Observer.Expect('flag off', 'EnableExternalImages=No;');
        Observer.Expect('same xml', 'Yes');
        Observer.Expect('xml with the property', '<DataItems>|    <DataItem language="en-US" formatRegion="en-US" name="Row">|      <Columns>|        <Column name="NumCol">1</Column>|        <Column name="ImageUrl">https://example.com/images/1.png</Column>|        <Column name="AmtCol" decimalformatter="#,##0.00">1.5</Column>|        <Column name="DayCol">1/31/2025</Column>|      </Columns>|    </DataItem>|    <DataItem language="en-US" formatRegion="en-US" name="Row">|      <Columns>|        <Column name="NumCol">2</Column>|        <Column name="ImageUrl">https://example.com/images/2.png</Column>|        <Column name="AmtCol" decimalformatter="#,##0.00">3.0</Column>|        <Column name="DayCol">1/31/2025</Column>|      </Columns>|    </DataItem>|  </DataItems>|</ReportDataSet>|');
        Observer.Verify();
    end;
}
