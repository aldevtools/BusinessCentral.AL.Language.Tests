// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: the log, subscriber and reports 52326..52333 of ReportDocumentReadyFixtures.al
// Facts: codeunit ReportManagement raises OnAfterDocumentReady once for every document BC produces, with that document in DocumentStream.
//   Success decides the result: true replaces the output with TargetStream, also when nothing was written.

codeunit 52328 "Test Report Document Ready"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        Log: Codeunit "LT DocReady Log";
        Output: Codeunit "Temp Blob";
        Saved: Boolean;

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

    local procedure Initialize(Mode: Integer)
    begin
        Log.Reset(Mode);
        Clear(Output);
        Saved := false;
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
