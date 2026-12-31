// Which printer and layout rows a report run reads, as the events of ReportManagement and "Reporting
// Triggers" show it: Printer Selection, Report Layout Selection and Custom Report Layout.
// Values measured on BC 28.5.
// Not measured: rows of a second real user; a custom layout of another type than the report; an
// OnDocumentPrintReady subscriber that changes Success; a SetupPrinters subscriber that adds a printer;
// Report.Execute of a Word report with a layout row; the OK action of a layout report's request page.
codeunit 58897 "Test Report Printer Rows"
{
    Subtype = Test;

    var
        Log: Codeunit "LT RptPrn Log";
        Assert: Codeunit Assert;
        PlatformSubs: Codeunit "LT RptPrn Platform Subs";
        ForwardSubs: Codeunit "LT RptPrn Forward Subs";

    // The first existing row of (user,report), ('',report), (user,0), ('',0) names the printer.
    [Test]
    procedure PrinterRow_FirstOfFourRowsWins()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        AddPrinter(UserId(), ReportNo, 'P-A');
        AddPrinter('', ReportNo, 'P-B');
        Assert.AreEqual('', Run(ReportNo, 1), 'p05');
        Assert.AreEqual(Layouts() + 'fPN(P-A|me,r);' + Named() + Printed('P-A'), Log.Take(), 'p05');

        NewCell();
        AddPrinter('', ReportNo, 'P-B');
        AddPrinter(UserId(), 0, 'P-C');
        Assert.AreEqual('', Run(ReportNo, 1), 'p08');
        Assert.AreEqual(Layouts() + 'fPN(P-B|,r);' + Named() + Printed('P-B'), Log.Take(), 'p08');

        NewCell();
        AddPrinter(UserId(), 0, 'P-C');
        AddPrinter('', 0, 'P-D');
        Assert.AreEqual('', Run(ReportNo, 1), 'p10');
        Assert.AreEqual(Layouts() + 'fPN(P-C|me,0);' + Named() + Printed('P-C'), Log.Take(), 'p10');

        NewCell();
        AddPrinter('OTHERUSER', 0, 'P-V');
        Assert.AreEqual('', Run(ReportNo, 1), 'p14');
        Assert.AreEqual(Layouts() + 'fPN(|,0);' + Unnamed() + Output(), Log.Take(), 'p14');
        Finish();
    end;

    // The first existing row wins even when its printer name is blank.
    [Test]
    procedure PrinterRow_BlankNameIsNoPrinter()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        AddPrinter(UserId(), ReportNo, '');
        Assert.AreEqual('', Run(ReportNo, 1), 'p17');
        Assert.AreEqual(Layouts() + 'fPN(|me,r);' + Unnamed() + Output(), Log.Take(), 'p17');

        NewCell();
        AddPrinter(UserId(), ReportNo, '');
        AddPrinter('', ReportNo, 'P-B');
        Assert.AreEqual('', Run(ReportNo, 1), 'p19');
        Assert.AreEqual(Layouts() + 'fPN(|me,r);' + Unnamed() + Output(), Log.Take(), 'p19');
        Finish();
    end;

    // With a printer name, SetupPrinters comes before GetPaperTrayForReport. Run, RunModal and Print
    // raise OnDocumentPrintReady with that name. Execute does not.
    [Test]
    procedure PrinterName_PrintReadyPerRoute()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        AddPrinter(UserId(), ReportNo, 'P-A');
        Assert.AreEqual('', Run(ReportNo, 1), 'p01');
        Assert.AreEqual(Layouts() + 'fPN(P-A|me,r);' + Named() + Printed('P-A'), Log.Take(), 'p01');
        Assert.AreEqual('', Run(ReportNo, 2), 'rA2');
        Assert.AreEqual(Layouts() + 'fPN(P-A|me,r);' + Named() + Printed('P-A'), Log.Take(), 'rA2');
        Assert.AreEqual('', Run(ReportNo, 3), 'rA3');
        Assert.AreEqual(Layouts() + 'fPN(P-A|me,r);' + Named() + Output(), Log.Take(), 'rA3');
        Assert.AreEqual('', Run(ReportNo, 4), 'rA4');
        Assert.AreEqual(Layouts() + 'fPN(P-A|me,r);' + Named() + Printed('P-A'), Log.Take(), 'rA4');
        Finish();
    end;

    // A printer that does not exist is a printer name like any other.
    [Test]
    procedure PrinterName_NonexistentPrinterSucceeds()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        AddPrinter(UserId(), ReportNo, '\\nosuchserver\No Such Printer');
        Assert.AreEqual('', Run(ReportNo, 1), 'p22');
        Assert.AreEqual(
            Layouts() + 'fPN(\\nosuchserver\No Such Printer|me,r);' + Named() + Printed('\\nosuchserver\No Such Printer'),
            Log.Take(), 'p22');
        Finish();
    end;

    // On a request page the name is read, and SetupPrinters raised, before the handler runs. Preview
    // raises no OnDocumentPrintReady, Print does.
    [Test]
    [HandlerFunctions('PreviewPage')]
    procedure RequestPage_PreviewWithPrinterRow()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        AddPrinter(UserId(), ReportNo, 'P-A');
        Assert.AreEqual('', Run(ReportNo, 7), 'qr1A');
        Assert.AreEqual(
            Layouts() + 'fPN(P-A|me,r);GPN;fSP0;SP;RPH;fTR;GPT;MS;FN;' + Output(), Log.Take(), 'qr1A');
        Finish();
    end;

    [Test]
    [HandlerFunctions('PrintPage')]
    procedure RequestPage_PrintWithPrinterRow()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        AddPrinter(UserId(), ReportNo, 'P-A');
        Assert.AreEqual('', Run(ReportNo, 7), 'qr2A');
        Assert.AreEqual(
            Layouts() + 'fPN(P-A|me,r);GPN;fSP0;SP;RPH;fTR;GPT;MS;FN;' + Printed('P-A'), Log.Take(), 'qr2A');
        Finish();
    end;

    // The name is read once, after SelectedBuiltinLayoutType and before OnPreReport.
    [Test]
    procedure PrinterRow_InsertedDuringTheRun()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        Log.InsertRowAtSubstituteReport();
        Assert.AreEqual('', Run(ReportNo, 1), 'tR1w2');
        Assert.AreEqual(
            'SUB;ins;fSLC;SLC;HCL;SBL;fPN(P-A|me,r);' + Named() + Printed('P-A'), Log.Take(), 'tR1w2');

        NewCell();
        Log.InsertRowAtPreReport();
        Assert.AreEqual('', Run(ReportNo, 1), 'tR1w1');
        Assert.AreEqual(
            Layouts() + 'fPN(|,0);' + Unnamed() + 'PRE;ins;RDY;fDL;DL;POST;', Log.Take(), 'tR1w1');
        Finish();
    end;

    // SaveAs, a processing-only report and Print with a printer argument do not call GetPrinterName.
    [Test]
    procedure PrinterRow_NotReadBySaveAsProcessingOrPrinterArgument()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        AddPrinter(UserId(), ReportNo, 'P-A');
        Assert.AreEqual('', Run(ReportNo, 5), 'rA5');
        Assert.AreEqual(Layouts() + 'MS;PRE;RDY;POST;out;', Log.Take(), 'rA5');

        Assert.AreEqual('', Run(ReportNo, 9), 'rA9');
        Assert.AreEqual(
            Layouts() + 'fSP0;SP;fTR;GPT;MS;FN;' + Printed('ARG PRINTER'), Log.Take(), 'rA9');

        ReportNo := Report::"LT RptPrn Processing";
        NewCell();
        AddPrinter(UserId(), ReportNo, 'P-A');
        Assert.AreEqual('', Run(ReportNo, 1), 'oA1');
        Assert.AreEqual('SUB;PRE;POST;', Log.Take(), 'oA1');
        Finish();
    end;

    // A processing-only request page raises SetupPrinters, but not GetPrinterName.
    [Test]
    [HandlerFunctions('ProcessingPage')]
    procedure RequestPage_ProcessingOnlyRaisesSetupPrinters()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Processing";

        NewCell();
        AddPrinter(UserId(), ReportNo, 'P-A');
        Assert.AreEqual('', Run(ReportNo, 7), 'qo3A');
        Assert.AreEqual('SUB;RPH;fSP0;SP;PRE;POST;', Log.Take(), 'qo3A');
        Finish();
    end;

    // These layout rows change nothing: the report's own built-in type, a custom layout selection with
    // a blank code, a custom layout without a selection row, and a row of another company.
    [Test]
    procedure LayoutRow_SameAsNoRow()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        SelectLayout(ReportNo, CompanyName(), 0, '');
        Assert.AreEqual('', Run(ReportNo, 1), 'r1k1');
        Assert.AreEqual(Layouts() + 'fPN(|,0);' + Unnamed() + Output(), Log.Take(), 'r1k1');

        NewCell();
        SelectLayout(ReportNo, CompanyName(), 2, '');
        Assert.AreEqual('', Run(ReportNo, 1), 'r6k1');
        Assert.AreEqual(Layouts() + 'fPN(|,0);' + Unnamed() + Output(), Log.Take(), 'r6k1');

        NewCell();
        AddCustomLayout(ReportNo, false);
        Assert.AreEqual('', Run(ReportNo, 1), 'r7k1');
        Assert.AreEqual(Layouts() + 'fPN(|,0);' + Unnamed() + Output(), Log.Take(), 'r7k1');

        NewCell();
        SelectLayout(ReportNo, 'Other Company', 1, '');
        Assert.AreEqual('', Run(ReportNo, 1), 'r8k1');
        Assert.AreEqual(Layouts() + 'fPN(|,0);' + Unnamed() + Output(), Log.Take(), 'r8k1');
        Finish();
    end;

    // A built-in selection of another type than the report's is an error right after the layout events.
    [Test]
    procedure LayoutRow_BuiltInTypeTheReportDoesNotHave()
    var
        ReportNo: Integer;
    begin
        Start();

        ReportNo := Report::"LT RptPrn Rdlc";
        NewCell();
        SelectLayout(ReportNo, CompanyName(), 1, '');
        Assert.AreEqual(NoLayoutOfType(ReportNo, 'Word'), Run(ReportNo, 1), 'r2k1');
        Assert.AreEqual(Layouts(), Log.Take(), 'r2k1');

        ReportNo := Report::"LT RptPrn Word";
        NewCell();
        SelectLayout(ReportNo, CompanyName(), 3, '');
        Assert.AreEqual(NoLayoutOfType(ReportNo, 'Excel'), Run(ReportNo, 1), 'w9k1');
        Assert.AreEqual(Layouts(), Log.Take(), 'w9k1');
        Finish();
    end;

    // A custom layout selection with a code raises no HasCustomLayout or SelectedBuiltinLayoutType.
    // With a record, FetchReportLayoutByCode comes after OnPreReport.
    [Test]
    procedure CustomLayoutSelection_WithARecord()
    var
        ReportNo: Integer;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        AddCustomLayout(ReportNo, true);
        SelectLayout(ReportNo, CompanyName(), 2, 'PRR-C');
        Assert.AreEqual('', Run(ReportNo, 1), 'r4k1');
        Assert.AreEqual(
            'SUB;fSLC;SLC;fPN(|,0);' + Unnamed() + 'PRE;FETCH;RDY;fDL;DL;POST;', Log.Take(), 'r4k1');

        NewCell();
        AddCustomLayout(ReportNo, false);
        SelectLayout(ReportNo, CompanyName(), 2, 'PRR-C');
        Assert.AreEqual(
            StrSubstNo('The selected layout PRR-C for report %1 is empty. Please verify and fix your layout.', Format(ReportNo, 0, 9)),
            Run(ReportNo, 1), 'r3k1');
        Assert.AreEqual(
            'SUB;fSLC;SLC;fPN(|,0);' + Unnamed() + 'PRE;FETCH;', Log.Take(), 'r3k1');
        Finish();
    end;

    [Test]
    procedure CustomLayoutSelection_WithoutARecord()
    var
        ReportNo: Integer;
        ErrorText: Text;
    begin
        Start();
        ReportNo := Report::"LT RptPrn Rdlc";

        NewCell();
        SelectLayout(ReportNo, CompanyName(), 2, 'PRR-NONE');
        ErrorText := Run(ReportNo, 1);
        Assert.IsTrue(
            ErrorText.StartsWith(
                StrSubstNo('Report %1 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and ', Format(ReportNo, 0, 9))),
            'r5k1: ' + ErrorText);
        Assert.AreEqual('SUB;fSLC;SLC;fPN(|,0);GPN;fTR;GPT;', Log.Take(), 'r5k1');
        Finish();
    end;

    [RequestPageHandler]
    procedure PreviewPage(var RequestPage: TestRequestPage "LT RptPrn Rdlc")
    begin
        Log.Add('RPH');
        RequestPage.Preview().Invoke();
    end;

    [RequestPageHandler]
    procedure PrintPage(var RequestPage: TestRequestPage "LT RptPrn Rdlc")
    begin
        Log.Add('RPH');
        RequestPage.Print().Invoke();
    end;

    [RequestPageHandler]
    procedure ProcessingPage(var RequestPage: TestRequestPage "LT RptPrn Processing")
    begin
        Log.Add('RPH');
        RequestPage.OK().Invoke();
    end;

    // The tests share one instance of this codeunit, so the subscribers may be bound already.
    local procedure Start()
    begin
        if BindSubscription(ForwardSubs) then;
        if BindSubscription(PlatformSubs) then;
    end;

    local procedure NewCell()
    begin
        DeleteRows();
        Log.Reset();
    end;

    local procedure Finish()
    begin
        DeleteRows();
        Commit();
    end;

    // The rows of the reports of this file, and the printer rows for every report.
    local procedure DeleteRows()
    var
        PrinterSelection: Record "Printer Selection";
        LayoutSelection: Record "Report Layout Selection";
        CustomLayout: Record "Custom Report Layout";
        Reports: Text;
    begin
        Reports := StrSubstNo('%1|%2|%3',
            Format(Report::"LT RptPrn Rdlc", 0, 9), Format(Report::"LT RptPrn Word", 0, 9),
            Format(Report::"LT RptPrn Processing", 0, 9));
        PrinterSelection.SetFilter("Report ID", '0|' + Reports);
        PrinterSelection.DeleteAll();
        LayoutSelection.SetFilter("Report ID", Reports);
        LayoutSelection.DeleteAll();
        CustomLayout.SetFilter("Report ID", Reports);
        CustomLayout.DeleteAll();
    end;

    // Returns the error text of the run, or '' when it succeeds. The trail holds this run only.
    local procedure Run(ReportNo: Integer; Route: Integer): Text
    begin
        Log.Take();
        Log.SetCall(ReportNo, Route);
        Commit();
        ClearLastError();
        if not Codeunit.Run(Codeunit::"LT RptPrn Call") then
            exit(GetLastErrorText());
    end;

    local procedure AddPrinter(UserName: Text; ReportNo: Integer; PrinterName: Text)
    var
        PrinterSelection: Record "Printer Selection";
    begin
        PrinterSelection."User ID" := CopyStr(UserName, 1, MaxStrLen(PrinterSelection."User ID"));
        PrinterSelection."Report ID" := ReportNo;
        PrinterSelection."Printer Name" := CopyStr(PrinterName, 1, MaxStrLen(PrinterSelection."Printer Name"));
        PrinterSelection.Insert(false);
    end;

    // LayoutType is the ordinal of the Type field: 0 RDLC, 1 Word, 2 custom layout, 3 Excel.
    local procedure SelectLayout(ReportNo: Integer; Company: Text; LayoutType: Integer; LayoutCode: Code[20])
    var
        LayoutSelection: Record "Report Layout Selection";
    begin
        LayoutSelection."Report ID" := ReportNo;
        LayoutSelection."Company Name" := CopyStr(Company, 1, MaxStrLen(LayoutSelection."Company Name"));
        LayoutSelection.Type := LayoutType;
        LayoutSelection."Custom Report Layout Code" := LayoutCode;
        LayoutSelection.Insert(false);
    end;

    // An RDLC custom layout with code PRR-C, empty or filled with the report's own layout.
    local procedure AddCustomLayout(ReportNo: Integer; Filled: Boolean)
    var
        CustomLayout: Record "Custom Report Layout";
        LayoutOut: OutStream;
        LayoutIn: InStream;
    begin
        CustomLayout.Code := 'PRR-C';
        CustomLayout."Report ID" := ReportNo;
        CustomLayout.Type := CustomLayout.Type::RDLC;
        if Filled then begin
            Assert.IsTrue(Report.RdlcLayout(ReportNo, LayoutIn), 'RdlcLayout');
            CustomLayout.Layout.CreateOutStream(LayoutOut);
            CopyStream(LayoutOut, LayoutIn);
        end;
        CustomLayout.Insert(false);
    end;

    // fPN stands before these. The layout events of a run without a custom layout selection.
    local procedure Layouts(): Text
    begin
        exit('SUB;fSLC;SLC;HCL;SBL;');
    end;

    // After fPN, with a printer name.
    local procedure Named(): Text
    begin
        exit('GPN;fSP0;SP;fTR;GPT;MS;FN;');
    end;

    // After fPN, without a printer name.
    local procedure Unnamed(): Text
    begin
        exit('GPN;fTR;GPT;MS;fSP0;SP;FN;');
    end;

    // From OnPreReport on, without OnDocumentPrintReady.
    local procedure Output(): Text
    begin
        exit('PRE;RDY;fDL;DL;POST;');
    end;

    // From OnPreReport on, with OnDocumentPrintReady for this printer.
    local procedure Printed(PrinterName: Text): Text
    begin
        exit('PRE;RDY;fPRDY;PRDY pn=' + PrinterName + ';fDL;DL;POST;');
    end;

    local procedure NoLayoutOfType(ReportNo: Integer; LayoutType: Text): Text
    begin
        exit(StrSubstNo('Report %1 does not have a layout of type %2.', Format(ReportNo, 0, 9), LayoutType));
    end;
}
