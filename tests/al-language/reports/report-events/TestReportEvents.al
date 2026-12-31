// Which report events Business Central raises on Run, RunModal, Execute and SaveAs, per layout kind
// (RDLC, Word, Excel, processing-only): the platform events of "Reporting Triggers" and the forwards of
// ReportManagement. Values measured on BC 28.5 and 29.0. GetCompanyMetadata exists from BC 29.
// Not measured: rows in Report Layout Selection, Custom Report Layout or Printer Selection; two
// subscribers of one event; a valid printer payload; a request page; Report.Print; custom layouts.
codeunit 58865 "Test Report Events"
{
    Subtype = Test;

    var
        Log: Codeunit "LT RptEv Log";
        Assert: Codeunit Assert;
        PlatformSubs: Codeunit "LT RptEv Platform Subs";
        ForwardSubs: Codeunit "LT RptEv Forward Subs";

    [Test]
    procedure RunsSucceed_Rdlc_WithAForwardSubscriber()
    var
        Route: Integer;
    begin
        StartForwards();
        for Route := 1 to 6 do
            Assert.AreEqual('', Call(Report::"LT RptEv Rdlc", Route), RouteName(Route));
        Assert.AreEqual(FormatNotSupported('Html'), Call(Report::"LT RptEv Rdlc", 7), RouteName(7));
        Assert.AreEqual('', Call(Report::"LT RptEv Rdlc", 8), RouteName(8));
    end;

    [Test]
    procedure RunsSucceed_Word_WithAForwardSubscriber()
    var
        Route: Integer;
    begin
        StartForwards();
        for Route := 1 to 5 do
            Assert.AreEqual('', Call(Report::"LT RptEv Word", Route), RouteName(Route));
        Assert.AreEqual(FormatNotSupported('Excel'), Call(Report::"LT RptEv Word", 6), RouteName(6));
        for Route := 7 to 8 do
            Assert.AreEqual('', Call(Report::"LT RptEv Word", Route), RouteName(Route));
    end;

    [Test]
    procedure RunsSucceed_ProcessingOnly_WithAForwardSubscriber()
    var
        Route: Integer;
    begin
        StartForwards();
        for Route := 1 to 3 do
            Assert.AreEqual('', Call(Report::"LT RptEv Processing", Route), RouteName(Route));
        for Route := 4 to 8 do
            Assert.AreEqual(
                StrSubstNo('Report %1 is a processing-only report. Output cannot be rendered and saved to a file.', Report::"LT RptEv Processing"),
                Call(Report::"LT RptEv Processing", Route), RouteName(Route));
    end;

    [Test]
    procedure Forwards_Rdlc_CalledPerRoute()
    var
        Route: Integer;
    begin
        StartForwards();
        for Route := 1 to 3 do
            CheckTrail(Report::"LT RptEv Rdlc", Route, 'fPN(in=);fTR(in=0/0/0);fSP(in=0);fDL(in=false);');
        for Route := 4 to 6 do
            CheckTrail(Report::"LT RptEv Rdlc", Route, '');
        Call(Report::"LT RptEv Rdlc", 7);
        Assert.AreEqual('', Log.Take(), RouteName(7));
        CheckTrail(Report::"LT RptEv Rdlc", 8, '');
    end;

    [Test]
    procedure Forwards_Word_CalledPerRoute()
    var
        Route: Integer;
    begin
        StartForwards();
        CheckTrail(Report::"LT RptEv Word", 1, 'fPN(in=);fTR(in=0/0/0);fSP(in=0);fDL(in=false);');
        CheckTrail(Report::"LT RptEv Word", 2, 'fPN(in=);fTR(in=0/0/0);fSP(in=0);fDL(in=false);');
        // Execute of a Word layout does not call OnAfterSetupPrinters.
        CheckTrail(Report::"LT RptEv Word", 3, 'fPN(in=);fTR(in=0/0/0);fDL(in=false);');
        for Route := 4 to 5 do
            CheckTrail(Report::"LT RptEv Word", Route, '');
        Call(Report::"LT RptEv Word", 6);
        Assert.AreEqual('', Log.Take(), RouteName(6));
        for Route := 7 to 8 do
            CheckTrail(Report::"LT RptEv Word", Route, '');
    end;

    [Test]
    procedure Forwards_Excel_CalledPerRoute()
    var
        Route: Integer;
    begin
        StartForwards();
        for Route := 1 to 3 do begin
            Assert.AreEqual(ExcelRunError(), Call(Report::"LT RptEv Excel", Route), RouteName(Route));
            Assert.AreEqual('fPN(in=);fTR(in=0/0/0);', Log.Take(), RouteName(Route));
        end;
        for Route := 4 to 8 do begin
            Call(Report::"LT RptEv Excel", Route);
            Assert.AreEqual('', Log.Take(), RouteName(Route));
        end;
    end;

    [Test]
    procedure Forwards_ProcessingOnly_CalledByNoRoute()
    var
        Route: Integer;
    begin
        StartForwards();
        for Route := 1 to 8 do begin
            Call(Report::"LT RptEv Processing", Route);
            Assert.AreEqual('', Log.Take(), RouteName(Route));
        end;
    end;

    [Test]
    procedure ForwardChange_PrinterName_Rdlc()
    var
        Route: Integer;
    begin
        StartBoth();
        Log.SetChange(1);
        for Route := 1 to 2 do
            CheckTrail(Report::"LT RptEv Rdlc", Route,
                'SUB;SLC;HCL;SBL;fPN(in=);GPN;fSP(in=0);SP;fTR(in=0/0/0);GPT;MS;FN;RDY;fPRDY;PRDY;fDL(in=false);DL(in=false);');
        // Execute raises no OnDocumentPrintReady.
        CheckTrail(Report::"LT RptEv Rdlc", 3,
            'SUB;SLC;HCL;SBL;fPN(in=);GPN;fSP(in=0);SP;fTR(in=0/0/0);GPT;MS;FN;RDY;fDL(in=false);DL(in=false);');
    end;

    [Test]
    procedure ForwardChange_PrinterName_Word()
    var
        Route: Integer;
    begin
        StartBoth();
        Log.SetChange(1);
        for Route := 1 to 2 do
            CheckTrail(Report::"LT RptEv Word", Route,
                'SUB;SLC;HCL;SBL;fPN(in=);GPN;fSP(in=0);SP;fTR(in=0/0/0);GPT;MS;FN;' + Meta() +
                'INT;INT;RDY;fPRDY;PRDY;fDL(in=false);DL(in=false);');
        // With a printer name, Execute of a Word layout calls OnAfterSetupPrinters too.
        CheckTrail(Report::"LT RptEv Word", 3,
            'SUB;SLC;HCL;SBL;fPN(in=);GPN;fSP(in=0);SP;fTR(in=0/0/0);GPT;MS;FN;' + Meta() + 'INT;INT;RDY;fDL(in=false);DL(in=false);');
    end;

    [Test]
    procedure ForwardChange_PrinterAdded_EmptyPayloadErrors()
    var
        Route: Integer;
    begin
        StartForwards();
        Log.SetChange(3);
        for Route := 1 to 3 do
            CheckPayloadError(Report::"LT RptEv Rdlc", Route);
        for Route := 1 to 2 do
            CheckPayloadError(Report::"LT RptEv Word", Route);
        // Execute of a Word layout does not call OnAfterSetupPrinters, so nothing is added.
        Assert.AreEqual('', Call(Report::"LT RptEv Word", 3), RouteName(3));
        Assert.AreEqual('', Call(Report::"LT RptEv Rdlc", 4), RouteName(4));
        Assert.AreEqual('', Call(Report::"LT RptEv Word", 4), RouteName(4));
    end;

    [Test]
    procedure ForwardChange_PaperTray_ChangesNothing()
    var
        Route: Integer;
    begin
        StartBoth();
        Log.SetChange(2);
        for Route := 1 to 3 do
            CheckTrail(Report::"LT RptEv Rdlc", Route,
                'SUB;SLC;HCL;SBL;fPN(in=);GPN;fTR(in=0/0/0);GPT;MS;fSP(in=0);SP;FN;RDY;fDL(in=false);DL(in=false);');
        for Route := 1 to 2 do
            CheckTrail(Report::"LT RptEv Word", Route,
                'SUB;SLC;HCL;SBL;fPN(in=);GPN;fTR(in=0/0/0);GPT;MS;fSP(in=0);SP;FN;' + Meta() + 'INT;INT;RDY;fDL(in=false);DL(in=false);');
    end;

    [Test]
    procedure ForwardChange_DownloadSuccess_ReachesPlatformEvent()
    var
        Route: Integer;
    begin
        StartBoth();
        Log.SetChange(4);
        for Route := 1 to 3 do
            CheckTrail(Report::"LT RptEv Rdlc", Route,
                'SUB;SLC;HCL;SBL;fPN(in=);GPN;fTR(in=0/0/0);GPT;MS;fSP(in=0);SP;FN;RDY;fDL(in=false);DL(in=true);');
        for Route := 1 to 2 do
            CheckTrail(Report::"LT RptEv Word", Route,
                'SUB;SLC;HCL;SBL;fPN(in=);GPN;fTR(in=0/0/0);GPT;MS;fSP(in=0);SP;FN;' + Meta() + 'INT;INT;RDY;fDL(in=false);DL(in=true);');
        CheckTrail(Report::"LT RptEv Word", 3,
            'SUB;SLC;HCL;SBL;fPN(in=);GPN;fTR(in=0/0/0);GPT;MS;FN;' + Meta() + 'INT;INT;RDY;fDL(in=false);DL(in=true);');
    end;

    [Test]
    procedure PlatformEvents_Rdlc_PerRoute()
    var
        Route: Integer;
    begin
        StartPlatform();
        for Route := 1 to 3 do
            CheckTrail(Report::"LT RptEv Rdlc", Route, 'SUB;SLC;HCL;SBL;GPN;GPT;MS;SP;FN;RDY;DL(in=false);');
        for Route := 4 to 6 do
            CheckTrail(Report::"LT RptEv Rdlc", Route, 'SUB;SLC;HCL;SBL;MS;RDY;');
        Call(Report::"LT RptEv Rdlc", 7);
        Assert.AreEqual('SUB;SLC;HCL;SBL;MS;', Log.Take(), RouteName(7));
        CheckTrail(Report::"LT RptEv Rdlc", 8, 'SUB;' + Meta() + 'RDY;');
    end;

    [Test]
    procedure PlatformEvents_Word_PerRoute()
    var
        Route: Integer;
    begin
        StartPlatform();
        for Route := 1 to 2 do
            CheckTrail(Report::"LT RptEv Word", Route, 'SUB;SLC;HCL;SBL;GPN;GPT;MS;SP;FN;' + Meta() + 'INT;INT;RDY;DL(in=false);');
        CheckTrail(Report::"LT RptEv Word", 3, 'SUB;SLC;HCL;SBL;GPN;GPT;MS;FN;' + Meta() + 'INT;INT;RDY;DL(in=false);');
        for Route := 4 to 5 do
            CheckTrail(Report::"LT RptEv Word", Route, 'SUB;SLC;HCL;SBL;MS;' + Meta() + 'INT;INT;RDY;');
        Call(Report::"LT RptEv Word", 6);
        Assert.AreEqual('SUB;SLC;HCL;SBL;MS;', Log.Take(), RouteName(6));
        CheckTrail(Report::"LT RptEv Word", 7, 'SUB;SLC;HCL;SBL;MS;' + Meta() + 'INT;INT;RDY;');
        CheckTrail(Report::"LT RptEv Word", 8, 'SUB;' + Meta() + 'RDY;');
    end;

    [Test]
    procedure PlatformEvents_Excel_PerRoute()
    var
        Route: Integer;
    begin
        StartPlatform();
        for Route := 1 to 3 do begin
            Assert.AreEqual(ExcelRunError(), Call(Report::"LT RptEv Excel", Route), RouteName(Route));
            Assert.AreEqual('SUB;SLC;HCL;SBL;GPN;GPT;MS;', Log.Take(), RouteName(Route));
        end;
        Assert.AreEqual(FormatNotSupported('Pdf'), Call(Report::"LT RptEv Excel", 4), RouteName(4));
        Assert.AreEqual('SUB;SLC;HCL;SBL;MS;', Log.Take(), RouteName(4));
        Assert.AreEqual(FormatNotSupported('Word'), Call(Report::"LT RptEv Excel", 5), RouteName(5));
        Assert.AreEqual('SUB;SLC;HCL;SBL;MS;', Log.Take(), RouteName(5));
        CheckTrail(Report::"LT RptEv Excel", 6, 'SUB;SLC;HCL;SBL;MS;RDY;');
        Assert.AreEqual(FormatNotSupported('Html'), Call(Report::"LT RptEv Excel", 7), RouteName(7));
        Assert.AreEqual('SUB;SLC;HCL;SBL;MS;', Log.Take(), RouteName(7));
        CheckTrail(Report::"LT RptEv Excel", 8, 'SUB;' + Meta() + 'RDY;');
    end;

    [Test]
    procedure PlatformEvents_ProcessingOnly_PerRoute()
    var
        Route: Integer;
    begin
        StartPlatform();
        for Route := 1 to 8 do begin
            Call(Report::"LT RptEv Processing", Route);
            Assert.AreEqual('SUB;', Log.Take(), RouteName(Route));
        end;
    end;

    local procedure StartForwards()
    begin
        Start();
        BindSubscription(ForwardSubs);
    end;

    local procedure StartPlatform()
    begin
        Start();
        BindSubscription(PlatformSubs);
    end;

    local procedure StartBoth()
    begin
        Start();
        BindSubscription(ForwardSubs);
        BindSubscription(PlatformSubs);
    end;

    // The tests share one instance of this codeunit: drop the bindings of an earlier test, so that
    // the trail holds the events of this test's subscribers only.
    local procedure Start()
    begin
        if UnbindSubscription(ForwardSubs) then;
        if UnbindSubscription(PlatformSubs) then;
        Log.Reset();
    end;

    // Returns the error text of the call, or '' when it succeeds. The trail holds this call only.
    local procedure Call(ReportNo: Integer; Route: Integer): Text
    begin
        Log.Take();
        Log.SetCall(ReportNo, Route);
        Commit();
        ClearLastError();
        if not Codeunit.Run(Codeunit::"LT RptEv Call") then
            exit(GetLastErrorText());
    end;

    local procedure CheckTrail(ReportNo: Integer; Route: Integer; Expected: Text)
    begin
        Assert.AreEqual('', Call(ReportNo, Route), RouteName(Route));
        Assert.AreEqual(Expected, Log.Take(), RouteName(Route));
    end;

    local procedure CheckPayloadError(ReportNo: Integer; Route: Integer)
    var
        ErrorText: Text;
    begin
        ErrorText := Call(ReportNo, Route);
        Assert.IsTrue(ErrorText.StartsWith('The provided payload for printer '), RouteName(Route) + ': ' + ErrorText);
        Assert.IsTrue(
            ErrorText.Contains('is not formatted correctly. Please update the payload and try again.'),
            RouteName(Route) + ': ' + ErrorText);
    end;

    // GetCompanyMetadata exists from BC 29.
    local procedure Meta(): Text
    begin
#if BC29PLUS
        exit('GCM;');
#else
        exit('');
#endif
    end;

    local procedure ExcelRunError(): Text
    begin
        exit('The current report operation is not supported for Excel Layout reports.');
    end;

    local procedure FormatNotSupported(Name: Text): Text
    begin
        exit(StrSubstNo('The %1 output format is not supported by the current report layout format.', Name));
    end;

    local procedure RouteName(Route: Integer): Text
    begin
        case Route of
            1:
                exit('Run');
            2:
                exit('RunModal');
            3:
                exit('Execute');
            4:
                exit('SaveAs Pdf');
            5:
                exit('SaveAs Word');
            6:
                exit('SaveAs Excel');
            7:
                exit('SaveAs Html');
            8:
                exit('SaveAs Xml');
        end;
    end;
}
