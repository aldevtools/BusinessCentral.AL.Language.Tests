// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-runrequestpage-method
// Scope: in-scope
// Fixtures used: Assert (60021), LT Y Line (75530)
// Facts: the parameters text Report.RunRequestPage returns after OK for a report that has neither a request page option variable nor a
//   data item (al-runner issue 11977): one self-closing ReportParameters element with name and id, no Options and no DataItems element.
//   The same text with request page controls bound to Rec of a source table (temporary or not), without a requestpage section and with
//   an empty one.
// Measured elsewhere: the same element after a handler leaves the page open and OnQueryClosePage answers false
//   (RequestPageLeftOpenSourceTable.al); the text with options and data items (W3ReportParametersText.al).
// BC versions: 27+

// local object: the request page with a temporary source table and no option variable is what is measured
report 68442 "RPT PrmBare TempSource"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
        end;
    }
}

// local object: the same over a database row
report 68443 "RPT PrmBare DbSource"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";

        layout
        {
            area(Content)
            {
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }
}

// local object: a report without a requestpage section
report 68444 "RPT PrmBare NoSection"
{
    UsageCategory = None;
    ProcessingOnly = true;
}

// local object: a request page with an empty content area
report 68445 "RPT PrmBare EmptySection"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
            }
        }
    }
}

codeunit 68441 "RPT PrmBare Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Line: Record "LT Y Line";
    begin
        Line.DeleteAll();
        Line.Init();
        Line.DocNo := 'PRMBARE';
        Line.Insert();
        Commit();
    end;

    local procedure SelfClosing(Name: Text; Id: Integer): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + Name + '" id="' + Format(Id, 0, 9) + '" />');
    end;

    [Test]
    [HandlerFunctions('TempSourceOK')]
    procedure Report_RunRequestPage_TempSourceTableOK_ReturnsSelfClosingElement()
    // CLAIM: Report.RunRequestPage and OK, request page over a temporary source table, no option and no data item: one self-closing ReportParameters element.
    begin
        Initialize();
        Assert.AreEqual(SelfClosing('RPT PrmBare TempSource', Report::"RPT PrmBare TempSource"),
            Report.RunRequestPage(Report::"RPT PrmBare TempSource"), 'parameters');
    end;

    [Test]
    [HandlerFunctions('TempSourceOK')]
    procedure Report_RunRequestPage_InstanceTempSourceTableOK_ReturnsSelfClosingElement()
    // CLAIM: RunRequestPage() of a report variable returns the same self-closing element as the static call.
    var
        Bare: Report "RPT PrmBare TempSource";
    begin
        Initialize();
        Assert.AreEqual(SelfClosing('RPT PrmBare TempSource', Report::"RPT PrmBare TempSource"), Bare.RunRequestPage(), 'parameters');
    end;

    [Test]
    [HandlerFunctions('DbSourceOK')]
    procedure Report_RunRequestPage_DbSourceTableOK_ReturnsSelfClosingElement()
    // CLAIM: a request page over a database row, no option and no data item: one self-closing ReportParameters element.
    begin
        Initialize();
        Assert.AreEqual(SelfClosing('RPT PrmBare DbSource', Report::"RPT PrmBare DbSource"),
            Report.RunRequestPage(Report::"RPT PrmBare DbSource"), 'parameters');
    end;

    [Test]
    [HandlerFunctions('NoSectionOK')]
    procedure Report_RunRequestPage_NoRequestPageSectionOK_ReturnsSelfClosingElement()
    // CLAIM: a report without a requestpage section still calls the handler, and OK returns one self-closing ReportParameters element.
    begin
        Initialize();
        Assert.AreEqual(SelfClosing('RPT PrmBare NoSection', Report::"RPT PrmBare NoSection"),
            Report.RunRequestPage(Report::"RPT PrmBare NoSection"), 'parameters');
    end;

    [Test]
    [HandlerFunctions('EmptySectionOK')]
    procedure Report_RunRequestPage_EmptyRequestPageOK_ReturnsSelfClosingElement()
    // CLAIM: a report with an empty request page content area: one self-closing ReportParameters element.
    begin
        Initialize();
        Assert.AreEqual(SelfClosing('RPT PrmBare EmptySection', Report::"RPT PrmBare EmptySection"),
            Report.RunRequestPage(Report::"RPT PrmBare EmptySection"), 'parameters');
    end;

    [RequestPageHandler]
    procedure TempSourceOK(var RequestPage: TestRequestPage "RPT PrmBare TempSource")
    begin
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure DbSourceOK(var RequestPage: TestRequestPage "RPT PrmBare DbSource")
    begin
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure NoSectionOK(var RequestPage: TestRequestPage "RPT PrmBare NoSection")
    begin
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure EmptySectionOK(var RequestPage: TestRequestPage "RPT PrmBare EmptySection")
    begin
        RequestPage.OK().Invoke();
    end;
}
