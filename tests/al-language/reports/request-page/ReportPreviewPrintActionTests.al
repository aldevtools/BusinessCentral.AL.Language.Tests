// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-preview-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope (Cloud-compatible)
// Fixtures used: W3 Row (67698), W3 Param (67701), Probe Observer (69160); the reports of ReportPreviewPrintActions.al;
//   the platform table "Object Options" (rows of report 89663 only: every test deletes the saved request page values first)
// Claim: the Preview and Print actions of a report's request page close the page with CloseAction Preview or Print and run the
// report. Measured: the page's close triggers and their answers, what CloseAction compares and formats as, how the report starts,
// the kind of its layout, two and nested data items, a report extension's triggers, and what the handler does before and after the action.
// The *_SaveValues_* tests ask the same of a request page with SaveValues = true, for every call form. Result (the same on 27.5, 28.5 and
// 29.0): Preview runs a second report inside the action, the page stays open and ends with Cancel, whatever the call form. An error of that
// second report (OnClosePage, OnPreReport, a column, no row) comes out of the Preview action itself, and OK is not found on the page
// after the action. An unhandled Message in OnQueryClosePage fails the call when the page closes.
// Each test notes the triggers in order with CurrReport.Preview, the answer of Codeunit.Run around the call and the last error.

codeunit 89687 "RPT ReqPreview Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Which: Text;
        HandlerDoes: Text;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_QueryCloseTrue_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_QueryCloseTrue_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Preview_NoRequestPageTriggers_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Bare", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Print_NoRequestPageTriggers_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Bare", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('QueryHandler')]
    procedure Preview_OnlyOnQueryClosePage_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Query", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;query Preview num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('QueryHandler')]
    procedure Print_OnlyOnQueryClosePage_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Query", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;query Print num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Preview_OnlyOnClosePage_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Close", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Print_OnlyOnClosePage_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Close", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_QueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_QueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_QueryCloseWithoutExit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('default', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_QueryCloseWithoutExit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('default', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_QueryCloseError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;Preview raised TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_QueryCloseError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print raised TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_QueryCloseFalseUnlessOK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('false for no OK', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_QueryCloseFalseUnlessOK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('false for no OK', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_QueryCloseFalseForCancel_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('false for Cancel', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_QueryCloseFalseForCancel_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('false for Cancel', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_CloseActionCompared()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('compare', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;None=No OK=No Cancel=No LookupOK=No LookupCancel=No Yes=No No=No RunObject=No RunSystem=No;not OK=Yes in OK, LookupOK=No;case else;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_CloseActionCompared()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('compare', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;None=No OK=No Cancel=No LookupOK=No LookupCancel=No Yes=No No=No RunObject=No RunSystem=No;not OK=Yes in OK, LookupOK=No;case else;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_CloseActionWritten()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('write', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;copy=Preview same=Yes variant=Preview substitute=Preview format0=Preview format1=Preview format2=Preview format9=Preview length=Preview     |;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_CloseActionWritten()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('write', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;copy=Print same=Yes variant=Print substitute=Print format0=Print format1=Print format2=Print format9=Print length=Print       |;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_OnClosePageError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', 'error', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview raised TestWrapped|One or more errors occurred while closing the page.\\close refuses;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_OnClosePageError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', 'error', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print raised TestWrapped|One or more errors occurred while closing the page.\\close refuses;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_QueryCloseFalse_CancelTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('true for Cancel', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_QueryCloseFalse_CancelTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('true for Cancel', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler,MessageHandler')]
    procedure Preview_QueryCloseError_MessageHandled()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'message');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;message query refuses;Preview returned;handler ends;query Cancel num=0 preview=No;message query refuses;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler,MessageHandler')]
    procedure Print_QueryCloseError_MessageHandled()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'message');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;message query refuses;Print returned;handler ends;query Cancel num=0 preview=No;message query refuses;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_OnPreReportError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', 'error');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|pre refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_OnPreReportError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', 'error');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|pre refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_OnPreReportQuit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', 'quit');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_OnPreReportQuit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', 'quit');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_ColumnError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', 'column error');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportSourceExpression|The SourceExpr for report control ''Noted'' is not valid. The following error occurred: column refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_ColumnError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', 'column error');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportSourceExpression|The SourceExpr for report control ''Noted'' is not valid. The following error occurred: column refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NestedHandler')]
    procedure Preview_NestedItem_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Nested", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;child 1 preview=Yes;column preview=Yes;column preview=Yes;child 2 preview=Yes;column preview=Yes;row 2 preview=Yes;child 1 preview=Yes;column preview=Yes;column preview=Yes;child 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NestedHandler')]
    procedure Print_NestedItem_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Nested", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;child 1 preview=No;column preview=No;column preview=No;child 2 preview=No;column preview=No;row 2 preview=No;child 1 preview=No;column preview=No;column preview=No;child 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_RunRequestWindow_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run true');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_RunRequestWindow_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run true');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_RunWithRecord_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run true, false, Rec');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[2] preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_RunWithRecord_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run true, false, Rec');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[2] preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_RunModal_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_RunModal_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_RunModalRequestWindow_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'RunModal true');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_RunModalRequestWindow_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'RunModal true');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_VariableRun_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Variable Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_VariableRun_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Variable Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_VariableRunModal_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Variable RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_VariableRunModal_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Variable RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_VariableSetTableView_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Variable view, UseRequestPage');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[2] preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_VariableSetTableView_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Variable view, UseRequestPage');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[2] preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoItemsHandler')]
    procedure Preview_TwoItems_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview TwoItems", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;second 1 preview=Yes;column preview=Yes;second 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoItemsHandler')]
    procedure Print_TwoItems_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview TwoItems", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;second 1 preview=No;column preview=No;second 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RdlcHandler')]
    procedure Preview_RdlcLayout_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Rdlc", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RdlcHandler')]
    procedure Print_RdlcLayout_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Rdlc", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ExcelHandler')]
    procedure Preview_ExcelLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Excel", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportUnsupportedOperation|The current report operation is not supported for Excel Layout reports.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ExcelHandler')]
    procedure Print_ExcelLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Excel", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportUnsupportedOperation|The current report operation is not supported for Excel Layout reports.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NoLayoutHandler')]
    procedure Preview_NoLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview NoLayout", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportNoLayout|Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NoLayoutHandler')]
    procedure Print_NoLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview NoLayout", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportNoLayout|Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NoColumnHandler')]
    procedure Preview_NoLayoutNoColumn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview NoColumn", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportNoLayout|Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NoColumnHandler')]
    procedure Print_NoLayoutNoColumn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview NoColumn", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportNoLayout|Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Preview_ProcessingOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Proc", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestActionNotFound|The built-in action = Preview is not found on the page.');
        Observer.Expect('log', 'init preview=No;open preview=No;Preview raised TestActionNotFound|The built-in action = Preview is not found on the page.;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Print_ProcessingOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Proc", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestActionNotFound|The built-in action = Print is not found on the page.');
        Observer.Expect('log', 'init preview=No;open preview=No;Print raised TestActionNotFound|The built-in action = Print is not found on the page.;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ExtHandler')]
    procedure Preview_ExtensionQueryCloseTrue_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Ext", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;ext query Preview;ext close;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ExtHandler')]
    procedure Print_ExtensionQueryCloseTrue_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Ext", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;ext query Print;ext close;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ExtHandler')]
    procedure Preview_ExtensionQueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview Ext", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;ext query Preview;Preview returned;handler ends;ext query Cancel;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ExtHandler')]
    procedure Print_ExtensionQueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview Ext", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;ext query Print;Print returned;handler ends;ext query Cancel;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ExtHandler')]
    procedure Preview_ExtensionCloseActionCompared()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', '');
        Bodies.Reset('compare', '', '');
        Start(Observer, Report::"RPT ReqPreview Ext", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;ext query Preview;None=No OK=No Cancel=No LookupOK=No LookupCancel=No Yes=No No=No RunObject=No RunSystem=No;not OK=Yes in OK, LookupOK=No;case else;ext close;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ExtHandler')]
    procedure Print_ExtensionCloseActionCompared()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', '');
        Bodies.Reset('compare', '', '');
        Start(Observer, Report::"RPT ReqPreview Ext", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;ext query Print;None=No OK=No Cancel=No LookupOK=No LookupCancel=No Yes=No No=No RunObject=No RunSystem=No;not OK=Yes in OK, LookupOK=No;case else;ext close;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_ControlAndFilterSet_ReachTheReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'set');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=7 preview=No;close num=7 preview=No;Preview returned;handler ends;pre num=7 preview=Yes;item filter=[2] preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_ControlAndFilterSet_ReachTheReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'set');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=7 preview=No;close num=7 preview=No;Print returned;handler ends;pre num=7 preview=No;item filter=[2] preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_HandlerGoesOnAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'goes on');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler goes on;Value raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_HandlerGoesOnAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'goes on');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler goes on;Value raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_HandlerErrorAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'error after');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|handler refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_HandlerErrorAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'error after');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|handler refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_ActionTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'twice');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;Preview raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_ActionTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'twice');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;Print raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_ThenOK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'then OK');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;OK raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_ThenOK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'then OK');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;OK raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_ThenCancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'then Cancel');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;Cancel raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_ThenCancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'then Cancel');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;Cancel raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_NotCaught_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'direct');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;close num=0 preview=No;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_NotCaught_RunsReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'direct');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_NotCaught_QueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'direct');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_NotCaught_QueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'direct');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_NotCaught_QueryCloseError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'direct');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Preview num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_NotCaught_QueryCloseError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'direct');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Preview_VisibleAndEnabled()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'visible');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;Preview visible=No enabled=Yes;Print visible=Yes enabled=Yes;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TriggersHandler')]
    procedure Print_VisibleAndEnabled()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'visible');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Triggers", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;Preview visible=No enabled=Yes;Print visible=Yes enabled=Yes;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RdlcHandler')]
    procedure Preview_VisibleAndEnabled_Rdlc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Preview', 'visible');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Rdlc", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;Preview visible=Yes enabled=Yes;Print visible=Yes enabled=Yes;query Preview num=0 preview=No;close num=0 preview=No;Preview returned;handler ends;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RdlcHandler')]
    procedure Print_VisibleAndEnabled_Rdlc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Print', 'visible');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview Rdlc", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;Preview visible=Yes enabled=Yes;Print visible=Yes enabled=Yes;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunRequestWindow()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id, true) runs the report inside the action; the page
    //   is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run true');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunRequestWindow()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id, true) runs the report after the handler; the page is
    //   asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run true');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunWithRecord()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id, true, false, Rec) runs the report inside the
    //   action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run true, false, Rec');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[2] preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunWithRecord()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id, true, false, Rec) runs the report after the handler;
    //   the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run true, false, Rec');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[2] preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id) runs the report inside the action; the page is
    //   asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id) runs the report after the handler; the page is
    //   asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModalRequestWindow()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id, true) runs the report inside the action; the
    //   page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal true');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModalRequestWindow()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id, true) runs the report after the handler; the
    //   page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal true');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModalWithRecord()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id, true, false, Rec) runs the report inside the
    //   action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal true, false, Rec');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[2] preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModalWithRecord()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id, true, false, Rec) runs the report after the
    //   handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal true, false, Rec');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[2] preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_VariableRun()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Run on a report variable runs the report inside the action; the
    //   page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_VariableRun()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Run on a report variable runs the report after the handler; the page
    //   is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_VariableRunModal()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by RunModal on a report variable runs the report inside the action;
    //   the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_VariableRunModal()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by RunModal on a report variable runs the report after the handler; the
    //   page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_VariableRunSetTableView()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by SetTableView and Run on a report variable runs the report inside
    //   the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues view, Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[2] preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_VariableRunSetTableView()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by SetTableView and Run on a report variable runs the report after the
    //   handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues view, Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[2] preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_VariableRunModalSetTableView()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by SetTableView and RunModal on a report variable runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues view, RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[2] preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_VariableRunModalSetTableView()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by SetTableView and RunModal on a report variable runs the report after
    //   the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues view, RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[2] preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_VariableRunGlobalSet()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Run on a report variable with a global set runs the report inside
    //   the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues global, Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=5 preview=No;pre num=5 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=5 preview=No;close num=5 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_VariableRunGlobalSet()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Run on a report variable with a global set runs the report after the
    //   handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues global, Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=5 preview=No;close num=5 preview=No;Print returned;handler ends;pre num=5 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_VariableRunModalGlobalSet()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by RunModal on a report variable with a global set runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues global, RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=5 preview=No;pre num=5 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=5 preview=No;close num=5 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_VariableRunModalGlobalSet()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by RunModal on a report variable with a global set runs the report
    //   after the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'SaveValues global, RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=5 preview=No;close num=5 preview=No;Print returned;handler ends;pre num=5 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_QueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnQueryClosePage returning false, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_QueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnQueryClosePage returning false, reaches no row of
    //   the report; the page is asked to close with Print then Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Print', '');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_QueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage returning false, runs the
    //   report inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_QueryCloseFalse()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage returning false, reaches no
    //   row of the report; the page is asked to close with Print then Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Print', '');
        Bodies.Reset('false', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_QueryCloseWithoutExit()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnQueryClosePage without an exit, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('default', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_QueryCloseWithoutExit()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnQueryClosePage without an exit, reaches no row of
    //   the report; the page is asked to close with Print then Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Print', '');
        Bodies.Reset('default', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_QueryCloseWithoutExit()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage without an exit, runs the
    //   report inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('default', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_QueryCloseWithoutExit()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage without an exit, reaches no
    //   row of the report; the page is asked to close with Print then Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Print', '');
        Bodies.Reset('default', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_QueryCloseError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnQueryClosePage raising an error, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: Message query refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_QueryCloseError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnQueryClosePage raising an error, runs the report
    //   after the handler; the page is asked to close with Print; the call returns true and the last error is MissingUIHandler.
    begin
        Initialize('Print', '');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print raised TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_QueryCloseError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage raising an error, runs the
    //   report inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: Message query refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_QueryCloseError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage raising an error, runs the
    //   report after the handler; the page is asked to close with Print; the call returns true and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Print', '');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print raised TestWrapped:MissingUIHandler|Unhandled UI: Message query refuses;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_QueryCloseFalseUnlessOK()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnQueryClosePage returning false unless OK, runs
    //   the report inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('false for no OK', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_QueryCloseFalseUnlessOK()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnQueryClosePage returning false unless OK, reaches
    //   no row of the report; the page is asked to close with Print then Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Print', '');
        Bodies.Reset('false for no OK', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_QueryCloseFalseUnlessOK()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage returning false unless OK,
    //   runs the report inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('false for no OK', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_QueryCloseFalseUnlessOK()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage returning false unless OK,
    //   reaches no row of the report; the page is asked to close with Print then Cancel; the call returns false and the last
    //   error is MissingUIHandler.
    begin
        Initialize('Print', '');
        Bodies.Reset('false for no OK', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;Print returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_QueryCloseFalseForCancel()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnQueryClosePage returning false for Cancel, runs
    //   the report inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('false for Cancel', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_QueryCloseFalseForCancel()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnQueryClosePage returning false for Cancel, runs
    //   the report after the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('false for Cancel', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_QueryCloseFalseForCancel()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage returning false for Cancel,
    //   runs the report inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   MissingUIHandler.
    begin
        Initialize('Preview', '');
        Bodies.Reset('false for Cancel', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_QueryCloseFalseForCancel()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage returning false for Cancel,
    //   runs the report after the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('false for Cancel', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_CloseActionCompared()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnQueryClosePage comparing CloseAction, runs the
    //   report inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('compare', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;None=No OK=No Cancel=Yes LookupOK=No LookupCancel=No Yes=No No=No RunObject=No RunSystem=No;not OK=Yes in OK, LookupOK=No;case cancelled;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_CloseActionCompared()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnQueryClosePage comparing CloseAction, runs the
    //   report after the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('compare', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;None=No OK=No Cancel=No LookupOK=No LookupCancel=No Yes=No No=No RunObject=No RunSystem=No;not OK=Yes in OK, LookupOK=No;case else;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_CloseActionCompared()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage comparing CloseAction, runs
    //   the report inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('compare', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;None=No OK=No Cancel=Yes LookupOK=No LookupCancel=No Yes=No No=No RunObject=No RunSystem=No;not OK=Yes in OK, LookupOK=No;case cancelled;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_CloseActionCompared()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage comparing CloseAction, runs
    //   the report after the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('compare', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;None=No OK=No Cancel=No LookupOK=No LookupCancel=No Yes=No No=No RunObject=No RunSystem=No;not OK=Yes in OK, LookupOK=No;case else;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_OnClosePageError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnClosePage raising an error, reaches no row of
    //   the report; the page is asked to close with Cancel; the call returns false and the last error is TestWrapped.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', 'error', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'TestWrapped|One or more errors occurred while closing the page.\\close refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;Preview raised TestWrapped:Dialog|close refuses;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_OnClosePageError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnClosePage raising an error, reaches no row of the
    //   report; the page is asked to close with Print; the call returns false and the last error is Dialog.
    begin
        Initialize('Print', '');
        Bodies.Reset('', 'error', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print raised TestWrapped|One or more errors occurred while closing the page.\\close refuses;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_OnClosePageError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnClosePage raising an error, reaches no row
    //   of the report; the page is asked to close with Cancel; the call returns false and the last error is TestWrapped.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', 'error', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'TestWrapped|One or more errors occurred while closing the page.\\close refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;Preview raised TestWrapped:Dialog|close refuses;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_OnClosePageError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnClosePage raising an error, reaches no row of
    //   the report; the page is asked to close with Print; the call returns false and the last error is Dialog.
    begin
        Initialize('Print', '');
        Bodies.Reset('', 'error', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print raised TestWrapped|One or more errors occurred while closing the page.\\close refuses;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler,MessageHandler')]
    procedure Preview_SaveValues_Run_QueryCloseError_MessageHandled()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnQueryClosePage raising a message with a
    //   MessageHandler, runs the report inside the action; the page is asked to close with Cancel; the call returns false and
    //   the last error is MissingUIHandler.
    begin
        Initialize('Preview', 'message');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;message query refuses;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler,MessageHandler')]
    procedure Print_SaveValues_Run_QueryCloseError_MessageHandled()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnQueryClosePage raising a message with a
    //   MessageHandler, reaches no row of the report; the page is asked to close with Print then Cancel; the call returns false
    //   and the last error is MissingUIHandler.
    begin
        Initialize('Print', 'message');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;message query refuses;Print returned;handler ends;query Cancel num=0 preview=No;message query refuses;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler,MessageHandler')]
    procedure Preview_SaveValues_RunModal_QueryCloseError_MessageHandled()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage raising a message with a
    //   MessageHandler, runs the report inside the action; the page is asked to close with Cancel; the call returns false and
    //   the last error is MissingUIHandler.
    begin
        Initialize('Preview', 'message');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;message query refuses;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler,MessageHandler')]
    procedure Print_SaveValues_RunModal_QueryCloseError_MessageHandled()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnQueryClosePage raising a message with a
    //   MessageHandler, reaches no row of the report; the page is asked to close with Print then Cancel; the call returns false
    //   and the last error is MissingUIHandler.
    begin
        Initialize('Print', 'message');
        Bodies.Reset('error', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'MissingUIHandler|Unhandled UI: ReportData <id>');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;message query refuses;Print returned;handler ends;query Cancel num=0 preview=No;message query refuses;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_OnPreReportError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnPreReport raising an error, reaches no row of
    //   the report; the page is asked to close with Cancel; the call returns true and the last error is Dialog.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', 'error');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:Dialog|pre refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;Preview raised TestWrapped:Dialog|pre refuses;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_OnPreReportError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnPreReport raising an error, reaches no row of the
    //   report; the page is asked to close with Print; the call returns false and the last error is Dialog.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', 'error');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|pre refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_OnPreReportError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnPreReport raising an error, reaches no row
    //   of the report; the page is asked to close with Cancel; the call returns true and the last error is Dialog.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', 'error');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:Dialog|pre refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;Preview raised TestWrapped:Dialog|pre refuses;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_OnPreReportError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnPreReport raising an error, reaches no row of
    //   the report; the page is asked to close with Print; the call returns false and the last error is Dialog.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', 'error');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|pre refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_OnPreReportQuit()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OnPreReport calling Quit, reaches no row of the
    //   report; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', 'quit');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_OnPreReportQuit()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OnPreReport calling Quit, reaches no row of the
    //   report; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', 'quit');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_OnPreReportQuit()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OnPreReport calling Quit, reaches no row of
    //   the report; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', 'quit');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_OnPreReportQuit()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OnPreReport calling Quit, reaches no row of the
    //   report; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', 'quit');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_ColumnError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), a column raising an error, runs the report inside
    //   the action; the page is asked to close with Cancel; the call returns true and the last error is ReportSourceExpression.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', 'column error');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:ReportSourceExpression|The SourceExpr for report control ''Noted'' is not valid. The following error occurred: column refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;Preview raised TestWrapped:ReportSourceExpression|The SourceExpr for report control ''Noted'' is not valid. The following error occurred: column refuses;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_ColumnError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), a column raising an error, runs the report after the
    //   handler; the page is asked to close with Print; the call returns false and the last error is ReportSourceExpression.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', 'column error');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportSourceExpression|The SourceExpr for report control ''Noted'' is not valid. The following error occurred: column refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_ColumnError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), a column raising an error, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns true and the last error is
    //   ReportSourceExpression.
    begin
        Initialize('Preview', '');
        Bodies.Reset('', '', 'column error');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:ReportSourceExpression|The SourceExpr for report control ''Noted'' is not valid. The following error occurred: column refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;Preview raised TestWrapped:ReportSourceExpression|The SourceExpr for report control ''Noted'' is not valid. The following error occurred: column refuses;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_ColumnError()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), a column raising an error, runs the report
    //   after the handler; the page is asked to close with Print; the call returns false and the last error is
    //   ReportSourceExpression.
    begin
        Initialize('Print', '');
        Bodies.Reset('', '', 'column error');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportSourceExpression|The SourceExpr for report control ''Noted'' is not valid. The following error occurred: column refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_ControlAndFilterSet()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), a control and a filter set by the handler, runs
    //   the report inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'set');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=7 preview=No;pre num=7 preview=Yes;item filter=[2] preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=7 preview=No;close num=7 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_ControlAndFilterSet()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), a control and a filter set by the handler, runs the
    //   report after the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', 'set');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=7 preview=No;close num=7 preview=No;Print returned;handler ends;pre num=7 preview=No;item filter=[2] preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_ControlAndFilterSet()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), a control and a filter set by the handler,
    //   runs the report inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'set');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=7 preview=No;pre num=7 preview=Yes;item filter=[2] preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=7 preview=No;close num=7 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_ControlAndFilterSet()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), a control and a filter set by the handler, runs
    //   the report after the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', 'set');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=7 preview=No;close num=7 preview=No;Print returned;handler ends;pre num=7 preview=No;item filter=[2] preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_HandlerGoesOnAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), the handler reading the page after the action,
    //   runs the report inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'goes on');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler goes on;value 0;Value returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_HandlerGoesOnAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), the handler reading the page after the action, runs
    //   the report after the handler; the page is asked to close with Print; the call returns true and the last error is
    //   TestPageNotOpened.
    begin
        Initialize('Print', 'goes on');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler goes on;Value raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_HandlerGoesOnAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), the handler reading the page after the
    //   action, runs the report inside the action; the page is asked to close with Cancel; the call returns true and leaves no
    //   error.
    begin
        Initialize('Preview', 'goes on');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler goes on;value 0;Value returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_HandlerGoesOnAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), the handler reading the page after the action,
    //   runs the report after the handler; the page is asked to close with Print; the call returns true and the last error is
    //   TestPageNotOpened.
    begin
        Initialize('Print', 'goes on');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler goes on;Value raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_HandlerErrorAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), the handler raising an error after the action,
    //   runs the report inside the action; the page is asked to close with Cancel; the call returns false and the last error is
    //   Dialog.
    begin
        Initialize('Preview', 'error after');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|handler refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_HandlerErrorAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), the handler raising an error after the action,
    //   reaches no row of the report; the page is asked to close with Print; the call returns false and the last error is
    //   Dialog.
    begin
        Initialize('Print', 'error after');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|handler refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_HandlerErrorAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), the handler raising an error after the
    //   action, runs the report inside the action; the page is asked to close with Cancel; the call returns false and the last
    //   error is Dialog.
    begin
        Initialize('Preview', 'error after');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|handler refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_HandlerErrorAfterTheAction()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), the handler raising an error after the action,
    //   reaches no row of the report; the page is asked to close with Print; the call returns false and the last error is
    //   Dialog.
    begin
        Initialize('Print', 'error after');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'Dialog|handler refuses');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_ActionTwice()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), the action invoked twice, runs the report inside
    //   the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'twice');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_ActionTwice()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), the action invoked twice, runs the report after the
    //   handler; the page is asked to close with Print; the call returns true and the last error is TestPageNotOpened.
    begin
        Initialize('Print', 'twice');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;Print raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_ActionTwice()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), the action invoked twice, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'twice');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_ActionTwice()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), the action invoked twice, runs the report after
    //   the handler; the page is asked to close with Print; the call returns true and the last error is TestPageNotOpened.
    begin
        Initialize('Print', 'twice');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;Print raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_ThenOK()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), OK invoked after the action, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns true and the last error is
    //   TestActionNotFound.
    begin
        Initialize('Preview', 'then OK');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestActionNotFound|The built-in action = OK is not found on the page.');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;OK raised TestActionNotFound|The built-in action = OK is not found on the page.;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_ThenOK()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), OK invoked after the action, runs the report after
    //   the handler; the page is asked to close with Print; the call returns true and the last error is TestPageNotOpened.
    begin
        Initialize('Print', 'then OK');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;OK raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_ThenOK()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), OK invoked after the action, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns true and the last error is
    //   TestActionNotFound.
    begin
        Initialize('Preview', 'then OK');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestActionNotFound|The built-in action = OK is not found on the page.');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;OK raised TestActionNotFound|The built-in action = OK is not found on the page.;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_ThenOK()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), OK invoked after the action, runs the report
    //   after the handler; the page is asked to close with Print; the call returns true and the last error is
    //   TestPageNotOpened.
    begin
        Initialize('Print', 'then OK');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;OK raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_ThenCancel()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), Cancel invoked after the action, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'then Cancel');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;query Cancel num=0 preview=No;close num=0 preview=No;Cancel returned;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_ThenCancel()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), Cancel invoked after the action, runs the report
    //   after the handler; the page is asked to close with Print; the call returns true and the last error is
    //   TestPageNotOpened.
    begin
        Initialize('Print', 'then Cancel');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;Cancel raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_ThenCancel()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), Cancel invoked after the action, runs the
    //   report inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'then Cancel');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;query Cancel num=0 preview=No;close num=0 preview=No;Cancel returned;handler ends;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_ThenCancel()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), Cancel invoked after the action, runs the
    //   report after the handler; the page is asked to close with Print; the call returns true and the last error is
    //   TestPageNotOpened.
    begin
        Initialize('Print', 'then Cancel');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;Cancel raised TestPageNotOpened|The TestPage is not open.;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_NotCaught()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), the action not caught, runs the report inside the
    //   action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'direct');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_NotCaught()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), the action not caught, runs the report after the
    //   handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', 'direct');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_NotCaught()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), the action not caught, runs the report inside
    //   the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'direct');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_NotCaught()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), the action not caught, runs the report after
    //   the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', 'direct');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_VisibleAndEnabled()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), Visible and Enabled read first, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'visible');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;Preview visible=No enabled=Yes;Print visible=Yes enabled=Yes;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_VisibleAndEnabled()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), Visible and Enabled read first, runs the report
    //   after the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', 'visible');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;Preview visible=No enabled=Yes;Print visible=Yes enabled=Yes;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_VisibleAndEnabled()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), Visible and Enabled read first, runs the
    //   report inside the action; the page is asked to close with Cancel; the call returns true and leaves no error.
    begin
        Initialize('Preview', 'visible');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;Preview visible=No enabled=Yes;Print visible=Yes enabled=Yes;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[] preview=Yes;row 1 preview=Yes;column preview=Yes;row 2 preview=Yes;column preview=Yes;post preview=Yes;Preview returned;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_VisibleAndEnabled()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), Visible and Enabled read first, runs the report
    //   after the handler; the page is asked to close with Print; the call returns true and leaves no error.
    begin
        Initialize('Print', 'visible');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', '|');
        Observer.Expect('log', 'init preview=No;open preview=No;Preview visible=No enabled=Yes;Print visible=Yes enabled=Yes;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[] preview=No;row 1 preview=No;column preview=No;row 2 preview=No;column preview=No;post preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_Run_FilterWithoutRow()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.Run(Id), a filter without a row, runs the report inside the
    //   action; the page is asked to close with Cancel; the call returns true and the last error is ReportResultEmpty.
    begin
        Initialize('Preview', 'set no row');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:ReportResultEmpty|The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[9] preview=Yes;Preview raised TestWrapped:ReportResultEmpty|The report couldn’t be generated, because it was empty. Adjust your filters and try again.;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_Run_FilterWithoutRow()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.Run(Id), a filter without a row, runs the report after the
    //   handler; the page is asked to close with Print; the call returns false and the last error is ReportResultEmpty.
    begin
        Initialize('Print', 'set no row');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'Run');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportResultEmpty|The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[9] preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Preview_SaveValues_RunModal_FilterWithoutRow()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Preview on a SaveValues request page started by Report.RunModal(Id), a filter without a row, runs the report
    //   inside the action; the page is asked to close with Cancel; the call returns true and the last error is
    //   ReportResultEmpty.
    begin
        Initialize('Preview', 'set no row');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error', 'TestWrapped:ReportResultEmpty|The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('log', 'init preview=No;open preview=No;init preview=No;open preview=No;close num=0 preview=No;pre num=0 preview=Yes;item filter=[9] preview=Yes;Preview raised TestWrapped:ReportResultEmpty|The report couldn’t be generated, because it was empty. Adjust your filters and try again.;handler ends;query Cancel num=0 preview=No;close num=0 preview=No;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveValuesHandler')]
    procedure Print_SaveValues_RunModal_FilterWithoutRow()
    var
        Observer: Codeunit "Probe Observer";
    // CLAIM: Print on a SaveValues request page started by Report.RunModal(Id), a filter without a row, runs the report after
    //   the handler; the page is asked to close with Print; the call returns false and the last error is ReportResultEmpty.
    begin
        Initialize('Print', 'set no row');
        Bodies.Reset('', '', '');
        Start(Observer, Report::"RPT ReqPreview SaveValues", 'RunModal');
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'ReportResultEmpty|The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('log', 'init preview=No;open preview=No;query Print num=0 preview=No;close num=0 preview=No;Print returned;handler ends;pre num=0 preview=No;item filter=[9] preview=No;');
        Observer.Verify();
    end;

    local procedure Initialize(NewWhich: Text; NewHandlerDoes: Text)
    var
        Row: Record "W3 Row";
        ObjectOptions: Record "Object Options";
    begin
        // no request page value that an earlier test saved
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RPT ReqPreview SaveValues");
        ObjectOptions.DeleteAll();
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Commit();
        Which := NewWhich;
        HandlerDoes := NewHandlerDoes;
    end;

    local procedure Start(var Observer: Codeunit "Probe Observer"; ReportId: Integer; Statement: Text)
    var
        Param: Record "W3 Param" temporary;
    begin
        Param.ReportId := ReportId;
        Param.Text1 := CopyStr(Statement, 1, MaxStrLen(Param.Text1));
        ClearLastError();
        Observer.Observe('ok', Format(Codeunit.Run(Codeunit::"RPT ReqPreview Start", Param)));
        Observer.Observe('error', GetLastErrorCode() + '|' + GetLastErrorText().Replace(Format(ReportId), '<id>'));
        Observer.Observe('log', Bodies.Take());
    end;

    [MessageHandler]
    procedure MessageHandler(Text: Text[1024])
    begin
        Bodies.Add('message ' + Text);
    end;

    [RequestPageHandler]
    procedure TriggersHandler(var RP: TestRequestPage "RPT ReqPreview Triggers")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeTriggers(RP, Which)
        else
            TryTriggers(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryTriggers(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryTriggers(RP, Which);
            'then OK':
                TryTriggers(RP, 'OK');
            'then Cancel':
                TryTriggers(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryTriggers(var RP: TestRequestPage "RPT ReqPreview Triggers"; What: Text)
    begin
        if TrappedTriggers(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedTriggers(var RP: TestRequestPage "RPT ReqPreview Triggers"; What: Text)
    begin
        InvokeTriggers(RP, What);
    end;

    local procedure InvokeTriggers(var RP: TestRequestPage "RPT ReqPreview Triggers"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure BareHandler(var RP: TestRequestPage "RPT ReqPreview Bare")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeBare(RP, Which)
        else
            TryBare(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryBare(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryBare(RP, Which);
            'then OK':
                TryBare(RP, 'OK');
            'then Cancel':
                TryBare(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryBare(var RP: TestRequestPage "RPT ReqPreview Bare"; What: Text)
    begin
        if TrappedBare(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedBare(var RP: TestRequestPage "RPT ReqPreview Bare"; What: Text)
    begin
        InvokeBare(RP, What);
    end;

    local procedure InvokeBare(var RP: TestRequestPage "RPT ReqPreview Bare"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure QueryHandler(var RP: TestRequestPage "RPT ReqPreview Query")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeQuery(RP, Which)
        else
            TryQuery(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryQuery(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryQuery(RP, Which);
            'then OK':
                TryQuery(RP, 'OK');
            'then Cancel':
                TryQuery(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryQuery(var RP: TestRequestPage "RPT ReqPreview Query"; What: Text)
    begin
        if TrappedQuery(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedQuery(var RP: TestRequestPage "RPT ReqPreview Query"; What: Text)
    begin
        InvokeQuery(RP, What);
    end;

    local procedure InvokeQuery(var RP: TestRequestPage "RPT ReqPreview Query"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure CloseHandler(var RP: TestRequestPage "RPT ReqPreview Close")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeClose(RP, Which)
        else
            TryClose(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryClose(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryClose(RP, Which);
            'then OK':
                TryClose(RP, 'OK');
            'then Cancel':
                TryClose(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryClose(var RP: TestRequestPage "RPT ReqPreview Close"; What: Text)
    begin
        if TrappedClose(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedClose(var RP: TestRequestPage "RPT ReqPreview Close"; What: Text)
    begin
        InvokeClose(RP, What);
    end;

    local procedure InvokeClose(var RP: TestRequestPage "RPT ReqPreview Close"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure NestedHandler(var RP: TestRequestPage "RPT ReqPreview Nested")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeNested(RP, Which)
        else
            TryNested(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryNested(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryNested(RP, Which);
            'then OK':
                TryNested(RP, 'OK');
            'then Cancel':
                TryNested(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryNested(var RP: TestRequestPage "RPT ReqPreview Nested"; What: Text)
    begin
        if TrappedNested(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedNested(var RP: TestRequestPage "RPT ReqPreview Nested"; What: Text)
    begin
        InvokeNested(RP, What);
    end;

    local procedure InvokeNested(var RP: TestRequestPage "RPT ReqPreview Nested"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure TwoItemsHandler(var RP: TestRequestPage "RPT ReqPreview TwoItems")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeTwoItems(RP, Which)
        else
            TryTwoItems(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryTwoItems(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryTwoItems(RP, Which);
            'then OK':
                TryTwoItems(RP, 'OK');
            'then Cancel':
                TryTwoItems(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryTwoItems(var RP: TestRequestPage "RPT ReqPreview TwoItems"; What: Text)
    begin
        if TrappedTwoItems(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedTwoItems(var RP: TestRequestPage "RPT ReqPreview TwoItems"; What: Text)
    begin
        InvokeTwoItems(RP, What);
    end;

    local procedure InvokeTwoItems(var RP: TestRequestPage "RPT ReqPreview TwoItems"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure RdlcHandler(var RP: TestRequestPage "RPT ReqPreview Rdlc")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeRdlc(RP, Which)
        else
            TryRdlc(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryRdlc(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryRdlc(RP, Which);
            'then OK':
                TryRdlc(RP, 'OK');
            'then Cancel':
                TryRdlc(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryRdlc(var RP: TestRequestPage "RPT ReqPreview Rdlc"; What: Text)
    begin
        if TrappedRdlc(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedRdlc(var RP: TestRequestPage "RPT ReqPreview Rdlc"; What: Text)
    begin
        InvokeRdlc(RP, What);
    end;

    local procedure InvokeRdlc(var RP: TestRequestPage "RPT ReqPreview Rdlc"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure ExcelHandler(var RP: TestRequestPage "RPT ReqPreview Excel")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeExcel(RP, Which)
        else
            TryExcel(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryExcel(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryExcel(RP, Which);
            'then OK':
                TryExcel(RP, 'OK');
            'then Cancel':
                TryExcel(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryExcel(var RP: TestRequestPage "RPT ReqPreview Excel"; What: Text)
    begin
        if TrappedExcel(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedExcel(var RP: TestRequestPage "RPT ReqPreview Excel"; What: Text)
    begin
        InvokeExcel(RP, What);
    end;

    local procedure InvokeExcel(var RP: TestRequestPage "RPT ReqPreview Excel"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure NoLayoutHandler(var RP: TestRequestPage "RPT ReqPreview NoLayout")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeNoLayout(RP, Which)
        else
            TryNoLayout(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryNoLayout(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryNoLayout(RP, Which);
            'then OK':
                TryNoLayout(RP, 'OK');
            'then Cancel':
                TryNoLayout(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryNoLayout(var RP: TestRequestPage "RPT ReqPreview NoLayout"; What: Text)
    begin
        if TrappedNoLayout(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedNoLayout(var RP: TestRequestPage "RPT ReqPreview NoLayout"; What: Text)
    begin
        InvokeNoLayout(RP, What);
    end;

    local procedure InvokeNoLayout(var RP: TestRequestPage "RPT ReqPreview NoLayout"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure NoColumnHandler(var RP: TestRequestPage "RPT ReqPreview NoColumn")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeNoColumn(RP, Which)
        else
            TryNoColumn(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryNoColumn(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryNoColumn(RP, Which);
            'then OK':
                TryNoColumn(RP, 'OK');
            'then Cancel':
                TryNoColumn(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryNoColumn(var RP: TestRequestPage "RPT ReqPreview NoColumn"; What: Text)
    begin
        if TrappedNoColumn(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedNoColumn(var RP: TestRequestPage "RPT ReqPreview NoColumn"; What: Text)
    begin
        InvokeNoColumn(RP, What);
    end;

    local procedure InvokeNoColumn(var RP: TestRequestPage "RPT ReqPreview NoColumn"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure ProcHandler(var RP: TestRequestPage "RPT ReqPreview Proc")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeProc(RP, Which)
        else
            TryProc(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryProc(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryProc(RP, Which);
            'then OK':
                TryProc(RP, 'OK');
            'then Cancel':
                TryProc(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryProc(var RP: TestRequestPage "RPT ReqPreview Proc"; What: Text)
    begin
        if TrappedProc(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedProc(var RP: TestRequestPage "RPT ReqPreview Proc"; What: Text)
    begin
        InvokeProc(RP, What);
    end;

    local procedure InvokeProc(var RP: TestRequestPage "RPT ReqPreview Proc"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure SaveValuesHandler(var RP: TestRequestPage "RPT ReqPreview SaveValues")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'set no row':
                RP.Row.SetFilter(Id, '9');
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeSaveValues(RP, Which)
        else
            TrySaveValues(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TrySaveValues(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TrySaveValues(RP, Which);
            'then OK':
                TrySaveValues(RP, 'OK');
            'then Cancel':
                TrySaveValues(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TrySaveValues(var RP: TestRequestPage "RPT ReqPreview SaveValues"; What: Text)
    begin
        if TrappedSaveValues(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedSaveValues(var RP: TestRequestPage "RPT ReqPreview SaveValues"; What: Text)
    begin
        InvokeSaveValues(RP, What);
    end;

    local procedure InvokeSaveValues(var RP: TestRequestPage "RPT ReqPreview SaveValues"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;

    [RequestPageHandler]
    procedure ExtHandler(var RP: TestRequestPage "RPT ReqPreview Ext")
    begin
        case HandlerDoes of
            'set':
                begin
                    RP.NumCtl.SetValue(7);
                    RP.Row.SetFilter(Id, '2');
                end;
            'visible':
                begin
                    Bodies.Add('Preview visible=' + Format(RP.Preview().Visible()) + ' enabled=' + Format(RP.Preview().Enabled()));
                    Bodies.Add('Print visible=' + Format(RP.Print().Visible()) + ' enabled=' + Format(RP.Print().Enabled()));
                end;
        end;
        if HandlerDoes = 'direct' then
            InvokeExt(RP, Which)
        else
            TryExt(RP, Which);
        case HandlerDoes of
            'goes on':
                begin
                    Bodies.Add('handler goes on');
                    TryExt(RP, 'Value');
                end;
            'error after':
                Error('handler refuses');
            'twice':
                TryExt(RP, Which);
            'then OK':
                TryExt(RP, 'OK');
            'then Cancel':
                TryExt(RP, 'Cancel');
        end;
        Bodies.Add('handler ends');
    end;

    local procedure TryExt(var RP: TestRequestPage "RPT ReqPreview Ext"; What: Text)
    begin
        if TrappedExt(RP, What) then
            Bodies.Add(What + ' returned')
        else
            Bodies.Add(What + ' raised ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrappedExt(var RP: TestRequestPage "RPT ReqPreview Ext"; What: Text)
    begin
        InvokeExt(RP, What);
    end;

    local procedure InvokeExt(var RP: TestRequestPage "RPT ReqPreview Ext"; What: Text)
    begin
        case What of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'OK':
                RP.OK().Invoke();
            'Cancel':
                RP.Cancel().Invoke();
            'Value':
                Bodies.Add('value ' + RP.NumCtl.Value());
        end;
    end;
}
