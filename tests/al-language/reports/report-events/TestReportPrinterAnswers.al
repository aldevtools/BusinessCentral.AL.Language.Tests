// What the report events carry and in which order they run when a subscriber answers them, when a
// Printer Selection row names a printer, and when a Tenant Report Layout Selection row selects a layout.
// The Base Application reports 1302, 1303, 1304 and 1306 have such a row in a new company.
// Values measured on BC 28.5.
//
// BC on Linux: these four reports fail with the picture of the demo company
// (System.Drawing.Image.RemovePropertyItem is missing). The test clears Company Information.Picture
// first; the rollback of the test codeunit restores it.
//
// Not measured: a subscriber in an app with a higher or lower id than the reports; a static subscriber
// of the test app (these are all manual); two manual subscribers bound in another order than their ids.
codeunit 59511 "Test Report Printer Answers"
{
    Subtype = Test;

    var
        Log: Codeunit "LT RptPick Log";
        Assert: Codeunit Assert;
        PlatformSubs: Codeunit "LT RptPick Platform Subs";
        ForwardSubs: Codeunit "LT RptPick Forward Subs";

    [Test]
    procedure NewCompany_BaseDocumentReportsHaveATenantLayoutRow()
    var
        PrinterSelection: Record "Printer Selection";
        LayoutSelection: Record "Report Layout Selection";
    begin
        AssertTenantRow(1302, 'StandardSalesProFormaInv.docx');
        AssertTenantRow(1303, 'StandardDraftSalesInvoiceBlue.docx');
        AssertTenantRow(1304, 'StandardSalesQuoteBlue.docx');
        AssertTenantRow(1306, 'StandardSalesInvoiceBlueSimple.docx');

        PrinterSelection.SetFilter("Report ID", '1302|1303|1304|1306');
        Assert.AreEqual(0, PrinterSelection.Count(), 'Printer Selection');
        LayoutSelection.SetFilter("Report ID", '1302|1303|1304|1306');
        Assert.AreEqual(0, LayoutSelection.Count(), 'Report Layout Selection');
    end;

    [Test]
    procedure Report1304_WithATenantLayoutRowRaisesEveryEvent()
    begin
        AllRoutes(1304, 'StandardSalesQuoteBlue.docx');
    end;

    [Test]
    procedure Report1302_WithATenantLayoutRowRaisesEveryEvent()
    begin
        AllRoutes(1302, 'StandardSalesProFormaInv.docx');
    end;

    [Test]
    procedure Report1303_WithATenantLayoutRowRaisesEveryEvent()
    begin
        AllRoutes(1303, 'StandardDraftSalesInvoiceBlue.docx');
    end;

    [Test]
    procedure Report1306_WithATenantLayoutRowRaisesEveryEvent()
    begin
        AllRoutes(1306, 'StandardSalesInvoiceBlueSimple.docx');
    end;

    // Without the row the same events run. The merge gets the layout of the report itself.
    [Test]
    procedure Report1304_WithoutTheTenantRowChangesOnlyTheLayout()
    var
        TenantSelection: Record "Tenant Report Layout Selection";
        TempKept: Record "Tenant Report Layout Selection" temporary;
    begin
        Start();
        TenantSelection.SetRange("Report ID", 1304);
        if TenantSelection.FindSet() then
            repeat
                TempKept := TenantSelection;
                TempKept.Insert();
            until TenantSelection.Next() = 0;
        TenantSelection.DeleteAll();

        Assert.AreEqual(
            Before(1304, 'Normal') + NoRow(1304) + Unnamed(1304, 'StandardSalesQuote.docx') + Word() + Ready() + Downloaded(),
            Run(1304, 1, ''), 'del 1304.norow');
        AddPrinter(1304);
        Assert.AreEqual(
            Before(1304, 'Normal') + Row(1304) + Named(1304, 'ROW PRINTER', 'StandardSalesQuote.docx') + Word() + Ready() +
            Printed('ROW PRINTER') + Downloaded(), Run(1304, 1, ''), 'del 1304.printer');
        Assert.AreEqual(
            Before(1304, 'RunModal') + Row(1304) + Named(1304, 'ROW PRINTER', 'StandardSalesQuote.docx') + Word() + Ready() +
            Printed('ROW PRINTER') + Downloaded(), Run(1304, 3, ''), 'del 1304.modal.printer');

        if TempKept.FindSet() then
            repeat
                TenantSelection := TempKept;
                TenantSelection.Insert();
            until TempKept.Next() = 0;
        Finish();
    end;

    // A row counts when its company is blank or the current one and its user is null or the current
    // one. A row of the user stands before a row for all users, a company row before a blank one.
    [Test]
    procedure TenantRow_SelectsTheLayoutOfTheRun()
    var
        Three: Integer;
    begin
        Start();
        Three := Report::"LT RptPick Three";

        Assert.AreEqual(WordRun(Three, 'W1'), Run(Three, 1, ''), 'norow');
        AddPrinter(Three);
        Assert.AreEqual(PrintedWordRun(Three, 'W1'), Run(Three, 1, ''), 'norow.printer');
        DeletePrinters();

        AssertLayout('W1,,', 'W1', 'W1');
        AssertLayout('W2,,', 'W2', 'W2');

        SelectTenantLayouts('W2,,');
        AddPrinter(Three);
        Assert.AreEqual(PrintedWordRun(Three, 'W2'), Run(Three, 1, ''), 'W2.printer');
        DeletePrinters();
        Assert.AreEqual(
            Before(Three, 'RunModal') + NoRow(Three) + Unnamed(Three, 'W2') + Word() + Ready() + Downloaded(),
            Run(Three, 3, ''), 'W2.modal');
        Assert.AreEqual(
            Before(Three, 'Execute') + NoRow(Three) + UnnamedExecute(Three, 'W2') + Word() + Ready() + Downloaded(),
            Run(Three, 4, ''), 'W2.exec');

        SelectTenantLayouts('R1,,');
        Assert.AreEqual(
            Before(Three, 'Normal') + NoRow(Three) + Unnamed(Three, 'R1') + Ready() + Downloaded(),
            Run(Three, 1, ''), 'R1');
        AddPrinter(Three);
        Assert.AreEqual(
            Before(Three, 'Normal') + Row(Three) + Named(Three, 'ROW PRINTER', 'R1') + Ready() + Printed('ROW PRINTER') +
            Downloaded(), Run(Three, 1, ''), 'R1.printer');
        DeletePrinters();

        AssertLayout('NOPE,,', 'W1', 'nolayout');
        AssertLayout('W2,C,', 'W2', 'W2.company');
        AssertLayout('W2,X,', 'W1', 'W2.otherco');
        AssertLayout('W2,,U', 'W2', 'W2.me');
        AssertLayout('W2,,X', 'W1', 'W2.otheruser');
        AssertLayout('W2,C,U', 'W2', 'W2.me.company');
        AssertLayout('R1,,;W2,,U', 'W2', 'blankR1+meW2');
        AssertLayout('R1,,;W2,C,', 'W2', 'blankR1+coW2');
        AssertLayout('R1,C,;W2,,U', 'W2', 'coR1+meW2');
        Finish();
    end;

    // The paper trays that a subscriber writes change no later event.
    [Test]
    procedure PaperTraysOfASubscriber_ChangeNoLaterEvent()
    begin
        Start();
        Trays(Report::"LT RptPrn Rdlc", 'Layout1', '');
        Trays(Report::"LT RptPrn Word", 'Layout1', Word());
        Finish();
    end;

    // The name after all GetPrinterName subscribers decides the order and OnDocumentPrintReady.
    [Test]
    procedure PrinterName_AfterAllSubscribersDecides()
    begin
        Start();
        Names(Report::"LT RptPrn Rdlc", 'Layout1', '');
        Names(Report::"LT RptPrn Word", 'Layout1', Word());
        Finish();
    end;

    // The subscribers of one event run by codeunit id, and each one gets the name the one before left.
    [Test]
    procedure PrinterNameSubscribers_RunByCodeunitId()
    var
        Low: Codeunit "LT RptPick Low";
        High: Codeunit "LT RptPick High";
        Late: Codeunit "LT RptPick Forward Late";
        Rdlc: Integer;
    begin
        Start();
        Rdlc := Report::"LT RptPrn Rdlc";

        BindSubscription(Low);
        BindSubscription(High);
        Assert.AreEqual(
            Before(Rdlc, 'Normal') + NoRow(Rdlc) + 'low() ' + Gpn(Rdlc, 'LOW') + 'high(LOW) ' + SetupFirst('Layout1') + Ready() +
            Printed('LOW') + Downloaded(), Run(Rdlc, 1, ''), 'low+high');
        UnbindSubscription(High);

        Assert.AreEqual(
            Before(Rdlc, 'Normal') + NoRow(Rdlc) + 'low() ' + Gpn(Rdlc, 'LOW') + SetupFirst('Layout1') + Ready() +
            Printed('PROBE PRINTER') + Downloaded(), Run(Rdlc, 1, 'name'), 'low.name');
        UnbindSubscription(Low);

        BindSubscription(High);
        Assert.AreEqual(
            Before(Rdlc, 'Normal') + NoRow(Rdlc) + Gpn(Rdlc, '') + 'high(PROBE PRINTER) ' + SetupFirst('Layout1') + Ready() +
            Printed('PROBE PRINTER') + Downloaded(), Run(Rdlc, 1, 'name'), 'high.name');
        UnbindSubscription(High);

        BindSubscription(Late);
        Assert.AreEqual(
            Before(Rdlc, 'Normal') + NoRow(Rdlc) + 'late.fPN(' + Format(Rdlc, 0, 9) + ',FWD PRINTER) ' +
            Gpn(Rdlc, 'FWD PRINTER') + SetupFirst('Layout1') + Ready() + Printed('FWD PRINTER') + Downloaded(),
            Run(Rdlc, 1, 'fname'), 'mf+fname');
        UnbindSubscription(Late);
        Finish();
    end;

    local procedure AssertTenantRow(ReportNo: Integer; LayoutName: Text)
    var
        TenantSelection: Record "Tenant Report Layout Selection";
        BaseApplicationId: Guid;
    begin
        Evaluate(BaseApplicationId, '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        TenantSelection.SetRange("Report ID", ReportNo);
        Assert.AreEqual(1, TenantSelection.Count(), StrSubstNo('rows of %1', Format(ReportNo, 0, 9)));
        TenantSelection.FindFirst();
        Assert.AreEqual(LayoutName, TenantSelection."Layout Name", 'Layout Name');
        Assert.AreEqual('', TenantSelection."Company Name", 'Company Name');
        Assert.IsTrue(IsNullGuid(TenantSelection."User ID"), 'User ID');
        Assert.AreEqual(BaseApplicationId, TenantSelection."App ID", 'App ID');
    end;

    // Run, RunModal and Execute, without and with a Printer Selection row.
    local procedure AllRoutes(ReportNo: Integer; Layout: Text)
    var
        Cell: Text;
    begin
        Start();
        Cell := Format(ReportNo, 0, 9);

        Assert.AreEqual(
            Before(ReportNo, 'Normal') + NoRow(ReportNo) + Unnamed(ReportNo, Layout) + Word() + Ready() + Downloaded(),
            Run(ReportNo, 1, ''), Cell + ' 1.norow');
        Assert.AreEqual(
            Before(ReportNo, 'RunModal') + NoRow(ReportNo) + Unnamed(ReportNo, Layout) + Word() + Ready() + Downloaded(),
            Run(ReportNo, 3, ''), Cell + ' 3.norow');
        Assert.AreEqual(
            Before(ReportNo, 'Execute') + NoRow(ReportNo) + UnnamedExecute(ReportNo, Layout) + Word() + Ready() + Downloaded(),
            Run(ReportNo, 4, ''), Cell + ' 4.norow');

        AddPrinter(ReportNo);
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + Row(ReportNo) + Named(ReportNo, 'ROW PRINTER', Layout) + Word() + Ready() +
            Printed('ROW PRINTER') + Downloaded(), Run(ReportNo, 1, ''), Cell + ' 1.printer');
        Assert.AreEqual(
            Before(ReportNo, 'RunModal') + Row(ReportNo) + Named(ReportNo, 'ROW PRINTER', Layout) + Word() + Ready() +
            Printed('ROW PRINTER') + Downloaded(), Run(ReportNo, 3, ''), Cell + ' 3.printer');
        Assert.AreEqual(
            Before(ReportNo, 'Execute') + Row(ReportNo) + Named(ReportNo, 'ROW PRINTER', Layout) + Word() + Ready() +
            Downloaded(), Run(ReportNo, 4, ''), Cell + ' 4.printer');
        Finish();
    end;

    local procedure AssertLayout(Rows: Text; Layout: Text; Cell: Text)
    var
        Three: Integer;
    begin
        Three := Report::"LT RptPick Three";
        SelectTenantLayouts(Rows);
        Assert.AreEqual(WordRun(Three, Layout), Run(Three, 1, ''), Cell);
    end;

    // Word: the tokens of the intermediate documents, or '' for an RDLC layout.
    local procedure Trays(ReportNo: Integer; Layout: Text; Merge: Text)
    var
        Forwarded: Text;
    begin
        DeletePrinters();
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + NoRow(ReportNo) + Unnamed(ReportNo, Layout) + Merge + Ready() + Downloaded(),
            Run(ReportNo, 1, 'tray'), 'tray.norow');

        AddPrinter(ReportNo);
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + Row(ReportNo) + Named(ReportNo, 'ROW PRINTER', Layout) + Merge + Ready() +
            Printed('ROW PRINTER') + Downloaded(), Run(ReportNo, 1, 'tray'), 'tray.row');
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + Row(ReportNo) + Named(ReportNo, 'ROW PRINTER', Layout) + Merge + Ready() +
            Printed('ROW PRINTER') + Downloaded(), Run(ReportNo, 1, 'traybad'), 'traybad.row');

        // The trays of the forwarded event arrive at the platform event.
        Forwarded := Gpn(ReportNo, 'ROW PRINTER') + 'fSP SP(0) fTR(0,0,0) GPT(6,7,8) MS(' + Layout + ') fFN FN ';
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + Row(ReportNo) + Forwarded + Merge + Ready() + Printed('ROW PRINTER') + Downloaded(),
            Run(ReportNo, 1, 'ftray'), 'ftray.row');
        Assert.AreEqual(
            Before(ReportNo, 'Execute') + Row(ReportNo) + Forwarded + Merge + Ready() + Downloaded(),
            Run(ReportNo, 4, 'tray,ftray'), 'tray+ftray.exec');
        DeletePrinters();
    end;

    local procedure Names(ReportNo: Integer; Layout: Text; Merge: Text)
    begin
        DeletePrinters();
        AddPrinter(ReportNo);
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + Row(ReportNo) + Gpn(ReportNo, 'ROW PRINTER') + SetupLast(Layout) + Merge + Ready() +
            Downloaded(), Run(ReportNo, 1, 'blank'), 'blank.row');
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + Row(ReportNo) + Gpn(ReportNo, '') + SetupLast(Layout) + Merge + Ready() + Downloaded(),
            Run(ReportNo, 1, 'fblank'), 'fblank.row');
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + Row(ReportNo) + Gpn(ReportNo, '') + SetupFirst(Layout) + Merge + Ready() +
            Printed('PROBE PRINTER') + Downloaded(), Run(ReportNo, 1, 'fblank,name'), 'fblank+name.row');
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + Row(ReportNo) + Gpn(ReportNo, 'FWD PRINTER') + SetupLast(Layout) + Merge + Ready() +
            Downloaded(), Run(ReportNo, 1, 'blank,fname'), 'blank+fname.row');

        DeletePrinters();
        Assert.AreEqual(
            Before(ReportNo, 'Normal') + NoRow(ReportNo) + Gpn(ReportNo, 'FWD PRINTER') + SetupFirst(Layout) + Merge + Ready() +
            Printed('FWD PRINTER') + Downloaded(), Run(ReportNo, 1, 'fname'), 'fname.norow');
    end;

    // The events before the printer name is read.
    local procedure Before(ReportNo: Integer; RunMode: Text): Text
    begin
        exit('SUB(' + Format(ReportNo, 0, 9) + ',' + RunMode + ') SLC(,None) HCL(None) SBL(None) ');
    end;

    // OnAfterGetPrinterName without and with a Printer Selection row.
    local procedure NoRow(ReportNo: Integer): Text
    begin
        exit('fPN(' + Format(ReportNo, 0, 9) + ',,ps=/0) ');
    end;

    local procedure Row(ReportNo: Integer): Text
    begin
        exit('fPN(' + Format(ReportNo, 0, 9) + ',ROW PRINTER,ps=ROW PRINTER/' + Format(ReportNo, 0, 9) + ') ');
    end;

    local procedure Gpn(ReportNo: Integer; PrinterName: Text): Text
    begin
        exit('GPN(' + Format(ReportNo, 0, 9) + ',' + PrinterName + ') ');
    end;

    // With a printer name SetupPrinters comes before GetPaperTrayForReport.
    local procedure SetupFirst(Layout: Text): Text
    begin
        exit('fSP SP(0) fTR(0,0,0) GPT(0,0,0) MS(' + Layout + ') fFN FN ');
    end;

    // Without a printer name it comes after the merge strategy.
    local procedure SetupLast(Layout: Text): Text
    begin
        exit('fTR(0,0,0) GPT(0,0,0) MS(' + Layout + ') fSP SP(0) fFN FN ');
    end;

    local procedure Named(ReportNo: Integer; PrinterName: Text; Layout: Text): Text
    begin
        exit(Gpn(ReportNo, PrinterName) + SetupFirst(Layout));
    end;

    local procedure Unnamed(ReportNo: Integer; Layout: Text): Text
    begin
        exit(Gpn(ReportNo, '') + SetupLast(Layout));
    end;

    // Execute without a printer name raises no SetupPrinters.
    local procedure UnnamedExecute(ReportNo: Integer; Layout: Text): Text
    begin
        exit(Gpn(ReportNo, '') + 'fTR(0,0,0) GPT(0,0,0) MS(' + Layout + ') fFN FN ');
    end;

    local procedure Word(): Text
    begin
        exit('INT INT ');
    end;

    local procedure Ready(): Text
    begin
        exit('RDY ');
    end;

    local procedure Printed(PrinterName: Text): Text
    begin
        exit('fPRDY PRDY(' + PrinterName + ') ');
    end;

    local procedure Downloaded(): Text
    begin
        exit('fDL DL ');
    end;

    // Report.Run of a Word layout without a printer, and with the Printer Selection row.
    local procedure WordRun(ReportNo: Integer; Layout: Text): Text
    begin
        exit(Before(ReportNo, 'Normal') + NoRow(ReportNo) + Unnamed(ReportNo, Layout) + Word() + Ready() + Downloaded());
    end;

    local procedure PrintedWordRun(ReportNo: Integer; Layout: Text): Text
    begin
        exit(Before(ReportNo, 'Normal') + Row(ReportNo) + Named(ReportNo, 'ROW PRINTER', Layout) + Word() + Ready() +
            Printed('ROW PRINTER') + Downloaded());
    end;

    // The tests share one instance of this codeunit, so the subscribers may be bound already.
    local procedure Start()
    var
        CompanyInformation: Record "Company Information";
    begin
        if BindSubscription(ForwardSubs) then;
        if BindSubscription(PlatformSubs) then;
        DeletePrinters();
        SelectTenantLayouts('');
        // See the head of this file.
        if CompanyInformation.Get() then begin
            Clear(CompanyInformation.Picture);
            CompanyInformation.Modify();
        end;
        Commit();
    end;

    local procedure Finish()
    begin
        DeletePrinters();
        SelectTenantLayouts('');
        Commit();
    end;

    // The trail of one run, with the error text at its end when the run fails.
    local procedure Run(ReportNo: Integer; Route: Integer; Flags: Text): Text
    var
        Trail: Text;
    begin
        Log.SetCall(ReportNo, Route, Flags);
        Commit();
        ClearLastError();
        if Codeunit.Run(Codeunit::"LT RptPick Call") then
            exit(Log.Take());
        Trail := Log.Take();
        exit(Trail + 'ERR=' + GetLastErrorText());
    end;

    local procedure AddPrinter(ReportNo: Integer)
    var
        PrinterSelection: Record "Printer Selection";
    begin
        PrinterSelection."User ID" := CopyStr(UserId(), 1, MaxStrLen(PrinterSelection."User ID"));
        PrinterSelection."Report ID" := ReportNo;
        PrinterSelection."Printer Name" := 'ROW PRINTER';
        PrinterSelection.Insert(false);
    end;

    local procedure DeletePrinters()
    var
        PrinterSelection: Record "Printer Selection";
    begin
        PrinterSelection.DeleteAll();
    end;

    // The tenant rows of "LT RptPick Three", as 'layout,company,user;...'. Company: blank, C the current
    // one, X another one. User: blank for all users, U the current one, X another one.
    local procedure SelectTenantLayouts(Rows: Text)
    var
        TenantSelection: Record "Tenant Report Layout Selection";
        Module: ModuleInfo;
        Spec: Text;
    begin
        TenantSelection.SetRange("Report ID", Report::"LT RptPick Three");
        TenantSelection.DeleteAll();
        if Rows = '' then
            exit;
        NavApp.GetCurrentModuleInfo(Module);
        foreach Spec in Rows.Split(';') do begin
            TenantSelection.Init();
            TenantSelection."Report ID" := Report::"LT RptPick Three";
            TenantSelection."Layout Name" := CopyStr(Spec.Split(',').Get(1), 1, MaxStrLen(TenantSelection."Layout Name"));
            TenantSelection."Company Name" := '';
            if Spec.Split(',').Get(2) = 'C' then
                TenantSelection."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(TenantSelection."Company Name"));
            if Spec.Split(',').Get(2) = 'X' then
                TenantSelection."Company Name" := 'OTHER CO';
            Clear(TenantSelection."User ID");
            if Spec.Split(',').Get(3) = 'U' then
                TenantSelection."User ID" := UserSecurityId();
            if Spec.Split(',').Get(3) = 'X' then
                TenantSelection."User ID" := CreateGuid();
            TenantSelection."App ID" := Module.Id();
            TenantSelection.Insert();
        end;
        Commit();
    end;
}
