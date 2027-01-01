// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: the log, subscriber, table and reports of ReportDocumentReadyFixtures.al
// Facts: codeunit ReportManagement raises OnAfterDocumentReady once for every document BC produces, with that document in DocumentStream.
//   Success decides the result: true replaces the output with TargetStream, also when nothing was written.
//   A report without a dataset row raises ReportResultEmpty on Run, RunModal and Execute; SaveAs of its RDLC layout answers true and
//   writes nothing, without the event, while Xml and an Excel layout still produce a document. A report whose OnPostReport fails still
//   raises the event for its document; an error of the subscriber replaces the report's error.

codeunit 52328 "Test Report Document Ready"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT DocReady Log";
        Output: Codeunit "Temp Blob";
        Saved: Boolean;
        RequestPagesShown: Integer;

    [Test]
    procedure SaveAs_Xml_NoLayout_RaisedOnce()
    begin
        SaveAs(52329, ReportFormat::Xml, 0);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure SaveAs_Xml_RdlcLayout_RaisedOnce()
    begin
        SaveAs(52330, ReportFormat::Xml, 0);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure SaveAs_Xml_WordLayout_RaisedOnce()
    begin
        SaveAs(52331, ReportFormat::Xml, 0);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure SaveAs_Xml_ExcelLayout_RaisedOnce()
    begin
        SaveAs(52332, ReportFormat::Xml, 0);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure SaveAs_Xml_ProcessingOnly_NotRaised()
    begin
        SaveAs(52333, ReportFormat::Xml, 0);
        AssertNoDocument();
    end;

    [Test]
    procedure SaveAs_ReportVariableNoLayout_RaisedOnce()
    var
        Report1: Report "LT DocReady No Layout";
        Subscriber: Codeunit "LT DocReady Subscriber";
        OutStr: OutStream;
    begin
        Initialize(0);
        Output.CreateOutStream(OutStr);
        BindSubscription(Subscriber);
        Saved := Report1.SaveAs('', ReportFormat::Xml, OutStr);
        UnbindSubscription(Subscriber);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure SaveAs_ReportVariableRdlc_RaisedOnce()
    var
        Report1: Report "LT DocReady Rdlc";
        Subscriber: Codeunit "LT DocReady Subscriber";
        OutStr: OutStream;
    begin
        Initialize(0);
        Output.CreateOutStream(OutStr);
        BindSubscription(Subscriber);
        Saved := Report1.SaveAs('', ReportFormat::Xml, OutStr);
        UnbindSubscription(Subscriber);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure SaveAs_Pdf_RdlcLayout_RaisedOnce()
    begin
        SaveAs(52330, ReportFormat::Pdf, 0);
        AssertRaisedOnceWithOutput('application/pdf', '%PDF');
    end;

    [Test]
    procedure SaveAs_Word_RdlcLayout_RaisedOnce()
    begin
        SaveAs(52330, ReportFormat::Word, 0);
        AssertRaisedOnceWithOutput('application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'PK');
    end;

    [Test]
    procedure SaveAs_Excel_RdlcLayout_RaisedOnce()
    begin
        SaveAs(52330, ReportFormat::Excel, 0);
        AssertRaisedOnceWithOutput('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'PK');
    end;

    [Test]
    procedure SaveAs_Html_RdlcLayout_NotRaised()
    begin
        SaveAs(52330, ReportFormat::Html, 0);
        AssertNoDocument();
    end;

    [Test]
    procedure SaveAs_Pdf_WordLayout_RaisedOnce()
    begin
        SaveAs(52331, ReportFormat::Pdf, 0);
        AssertRaisedOnceWithOutput('application/pdf', '%PDF');
    end;

    [Test]
    procedure SaveAs_Word_WordLayout_RaisedOnce()
    begin
        SaveAs(52331, ReportFormat::Word, 0);
        AssertRaisedOnceWithOutput('application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'PK');
    end;

    [Test]
    procedure SaveAs_Html_WordLayout_RaisedOnce()
    begin
        SaveAs(52331, ReportFormat::Html, 0);
        AssertRaisedOnceWithOutput('text/html', '<html');
    end;

    [Test]
    procedure SaveAs_Excel_ExcelLayout_RaisedOnce()
    begin
        SaveAs(52332, ReportFormat::Excel, 0);
        AssertRaisedOnceWithOutput('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'PK');
    end;

    [Test]
    procedure SaveAs_Pdf_ExcelLayout_NotRaised()
    begin
        SaveAs(52332, ReportFormat::Pdf, 0);
        AssertNoDocument();
    end;

    [Test]
    procedure SaveAs_Pdf_NoLayout_NotRaised()
    begin
        SaveAs(52329, ReportFormat::Pdf, 0);
        AssertNoDocument();
    end;

    [Test]
    procedure SaveAs_Word_NoLayout_NotRaised()
    begin
        SaveAs(52329, ReportFormat::Word, 0);
        AssertNoDocument();
    end;

    [Test]
    procedure Run_RdlcLayout_RaisedOnceWithPdf()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        Report.Run(Report::"LT DocReady Rdlc", false);
        UnbindSubscription(Subscriber);
        AssertRaisedOnce('application/pdf', '%PDF');
    end;

    [Test]
    procedure RunModal_RdlcLayout_RaisedOnceWithPdf()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        Report.RunModal(Report::"LT DocReady Rdlc", false);
        UnbindSubscription(Subscriber);
        AssertRaisedOnce('application/pdf', '%PDF');
    end;

    [Test]
    procedure Execute_RdlcLayout_RaisedOnceWithPdf()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        Report.Execute(Report::"LT DocReady Rdlc", '');
        UnbindSubscription(Subscriber);
        AssertRaisedOnce('application/pdf', '%PDF');
    end;

    [Test]
    procedure Run_NoLayout_ErrorsAndNotRaised()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        asserterror Report.Run(Report::"LT DocReady No Layout", false);
        UnbindSubscription(Subscriber);
        Assert.ExpectedError('Report 52329 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Assert.AreEqual(0, Log.Calls(), 'no document, no event');
    end;

    [Test]
    procedure Execute_NoLayout_ErrorsAndNotRaised()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        asserterror Report.Execute(Report::"LT DocReady No Layout", '');
        UnbindSubscription(Subscriber);
        Assert.ExpectedError('Report 52329 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Assert.AreEqual(0, Log.Calls(), 'no document, no event');
    end;

    [Test]
    procedure Write_Xml_NoLayout_WriteOnly_KeepsReportOutput()
    begin
        SaveAs(52329, ReportFormat::Xml, 1);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure Write_Xml_NoLayout_SuccessOnly_EmptiesOutput()
    begin
        SaveAs(52329, ReportFormat::Xml, 2);
        AssertOutputReplaced('len=0 head=');
    end;

    [Test]
    procedure Write_Xml_NoLayout_WriteAndSuccess_ReplacesOutput()
    begin
        SaveAs(52329, ReportFormat::Xml, 3);
        AssertOutputReplaced('len=3 head=SUB');
    end;

    [Test]
    procedure Write_Xml_NoLayout_WriteAndSuccessFalse_KeepsReportOutput()
    begin
        SaveAs(52329, ReportFormat::Xml, 4);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure Write_Xml_Rdlc_WriteOnly_KeepsReportOutput()
    begin
        SaveAs(52330, ReportFormat::Xml, 1);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure Write_Xml_Rdlc_SuccessOnly_EmptiesOutput()
    begin
        SaveAs(52330, ReportFormat::Xml, 2);
        AssertOutputReplaced('len=0 head=');
    end;

    [Test]
    procedure Write_Xml_Rdlc_WriteAndSuccess_ReplacesOutput()
    begin
        SaveAs(52330, ReportFormat::Xml, 3);
        AssertOutputReplaced('len=3 head=SUB');
    end;

    [Test]
    procedure Write_Pdf_Rdlc_WriteOnly_KeepsReportOutput()
    begin
        SaveAs(52330, ReportFormat::Pdf, 1);
        AssertRaisedOnceWithOutput('application/pdf', '%PDF');
    end;

    [Test]
    procedure Write_Pdf_Rdlc_SuccessOnly_EmptiesOutput()
    begin
        SaveAs(52330, ReportFormat::Pdf, 2);
        AssertOutputReplaced('len=0 head=');
    end;

    [Test]
    procedure Write_Pdf_Rdlc_WriteAndSuccess_ReplacesOutput()
    begin
        SaveAs(52330, ReportFormat::Pdf, 3);
        AssertOutputReplaced('len=3 head=SUB');
    end;

    [Test]
    procedure Write_Word_Rdlc_WriteAndSuccess_ReplacesOutput()
    begin
        SaveAs(52330, ReportFormat::Word, 3);
        AssertOutputReplaced('len=3 head=SUB');
    end;

    [Test]
    procedure Write_Word_WordLayout_WriteAndSuccess_ReplacesOutput()
    begin
        SaveAs(52331, ReportFormat::Word, 3);
        AssertOutputReplaced('len=3 head=SUB');
    end;

    [Test]
    procedure Write_Excel_ExcelLayout_WriteAndSuccess_ReplacesOutput()
    begin
        SaveAs(52332, ReportFormat::Excel, 3);
        AssertOutputReplaced('len=3 head=SUB');
    end;

    [Test]
    procedure Run_Rdlc_SubscriberSetsSuccess_Completes()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(2);
        BindSubscription(Subscriber);
        Report.Run(Report::"LT DocReady Rdlc", false);
        UnbindSubscription(Subscriber);
        AssertRaisedOnce('application/pdf', '%PDF');
    end;

    [Test]
    procedure Write_Word_WordLayout_WriteOnly_KeepsReportOutput()
    begin
        SaveAsUnread(52331, ReportFormat::Word, 1);
        AssertRaisedOnceWithDocument('application/vnd.openxmlformats-officedocument.wordprocessingml.document');
    end;

    [Test]
    procedure Write_Word_WordLayout_SuccessOnly_EmptiesOutput()
    begin
        SaveAsUnread(52331, ReportFormat::Word, 2);
        AssertRaisedOnceEmptied('application/vnd.openxmlformats-officedocument.wordprocessingml.document');
    end;

    [Test]
    procedure Write_Excel_ExcelLayout_WriteOnly_KeepsReportOutput()
    begin
        SaveAsUnread(52332, ReportFormat::Excel, 1);
        AssertRaisedOnceWithDocument('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    end;

    [Test]
    procedure Write_Excel_ExcelLayout_SuccessOnly_EmptiesOutput()
    begin
        SaveAsUnread(52332, ReportFormat::Excel, 2);
        AssertRaisedOnceEmptied('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    end;

    [Test]
    procedure Write_Html_WordLayout_WriteOnly_KeepsReportOutput()
    begin
        SaveAsUnread(52331, ReportFormat::Html, 1);
        AssertRaisedOnceWithDocument('text/html');
    end;

    [Test]
    procedure Write_Html_WordLayout_SuccessOnly_EmptiesOutput()
    begin
        SaveAsUnread(52331, ReportFormat::Html, 2);
        AssertRaisedOnceEmptied('text/html');
    end;

    [Test]
    procedure Write_Html_WordLayout_WriteAndSuccess_ReplacesOutput()
    begin
        SaveAsUnread(52331, ReportFormat::Html, 3);
        AssertOutputReplaced('len=3 head=SUB');
    end;

    [Test]
    [HandlerFunctions('CancelRequestPageHandler')]
    procedure Run_RequestPageCancelled_NotRaised()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        Report.Run(Report::"LT DocReady Rdlc", true);
        UnbindSubscription(Subscriber);
        AssertCancelledWithoutDocument();
    end;

    [Test]
    [HandlerFunctions('CancelRequestPageHandler')]
    procedure RunModal_RequestPageCancelled_NotRaised()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        Report.RunModal(Report::"LT DocReady Rdlc", true);
        UnbindSubscription(Subscriber);
        AssertCancelledWithoutDocument();
    end;

    [Test]
    [HandlerFunctions('CancelRequestPageHandler')]
    procedure VariableRun_RequestPageCancelled_NotRaised()
    var
        Report1: Report "LT DocReady Rdlc";
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        Report1.UseRequestPage(true);
        Report1.Run();
        UnbindSubscription(Subscriber);
        AssertCancelledWithoutDocument();
    end;

    [Test]
    [HandlerFunctions('CancelRequestPageHandler')]
    procedure VariableRunModal_RequestPageCancelled_NotRaised()
    var
        Report1: Report "LT DocReady Rdlc";
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        Report1.UseRequestPage(true);
        Report1.RunModal();
        UnbindSubscription(Subscriber);
        AssertCancelledWithoutDocument();
    end;

    [Test]
    procedure Rows0_Run_RaisesEmpty()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        asserterror Report.Run(Report::"LT DocReady Rows Rdlc", false);
        UnbindSubscription(Subscriber);
        AssertEmptyReportError();
    end;

    [Test]
    procedure Rows0_RunModal_RaisesEmpty()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        asserterror Report.RunModal(Report::"LT DocReady Rows Rdlc", false);
        UnbindSubscription(Subscriber);
        AssertEmptyReportError();
    end;

    [Test]
    procedure Rows0_Execute_RaisesEmpty()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(0);
        BindSubscription(Subscriber);
        asserterror Report.Execute(Report::"LT DocReady Rows Rdlc", '');
        UnbindSubscription(Subscriber);
        AssertEmptyReportError();
    end;

    [Test]
    procedure Rows0_SaveAs_Pdf_Rdlc_NotRaised()
    begin
        SaveAs(52339, ReportFormat::Pdf, 0);
        AssertSavedNothing();
    end;

    [Test]
    procedure Rows0_SaveAs_Word_Rdlc_NotRaised()
    begin
        SaveAs(52339, ReportFormat::Word, 0);
        AssertSavedNothing();
    end;

    [Test]
    procedure Rows0_SaveAs_Excel_Rdlc_NotRaised()
    begin
        SaveAs(52339, ReportFormat::Excel, 0);
        AssertSavedNothing();
    end;

    [Test]
    procedure Rows0_SaveAs_Html_Rdlc_ReturnsFalse()
    begin
        SaveAs(52339, ReportFormat::Html, 0);
        Assert.AreEqual(0, Log.Calls(), 'no document, no event');
        Assert.IsFalse(Saved, 'SaveAs result');
        Assert.IsFalse(Output.HasValue(), 'SaveAs output');
    end;

    [Test]
    procedure Rows0_SaveAs_Xml_RaisedOnce()
    begin
        SaveAs(52339, ReportFormat::Xml, 0);
        AssertRaisedOnceWithOutput('text/xml', '#239##187##191#<?xml');
    end;

    [Test]
    procedure Rows0_SaveAs_Excel_ExcelLayout_Raised()
    begin
        SaveAsUnread(52340, ReportFormat::Excel, 0);
        AssertRaisedOnceWithDocument('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    end;

    [Test]
    procedure Rows0_SaveAs_Excel_ExcelLayout_SuccessOnly_EmptiesOutput()
    begin
        SaveAsUnread(52340, ReportFormat::Excel, 2);
        AssertRaisedOnceEmptied('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    end;

    [Test]
    procedure Rows0_SaveAs_Pdf_ExcelLayout_NotRaised()
    begin
        SaveAs(52340, ReportFormat::Pdf, 0);
        AssertNoDocument();
    end;

    [Test]
    procedure Rows0_NoSubscriber_Run_RaisesEmpty()
    begin
        Initialize(0);
        asserterror Report.Run(Report::"LT DocReady Rows Rdlc", false);
        AssertEmptyReportError();
    end;

    [Test]
    procedure Rows0_NoSubscriber_RunModal_RaisesEmpty()
    begin
        Initialize(0);
        asserterror Report.RunModal(Report::"LT DocReady Rows Rdlc", false);
        AssertEmptyReportError();
    end;

    [Test]
    procedure Rows0_NoSubscriber_Execute_RaisesEmpty()
    begin
        Initialize(0);
        asserterror Report.Execute(Report::"LT DocReady Rows Rdlc", '');
        AssertEmptyReportError();
    end;

    [Test]
    procedure Rows0_NoSubscriber_SaveAs_Pdf_Rdlc_WritesNothing()
    begin
        SaveAsUnbound(52339, ReportFormat::Pdf);
        AssertSavedNothing();
    end;

    [Test]
    procedure Rows0_NoSubscriber_SaveAs_Word_Rdlc_WritesNothing()
    begin
        SaveAsUnbound(52339, ReportFormat::Word);
        AssertSavedNothing();
    end;

    [Test]
    procedure Rows0_NoSubscriber_SaveAs_Excel_Rdlc_WritesNothing()
    begin
        SaveAsUnbound(52339, ReportFormat::Excel);
        AssertSavedNothing();
    end;

    [Test]
    procedure Rows0_NoSubscriber_SaveAs_Excel_ExcelLayout_WritesDocument()
    begin
        SaveAsUnbound(52340, ReportFormat::Excel);
        Assert.IsTrue(Saved, 'SaveAs result');
        Assert.IsTrue(Output.HasValue(), 'SaveAs output');
    end;

    [Test]
    procedure PreError_Xml_NotRaised()
    begin
        AssertPreError(ReportFormat::Xml);
    end;

    [Test]
    procedure PreError_Pdf_NotRaised()
    begin
        AssertPreError(ReportFormat::Pdf);
    end;

    [Test]
    procedure PostError_Xml_NoReply()
    begin
        AssertPostError(ReportFormat::Xml, 0, 'POSTERR', 'document');
    end;

    [Test]
    procedure PostError_Pdf_NoReply()
    begin
        AssertPostError(ReportFormat::Pdf, 0, 'POSTERR', 'document');
    end;

    [Test]
    procedure PostError_Xml_WriteOnly()
    begin
        AssertPostError(ReportFormat::Xml, 1, 'POSTERR', 'document');
    end;

    [Test]
    procedure PostError_Pdf_WriteOnly()
    begin
        AssertPostError(ReportFormat::Pdf, 1, 'POSTERR', 'document');
    end;

    [Test]
    procedure PostError_Xml_SuccessOnly()
    begin
        AssertPostError(ReportFormat::Xml, 2, 'POSTERR', 'empty');
    end;

    [Test]
    procedure PostError_Pdf_SuccessOnly()
    begin
        AssertPostError(ReportFormat::Pdf, 2, 'POSTERR', 'empty');
    end;

    [Test]
    procedure PostError_Xml_WriteAndSuccess()
    begin
        AssertPostError(ReportFormat::Xml, 3, 'POSTERR', 'subscriber');
    end;

    [Test]
    procedure PostError_Pdf_WriteAndSuccess()
    begin
        AssertPostError(ReportFormat::Pdf, 3, 'POSTERR', 'subscriber');
    end;

    [Test]
    procedure PostError_Xml_SubscriberError()
    begin
        AssertPostError(ReportFormat::Xml, 5, 'SUBERR', 'empty');
    end;

    [Test]
    procedure PostError_Pdf_SubscriberError()
    begin
        AssertPostError(ReportFormat::Pdf, 5, 'SUBERR', 'empty');
    end;

    [Test]
    procedure PostError_Xml_WriteSuccessAndSubscriberError()
    begin
        AssertPostError(ReportFormat::Xml, 6, 'SUBERR', 'empty');
    end;

    [Test]
    procedure PostError_Pdf_WriteSuccessAndSubscriberError()
    begin
        AssertPostError(ReportFormat::Pdf, 6, 'SUBERR', 'empty');
    end;

    [Test]
    procedure PostError_NoSubscriber_Xml_WritesDocument()
    begin
        AssertPostErrorUnbound(ReportFormat::Xml);
    end;

    [Test]
    procedure PostError_NoSubscriber_Pdf_WritesDocument()
    begin
        AssertPostErrorUnbound(ReportFormat::Pdf);
    end;

    [Test]
    procedure SubscriberError_SaveAs_Xml_Used()
    begin
        SaveAs(52330, ReportFormat::Xml, 5);
        AssertFailedSave();
    end;

    [Test]
    procedure SubscriberError_SaveAs_Pdf_Used()
    begin
        SaveAs(52330, ReportFormat::Pdf, 5);
        AssertFailedSave();
    end;

    [Test]
    procedure SubscriberError_SaveAs_Xml_Raises()
    begin
        AssertSaveStatementRaises(ReportFormat::Xml);
    end;

    [Test]
    procedure SubscriberError_SaveAs_Pdf_Raises()
    begin
        AssertSaveStatementRaises(ReportFormat::Pdf);
    end;

    [Test]
    procedure SubscriberError_Run()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(5);
        BindSubscription(Subscriber);
        asserterror Report.Run(Report::"LT DocReady Rdlc", false);
        UnbindSubscription(Subscriber);
        AssertSubscriberError();
    end;

    [Test]
    procedure SubscriberError_RunModal()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(5);
        BindSubscription(Subscriber);
        asserterror Report.RunModal(Report::"LT DocReady Rdlc", false);
        UnbindSubscription(Subscriber);
        AssertSubscriberError();
    end;

    [Test]
    procedure SubscriberError_Execute()
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
    begin
        Initialize(5);
        BindSubscription(Subscriber);
        asserterror Report.Execute(Report::"LT DocReady Rdlc", '');
        UnbindSubscription(Subscriber);
        AssertSubscriberError();
    end;

    [RequestPageHandler]
    procedure CancelRequestPageHandler(var RequestPage: TestRequestPage "LT DocReady Rdlc")
    begin
        RequestPagesShown += 1;
        RequestPage.Cancel().Invoke();
    end;

    local procedure Initialize(Mode: Integer)
    begin
        Log.Reset(Mode);
        Clear(Output);
        Saved := false;
        RequestPagesShown := 0;
        ClearLastError();
    end;

    local procedure SaveAsUnread(ReportId: Integer; Format1: ReportFormat; Mode: Integer)
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
        OutStr: OutStream;
    begin
        Initialize(Mode);
        Log.SkipStreamRead();
        Output.CreateOutStream(OutStr);
        BindSubscription(Subscriber);
        Saved := Report.SaveAs(ReportId, '', Format1, OutStr);
        UnbindSubscription(Subscriber);
    end;

    local procedure SaveAsUnbound(ReportId: Integer; Format1: ReportFormat)
    var
        OutStr: OutStream;
    begin
        Initialize(0);
        Output.CreateOutStream(OutStr);
        Saved := Report.SaveAs(ReportId, '', Format1, OutStr);
    end;

    local procedure AssertRaisedOnceWithDocument(DocType: Text)
    begin
        Assert.AreEqual(1, Log.Calls(), 'the event is raised once');
        Assert.AreEqual(DocType, Log.GetDocType(), 'documenttype of the payload');
        Assert.IsTrue(Saved, 'SaveAs result');
        Assert.IsTrue(Output.HasValue(), 'SaveAs output');
    end;

    local procedure AssertRaisedOnceEmptied(DocType: Text)
    begin
        Assert.AreEqual(1, Log.Calls(), 'the event is raised once');
        Assert.AreEqual(DocType, Log.GetDocType(), 'documenttype of the payload');
        Assert.IsTrue(Saved, 'SaveAs result');
        Assert.IsFalse(Output.HasValue(), 'SaveAs output');
    end;

    local procedure AssertSavedNothing()
    begin
        Assert.AreEqual(0, Log.Calls(), 'no document, no event');
        Assert.IsTrue(Saved, 'SaveAs result');
        Assert.IsFalse(Output.HasValue(), 'SaveAs output');
    end;

    local procedure AssertCancelledWithoutDocument()
    begin
        Assert.AreEqual(1, RequestPagesShown, 'the request page is shown');
        Assert.AreEqual(0, Log.Calls(), 'no document, no event');
    end;

    local procedure AssertEmptyReportError()
    var
        EmptyErr: Label 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.', Locked = true;
    begin
        Assert.ExpectedError(EmptyErr);
        Assert.AreEqual('ReportResultEmpty', GetLastErrorCode(), 'error code');
        Assert.AreEqual(0, Log.Calls(), 'no document, no event');
    end;

    local procedure AssertPreError(Format1: ReportFormat)
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
        OutStr: OutStream;
    begin
        Initialize(0);
        Output.CreateOutStream(OutStr);
        BindSubscription(Subscriber);
        asserterror Report.SaveAs(Report::"LT DocReady Pre Error", '', Format1, OutStr);
        Assert.ExpectedError('PREERR');
        Saved := Report.SaveAs(Report::"LT DocReady Pre Error", '', Format1, OutStr);
        UnbindSubscription(Subscriber);
        AssertNoDocument();
    end;

    // A save of a report whose OnPostReport raises POSTERR: first as a statement, then with its result read.
    local procedure AssertPostError(Format1: ReportFormat; Mode: Integer; StatementError: Text; Expected: Text)
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
        OutStr: OutStream;
    begin
        Initialize(Mode);
        Output.CreateOutStream(OutStr);
        BindSubscription(Subscriber);
        asserterror Report.SaveAs(Report::"LT DocReady Post Error", '', Format1, OutStr);
        Assert.ExpectedError(StatementError);
        AssertPostErrorOutput(Expected);

        Initialize(Mode);
        Output.CreateOutStream(OutStr);
        Saved := Report.SaveAs(Report::"LT DocReady Post Error", '', Format1, OutStr);
        UnbindSubscription(Subscriber);
        Assert.IsFalse(Saved, 'SaveAs result');
        AssertPostErrorOutput(Expected);
    end;

    local procedure AssertPostErrorOutput(Expected: Text)
    begin
        Assert.AreEqual(1, Log.Calls(), 'the event is raised once');
        case Expected of
            'document':
                Assert.IsTrue(Output.HasValue(), 'SaveAs output');
            'empty':
                Assert.IsFalse(Output.HasValue(), 'SaveAs output');
            'subscriber':
                Assert.AreEqual('len=3 head=SUB', Log.Describe(Output), 'SaveAs output');
        end;
    end;

    local procedure AssertPostErrorUnbound(Format1: ReportFormat)
    var
        OutStr: OutStream;
    begin
        Initialize(0);
        Output.CreateOutStream(OutStr);
        asserterror Report.SaveAs(Report::"LT DocReady Post Error", '', Format1, OutStr);
        Assert.ExpectedError('POSTERR');
        Assert.IsTrue(Output.HasValue(), 'SaveAs output of the statement');

        Initialize(0);
        Output.CreateOutStream(OutStr);
        Saved := Report.SaveAs(Report::"LT DocReady Post Error", '', Format1, OutStr);
        Assert.IsFalse(Saved, 'SaveAs result');
        Assert.IsTrue(Output.HasValue(), 'SaveAs output');
    end;

    local procedure AssertFailedSave()
    begin
        Assert.AreEqual(1, Log.Calls(), 'the event is raised once');
        Assert.IsFalse(Saved, 'SaveAs result');
        Assert.IsFalse(Output.HasValue(), 'SaveAs output');
    end;

    local procedure AssertSaveStatementRaises(Format1: ReportFormat)
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
        OutStr: OutStream;
    begin
        Initialize(5);
        Output.CreateOutStream(OutStr);
        BindSubscription(Subscriber);
        asserterror Report.SaveAs(Report::"LT DocReady Rdlc", '', Format1, OutStr);
        UnbindSubscription(Subscriber);
        AssertSubscriberError();
        Assert.IsFalse(Output.HasValue(), 'SaveAs output');
    end;

    local procedure AssertSubscriberError()
    begin
        Assert.ExpectedError('SUBERR');
        Assert.AreEqual(1, Log.Calls(), 'the event is raised once');
    end;

    local procedure SaveAs(ReportId: Integer; Format1: ReportFormat; Mode: Integer)
    var
        Subscriber: Codeunit "LT DocReady Subscriber";
        OutStr: OutStream;
    begin
        Initialize(Mode);
        Output.CreateOutStream(OutStr);
        BindSubscription(Subscriber);
        Saved := Report.SaveAs(ReportId, '', Format1, OutStr);
        UnbindSubscription(Subscriber);
    end;

    local procedure AssertRaisedOnce(DocType: Text; Head: Text)
    var
        Document: Text;
    begin
        Assert.AreEqual(1, Log.Calls(), 'the event is raised once');
        Assert.AreEqual(DocType, Log.GetDocType(), 'documenttype of the payload');
        Assert.IsFalse(Log.GetSuccessOnEntry(), 'Success on entry');
        Document := Log.GetDocument();
        Assert.AreEqual(Head, CopyStr(Document, StrPos(Document, 'head=') + 5, StrLen(Head)), 'first bytes of DocumentStream');
    end;

    local procedure AssertRaisedOnceWithOutput(DocType: Text; Head: Text)
    begin
        AssertRaisedOnce(DocType, Head);
        Assert.IsTrue(Saved, 'SaveAs result');
        Assert.AreEqual(Log.GetDocument(), Log.Describe(Output), 'DocumentStream holds the document SaveAs returns');
    end;

    local procedure AssertOutputReplaced(Expected: Text)
    begin
        Assert.AreEqual(1, Log.Calls(), 'the event is raised once');
        Assert.IsTrue(Saved, 'SaveAs result');
        Assert.AreEqual(Expected, Log.Describe(Output), 'SaveAs output');
    end;

    local procedure AssertNoDocument()
    begin
        Assert.AreEqual(0, Log.Calls(), 'no document, no event');
        Assert.IsFalse(Saved, 'SaveAs result');
        Assert.AreEqual('len=0 head=', Log.Describe(Output), 'SaveAs output');
    end;
}
