// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-get-started-call-dotnet-from-al
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer
// Fixtures used: reports 99420 to 99427 and log 99428 (LTDtPlacesReports.al), System Application "Temp Blob"
// Probe: the character before AM/PM in DotNet System.DateTime.ToString() and ToString('t') in the places of a report that
//   codeunit 99043 "LT DotNet DtAmPmSpace" does not read: request page triggers, request page handler, report handler,
//   report triggers, and a FormatRegion or Language from the property, a report variable, a trigger or the request page.
//   One test reads one place. The expected text is "ToString() | ToString('t')"; <U+202F> is the narrow no-break space,
//   a space is U+0020.
// Measured locally on BC on Linux 28.5:
//   - No place writes U+202F. With the session's culture or en-US the texts are "1/15/2023 3:04:05 PM | 3:04 PM", with U+0020.
//   - A report with FormatRegion = 'de-DE' still has the session's culture in OnInitReport, in the request page's OnInit, in a
//     [ReportHandler] and in a procedure of its report variable. Its request page handler, OnOpenPage, OnClosePage and the
//     report triggers from OnPreReport on are de-DE.
//   - CurrReport.Language := 1031 does not change the .NET texts.
// Not measured: a FormatRegion other than de-DE and en-US, other moments than 15:04:05 (codeunit 99043 reads them), a
//   request page or a [ReportHandler] of a report started by another report, a report with a layout.
// BC versions: 27, 28, 29

codeunit 99429 "LT DtPl Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT DtPl Log";

    local procedure UsPlain(): Text
    begin
        exit('1/15/2023 3:04:05 PM | 3:04 PM');
    end;

    local procedure German(): Text
    begin
        exit('15.01.2023 15:04:05 | 15:04');
    end;

    local procedure Verify(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('is [%1], expected [%2]', Actual, Expected);
    end;

    local procedure Cell(Expected: Text; Route: Text; De: Boolean; Place: Text)
    begin
        Log.Start('');
        Go(Route, De);
        Verify(Expected, Log.Read(Place));
    end;

    local procedure SetCell(Expected: Text; Mode: Text; ReportId: Integer; Place: Text)
    begin
        Log.Start(Mode);
        Report.Run(ReportId, false);
        Verify(Expected, Log.Read(Place));
    end;

    local procedure Parameters(ReportId: Integer; ReportName: Text): Text
    var
        Xml: Label '<?xml version="1.0" standalone="yes"?><ReportParameters name="%1" id="%2"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', Locked = true;
    begin
        exit(StrSubstNo(Xml, ReportName, Format(ReportId, 0, 9)));
    end;

    local procedure Go(Route: Text; De: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Proc: Integer;
        ProcName: Text;
        Xml: Integer;
        XmlName: Text;
    begin
        Proc := Report::"LT DtPl Proc";
        ProcName := 'LT DtPl Proc';
        Xml := Report::"LT DtPl Xml";
        XmlName := 'LT DtPl Xml';
        if De then begin
            Proc := Report::"LT DtPl Proc De";
            ProcName := 'LT DtPl Proc De';
            Xml := Report::"LT DtPl Xml De";
            XmlName := 'LT DtPl Xml De';
        end;
        TempBlob.CreateOutStream(Out);
        case Route of
            'run':
                Report.Run(Proc, false);
            'execute':
                Report.Execute(Proc, '');
            'executeparam':
                Report.Execute(Proc, Parameters(Proc, ProcName));
            'savexml':
                Report.SaveAs(Xml, '', ReportFormat::Xml, Out);
            'savexmlparam':
                Report.SaveAs(Xml, Parameters(Xml, XmlName), ReportFormat::Xml, Out);
            'saveproc':
                if Report.SaveAs(Proc, '', ReportFormat::Xml, Out) then;
            'dialog':
                Report.Run(Proc);
            'requestonly':
                if Report.RunRequestPage(Proc) = '' then;
        end;
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "LT DtPl Proc")
    begin
        Log.Add('handler');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PageHandlerDe(var RequestPage: TestRequestPage "LT DtPl Proc De")
    begin
        Log.Add('handler');
        RequestPage.OK().Invoke();
    end;

    [ReportHandler]
    procedure ReportHandler(var Handled: Report "LT DtPl Proc")
    begin
        Log.Add('handler');
    end;

    [ReportHandler]
    procedure ReportHandlerDe(var Handled: Report "LT DtPl Proc De")
    begin
        Log.Add('handler');
    end;

    // Report.Run without the request page
    [Test]
    procedure Run_OnInitReport()
    begin
        Cell(UsPlain(), 'run', false, 'init');
    end;

    [Test]
    procedure Run_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'run', false, 'rpinit');
    end;

    [Test]
    procedure Run_OnPreReport()
    begin
        Cell(UsPlain(), 'run', false, 'pre');
    end;

    [Test]
    procedure Run_OnPreDataItem()
    begin
        Cell(UsPlain(), 'run', false, 'preitem');
    end;

    [Test]
    procedure Run_OnAfterGetRecord()
    begin
        Cell(UsPlain(), 'run', false, 'row');
    end;

    [Test]
    procedure Run_OnPostDataItem()
    begin
        Cell(UsPlain(), 'run', false, 'postitem');
    end;

    [Test]
    procedure Run_OnPostReport()
    begin
        Cell(UsPlain(), 'run', false, 'post');
    end;

    [Test]
    procedure RunDe_OnInitReport()
    begin
        Cell(UsPlain(), 'run', true, 'init');
    end;

    [Test]
    procedure RunDe_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'run', true, 'rpinit');
    end;

    [Test]
    procedure RunDe_OnPreReport()
    begin
        Cell(German(), 'run', true, 'pre');
    end;

    [Test]
    procedure RunDe_OnPreDataItem()
    begin
        Cell(German(), 'run', true, 'preitem');
    end;

    [Test]
    procedure RunDe_OnAfterGetRecord()
    begin
        Cell(German(), 'run', true, 'row');
    end;

    [Test]
    procedure RunDe_OnPostDataItem()
    begin
        Cell(German(), 'run', true, 'postitem');
    end;

    [Test]
    procedure RunDe_OnPostReport()
    begin
        Cell(German(), 'run', true, 'post');
    end;

    // Report.Execute
    [Test]
    procedure Execute_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'execute', false, 'rpinit');
    end;

    [Test]
    procedure ExecuteDe_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'execute', true, 'rpinit');
    end;

    [Test]
    procedure ExecuteParam_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'executeparam', false, 'rpinit');
    end;

    [Test]
    procedure ExecuteParam_OnOpenPage()
    begin
        Cell(UsPlain(), 'executeparam', false, 'rpopen');
    end;

    [Test]
    procedure ExecuteParam_OnClosePage()
    begin
        Cell(UsPlain(), 'executeparam', false, 'rpclose');
    end;

    [Test]
    procedure ExecuteParamDe_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'executeparam', true, 'rpinit');
    end;

    [Test]
    procedure ExecuteParamDe_OnOpenPage()
    begin
        Cell(German(), 'executeparam', true, 'rpopen');
    end;

    [Test]
    procedure ExecuteParamDe_OnClosePage()
    begin
        Cell(German(), 'executeparam', true, 'rpclose');
    end;

    // Report.SaveAs Xml
    [Test]
    procedure SaveXml_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'savexml', false, 'rpinit');
    end;

    [Test]
    procedure SaveXmlDe_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'savexml', true, 'rpinit');
    end;

    [Test]
    procedure SaveXmlParam_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'savexmlparam', false, 'rpinit');
    end;

    [Test]
    procedure SaveXmlParam_OnOpenPage()
    begin
        Cell(UsPlain(), 'savexmlparam', false, 'rpopen');
    end;

    [Test]
    procedure SaveXmlParam_OnClosePage()
    begin
        Cell(UsPlain(), 'savexmlparam', false, 'rpclose');
    end;

    [Test]
    procedure SaveXmlParamDe_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'savexmlparam', true, 'rpinit');
    end;

    [Test]
    procedure SaveXmlParamDe_OnOpenPage()
    begin
        Cell(German(), 'savexmlparam', true, 'rpopen');
    end;

    [Test]
    procedure SaveXmlParamDe_OnClosePage()
    begin
        Cell(German(), 'savexmlparam', true, 'rpclose');
    end;

    // Report.SaveAs Xml of a processing-only report: the call fails after OnInit
    [Test]
    procedure SaveProcOnly_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'saveproc', false, 'rpinit');
    end;

    [Test]
    procedure SaveProcOnlyDe_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'saveproc', true, 'rpinit');
    end;

    // Report.Run answered by a [ReportHandler]
    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure ReportHandlerRun_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'dialog', false, 'rpinit');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure ReportHandlerRun_Handler()
    begin
        Cell(UsPlain(), 'dialog', false, 'handler');
    end;

    [Test]
    [HandlerFunctions('ReportHandlerDe')]
    procedure ReportHandlerRunDe_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'dialog', true, 'rpinit');
    end;

    [Test]
    [HandlerFunctions('ReportHandlerDe')]
    procedure ReportHandlerRunDe_Handler()
    begin
        Cell(UsPlain(),'dialog', true, 'handler');
    end;

    // Report.RunRequestPage answered by a [ReportHandler]
    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure ReportHandlerReqPage_OnInit()
    begin
        Cell(UsPlain(), 'requestonly', false, 'rpinit');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure ReportHandlerReqPage_Handler()
    begin
        Cell(UsPlain(), 'requestonly', false, 'handler');
    end;

    [Test]
    [HandlerFunctions('ReportHandlerDe')]
    procedure ReportHandlerReqPageDe_OnInit()
    begin
        Cell(UsPlain(), 'requestonly', true, 'rpinit');
    end;

    [Test]
    [HandlerFunctions('ReportHandlerDe')]
    procedure ReportHandlerReqPageDe_Handler()
    begin
        Cell(UsPlain(),'requestonly', true, 'handler');
    end;

    // Report.Run with the request page shown to a [RequestPageHandler]
    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Shown_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'dialog', false, 'rpinit');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Shown_OnOpenPage()
    begin
        Cell(UsPlain(), 'dialog', false, 'rpopen');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Shown_RequestPageHandler()
    begin
        Cell(UsPlain(), 'dialog', false, 'handler');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Shown_OnClosePage()
    begin
        Cell(UsPlain(), 'dialog', false, 'rpclose');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Shown_OnPreReport()
    begin
        Cell(UsPlain(), 'dialog', false, 'pre');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure ShownDe_RequestPageOnInit()
    begin
        Cell(UsPlain(), 'dialog', true, 'rpinit');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure ShownDe_OnOpenPage()
    begin
        Cell(German(), 'dialog', true, 'rpopen');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure ShownDe_RequestPageHandler()
    begin
        Cell(German(), 'dialog', true, 'handler');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure ShownDe_OnClosePage()
    begin
        Cell(German(), 'dialog', true, 'rpclose');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure ShownDe_OnPreReport()
    begin
        Cell(German(), 'dialog', true, 'pre');
    end;

    // Report.RunRequestPage with the page shown to a [RequestPageHandler]
    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ReqPageOnly_OnInit()
    begin
        Cell(UsPlain(), 'requestonly', false, 'rpinit');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ReqPageOnly_OnOpenPage()
    begin
        Cell(UsPlain(), 'requestonly', false, 'rpopen');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ReqPageOnly_RequestPageHandler()
    begin
        Cell(UsPlain(), 'requestonly', false, 'handler');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ReqPageOnly_OnClosePage()
    begin
        Cell(UsPlain(), 'requestonly', false, 'rpclose');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure ReqPageOnlyDe_OnInit()
    begin
        Cell(UsPlain(), 'requestonly', true, 'rpinit');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure ReqPageOnlyDe_OnOpenPage()
    begin
        Cell(German(), 'requestonly', true, 'rpopen');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure ReqPageOnlyDe_RequestPageHandler()
    begin
        Cell(German(), 'requestonly', true, 'handler');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure ReqPageOnlyDe_OnClosePage()
    begin
        Cell(German(), 'requestonly', true, 'rpclose');
    end;

    // FormatRegion = 'en-US' as a property
    [Test]
    procedure PropertyUs_OnPreReport()
    begin
        SetCell(UsPlain(), '', Report::"LT DtPl Us", 'pre');
    end;

    [Test]
    procedure PropertyUs_OnAfterGetRecord()
    begin
        SetCell(UsPlain(), '', Report::"LT DtPl Us", 'row');
    end;

    // Set by OnPreReport of the run
    [Test]
    procedure PreReportSetsDe_SameTrigger()
    begin
        SetCell(German(), 'pre de', Report::"LT DtPl Set", 'pre');
    end;

    [Test]
    procedure PreReportSetsDe_OnAfterGetRecord()
    begin
        SetCell(UsPlain(), 'pre de', Report::"LT DtPl Set", 'row');
    end;

    [Test]
    procedure PreReportSetsUs_SameTrigger()
    begin
        SetCell(UsPlain(), 'pre en', Report::"LT DtPl Set", 'pre');
    end;

    [Test]
    procedure PreReportSetsUs_OnAfterGetRecord()
    begin
        SetCell(UsPlain(), 'pre en', Report::"LT DtPl Set", 'row');
    end;

    [Test]
    procedure DeReportPreSetsUs_SameTrigger()
    begin
        SetCell(UsPlain(), 'pre en', Report::"LT DtPl Set De", 'pre');
    end;

    [Test]
    procedure DeReportPreSetsUs_OnAfterGetRecord()
    begin
        SetCell(German(), 'pre en', Report::"LT DtPl Set De", 'row');
    end;

    [Test]
    procedure PreReportSetsLang_SameTrigger()
    begin
        SetCell(UsPlain(), 'pre lang', Report::"LT DtPl Set", 'pre');
    end;

    [Test]
    procedure PreReportSetsLang_OnAfterGetRecord()
    begin
        SetCell(UsPlain(), 'pre lang', Report::"LT DtPl Set", 'row');
    end;

    // Set by OnInitReport
    [Test]
    procedure InitSetsDe_OnInitReport()
    begin
        SetCell(German(), 'init de', Report::"LT DtPl Set", 'init');
    end;

    [Test]
    procedure InitSetsDe_OnPreReport()
    begin
        SetCell(German(), 'init de', Report::"LT DtPl Set", 'pre');
    end;

    [Test]
    procedure InitSetsUs_OnInitReport()
    begin
        SetCell(UsPlain(), 'init en', Report::"LT DtPl Set", 'init');
    end;

    [Test]
    procedure InitSetsUs_OnPreReport()
    begin
        SetCell(UsPlain(), 'init en', Report::"LT DtPl Set", 'pre');
    end;

    [Test]
    procedure DeReportInitSetsUs_OnInitReport()
    begin
        SetCell(UsPlain(), 'init en', Report::"LT DtPl Set De", 'init');
    end;

    [Test]
    procedure DeReportInitSetsUs_OnPreReport()
    begin
        SetCell(UsPlain(), 'init en', Report::"LT DtPl Set De", 'pre');
    end;

    [Test]
    procedure InitSetsLang_OnInitReport()
    begin
        SetCell(UsPlain(), 'init lang', Report::"LT DtPl Set", 'init');
    end;

    [Test]
    procedure InitSetsLang_OnPreReport()
    begin
        SetCell(UsPlain(), 'init lang', Report::"LT DtPl Set", 'pre');
    end;

    // Set on the request page (OnOpenPage)
    [Test]
    [HandlerFunctions('PageHandler')]
    procedure PageSetsDe_OnOpenPage()
    begin
        Log.Start('page de');
        Go('dialog', false);
        Verify(German(), Log.Read('rpopen'));
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure PageSetsDe_OnPreReport()
    begin
        Log.Start('page de');
        Go('dialog', false);
        Verify(German(), Log.Read('pre'));
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure PageSetsUs_OnOpenPage()
    begin
        Log.Start('page en');
        Go('dialog', false);
        Verify(UsPlain(), Log.Read('rpopen'));
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure PageSetsUs_OnPreReport()
    begin
        Log.Start('page en');
        Go('dialog', false);
        Verify(UsPlain(), Log.Read('pre'));
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure PageSetsLang_OnOpenPage()
    begin
        Log.Start('page lang');
        Go('dialog', false);
        Verify(UsPlain(), Log.Read('rpopen'));
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure PageSetsLang_OnPreReport()
    begin
        Log.Start('page lang');
        Go('dialog', false);
        Verify(UsPlain(), Log.Read('pre'));
    end;

    // Set on the report variable before the run
    [Test]
    procedure VariableSetsDe_OnPreReport()
    var
        SetReport: Report "LT DtPl Set";
    begin
        Log.Start('');
        SetReport.FormatRegion := 'de-DE';
        SetReport.Run();
        Verify(German(), Log.Read('pre'));
    end;

    [Test]
    procedure VariableSetsUs_OnPreReport()
    var
        SetReport: Report "LT DtPl Set";
    begin
        Log.Start('');
        SetReport.FormatRegion := 'en-US';
        SetReport.Run();
        Verify(UsPlain(), Log.Read('pre'));
    end;

    [Test]
    procedure DeReportVarSetsUs_OnPreReport()
    var
        SetReport: Report "LT DtPl Set De";
    begin
        Log.Start('');
        SetReport.FormatRegion := 'en-US';
        SetReport.Run();
        Verify(UsPlain(), Log.Read('pre'));
    end;

    [Test]
    procedure VariableSetsLang_OnPreReport()
    var
        SetReport: Report "LT DtPl Set";
    begin
        Log.Start('');
        SetReport.Language := 1031;
        SetReport.Run();
        Verify(UsPlain(), Log.Read('pre'));
    end;

    // A procedure of a report variable, outside a run
    [Test]
    procedure VariableProcedure_NoRegion()
    var
        SetReport: Report "LT DtPl Set";
    begin
        Log.Start('');
        Verify(UsPlain(), SetReport.Show());
    end;

    [Test]
    procedure VariableProcedure_PropertyDe()
    var
        SetReport: Report "LT DtPl Set De";
    begin
        Log.Start('');
        Verify(UsPlain(), SetReport.Show());
    end;

    [Test]
    procedure VariableProcedure_SetDe()
    var
        SetReport: Report "LT DtPl Set";
    begin
        Log.Start('');
        SetReport.FormatRegion := 'de-DE';
        Verify(German(), SetReport.Show());
    end;

    // A report started by a report
    [Test]
    procedure NestedInDeReport_InnerOnPreReport()
    begin
        SetCell(German(), 'nest', Report::"LT DtPl Set De", 'inner pre');
    end;

    [Test]
    procedure NestedInPlainReport_InnerOnPreReport()
    begin
        SetCell(UsPlain(), 'nest', Report::"LT DtPl Set", 'inner pre');
    end;

    [Test]
    procedure NestedInLangReport_InnerOnPreReport()
    begin
        SetCell(UsPlain(), 'nest lang', Report::"LT DtPl Set", 'inner pre');
    end;

    // The session after report code set a region
    [Test]
    procedure Session_AfterDeReport()
    begin
        Log.Start('');
        Go('run', true);
        Verify(UsPlain(), Log.Texts());
    end;

    [Test]
    procedure Session_AfterDeRequestPageOnly()
    begin
        Log.Start('');
        Go('saveproc', true);
        Verify(UsPlain(), Log.Texts());
    end;
}
