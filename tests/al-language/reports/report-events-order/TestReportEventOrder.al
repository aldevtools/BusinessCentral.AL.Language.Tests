// The order of the events and report triggers of one report run, and how the run ends: Run, a report
// variable, RunModal and Execute of RDLC, Word and Excel reports. Measured on BC 28.5.
// Tokens: SUB SubstituteReport, SLC SelectReportLayoutCode, HCL HasCustomLayout, SBL SelectedBuiltinLayoutType,
// GPN GetPrinterName, GPT GetPaperTrayForReport, MS ApplicationReportMergeStrategy, SP SetupPrinters,
// FN GetFilename, INT OnIntermediateDocumentReady, RDY OnDocumentReady, PRDY OnDocumentPrintReady,
// DL OnDocumentDownload; "f..." the ReportManagement forward; "m...." the subscriber bound by hand;
// "T..." a report trigger; "-" Success was false on entry.
// Not measured: BC 27 and 29; a report extension with a layout; Report.Print; SaveAs; a printer payload with
// wrong content; RunModal of a report variable; preview with a printer name; a printer name on an Excel layout.
codeunit 59466 "Test Report Event Order"
{
    Subtype = Test;

    var
        Log: Codeunit "LT RptOrd Log";
        Assert: Codeunit Assert;

    [Test]
    procedure Rdlc_Run_EventsAroundTheTriggers()
    begin
        Cell('A_Rdlc arg.1', Report::"LT RptOrd Rdlc", 1, 2, 0, '', '',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    procedure Word_Run_TwoIntermediateDocuments()
    begin
        Cell('A_Word arg.1', Report::"LT RptOrd Word", 1, 2, 0, '', '',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    procedure ReportVariable_Run_NoSubstituteReport()
    begin
        Cell('A_Rdlc arg.2', Report::"LT RptOrd Rdlc", 2, 2, 0, '', '',
            NoSub() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
        Cell('A_Word arg.2', Report::"LT RptOrd Word", 2, 2, 0, '', '',
            NoSub() + Q() + 'Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    procedure RunModalExecuteAndNoPageReport_SameEvents()
    begin
        Cell('A_Rdlc arg.3', Report::"LT RptOrd Rdlc", 3, 2, 0, '', '',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
        Cell('A_Rdlc arg.4', Report::"LT RptOrd Rdlc", 4, 2, 0, '', '',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
        // UseRequestPage = false on the report; this report has no triggers.
        Cell('A_Rdlc prop.1', Report::"LT RptOrd NoPage", 1, 1, 0, '', '', P() + Q() + 'RDY;fDL-;DL-;', '');
    end;

    [Test]
    procedure WordExecute_WithoutPrinterName_NoSetupPrinters()
    begin
        Cell('A_Word arg.4', Report::"LT RptOrd Word", 4, 2, 0, '', '',
            P() + 'fFN;FN;Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fDL-;DL-;Tpost;', '');
        // The parameters filter the data item to one row.
        Cell('A_Word arg.5', Report::"LT RptOrd Word", 5, 2, 0, '', '',
            P() + 'fFN;FN;Tpre;Tdi;Tagr;INT;INT;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    procedure PrinterName_SetupPrintersBeforePaperTray()
    begin
        Cell('F_Rdlc name ok=true', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'name',
            Head() + 'fSP;SP;fTR;GPT;MS;fFN;FN;Tpre;Tdi;Tagr;Tagr;RDY;fPRDY;PRDY-;fDL-;DL-;Tpost;', '');
        // Execute raises no OnDocumentPrintReady.
        Cell('D_Word name add:full.4', Report::"LT RptOrd Word", 4, 2, 0, '', 'name add:full',
            Head() + 'fSP;SP;fTR;GPT;MS;fFN;FN;Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    [HandlerFunctions('RdlcRequestPageHandler')]
    procedure RequestPage_Preview_RunsTheRest()
    begin
        Cell('H_Rdlc h:preview.1', Report::"LT RptOrd Rdlc", 1, 3, 0, '', 'h:preview',
            Head() + 'HANDLER;fSP;SP;fTR;GPT;MS;fFN;FN;Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
        Cell('H_Rdlc h:preview.2', Report::"LT RptOrd Rdlc", 2, 3, 0, '', 'h:preview',
            'SLC;HCL;SBL;fPN;GPN;HANDLER;fSP;SP;fTR;GPT;MS;fFN;FN;Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    [HandlerFunctions('WordRequestPageHandler')]
    procedure RequestPage_CancelOrNoAction_Stops()
    begin
        Cell('H_Word h:cancel.1', Report::"LT RptOrd Word", 1, 3, 0, '', 'h:cancel', Head() + 'HANDLER;fSP;SP;', '');
        Cell('H_Word h:none.2', Report::"LT RptOrd Word", 2, 3, 0, '', 'h:none', 'SLC;HCL;SBL;fPN;GPN;HANDLER;fSP;SP;', '');
    end;

    [Test]
    [HandlerFunctions('RdlcRequestPageHandler')]
    procedure RequestPage_Ok_NotOnALayoutReportPage()
    begin
        Cell('H_Rdlc page.1', Report::"LT RptOrd Rdlc", 1, 3, 0, '', '',
            Head() + 'HANDLER;fSP;SP;', 'The built-in action = OK is not found on the page.');
        // With a printer name, SetupPrinters is raised before the handler runs.
        Cell('H_Rdlc name h:ok.1', Report::"LT RptOrd Rdlc", 1, 3, 0, '', 'name h:ok',
            Head() + 'fSP;SP;HANDLER;', 'The built-in action = OK is not found on the page.');
    end;

    [Test]
    procedure ExcelLayout_ErrorAfterTheMergeStrategy()
    begin
        Cell('A_Excel arg.2', Report::"LT RptOrd Excel", 2, 2, 0, '', '', NoSub(), ExcelError());
        // No report trigger runs, so a filter without rows and an error in OnPreReport change nothing.
        Cell('B_Excel viewNone', Report::"LT RptOrd Excel", 1, 2, 2, '', '', P(), ExcelError());
        Cell('E_Excel err:pre', Report::"LT RptOrd Excel", 1, 2, 0, 'err:pre', '', P(), ExcelError());
    end;

    [Test]
    [HandlerFunctions('ExcelRequestPageHandler')]
    procedure ExcelLayout_RequestPageOpensBeforeTheError()
    begin
        Cell('H_Excel page.1', Report::"LT RptOrd Excel", 1, 3, 0, '', '',
            Head() + 'HANDLER;fSP;SP;', 'The built-in action = OK is not found on the page.');
    end;

    [Test]
    procedure NoRow_EmptyReportError()
    begin
        Cell('B_Rdlc viewNone', Report::"LT RptOrd Rdlc", 1, 2, 2, '', '', P() + Q() + 'Tpre;Tdi;', EmptyError());
        Cell('B_Rdlc skip', Report::"LT RptOrd Rdlc", 1, 2, 0, 'skip', '', P() + Q() + 'Tpre;Tdi;Tagr;Tagr;', EmptyError());
        Cell('B_Word breakdi', Report::"LT RptOrd Word", 1, 2, 0, 'breakdi', '', P() + Q() + 'Tpre;Tdi;', EmptyError());
    end;

    [Test]
    procedure Quit_EndsWithoutADocument()
    begin
        Cell('B_Rdlc quitpre', Report::"LT RptOrd Rdlc", 1, 2, 0, 'quitpre', '', P() + Q() + 'Tpre;', '');
        Cell('B_Word quitagr', Report::"LT RptOrd Word", 1, 2, 0, 'quitagr', '', P() + Q() + 'Tpre;Tdi;Tagr;', '');
    end;

    [Test]
    procedure TriggerError_AfterTheEventsUpToGetFilename()
    begin
        Cell('E_Rdlc err:di', Report::"LT RptOrd Rdlc", 1, 2, 0, 'err:di', '', P() + Q() + 'Tpre;Tdi;', 'E di');
        // The document is ready and downloaded before OnPostReport.
        Cell('E_Word err:post', Report::"LT RptOrd Word", 1, 2, 0, 'err:post', '',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fDL-;DL-;Tpost;', 'E post');
    end;

    [Test]
    procedure ReportExtension_SameEvents()
    begin
        Cell('X_Ext ext50206', Report::"LT RptOrd Ext Col", 1, 2, 0, '', '', P() + Q() + 'RDY;fDL-;DL-;', '');
        Cell('X_Ext ext50207', Report::"LT RptOrd Ext Item", 1, 2, 0, '', '', P() + Q() + 'Xdi;Xdi;RDY;fDL-;DL-;', '');
        Cell('X_Ext ext50208', Report::"LT RptOrd Ext Trig", 1, 2, 0, '', '', P() + Q() + 'Xpre;INT;INT;RDY;fDL-;DL-;Xpost;', '');
    end;

    [Test]
    procedure Binding_InAReportTrigger()
    begin
        Cell('C_Rdlc bind:pre', Report::"LT RptOrd Rdlc", 1, 2, 0, 'bind:pre', '',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;m.RDY;fDL-;DL-;m.DL;Tpost;', '');
        Cell('C_Rdlc unbind:agr', Report::"LT RptOrd Rdlc", 1, 2, 0, 'unbind:agr', '',
            'SUB;m.SUB;SLC;HCL;SBL;fPN;GPN;m.GPN;fTR;GPT;m.GPT;MS;fSP;SP;m.SP;fFN;FN;m.FN;Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    procedure Binding_InAnEvent_AppliesToTheSameEvent()
    begin
        Cell('V_Rdlc bind@SUB', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'bind@SUB',
            'SUB;m.SUB;SLC;HCL;SBL;fPN;GPN;m.GPN;fTR;GPT;m.GPT;MS;fSP;SP;m.SP;fFN;FN;m.FN;Tpre;Tdi;Tagr;Tagr;RDY;m.RDY;fDL-;DL-;m.DL;Tpost;', '');
        Cell('V_Rdlc unbind@GPN', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'unbind@GPN',
            'SUB;m.SUB;' + NoSub() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
        Cell('V_Rdlc unbind@SUB', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'unbind@SUB',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    procedure PrinterEntry_EmptyPayload_ErrorAfterSetupPrinters()
    begin
        Cell('D_Rdlc add:empty.1', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'add:empty', P() + 'fSP;SP;', PayloadError());
        Cell('D_Word name add:empty.4', Report::"LT RptOrd Word", 4, 2, 0, '', 'name add:empty',
            Head() + 'fSP;SP;', PayloadError());
        // Word Execute without a printer name raises no SetupPrinters, so the run succeeds.
        Cell('D_Word add:empty.4', Report::"LT RptOrd Word", 4, 2, 0, '', 'add:empty',
            P() + 'fFN;FN;Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    procedure PrinterEntry_FilledPayload_RunUnchanged()
    begin
        Cell('D_Rdlc add:full.1', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'add:full',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
        Cell('D_Word add:full.3', Report::"LT RptOrd Word", 3, 2, 0, '', 'add:full',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fDL-;DL-;Tpost;', '');
    end;

    [Test]
    procedure DocumentStream_Rdlc_WholePdf()
    var
        ReadLength: Text;
    begin
        Cell('S_Rdlc read', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'read',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;eos0=No b=1:%,1:P,1:D,1:F, eos=No;Tpost;', '');
        ReadLength := Log.GetLengths();
        Cell('S_Rdlc copy', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'copy',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;copy b=1:%,1:P,1:D,1:F,;Tpost;', '');
        // InStream.Length is the number of bytes CopyStream writes.
        Assert.AreEqual(ReadLength, Log.GetLengths(), 'S_Rdlc length');
    end;

    [Test]
    procedure DocumentStream_Word_PrintReadyAndDownload()
    var
        ReadLengths: Text;
        Lengths: List of [Text];
    begin
        Cell('S_Word name read', Report::"LT RptOrd Word", 1, 2, 0, '', 'name read',
            Head() + 'fSP;SP;fTR;GPT;MS;fFN;FN;Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fPRDY;PRDY-;eos0=No b=1:%,1:P,1:D,1:F, eos=No;' +
            'fDL-;DL-;eos0=No b=1:%,1:P,1:D,1:F, eos=No;Tpost;', '');
        ReadLengths := Log.GetLengths();
        Cell('S_Word name copy', Report::"LT RptOrd Word", 1, 2, 0, '', 'name copy',
            Head() + 'fSP;SP;fTR;GPT;MS;fFN;FN;Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fPRDY;PRDY-;copy b=1:%,1:P,1:D,1:F,;' +
            'fDL-;DL-;copy b=1:%,1:P,1:D,1:F,;Tpost;', '');
        Assert.AreEqual(ReadLengths, Log.GetLengths(), 'S_Word length');
        // Both events get the same document.
        Lengths := ReadLengths.Split(';');
        Assert.AreEqual(Lengths.Get(1), Lengths.Get(2), 'S_Word print ready and download length');
    end;

    [Test]
    procedure Success_InPrintReady_NoDownload()
    begin
        Cell('F_Rdlc name succ', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'name succ',
            Head() + 'fSP;SP;fTR;GPT;MS;fFN;FN;Tpre;Tdi;Tagr;Tagr;RDY;fPRDY;PRDY-;Tpost;', '');
        Cell('F_Word name succ', Report::"LT RptOrd Word", 1, 2, 0, '', 'name succ',
            Head() + 'fSP;SP;fTR;GPT;MS;fFN;FN;Tpre;Tdi;Tagr;Tagr;INT;INT;RDY;fPRDY;PRDY-;Tpost;', '');
    end;

    [Test]
    procedure Success_InDownloadOrGetFilename_RunUnchanged()
    begin
        Cell('F_Rdlc succ', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'succ',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
        // GetFilename changes Filename and sets Success.
        Cell('F_Rdlc fn', Report::"LT RptOrd Rdlc", 1, 2, 0, '', 'fn',
            P() + Q() + 'Tpre;Tdi;Tagr;Tagr;RDY;fDL-;DL-;Tpost;', '');
    end;

    // Cell is the id of the measured case. Each call starts with two rows in the report table.
    local procedure Cell(CellId: Text; ReportNo: Integer; Start: Integer; Supp: Integer; View: Integer; Mode: Text; Subs: Text; ExpectedTrail: Text; ExpectedError: Text)
    var
        Row: Record "LT RptOrd Row";
        ErrorText: Text;
        Trail: Text;
    begin
        Row.DeleteAll();
        Row.No := 1;
        Row.Insert();
        Row.No := 2;
        Row.Insert();
        Commit();
        Log.Setup(ReportNo, Start, Supp, View, Mode, Subs);
        ClearLastError();
        if not Codeunit.Run(Codeunit::"LT RptOrd Call") then
            ErrorText := GetLastErrorText();
        Trail := Log.Stop();
        Assert.AreEqual(ExpectedTrail, Trail, CellId + ' ' + ErrorText);
        Assert.AreEqual(ExpectedError, ErrorText, CellId);
    end;

    local procedure Head(): Text
    begin
        exit('SUB;SLC;HCL;SBL;fPN;GPN;');
    end;

    local procedure P(): Text
    begin
        exit('SUB;SLC;HCL;SBL;fPN;GPN;fTR;GPT;MS;');
    end;

    local procedure NoSub(): Text
    begin
        exit('SLC;HCL;SBL;fPN;GPN;fTR;GPT;MS;');
    end;

    local procedure Q(): Text
    begin
        exit('fSP;SP;fFN;FN;');
    end;

    local procedure EmptyError(): Text
    begin
        exit('The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
    end;

    local procedure ExcelError(): Text
    begin
        exit('The current report operation is not supported for Excel Layout reports.');
    end;

    local procedure PayloadError(): Text
    begin
        exit('The provided payload for printer ''<redacted>'' is not formatted correctly. Please update the payload and try again.');
    end;

    [RequestPageHandler]
    procedure RdlcRequestPageHandler(var RequestPage: TestRequestPage "LT RptOrd Rdlc")
    begin
        Log.Add('HANDLER');
        if Log.Sub('h:preview') then
            RequestPage.Preview().Invoke()
        else
            if Log.Sub('h:cancel') then
                RequestPage.Cancel().Invoke()
            else
                if not Log.Sub('h:none') then
                    RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure WordRequestPageHandler(var RequestPage: TestRequestPage "LT RptOrd Word")
    begin
        Log.Add('HANDLER');
        if Log.Sub('h:preview') then
            RequestPage.Preview().Invoke()
        else
            if Log.Sub('h:cancel') then
                RequestPage.Cancel().Invoke()
            else
                if not Log.Sub('h:none') then
                    RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure ExcelRequestPageHandler(var RequestPage: TestRequestPage "LT RptOrd Excel")
    begin
        Log.Add('HANDLER');
        RequestPage.OK().Invoke();
    end;
}
