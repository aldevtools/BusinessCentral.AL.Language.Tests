// Report events of a run: RunModal of a report variable; what OnDocumentReady and OnAfterDocumentReady
// read; the errors of a SetupPrinters payload; captions up to and over 250 characters; GetFilename per
// way of starting a report.
// Values measured on BC 28.5 only, with a standalone app whose subscribers were static and switched on
// per cell; here they are bound by hand.
// Not measured: BC 27 and 29; Excel layouts; RunModal of a report variable with a manual subscriber
// bound inside the run; a hidden SetupPrinters subscriber; a caption over 250 characters with no
// subscriber that takes Caption; Report.Run with a record on a caption with a slash; the exact document
// length (it depends on the layout); the SaveAs file name event.
codeunit 59560 "Test Report Run Cells"
{
    Subtype = Test;

    var
        Log: Codeunit "LT RptRc Log";
        Assert: Codeunit Assert;
        PlatformSubs: Codeunit "LT RptRc Platform Subs";
        ForwardSubs: Codeunit "LT RptRc Forward Subs";

    [Test]
    procedure RunModalVariable_Rdlc_RaisesWhatRunRaises()
    var
        Route: Integer;
    begin
        // 2 = variable Run, 3 = variable RunModal. Neither raises SubstituteReport.
        for Route := 2 to 3 do begin
            Start('');
            Assert.AreEqual('', Call(Report::"LT RptRc Rdlc", Route, 0), Format(Route));
            Assert.AreEqual(Variable() + Named() + Rows() + Done() + 'Tpost;', Log.Take(), Format(Route));
        end;
    end;

    [Test]
    procedure RunModalVariable_Word_RaisesWhatRunRaises()
    var
        Route: Integer;
    begin
        for Route := 2 to 3 do begin
            Start('');
            Assert.AreEqual('', Call(Report::"LT RptRc Word", Route, 0), Format(Route));
            Assert.AreEqual(Variable() + Named() + Rows() + 'INT;INT;' + Done() + 'Tpost;', Log.Take(), Format(Route));
        end;
    end;

    [Test]
    procedure RunModalVariable_Rdlc_PrinterName()
    begin
        Start('name');
        Assert.AreEqual('', Call(Report::"LT RptRc Rdlc", 3, 0), 'error');
        Assert.AreEqual(Printer() + NamedPrinterRun(), Log.Take(), 'trail');
    end;

    [Test]
    procedure RunModalVariable_Rdlc_SetTableView()
    begin
        Start('');
        Assert.AreEqual('', Call(Report::"LT RptRc Rdlc", 3, 1), 'error');
        Assert.AreEqual(Variable() + Named() + 'Tpre;Tdi;Tagr;' + Done() + 'Tpost;', Log.Take(), 'trail');
    end;

    [Test]
    procedure RunModalVariable_Rdlc_SetTableViewWithoutRows()
    begin
        Start('');
        Assert.AreEqual(
            'The report couldn’t be generated, because it was empty. Adjust your filters and try again.',
            Call(Report::"LT RptRc Rdlc", 3, 9), 'error');
        Assert.AreEqual(Variable() + Named() + 'Tpre;Tdi;', Log.Take(), 'trail');
    end;

    [Test]
    [HandlerFunctions('PreviewHandler')]
    procedure RunModalVariable_Rdlc_ShownRequestPagePreview()
    begin
        Start('');
        Assert.AreEqual('', Call(Report::"LT RptRc Rdlc", 4, 0), 'error');
        Assert.AreEqual(
            'SLC;HCL;SBL;fPN;GPN;HANDLER;fSP;SP;fTR;GPT;MS;fFN;FN;' + Rows() + Done() + 'Tpost;', Log.Take(), 'trail');
    end;

    [Test]
    procedure DocumentReady_Rdlc_Run()
    begin
        CheckReads(Report::"LT RptRc Rdlc", 1, 'platform', Full() + Named() + Rows() + 'RDY;LOOK;');
    end;

    [Test]
    procedure DocumentReady_Rdlc_RunModalVariable()
    begin
        CheckReads(Report::"LT RptRc Rdlc", 3, 'platform', Variable() + Named() + Rows() + 'RDY;LOOK;');
    end;

    [Test]
    procedure DocumentReady_Word_Run()
    begin
        CheckReads(Report::"LT RptRc Word", 1, 'platform', Full() + Named() + Rows() + 'INT;INT;RDY;LOOK;');
    end;

    [Test]
    procedure DocumentReady_Word_RunModalVariable()
    begin
        CheckReads(Report::"LT RptRc Word", 3, 'platform', Variable() + Named() + Rows() + 'INT;INT;RDY;LOOK;');
    end;

    // The forward OnAfterDocumentReady runs before the platform event OnDocumentReady.
    [Test]
    procedure AfterDocumentReady_Rdlc_Forward()
    begin
        CheckReads(Report::"LT RptRc Rdlc", 1, 'forward', Full() + Named() + Rows() + 'LOOK;RDY;');
    end;

    [Test]
    procedure AfterDocumentReady_Word_Forward()
    begin
        CheckReads(Report::"LT RptRc Word", 1, 'forward', Full() + Named() + Rows() + 'INT;INT;LOOK;RDY;');
    end;

    [Test]
    procedure SetupPrinters_Rdlc_PayloadErrors()
    begin
        CheckPayloadErrors(Report::"LT RptRc Rdlc", '', Full() + 'fSP;SP;');
    end;

    [Test]
    procedure SetupPrinters_Word_PayloadErrors()
    begin
        CheckPayloadErrors(Report::"LT RptRc Word", '', Full() + 'fSP;SP;');
    end;

    [Test]
    procedure SetupPrinters_Rdlc_PayloadErrorsWithAPrinterName()
    begin
        CheckPayloadErrors(Report::"LT RptRc Rdlc", 'name ', 'SUB;' + Printer() + 'fSP;SP;');
    end;

    [Test]
    procedure SetupPrinters_GoodPayloadsLeaveTheRun()
    var
        Payload: Text;
    begin
        foreach Payload in 'pp:many,pp:twogood'.Split(',') do begin
            Start(Payload);
            Assert.AreEqual('', Call(Report::"LT RptRc Rdlc", 1, 0), Payload);
            Assert.AreEqual(Full() + Named() + Rows() + Done() + 'Tpost;', Log.Take(), Payload);

            Start(Payload);
            Assert.AreEqual('', Call(Report::"LT RptRc Word", 1, 0), Payload);
            Assert.AreEqual(Full() + Named() + Rows() + 'INT;INT;' + Done() + 'Tpost;', Log.Take(), Payload);

            Start('name ' + Payload);
            Assert.AreEqual('', Call(Report::"LT RptRc Rdlc", 1, 0), Payload);
            Assert.AreEqual('SUB;' + Printer() + NamedPrinterRun(), Log.Take(), Payload);
        end;
    end;

    [Test]
    procedure Caption_246To250_NamesTheFile()
    begin
        CheckCaption(Report::"LT RptRc Cap246", 'caplen=246 captail=456789012345 filelen=250 filetail=89012345.pdf');
        CheckCaption(Report::"LT RptRc Cap247", 'caplen=247 captail=567890123456 filelen=251 filetail=90123456.pdf');
        CheckCaption(Report::"LT RptRc Cap250", 'caplen=250 captail=890123456789 filelen=254 filetail=23456789.pdf');
    end;

    [Test]
    procedure Caption_251And256_ErrorAfterSetupPrinters()
    begin
        CheckLongCaption(Report::"LT RptRc Cap251", 251);
        CheckLongCaption(Report::"LT RptRc Cap256", 256);
    end;

    [Test]
    procedure GetFilename_CaptionWithSlash_PerStart()
    begin
        CheckFilename(Report::"LT RptRc Slash", 1, 'A/B', 'A_B.pdf', '0');
        CheckFilename(Report::"LT RptRc Slash", 5, 'A/B', 'A_B.pdf', RecordStart());
        CheckFilename(Report::"LT RptRc Slash", 6, 'A/B', 'A_B.pdf', TemporaryStart());
        CheckFilename(Report::"LT RptRc Slash", 7, 'A/B', 'A_B.pdf', ExecuteStart());
    end;

    [Test]
    procedure GetFilename_PlainCaption_PerStart()
    begin
        CheckFilename(Report::"LT RptRc Plain", 1, 'Own Caption', 'Own Caption.pdf', '0');
        CheckFilename(Report::"LT RptRc Plain", 5, 'Own Caption', 'Own Caption.pdf', RecordStart());
        CheckFilename(Report::"LT RptRc Plain", 6, 'Own Caption', 'Own Caption.pdf', TemporaryStart());
        CheckFilename(Report::"LT RptRc Plain", 7, 'Own Caption', 'Own Caption.pdf', ExecuteStart());
        CheckFilename(Report::"LT RptRc Plain", 8, 'Own Caption', 'Own Caption.pdf', RecordStart());
    end;

    [RequestPageHandler]
    procedure PreviewHandler(var RequestPage: TestRequestPage "LT RptRc Rdlc")
    begin
        Log.Add('HANDLER');
        RequestPage.Preview().Invoke();
    end;

    // The tests share one instance of this codeunit: drop the bindings of an earlier test first.
    local procedure Start(Switches: Text)
    var
        Row: Record "LT RptRc Row";
    begin
        if UnbindSubscription(ForwardSubs) then;
        if UnbindSubscription(PlatformSubs) then;
        BindSubscription(ForwardSubs);
        BindSubscription(PlatformSubs);
        Row.DeleteAll();
        Row.No := 1;
        Row.Insert();
        Row.No := 2;
        Row.Insert();
        Log.Reset();
        Log.SetSwitches(Switches);
    end;

    // Returns the error text of the call, or '' when it succeeds.
    local procedure Call(ReportNo: Integer; Route: Integer; ViewNo: Integer): Text
    begin
        Log.SetCall(ReportNo, Route, ViewNo);
        Commit();
        ClearLastError();
        if not Codeunit.Run(Codeunit::"LT RptRc Call") then
            exit(GetLastErrorText());
    end;

    local procedure Full(): Text
    begin
        exit('SUB;' + Variable());
    end;

    // A report variable raises no SubstituteReport.
    local procedure Variable(): Text
    begin
        exit('SLC;HCL;SBL;fPN;GPN;fTR;GPT;MS;');
    end;

    local procedure Named(): Text
    begin
        exit('fSP;SP;fFN;FN;');
    end;

    local procedure Rows(): Text
    begin
        exit('Tpre;Tdi;Tagr;Tagr;');
    end;

    local procedure Done(): Text
    begin
        exit('RDY;fDL(in=false);DL(in=false);');
    end;

    // The events up to the printer name.
    local procedure Printer(): Text
    begin
        exit('SLC;HCL;SBL;fPN;GPN;');
    end;

    // With a printer name the run prints: the printers come before the paper tray, and
    // OnDocumentPrintReady is raised. Follows Printer().
    local procedure NamedPrinterRun(): Text
    begin
        exit('fSP;SP;fTR;GPT;MS;fFN;FN;' + Rows() + 'RDY;fPRDY;PRDY(in=false);fDL(in=false);DL(in=false);Tpost;');
    end;

    // Four reads of the document, one run each. The OnDocumentDownload subscriber reads the start of
    // the document again after OnDocumentReady has read it.
    local procedure CheckReads(ReportNo: Integer; Route: Integer; Where: Text; UpToLook: Text)
    var
        Expected: Text;
        Length: Text;
        Pdf: Text;
        PdfStart: Text;
    begin
        Pdf := '1:%,1:P,1:D,1:F,1:-,';
        PdfStart := '1:%,1:P,1:D,1:F,';
        Expected := UpToLook + 'fDL(in=false);DL(in=false);Tpost;';

        ReadRun(ReportNo, Route, Where + ' read', Expected);
        Length := Log.Saw('length');
        Assert.AreEqual('false', Log.Saw('eos'), 'EOS before reading');
        Assert.AreEqual(Pdf, Log.Saw('bytes'), 'first five bytes');
        Assert.AreEqual('false', Log.Saw('eosafter'), 'EOS after five bytes');
        Assert.AreNotEqual('0', Length, 'Length');
        Assert.AreEqual(PdfStart, Log.Saw('download'), 'download after a read');

        ReadRun(ReportNo, Route, Where + ' text', Expected);
        Assert.AreEqual('n=5 t=%PDF-', Log.Saw('text'), 'ReadText');
        Assert.AreEqual('false', Log.Saw('eosafter'), 'EOS after ReadText');

        ReadRun(ReportNo, Route, Where + ' copy', Expected);
        Assert.AreEqual(Length, Log.Saw('copylength'), 'CopyStream copies Length bytes');
        Assert.AreEqual(Pdf, Log.Saw('copybytes'), 'bytes of the copy');
        Assert.AreEqual('n=5 t=%PDF-', Log.Saw('copytext'), 'ReadText of the copy');
        Assert.AreEqual(PdfStart, Log.Saw('download'), 'download after a copy');

        ReadRun(ReportNo, Route, Where + ' pay', Expected);
        Assert.AreEqual('"application/pdf"', Log.Saw('documenttype'), 'documenttype');
        Assert.AreEqual('19', Log.Saw('keys'), 'keys of the payload');
    end;

    local procedure ReadRun(ReportNo: Integer; Route: Integer; Switches: Text; Expected: Text)
    begin
        Start(Switches);
        Assert.AreEqual('', Call(ReportNo, Route, 0), Switches);
        Assert.AreEqual(Expected, Log.Take(), Switches);
    end;

    // The error stops the run after SetupPrinters.
    local procedure CheckPayloadErrors(ReportNo: Integer; Prefix: Text; Expected: Text)
    var
        NotFormatted: Text;
        BadVersion: Text;
        NoTrays: Text;
    begin
        NotFormatted := 'The provided payload for printer ''<redacted>'' is not formatted correctly. Please update the payload and try again.';
        BadVersion := 'The payload version ''%1'' is not valid for the printer ''<redacted>''. The version must be a positive number not greater than 1. Please change the version and try again.';
        NoTrays := 'The printer ''<redacted>'' is missing a setup for paper trays in the payload. Please provide the required information and try again.';
        CheckPayloadError(ReportNo, Prefix + 'pp:nover', NotFormatted, Expected);
        CheckPayloadError(ReportNo, Prefix + 'pp:ver0', StrSubstNo(BadVersion, '0'), Expected);
        CheckPayloadError(ReportNo, Prefix + 'pp:ver2', StrSubstNo(BadVersion, '2'), Expected);
        CheckPayloadError(ReportNo, Prefix + 'pp:notrays', NotFormatted, Expected);
        CheckPayloadError(ReportNo, Prefix + 'pp:emptytrays', NoTrays, Expected);
        CheckPayloadError(ReportNo, Prefix + 'pp:twobad', NotFormatted, Expected);
    end;

    local procedure CheckPayloadError(ReportNo: Integer; Switches: Text; ErrorText: Text; Expected: Text)
    begin
        Start(Switches);
        Assert.AreEqual(ErrorText, Call(ReportNo, 1, 0), Switches);
        Assert.AreEqual(Expected, Log.Take(), Switches);
    end;

    local procedure CheckCaption(ReportNo: Integer; Expected: Text)
    begin
        Start('len');
        Assert.AreEqual('', Call(ReportNo, 1, 0), Expected);
        Assert.AreEqual(Full() + Named() + Done(), Log.Take(), Expected);
        Assert.AreEqual(Expected, Log.Saw('forward'), 'forward');
        Assert.AreEqual(Expected, Log.Saw('platform'), 'platform');
    end;

    // The error quotes the first 200 characters of the caption.
    local procedure CheckLongCaption(ReportNo: Integer; Length: Integer)
    var
        Quoted: Text;
        K: Integer;
    begin
        for K := 1 to 20 do
            Quoted += '0123456789';
        Start('len');
        Assert.AreEqual(
            StrSubstNo('The length of the string is %1, but it must be less than or equal to 250 characters. Value: %2...', Length, Quoted),
            Call(ReportNo, 1, 0), Format(Length));
        Assert.AreEqual(Full() + 'fSP;SP;', Log.Take(), Format(Length));
        Assert.AreEqual('<not seen>', Log.Saw('forward'), 'no GetFilename');
    end;

    // The forward and both platform subscribers get the call; the forward runs first.
    local procedure CheckFilename(ReportNo: Integer; Route: Integer; Caption: Text; Filename: Text; Ref: Text)
    var
        Expected: Text;
    begin
        Start('file');
        Assert.AreEqual('', Call(ReportNo, Route, 0), Format(Route));
        Assert.AreEqual(Full() + Named() + Done(), Log.Take(), Format(Route));
        Expected := 'cap=' + Caption + ';file=' + Filename + ';ref=' + Ref;
        Assert.AreEqual(Expected, Log.Saw('forward'), 'forward ' + Format(Route));
        Assert.AreEqual(Expected, Log.Saw('platform'), 'platform ' + Format(Route));
        Assert.AreEqual('true', Log.Saw('parameterless'), 'parameterless ' + Format(Route));
    end;

    local procedure RecordStart(): Text
    begin
        exit(Format(Database::"LT RptRc Row") + '||n2|Field1=0(2)|tfalse|VERSION(1) SORTING(Field1)');
    end;

    local procedure TemporaryStart(): Text
    begin
        exit(Format(Database::"LT RptRc Row") + '||n2|Field1=0(8)|ttrue|VERSION(1) SORTING(Field1)');
    end;

    local procedure ExecuteStart(): Text
    begin
        exit(Format(Database::"LT RptRc Row") + '|No: 2|n1|Field1=0(0)|tfalse|VERSION(1) SORTING(Field1) WHERE(Field1=1(2))');
    end;
}
