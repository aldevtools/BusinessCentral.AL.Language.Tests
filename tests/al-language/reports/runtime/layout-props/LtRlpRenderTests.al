// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enableexternalimages-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT RLP Routes (95901), LT RLP Log (95900), reports of LtRlpRenderReports.al (56610-56699, extensions 56700-56789) and LtRlpImageReports.al (56670-56679)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced. A literal is the result of one
//   route: ok or the error (the report id replaced by <id>) and its code, for SaveAs whether the stream was written (size>0), and the
//   triggers that ran in order.
// Facts: (1) EnableExternalImages = true and not set, per route (Run, RunModal, Execute, SaveAs Xml, Pdf, Word, Excel, Html) and layout shape (no
//   layout, RDLCLayout property, rendering section, ProcessingOnly): the property changes no result on any route. (2) A report extension that
//   sets a layout property on a base report without layout (runtime issues 10990, 10994): an RDLC property is a usable layout, a Word or Excel property
//   alone is not (only SaveAs Xml works), and the extension triggers run after the base triggers.
// Already pinned elsewhere, so not repeated: SaveAs Xml of a report without layout, with and without the property
//   (corpus:"LT Y Report Props Tests"/EnableExternalImages_SaveAsXml_SameAsWithout) and Report.Execute of a report without layout and with the
//   property set (corpus:"LT RCF Tests"/RCF_EnableExternalImages_SaveAsAndExecute, the property set side only).
// SaveAs Pdf of an RDLC layout (RdlcProperty, Rendering section): the stream is written on BC 27.5, 28.5 and 29.0 alike (size>0, triggers ran), measured on the Linux BC container; the Windows service tier was not measured here, and size>0 does not tell a rendered PDF from a stub (see TestReportSaveAsPdfContent.al for the content).
// (3) EnableExternalImages with a WordLayout property, an ExcelLayout property or a rendering section with Word and Excel layouts changes no
//   result. With an RDLC layout that has an external image item, the report renders with the property and fails with the internal rendering
//   error without it (Run, RunModal, Execute, SaveAs Pdf, Word, Excel); SaveAs Xml and Html are the same. A shown request page has no built-in
//   OK action, with and without the property. The reports are in LtRlpImageReports.al.
// BC versions: 27-29

codeunit 95902 "LT RLP Render Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Routes: Codeunit "LT RLP Routes";

    local procedure Pair(var Observer: Codeunit "Probe Observer"; OnId: Integer; OffId: Integer; Route: Integer)
    var
        OnText: Text;
        OffText: Text;
    begin
        OnText := Routes.One(OnId, Route);
        OffText := Routes.One(OffId, Route);
        Observer.Observe('on', OnText);
        Observer.Observe('off', OffText);
        Observer.Observe('same', Format(OnText = OffText));
    end;

    local procedure AllRoutes(var Observer: Codeunit "Probe Observer"; ReportId: Integer)
    var
        Route: Integer;
    begin
        Observer.Observe('default', Format(Report.DefaultLayout(ReportId)));
        for Route := 1 to 8 do
            Observer.Observe(Routes.RouteName(Route), Routes.One(ReportId, Route));
    end;

    // CLAIM: Report.Run of a report with no layout: EnableExternalImages = true gives the same result as without the property (error ReportNoLayout before any trigger runs).
    [Test]
    procedure EnableExternalImages_NoLayout_Run_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A NoLayout On", Report::"LT RLP A NoLayout Off", 1);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with no layout: EnableExternalImages = true gives the same result as without the property (error ReportNoLayout before any trigger runs).
    [Test]
    procedure EnableExternalImages_NoLayout_RunModal_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A NoLayout On", Report::"LT RLP A NoLayout Off", 2);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Execute of a report with no layout: EnableExternalImages = true gives the same result as without the property (error ReportNoLayout before any trigger runs).
    [Test]
    procedure EnableExternalImages_NoLayout_Execute_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A NoLayout On", Report::"LT RLP A NoLayout Off", 3);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Pdf) of a report with no layout: EnableExternalImages = true gives the same result as without the property (error ReportNoLayout before any trigger runs).
    [Test]
    procedure EnableExternalImages_NoLayout_SaveAsPdf_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A NoLayout On", Report::"LT RLP A NoLayout Off", 5);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Word) of a report with no layout: EnableExternalImages = true gives the same result as without the property (error ReportNoLayout before any trigger runs).
    [Test]
    procedure EnableExternalImages_NoLayout_SaveAsWord_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A NoLayout On", Report::"LT RLP A NoLayout Off", 6);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Excel) of a report with no layout: EnableExternalImages = true gives the same result as without the property (error ReportNoLayout before any trigger runs).
    [Test]
    procedure EnableExternalImages_NoLayout_SaveAsExcel_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A NoLayout On", Report::"LT RLP A NoLayout Off", 7);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Html) of a report with no layout: EnableExternalImages = true gives the same result as without the property (error ReportNoLayout before any trigger runs).
    [Test]
    procedure EnableExternalImages_NoLayout_SaveAsHtml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A NoLayout On", Report::"LT RLP A NoLayout Off", 8);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Run of a report with an RDLCLayout property: EnableExternalImages = true gives the same result as without the property (ok (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RdlcProperty_Run_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A RdlcProp On", Report::"LT RLP A RdlcProp Off", 1);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with an RDLCLayout property: EnableExternalImages = true gives the same result as without the property (ok (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RdlcProperty_RunModal_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A RdlcProp On", Report::"LT RLP A RdlcProp Off", 2);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Execute of a report with an RDLCLayout property: EnableExternalImages = true gives the same result as without the property (ok (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RdlcProperty_Execute_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A RdlcProp On", Report::"LT RLP A RdlcProp Off", 3);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Xml) of a report with an RDLCLayout property: EnableExternalImages = true gives the same result as without the property (ok, the stream is written (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RdlcProperty_SaveAsXml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A RdlcProp On", Report::"LT RLP A RdlcProp Off", 4);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Pdf) of a report with an RDLCLayout property: EnableExternalImages = true gives the same result as without the property (ok, the stream is written (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RdlcProperty_SaveAsPdf_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A RdlcProp On", Report::"LT RLP A RdlcProp Off", 5);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Word) of a report with an RDLCLayout property: EnableExternalImages = true gives the same result as without the property (ok, the stream is written (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RdlcProperty_SaveAsWord_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A RdlcProp On", Report::"LT RLP A RdlcProp Off", 6);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Excel) of a report with an RDLCLayout property: EnableExternalImages = true gives the same result as without the property (ok, the stream is written (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RdlcProperty_SaveAsExcel_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A RdlcProp On", Report::"LT RLP A RdlcProp Off", 7);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Html) of a report with an RDLCLayout property: EnableExternalImages = true gives the same result as without the property (error ReportUnsupportedFormat before any trigger runs).
    [Test]
    procedure EnableExternalImages_RdlcProperty_SaveAsHtml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A RdlcProp On", Report::"LT RLP A RdlcProp Off", 8);
        Observer.Expect('on', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('off', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Run of a report with an RDLC layout in a rendering section: EnableExternalImages = true gives the same result as without the property (ok (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RenderingSection_Run_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A Rendering On", Report::"LT RLP A Rendering Off", 1);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with an RDLC layout in a rendering section: EnableExternalImages = true gives the same result as without the property (ok (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RenderingSection_RunModal_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A Rendering On", Report::"LT RLP A Rendering Off", 2);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Execute of a report with an RDLC layout in a rendering section: EnableExternalImages = true gives the same result as without the property (ok (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RenderingSection_Execute_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A Rendering On", Report::"LT RLP A Rendering Off", 3);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Xml) of a report with an RDLC layout in a rendering section: EnableExternalImages = true gives the same result as without the property (ok, the stream is written (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RenderingSection_SaveAsXml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A Rendering On", Report::"LT RLP A Rendering Off", 4);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Pdf) of a report with an RDLC layout in a rendering section: EnableExternalImages = true gives the same result as without the property (ok, the stream is written (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RenderingSection_SaveAsPdf_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A Rendering On", Report::"LT RLP A Rendering Off", 5);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Word) of a report with an RDLC layout in a rendering section: EnableExternalImages = true gives the same result as without the property (ok, the stream is written (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RenderingSection_SaveAsWord_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A Rendering On", Report::"LT RLP A Rendering Off", 6);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Excel) of a report with an RDLC layout in a rendering section: EnableExternalImages = true gives the same result as without the property (ok, the stream is written (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_RenderingSection_SaveAsExcel_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A Rendering On", Report::"LT RLP A Rendering Off", 7);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Html) of a report with an RDLC layout in a rendering section: EnableExternalImages = true gives the same result as without the property (error ReportUnsupportedFormat before any trigger runs).
    [Test]
    procedure EnableExternalImages_RenderingSection_SaveAsHtml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A Rendering On", Report::"LT RLP A Rendering Off", 8);
        Observer.Expect('on', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('off', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Run of a report with ProcessingOnly = true: EnableExternalImages = true gives the same result as without the property (ok (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_ProcessingOnly_Run_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A ProcOnly On", Report::"LT RLP A ProcOnly Off", 1);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with ProcessingOnly = true: EnableExternalImages = true gives the same result as without the property (ok (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_ProcessingOnly_RunModal_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A ProcOnly On", Report::"LT RLP A ProcOnly Off", 2);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Execute of a report with ProcessingOnly = true: EnableExternalImages = true gives the same result as without the property (ok (triggers ran: Pre,Row,Row,Post)).
    [Test]
    procedure EnableExternalImages_ProcessingOnly_Execute_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A ProcOnly On", Report::"LT RLP A ProcOnly Off", 3);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Xml) of a report with ProcessingOnly = true: EnableExternalImages = true gives the same result as without the property (error ReportProcessingOnly before any trigger runs).
    [Test]
    procedure EnableExternalImages_ProcessingOnly_SaveAsXml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A ProcOnly On", Report::"LT RLP A ProcOnly Off", 4);
        Observer.Expect('on', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('off', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Pdf) of a report with ProcessingOnly = true: EnableExternalImages = true gives the same result as without the property (error ReportProcessingOnly before any trigger runs).
    [Test]
    procedure EnableExternalImages_ProcessingOnly_SaveAsPdf_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A ProcOnly On", Report::"LT RLP A ProcOnly Off", 5);
        Observer.Expect('on', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('off', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Word) of a report with ProcessingOnly = true: EnableExternalImages = true gives the same result as without the property (error ReportProcessingOnly before any trigger runs).
    [Test]
    procedure EnableExternalImages_ProcessingOnly_SaveAsWord_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A ProcOnly On", Report::"LT RLP A ProcOnly Off", 6);
        Observer.Expect('on', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('off', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Excel) of a report with ProcessingOnly = true: EnableExternalImages = true gives the same result as without the property (error ReportProcessingOnly before any trigger runs).
    [Test]
    procedure EnableExternalImages_ProcessingOnly_SaveAsExcel_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A ProcOnly On", Report::"LT RLP A ProcOnly Off", 7);
        Observer.Expect('on', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('off', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Html) of a report with ProcessingOnly = true: EnableExternalImages = true gives the same result as without the property (error ReportProcessingOnly before any trigger runs).
    [Test]
    procedure EnableExternalImages_ProcessingOnly_SaveAsHtml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP A ProcOnly On", Report::"LT RLP A ProcOnly Off", 8);
        Observer.Expect('on', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('off', 'error:Report <id> is a processing-only report. Output cannot be rendered and saved to a file.|ReportProcessingOnly log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: ReportExtension RdlcLayoutOnly RunsAndSavesAndTriggerOrder: Report.Run gives ok (triggers ran: Pre,XPre,Row,Row,Post,XPost); SaveAs Xml gives ok, the stream is written (triggers ran: Pre,XPre,Row,Row,Post,XPost); SaveAs Pdf gives ok, the stream is written (triggers ran: Pre,XPre,Row,Row,Post,XPost).
    [Test]
    procedure ReportExtension_RdlcLayoutOnly_RunsAndSavesAndTriggerOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AllRoutes(Observer, Report::"LT RLP C NoneXR");
        Observer.Expect('default', 'RDLC');
        Observer.Expect('Run', 'ok log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('RunModal', 'ok log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('Execute', 'ok log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Xml', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Pdf', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Word', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Excel', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Html', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    // CLAIM: ReportExtension WordLayoutOnly NoLayoutExceptXml: Report.Run gives error ReportNoLayout before any trigger runs; SaveAs Xml gives ok, the stream is written (triggers ran: Pre,XPre,Row,Row,Post,XPost); SaveAs Pdf gives error ReportNoLayout before any trigger runs.
    [Test]
    procedure ReportExtension_WordLayoutOnly_NoLayoutExceptXml()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AllRoutes(Observer, Report::"LT RLP C NoneXW");
        Observer.Expect('default', 'RDLC');
        Observer.Expect('Run', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('RunModal', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('Execute', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Xml', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Pdf', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Word', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Excel', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Html', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Verify();
    end;

    // CLAIM: ReportExtension ExcelLayoutOnly NoLayoutExceptXml: Report.Run gives error ReportNoLayout before any trigger runs; SaveAs Xml gives ok, the stream is written (triggers ran: Pre,XPre,Row,Row,Post,XPost); SaveAs Pdf gives error ReportNoLayout before any trigger runs.
    [Test]
    procedure ReportExtension_ExcelLayoutOnly_NoLayoutExceptXml()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AllRoutes(Observer, Report::"LT RLP C NoneXX");
        Observer.Expect('default', 'RDLC');
        Observer.Expect('Run', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('RunModal', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('Execute', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Xml', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Pdf', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Word', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Excel', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Html', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Verify();
    end;

    // CLAIM: ReportExtension NoLayoutProperty NoLayoutExceptXml: Report.Run gives error ReportNoLayout before any trigger runs; SaveAs Xml gives ok, the stream is written (triggers ran: Pre,XPre,Row,Row,Post,XPost); SaveAs Pdf gives error ReportNoLayout before any trigger runs.
    [Test]
    procedure ReportExtension_NoLayoutProperty_NoLayoutExceptXml()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AllRoutes(Observer, Report::"LT RLP C NoneXNoProp");
        Observer.Expect('default', 'RDLC');
        Observer.Expect('Run', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('RunModal', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('Execute', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Xml', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Pdf', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Word', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Excel', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('SaveAs Html', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Verify();
    end;

    // CLAIM: ReportExtension RdlcLayoutOverBaseRdlc RunsAndSaves: Report.Run gives ok (triggers ran: Pre,XPre,Row,Row,Post,XPost); SaveAs Xml gives ok, the stream is written (triggers ran: Pre,XPre,Row,Row,Post,XPost); SaveAs Pdf gives ok, the stream is written (triggers ran: Pre,XPre,Row,Row,Post,XPost).
    [Test]
    procedure ReportExtension_RdlcLayoutOverBaseRdlc_RunsAndSaves()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AllRoutes(Observer, Report::"LT RLP C RdlcXR");
        Observer.Expect('default', 'RDLC');
        Observer.Expect('Run', 'ok log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('RunModal', 'ok log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('Execute', 'ok log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Xml', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Pdf', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Word', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Excel', 'ok size>0=Yes log=Pre,XPre,Row,Row,Post,XPost');
        Observer.Expect('SaveAs Html', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    // CLAIM: ReportExtension TwoRdlcExtensions BothTriggersRun: Report.Run gives ok (triggers ran: Pre,XPre,XPre,Row,Row,Post,XPost,XPost); SaveAs Xml gives ok, the stream is written (triggers ran: Pre,XPre,XPre,Row,Row,Post,XPost,XPost); SaveAs Pdf gives ok, the stream is written (triggers ran: Pre,XPre,XPre,Row,Row,Post,XPost,XPost).
    [Test]
    procedure ReportExtension_TwoRdlcExtensions_BothTriggersRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AllRoutes(Observer, Report::"LT RLP C NoneX2R");
        Observer.Expect('default', 'RDLC');
        Observer.Expect('Run', 'ok log=Pre,XPre,XPre,Row,Row,Post,XPost,XPost');
        Observer.Expect('RunModal', 'ok log=Pre,XPre,XPre,Row,Row,Post,XPost,XPost');
        Observer.Expect('Execute', 'ok log=Pre,XPre,XPre,Row,Row,Post,XPost,XPost');
        Observer.Expect('SaveAs Xml', 'ok size>0=Yes log=Pre,XPre,XPre,Row,Row,Post,XPost,XPost');
        Observer.Expect('SaveAs Pdf', 'ok size>0=Yes log=Pre,XPre,XPre,Row,Row,Post,XPost,XPost');
        Observer.Expect('SaveAs Word', 'ok size>0=Yes log=Pre,XPre,XPre,Row,Row,Post,XPost,XPost');
        Observer.Expect('SaveAs Excel', 'ok size>0=Yes log=Pre,XPre,XPre,Row,Row,Post,XPost,XPost');
        Observer.Expect('SaveAs Html', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Verify();
    end;


    // CLAIM: Report.Run of a report with a WordLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordProp_Run_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordProp On", Report::"LT RLP D WordProp Off", 1);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with a WordLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordProp_RunModal_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordProp On", Report::"LT RLP D WordProp Off", 2);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Execute of a report with a WordLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordProp_Execute_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordProp On", Report::"LT RLP D WordProp Off", 3);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Xml) of a report with a WordLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordProp_SaveAsXml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordProp On", Report::"LT RLP D WordProp Off", 4);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Pdf) of a report with a WordLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordProp_SaveAsPdf_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordProp On", Report::"LT RLP D WordProp Off", 5);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Word) of a report with a WordLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordProp_SaveAsWord_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordProp On", Report::"LT RLP D WordProp Off", 6);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Excel) of a report with a WordLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordProp_SaveAsExcel_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordProp On", Report::"LT RLP D WordProp Off", 7);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Html) of a report with a WordLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordProp_SaveAsHtml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordProp On", Report::"LT RLP D WordProp Off", 8);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Run of a report with an ExcelLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_ExcelProp_Run_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D ExcelProp On", Report::"LT RLP D ExcelProp Off", 1);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with an ExcelLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_ExcelProp_RunModal_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D ExcelProp On", Report::"LT RLP D ExcelProp Off", 2);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Execute of a report with an ExcelLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_ExcelProp_Execute_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D ExcelProp On", Report::"LT RLP D ExcelProp Off", 3);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Xml) of a report with an ExcelLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_ExcelProp_SaveAsXml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D ExcelProp On", Report::"LT RLP D ExcelProp Off", 4);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Pdf) of a report with an ExcelLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_ExcelProp_SaveAsPdf_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D ExcelProp On", Report::"LT RLP D ExcelProp Off", 5);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Word) of a report with an ExcelLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_ExcelProp_SaveAsWord_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D ExcelProp On", Report::"LT RLP D ExcelProp Off", 6);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Excel) of a report with an ExcelLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_ExcelProp_SaveAsExcel_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D ExcelProp On", Report::"LT RLP D ExcelProp Off", 7);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Html) of a report with an ExcelLayout property: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_ExcelProp_SaveAsHtml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D ExcelProp On", Report::"LT RLP D ExcelProp Off", 8);
        Observer.Expect('on', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('off', 'error:Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.|ReportNoLayout log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Run of a report with a rendering section with a Word and an Excel layout: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordExcel_Run_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordExcel On", Report::"LT RLP D WordExcel Off", 1);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with a rendering section with a Word and an Excel layout: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordExcel_RunModal_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordExcel On", Report::"LT RLP D WordExcel Off", 2);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Execute of a report with a rendering section with a Word and an Excel layout: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordExcel_Execute_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordExcel On", Report::"LT RLP D WordExcel Off", 3);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Xml) of a report with a rendering section with a Word and an Excel layout: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordExcel_SaveAsXml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordExcel On", Report::"LT RLP D WordExcel Off", 4);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Pdf) of a report with a rendering section with a Word and an Excel layout: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordExcel_SaveAsPdf_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordExcel On", Report::"LT RLP D WordExcel Off", 5);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Word) of a report with a rendering section with a Word and an Excel layout: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordExcel_SaveAsWord_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordExcel On", Report::"LT RLP D WordExcel Off", 6);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Excel) of a report with a rendering section with a Word and an Excel layout: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordExcel_SaveAsExcel_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordExcel On", Report::"LT RLP D WordExcel Off", 7);
        Observer.Expect('on', 'error:The Excel output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('off', 'error:The Excel output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Html) of a report with a rendering section with a Word and an Excel layout: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_WordExcel_SaveAsHtml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D WordExcel On", Report::"LT RLP D WordExcel Off", 8);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Run of a report with an RDLC layout with an external image item: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Image_Run_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Image On", Report::"LT RLP D Image Off", 1);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with an RDLC layout with an external image item: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Image_RunModal_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Image On", Report::"LT RLP D Image Off", 2);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.Execute of a report with an RDLC layout with an external image item: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Image_Execute_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Image On", Report::"LT RLP D Image Off", 3);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Xml) of a report with an RDLC layout with an external image item: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_Image_SaveAsXml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Image On", Report::"LT RLP D Image Off", 4);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Pdf) of a report with an RDLC layout with an external image item: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Image_SaveAsPdf_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Image On", Report::"LT RLP D Image Off", 5);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Word) of a report with an RDLC layout with an external image item: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Image_SaveAsWord_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Image On", Report::"LT RLP D Image Off", 6);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Excel) of a report with an RDLC layout with an external image item: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Image_SaveAsExcel_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Image On", Report::"LT RLP D Image Off", 7);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Html) of a report with an RDLC layout with an external image item: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_Image_SaveAsHtml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Image On", Report::"LT RLP D Image Off", 8);
        Observer.Expect('on', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('off', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Xml) of a report with an RDLC layout with an external image item and a shown request page: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_Page_SaveAsXml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Page On", Report::"LT RLP D Page Off", 4);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Pdf) of a report with an RDLC layout with an external image item and a shown request page: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Page_SaveAsPdf_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Page On", Report::"LT RLP D Page Off", 5);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Word) of a report with an RDLC layout with an external image item and a shown request page: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Page_SaveAsWord_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Page On", Report::"LT RLP D Page Off", 6);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Excel) of a report with an RDLC layout with an external image item and a shown request page: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Page_SaveAsExcel_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Page On", Report::"LT RLP D Page Off", 7);
        Observer.Expect('on', 'ok size>0=Yes log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.SaveAs(Html) of a report with an RDLC layout with an external image item and a shown request page: with EnableExternalImages = true gives the same result as without the property.
    [Test]
    procedure EnableExternalImages_Page_SaveAsHtml_SameAsWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Page On", Report::"LT RLP D Page Off", 8);
        Observer.Expect('on', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('off', 'error:The Html output format is not supported by the current report layout format.|ReportUnsupportedFormat log=');
        Observer.Expect('same', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Report.Execute of a report with an RDLC layout with an external image item and a shown request page: with EnableExternalImages = true runs, and without the property fails with the internal rendering error.
    [Test]
    procedure EnableExternalImages_Page_Execute_DiffersFromWithout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Pair(Observer, Report::"LT RLP D Page On", Report::"LT RLP D Page Off", 3);
        Observer.Expect('on', 'ok log=Pre,Row,Row,Post');
        Observer.Expect('off', 'error:The system encountered an internal error while rendering the report.|ReportingService:Rpc log=Pre,Row,Row');
        Observer.Expect('same', 'No');
        Observer.Verify();
    end;

    // CLAIM: Report.Run of a report with an RDLC layout with an external image item and a shown request page, EnableExternalImages set: the request page opens and has no built-in OK action.
    [Test]
    [HandlerFunctions('PageOnHandler')]
    procedure EnableExternalImages_Page_Run_On_HasNoOkAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', Routes.One(Report::"LT RLP D Page On", 1));
        Observer.Expect('result', 'error:The built-in action = OK is not found on the page.|TestActionNotFound log=Handler');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with an RDLC layout with an external image item and a shown request page, EnableExternalImages set: the request page opens and has no built-in OK action.
    [Test]
    [HandlerFunctions('PageOnHandler')]
    procedure EnableExternalImages_Page_RunModal_On_HasNoOkAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', Routes.One(Report::"LT RLP D Page On", 2));
        Observer.Expect('result', 'error:The built-in action = OK is not found on the page.|TestActionNotFound log=Handler');
        Observer.Verify();
    end;

    // CLAIM: Report.Run of a report with an RDLC layout with an external image item and a shown request page, EnableExternalImages not set: the request page opens and has no built-in OK action.
    [Test]
    [HandlerFunctions('PageOffHandler')]
    procedure EnableExternalImages_Page_Run_Off_HasNoOkAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', Routes.One(Report::"LT RLP D Page Off", 1));
        Observer.Expect('result', 'error:The built-in action = OK is not found on the page.|TestActionNotFound log=Handler');
        Observer.Verify();
    end;

    // CLAIM: Report.RunModal of a report with an RDLC layout with an external image item and a shown request page, EnableExternalImages not set: the request page opens and has no built-in OK action.
    [Test]
    [HandlerFunctions('PageOffHandler')]
    procedure EnableExternalImages_Page_RunModal_Off_HasNoOkAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', Routes.One(Report::"LT RLP D Page Off", 2));
        Observer.Expect('result', 'error:The built-in action = OK is not found on the page.|TestActionNotFound log=Handler');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure PageOnHandler(var RequestPage: TestRequestPage "LT RLP D Page On")
    var
        Log: Codeunit "LT RLP Log";
    begin
        Log.Add('Handler');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PageOffHandler(var RequestPage: TestRequestPage "LT RLP D Page Off")
    var
        Log: Codeunit "LT RLP Log";
    begin
        Log.Add('Handler');
        RequestPage.OK().Invoke();
    end;
}
