// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: the log, subscriber, tables and reports of ReportReadyTriggersFixtures.al, table and Excel report of
//   ReportDocumentReadyFixtures.al
// Facts: codeunit ReportManagement raises OnAfterDocumentReady when a report gets past its items and has a document to deliver, in
//   a run and in a save alike. An error or Quit in OnPreReport or OnAfterGetRecord ends the report without the event. An error in
//   OnPostReport raises after the document is delivered. A cancel by MaximumDatasetSize delivers nothing, and the next SaveAs of
//   another report answers false once with the cancel text. The inputs of a run (record, view, parameters, layout selection, report
//   extension) do not change whether the event is raised.
// Not measured: request page actions other than Cancel on a layout report, a cancel followed by a run instead of a SaveAs, the
//   leaked cancel without a bound subscriber.

codeunit 52348 "Test Report Ready Triggers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ReadyTrig Log";
        Subscriber: Codeunit "LT ReadyTrig Subscriber";
        Output: Codeunit "Temp Blob";

    [Test]
    procedure Run_PreReportError_RaisesWithoutEvent()
    begin
        AssertRunsRaise(1, 'PREERR', 0);
    end;

    [Test]
    procedure Run_AfterGetRecordError_RaisesWithoutEvent()
    begin
        AssertRunsRaise(2, 'AGRERR', 0);
    end;

    [Test]
    procedure Run_PostReportError_RaisesAfterTheEvent()
    begin
        AssertRunsRaise(3, 'POSTERR', 1);
    end;

    [Test]
    procedure Run_PreReportQuit_EndsWithoutEvent()
    begin
        AssertRunsQuit(1, 0);
    end;

    [Test]
    procedure Run_AfterGetRecordQuit_EndsWithoutEvent()
    begin
        AssertRunsQuit(2, 0);
    end;

    [Test]
    procedure Run_PostReportQuit_RaisesEvent()
    begin
        AssertRunsQuit(3, 1);
    end;

    [Test]
    procedure SaveAs_Pdf_AfterGetRecordError_NoDocument()
    begin
        AssertSaveRaises(0, ReportFormat::Pdf, 2, 'AGRERR', false, 0);
    end;

    [Test]
    procedure SaveAs_Pdf_PreReportQuit_AnswersFalse()
    begin
        AssertSaveEnds(0, ReportFormat::Pdf, 1, false, false, 0);
    end;

    [Test]
    procedure SaveAs_Pdf_AfterGetRecordQuit_AnswersFalse()
    begin
        AssertSaveEnds(0, ReportFormat::Pdf, 2, false, false, 0);
    end;

    [Test]
    procedure SaveAs_Pdf_PostReportQuit_DeliversDocument()
    begin
        AssertSaveEnds(0, ReportFormat::Pdf, 3, true, true, 1);
    end;

    [Test]
    procedure SaveAs_Parameters_DeliversDocument()
    begin
        AssertSaveEnds(1, ReportFormat::Pdf, 0, true, true, 1);
    end;

    [Test]
    procedure SaveAs_Parameters_AfterGetRecordError_NoDocument()
    begin
        AssertSaveRaises(1, ReportFormat::Pdf, 2, 'AGRERR', false, 0);
    end;

    [Test]
    procedure SaveAs_Parameters_PostReportError_DeliversDocument()
    begin
        AssertSaveRaises(1, ReportFormat::Pdf, 3, 'POSTERR', true, 1);
    end;

    [Test]
    procedure SaveAs_Parameters_PostReportQuit_DeliversDocument()
    begin
        AssertSaveEnds(1, ReportFormat::Pdf, 3, true, true, 1);
    end;

    [Test]
    procedure SaveAs_Record_DeliversDocument()
    begin
        AssertSaveEnds(2, ReportFormat::Pdf, 0, true, true, 1);
    end;

    [Test]
    procedure SaveAs_Record_AfterGetRecordError_NoDocument()
    begin
        AssertSaveRaises(2, ReportFormat::Pdf, 2, 'AGRERR', false, 0);
    end;

    [Test]
    procedure SaveAs_Record_PostReportError_DeliversDocument()
    begin
        AssertSaveRaises(2, ReportFormat::Pdf, 3, 'POSTERR', true, 1);
    end;

    [Test]
    procedure SaveAs_Record_PostReportQuit_DeliversDocument()
    begin
        AssertSaveEnds(2, ReportFormat::Pdf, 3, true, true, 1);
    end;

    [Test]
    procedure Rows0_SaveAs_Xml_WordLayout_RaisedOnce()
    begin
        SetupRows(0);
        AssertReportSave(Report::"LT ReadyTrig Word Rows", ReportFormat::Xml, true, true, 1, 'text/xml');
    end;

    [Test]
    procedure Rows0_SaveAs_Xml_ExcelLayout_RaisedOnce()
    begin
        SetupRows(0);
        AssertReportSave(Report::"LT DocReady Rows Excel", ReportFormat::Xml, true, true, 1, 'text/xml');
    end;

    [Test]
    procedure Rows0_SaveAs_Xml_PostReportError_DeliversDocument()
    begin
        SetupRows(0);
        AssertZeroRowsPostError(ReportFormat::Xml, true, 1);
    end;

    [Test]
    procedure Rows0_SaveAs_Pdf_PostReportError_NoDocument()
    begin
        SetupRows(0);
        AssertZeroRowsPostError(ReportFormat::Pdf, false, 0);
    end;

    [Test]
    procedure NoDataItem_Run_RaisesEmpty()
    var
        How: Integer;
        EmptyErr: Label 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.', Locked = true;
    begin
        SetupRows(0);
        for How := 1 to 3 do begin
            Start(0, 0);
            asserterror RunReport(How, Report::"LT ReadyTrig No Item");
            Assert.ExpectedError(EmptyErr);
            Assert.AreEqual('ReportResultEmpty', GetLastErrorCode(), 'error code');
            AssertEvent(0, '');
        end;
    end;

    [Test]
    procedure NoDataItem_SaveAs_Xml_RaisedOnce()
    begin
        SetupRows(0);
        AssertReportSave(Report::"LT ReadyTrig No Item", ReportFormat::Xml, true, true, 1, 'text/xml');
    end;

    [Test]
    procedure NoDataItem_SaveAs_Pdf_WritesNothing()
    begin
        SetupRows(0);
        AssertReportSave(Report::"LT ReadyTrig No Item", ReportFormat::Pdf, true, false, 0, '');
    end;

    [Test]
    procedure MaxDataset_Run_CancelsWithoutEvent()
    var
        How: Integer;
    begin
        SetupRows(1);
        for How := 1 to 3 do begin
            Start(0, 0);
            asserterror RunReport(How, Report::"LT ReadyTrig Max");
            AssertCancelled();
            AssertEvent(0, '');
            ConsumeCancel();
        end;
    end;

    [Test]
    procedure MaxDataset_SaveAs_Xml_CancelsWithoutDocument()
    begin
        AssertMaxSave(ReportFormat::Xml);
    end;

    [Test]
    procedure MaxDataset_SaveAs_Pdf_CancelsWithoutDocument()
    begin
        AssertMaxSave(ReportFormat::Pdf);
    end;

    [Test]
    procedure MaxDataset_NextSaveOfAnotherReport_FailsOnce()
    var
        OutStr: OutStream;
        Answered: Boolean;
    begin
        SetupRows(1);
        Start(0, 0);
        Output.CreateOutStream(OutStr);
        asserterror Report.SaveAs(Report::"LT ReadyTrig Max", '', ReportFormat::Xml, OutStr);
        AssertCancelled();
        ClearLastError();

        Answered := SaveAnswer(0, Report::"LT ReadyTrig Mode", ReportFormat::Xml);
        Assert.IsFalse(Answered, 'first SaveAs after the cancel');
        Assert.ExpectedError(CancelText());
        ClearLastError();

        Answered := SaveAnswer(0, Report::"LT ReadyTrig Mode", ReportFormat::Xml);
        Assert.IsTrue(Answered, 'second SaveAs after the cancel');
    end;

    [Test]
    procedure Run_Record_RaisedOnce()
    var
        Row: Record "LT ReadyTrig Row";
    begin
        SetupFilteredRow(Row);
        Report.Run(Report::"LT ReadyTrig Mode", false, false, Row);
        AssertEvent(1, 'application/pdf');
    end;

    [Test]
    procedure Execute_RecordRef_RaisedOnce()
    var
        Row: Record "LT ReadyTrig Row";
        RowRef: RecordRef;
    begin
        SetupFilteredRow(Row);
        RowRef.GetTable(Row);
        Report.Execute(Report::"LT ReadyTrig Mode", '', RowRef);
        AssertEvent(1, 'application/pdf');
    end;

    [Test]
    procedure Run_SetTableView_RaisedOnce()
    var
        Row: Record "LT ReadyTrig Row";
        ModeReport: Report "LT ReadyTrig Mode";
    begin
        SetupFilteredRow(Row);
        ModeReport.SetTableView(Row);
        ModeReport.Run();
        AssertEvent(1, 'application/pdf');
    end;

    [Test]
    procedure Execute_Parameters_RaisedOnce()
    var
        Parameters: Text;
    begin
        SetupRows(2);
        Start(0, 0);
        Parameters := '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT ReadyTrig Mode" id="52351"><DataItems>' +
            '<DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1))</DataItem></DataItems></ReportParameters>';
        Report.Execute(Report::"LT ReadyTrig Mode", Parameters);
        AssertEvent(1, 'application/pdf');
    end;

    [Test]
    procedure Run_SelectedDefaultLayout_RaisedOnce()
    begin
        AssertRunWithSelection(Report::"LT ReadyTrig Both", 1);
    end;

    [Test]
    procedure Run_SelectedOtherLayout_RaisedOnce()
    begin
        AssertRunWithSelection(Report::"LT ReadyTrig Both", 2);
    end;

    [Test]
    procedure Run_SelectedCustomLayout_RaisedOnce()
    begin
        AssertRunWithSelection(Report::"LT ReadyTrig Rdlc", 3);
    end;

    [Test]
    procedure Run_ExtendedReport_RaisedOnce()
    begin
        SetupRows(0);
        Start(0, 0);
        Report.Run(Report::"LT ReadyTrig Extended", false);
        AssertEvent(1, 'application/pdf');
    end;

    [Test]
    procedure SaveAs_SelectedRdlc_Pdf_RaisedOnce()
    begin
        AssertSelectedSave(Report::"LT ReadyTrig Both", 1, ReportFormat::Pdf, true, 'application/pdf');
    end;

    [Test]
    procedure SaveAs_SelectedRdlc_Html_AnswersFalse()
    begin
        AssertSelectedSave(Report::"LT ReadyTrig Both", 1, ReportFormat::Html, false, '');
    end;

    [Test]
    procedure SaveAs_SelectedWord_Pdf_RaisedOnce()
    begin
        AssertSelectedSave(Report::"LT ReadyTrig Both", 2, ReportFormat::Pdf, true, 'application/pdf');
    end;

    [Test]
    procedure SaveAs_SelectedWord_Word_RaisedOnce()
    begin
        AssertSelectedSave(Report::"LT ReadyTrig Both", 2, ReportFormat::Word, true,
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document');
    end;

    [Test]
    procedure SaveAs_SelectedWord_Excel_AnswersFalse()
    begin
        AssertSelectedSave(Report::"LT ReadyTrig Both", 2, ReportFormat::Excel, false, '');
    end;

    [Test]
    procedure SaveAs_SelectedWord_Html_RaisedOnce()
    begin
        AssertSelectedSave(Report::"LT ReadyTrig Both", 2, ReportFormat::Html, true, 'text/html');
    end;

    [Test]
    procedure SaveAs_CustomLayout_Pdf_RaisedOnce()
    begin
        AssertSelectedSave(Report::"LT ReadyTrig Rdlc", 3, ReportFormat::Pdf, true, 'application/pdf');
    end;

    [Test]
    procedure SaveAs_CustomLayout_Word_RaisedOnce()
    begin
        AssertSelectedSave(Report::"LT ReadyTrig Rdlc", 3, ReportFormat::Word, true,
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document');
    end;

    [Test]
    procedure SaveAs_CustomLayout_Html_AnswersFalse()
    begin
        AssertSelectedSave(Report::"LT ReadyTrig Rdlc", 3, ReportFormat::Html, false, '');
    end;

    [Test]
    procedure SaveAs_ExtendedReport_Xml_RaisedOnce()
    begin
        SetupRows(0);
        AssertReportSave(Report::"LT ReadyTrig Extended", ReportFormat::Xml, true, true, 1, 'text/xml');
    end;

    [Test]
    procedure SaveAs_ExtendedReport_Pdf_RaisedOnce()
    begin
        SetupRows(0);
        AssertReportSave(Report::"LT ReadyTrig Extended", ReportFormat::Pdf, true, true, 1, 'application/pdf');
    end;

    [Test]
    procedure SaveAs_ExtendedReport_Html_AnswersFalse()
    begin
        SetupRows(0);
        AssertReportSave(Report::"LT ReadyTrig Extended", ReportFormat::Html, false, false, 0, '');
    end;

    local procedure SetupRows(Count: Integer)
    var
        Row: Record "LT ReadyTrig Row";
        Index: Integer;
    begin
        Row.DeleteAll();
        for Index := 1 to Count do begin
            Row.Id := Index;
            Row.Insert();
        end;
        DeleteLayoutSelections();
        Commit();
    end;

    local procedure DeleteLayoutSelections()
    var
        Selection: Record "Report Layout Selection";
        CustomLayout: Record "Custom Report Layout";
    begin
        Selection.SetFilter("Report ID", '%1..%2', Report::"LT ReadyTrig Mode", Report::"LT ReadyTrig Extended");
        Selection.DeleteAll();
        CustomLayout.SetFilter("Report ID", '%1..%2', Report::"LT ReadyTrig Mode", Report::"LT ReadyTrig Extended");
        CustomLayout.DeleteAll();
    end;

    // Stage: 0 none, 1 OnPreReport, 2 OnAfterGetRecord, 3 OnPostReport. Kind: 1 Error, 2 Quit.
    local procedure Start(Stage: Integer; Kind: Integer)
    begin
        Commit();
        Clear(Subscriber);
        BindSubscription(Subscriber);
        Log.Reset(Stage, Kind);
        ClearLastError();
    end;

    local procedure AssertEvent(Calls: Integer; DocType: Text)
    begin
        Assert.AreEqual(Calls, Log.Calls(), 'calls of OnAfterDocumentReady');
        if Calls > 0 then
            Assert.AreEqual(DocType, Log.GetDocType(), 'documenttype of the payload');
    end;

    // How: 1 Report.Run, 2 Report.RunModal, 3 Report.Execute.
    local procedure RunReport(How: Integer; ReportId: Integer)
    begin
        case How of
            1:
                Report.Run(ReportId, false);
            2:
                Report.RunModal(ReportId, false);
            3:
                Report.Execute(ReportId, '');
        end;
    end;

    local procedure AssertRunsRaise(Stage: Integer; ErrorText: Text; Calls: Integer)
    var
        How: Integer;
    begin
        SetupRows(1);
        for How := 1 to 3 do begin
            Start(Stage, 1);
            asserterror RunReport(How, Report::"LT ReadyTrig Mode");
            Assert.ExpectedError(ErrorText);
            AssertEvent(Calls, 'application/pdf');
        end;
    end;

    local procedure AssertRunsQuit(Stage: Integer; Calls: Integer)
    var
        How: Integer;
    begin
        SetupRows(1);
        for How := 1 to 3 do begin
            Start(Stage, 2);
            RunReport(How, Report::"LT ReadyTrig Mode");
            AssertEvent(Calls, 'application/pdf');
        end;
    end;

    // How: 0 plain, 1 request page parameters, 2 record
    local procedure SaveStatement(How: Integer; ReportId: Integer; Format1: ReportFormat)
    var
        RowRef: RecordRef;
        OutStr: OutStream;
    begin
        Clear(Output);
        Output.CreateOutStream(OutStr);
        case How of
            0:
                Report.SaveAs(ReportId, '', Format1, OutStr);
            1:
                Report.SaveAs(ReportId, ModeParameters(), Format1, OutStr);
            2:
                begin
                    RowRef.Open(Database::"LT ReadyTrig Row");
                    Report.SaveAs(ReportId, '', Format1, OutStr, RowRef);
                end;
        end;
    end;

    local procedure SaveAnswer(How: Integer; ReportId: Integer; Format1: ReportFormat) Answered: Boolean
    var
        RowRef: RecordRef;
        OutStr: OutStream;
    begin
        Clear(Output);
        Output.CreateOutStream(OutStr);
        case How of
            0:
                Answered := Report.SaveAs(ReportId, '', Format1, OutStr);
            1:
                Answered := Report.SaveAs(ReportId, ModeParameters(), Format1, OutStr);
            2:
                begin
                    RowRef.Open(Database::"LT ReadyTrig Row");
                    Answered := Report.SaveAs(ReportId, '', Format1, OutStr, RowRef);
                end;
        end;
    end;

    local procedure ModeParameters(): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="LT ReadyTrig Mode" id="52351"><DataItems>' +
            '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    // The save as a statement raises; with its result read it answers false. Filled: whether the output holds a document.
    local procedure AssertSaveRaises(How: Integer; Format1: ReportFormat; Stage: Integer; ErrorText: Text; Filled: Boolean; Calls: Integer)
    var
        Answered: Boolean;
    begin
        SetupRows(1);
        Start(Stage, 1);
        asserterror SaveStatement(How, Report::"LT ReadyTrig Mode", Format1);
        Assert.ExpectedError(ErrorText);
        Assert.AreEqual(Filled, Output.HasValue(), 'output of the statement');
        AssertEvent(Calls, 'application/pdf');

        Start(Stage, 1);
        Answered := SaveAnswer(How, Report::"LT ReadyTrig Mode", Format1);
        Assert.IsFalse(Answered, 'SaveAs result');
        Assert.AreEqual(Filled, Output.HasValue(), 'SaveAs output');
        AssertEvent(Calls, 'application/pdf');
    end;

    // The save as a statement raises no error; with its result read it answers Expected. Stage 1 to 3 calls CurrReport.Quit.
    local procedure AssertSaveEnds(How: Integer; Format1: ReportFormat; Stage: Integer; Expected: Boolean; Filled: Boolean; Calls: Integer)
    var
        Answered: Boolean;
    begin
        SetupRows(1);
        Start(Stage, 2);
        SaveStatement(How, Report::"LT ReadyTrig Mode", Format1);
        Assert.AreEqual(Filled, Output.HasValue(), 'output of the statement');
        AssertEvent(Calls, 'application/pdf');

        Start(Stage, 2);
        Answered := SaveAnswer(How, Report::"LT ReadyTrig Mode", Format1);
        Assert.AreEqual(Expected, Answered, 'SaveAs result');
        Assert.AreEqual(Filled, Output.HasValue(), 'SaveAs output');
        AssertEvent(Calls, 'application/pdf');
    end;

    local procedure AssertReportSave(ReportId: Integer; Format1: ReportFormat; Expected: Boolean; Filled: Boolean; Calls: Integer; DocType: Text)
    var
        Answered: Boolean;
    begin
        Start(0, 0);
        Answered := SaveAnswer(0, ReportId, Format1);
        Assert.AreEqual(Expected, Answered, 'SaveAs result');
        Assert.AreEqual(Filled, Output.HasValue(), 'SaveAs output');
        AssertEvent(Calls, DocType);
    end;

    local procedure AssertZeroRowsPostError(Format1: ReportFormat; Filled: Boolean; Calls: Integer)
    var
        Answered: Boolean;
    begin
        Start(3, 1);
        asserterror SaveStatement(0, Report::"LT ReadyTrig Mode", Format1);
        Assert.ExpectedError('POSTERR');
        Assert.AreEqual(Filled, Output.HasValue(), 'output of the statement');
        AssertEvent(Calls, 'text/xml');

        Start(3, 1);
        Answered := SaveAnswer(0, Report::"LT ReadyTrig Mode", Format1);
        Assert.IsFalse(Answered, 'SaveAs result');
        Assert.AreEqual(Filled, Output.HasValue(), 'SaveAs output');
        AssertEvent(Calls, 'text/xml');
    end;

    local procedure CancelText(): Text
    var
        CancelErr: Label 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.', Locked = true;
    begin
        exit(CancelErr);
    end;

    local procedure AssertCancelled()
    begin
        Assert.ExpectedError(CancelText());
        Assert.AreEqual('AL:OperationCanceled', GetLastErrorCode(), 'error code');
    end;

    // The next SaveAs of another report after a cancel fails once. This save takes that failure.
    local procedure ConsumeCancel()
    begin
        Start(0, 0);
        if SaveAnswer(0, Report::"LT ReadyTrig Mode", ReportFormat::Xml) then;
        ClearLastError();
    end;

    local procedure AssertMaxSave(Format1: ReportFormat)
    var
        Answered: Boolean;
    begin
        SetupRows(1);
        Start(0, 0);
        asserterror SaveStatement(0, Report::"LT ReadyTrig Max", Format1);
        AssertCancelled();
        Assert.IsFalse(Output.HasValue(), 'output of the statement');
        AssertEvent(0, '');
        ConsumeCancel();

        Start(0, 0);
        Answered := SaveAnswer(0, Report::"LT ReadyTrig Max", Format1);
        Assert.IsFalse(Answered, 'SaveAs result');
        Assert.IsFalse(Output.HasValue(), 'SaveAs output');
        AssertEvent(0, '');
        ConsumeCancel();
    end;

    local procedure SetupFilteredRow(var Row: Record "LT ReadyTrig Row")
    begin
        SetupRows(2);
        Row.SetRange(Id, 1);
        Start(0, 0);
    end;

    // Kind: 1 the RDLC layout of the report, 2 its Word layout, 3 a custom layout made from its RDLC layout.
    local procedure SelectLayout(ReportId: Integer; Kind: Integer)
    var
        Selection: Record "Report Layout Selection";
        CustomLayout: Record "Custom Report Layout";
    begin
        SetupRows(1);
        Selection.Init();
        Selection."Report ID" := ReportId;
        Selection."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Selection."Company Name"));
        case Kind of
            1:
                Selection.Type := Selection.Type::"RDLC (built-in)";
            2:
                Selection.Type := Selection.Type::"Word (built-in)";
            3:
                begin
                    Selection.Type := Selection.Type::"Custom Layout";
                    Selection."Custom Report Layout Code" :=
                        CustomLayout.InitBuiltInLayout(ReportId, CustomLayout.Type::RDLC.AsInteger());
                end;
        end;
        Selection.Insert();
        Start(0, 0);
    end;

    local procedure AssertRunWithSelection(ReportId: Integer; Kind: Integer)
    var
        How: Integer;
    begin
        SelectLayout(ReportId, Kind);
        How := 1;
        RunReport(How, ReportId);
        AssertEvent(1, 'application/pdf');
        DeleteLayoutSelections();
    end;

    local procedure AssertSelectedSave(ReportId: Integer; Kind: Integer; Format1: ReportFormat; Delivered: Boolean; DocType: Text)
    var
        Calls: Integer;
    begin
        SelectLayout(ReportId, Kind);
        if Delivered then
            Calls := 1;
        AssertReportSave(ReportId, Format1, Delivered, Delivered, Calls, DocType);
        DeleteLayoutSelections();
    end;
}
