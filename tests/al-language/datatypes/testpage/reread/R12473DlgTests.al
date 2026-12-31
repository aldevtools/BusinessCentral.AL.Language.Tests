// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473DlgObjects.al
// local object: the triggers, subscriber and page extension under test must be the fixture's own, and the test commits.
// Probe: al-runner pull request 12473: a value typed on a TestPage, then a save in which a dialog, Error or TestField
//   runs. Test name: dialog, handler, trigger of the save, then the step that saves. The assert message names the cell.
// Asserted string: 1 the first Invoke, p what the page shows, 2 a second Invoke, 3 Close; for Close: C the Close,
//   after what the page shows, C2 a second Close. Hooks run in brackets, then the stored value and trace row count.
//   'F' = the site raises, 'after' = the statement after it still ran. DMBE stands for the TestField error text.
// Where a declared request page handler cannot run during the save, the test runs the request page once after the
//   assertion, so that Business Central does not report the handler as not executed.
// Measured on BC 28.5.
// Not measured: dialogs in page triggers other than Message and TestField; a list page; Notification.Recall,
//   HyperLink, file upload and download, FilterPageBuilder, XMLport request page.
// Left out: a request page handler declared and not run, in a test that ends without any assertion. Business Central
//   fails that test itself ("The following UI handlers were not executed: RepRaise").
// BC versions: 27, 28, 29

codeunit 87963 "RD Dialog Save Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        D: Codeunit "RD Driver";

    local procedure Check(Cell: Text; Actual: Text; Expected: Text)
    begin
        Assert.AreEqual(
            Expected.Replace('DMBE ''zz''', 'Description must be equal to ''zz''  in RD Row: Line No.=10000'),
            Actual, 'cell ' + Cell);
    end;

    local procedure RunReportAfterRaise()
    var
        Params: Text;
    begin
        Commit();
        asserterror Params := Report.RunRequestPage(Report::"RD Rep");
    end;

    local procedure RunReportAfterOk()
    var
        Params: Text;
    begin
        Commit();
        Params := Report.RunRequestPage(Report::"RD Rep");
    end;

    // StrMenu in table OnModify
    [Test]
    procedure StrMenuNoHandlerOnModifySamePage()
    begin
        Check('SM_N_S', D.Card('SM', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!Unhandled UI: StrMenu one,two|p typed n=1 v=Unhandled UI: StrMenu one,two|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    procedure StrMenuNoHandlerOnModifyOtherPage()
    begin
        Check('SM_N_O', D.Card('SM', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!Unhandled UI: StrMenu one,two|p typed n=1 v=Unhandled UI: StrMenu one,two|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    procedure StrMenuNoHandlerOnModifyClose()
    begin
        Check('SM_N_C', D.Card('SM', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!Unhandled UI: StrMenu one,two|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    [HandlerFunctions('SMRaise')]
    procedure StrMenuHandlerRaisesOnModifySamePage()
    begin
        Check('SM_E_S', D.Card('SM', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!handler raised|p typed n=1 v=handler raised|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    [HandlerFunctions('SMRaise')]
    procedure StrMenuHandlerRaisesOnModifyOtherPage()
    begin
        Check('SM_E_O', D.Card('SM', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!handler raised|p typed n=1 v=handler raised|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    [HandlerFunctions('SMRaise')]
    procedure StrMenuHandlerRaisesOnModifyClose()
    begin
        Check('SM_E_C', D.Card('SM', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!handler raised|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    [HandlerFunctions('SMOk')]
    procedure StrMenuHandledOnModifySamePage()
    begin
        Check('SM_H_S', D.Card('SM', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F c2 after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    [HandlerFunctions('SMOk')]
    procedure StrMenuHandledOnModifyOtherPage()
    begin
        Check('SM_H_O', D.Card('SM', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F c2 after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    [HandlerFunctions('SMOk')]
    procedure StrMenuHandledOnModifyClose()
    begin
        Check('SM_H_C', D.Card('SM', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F c2 after SA(typed/t1) returned]a/t0!X|after[]a/t0!The TestPage is not open.|C2[]a/t0!The TestPage is not open.');
    end;

    [Test]
    procedure StrMenuNoHandlerOnModifyNoWriteSamePage()
    begin
        Check('SM_N_S_nowrite', D.Card('SM', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F]a/t0!Unhandled UI: StrMenu one,two|p typed n=1 v=Unhandled UI: StrMenu one,two|p[]a/t0|2[]a/t0|3[]a/t0');
    end;

    [Test]
    procedure StrMenuNoHandlerOnModifySamePageEndsNormally()
    begin
        D.Card('SM', 'S', 'T', true, true); // cell G_SM_N_S: passes
    end;

    [Test]
    procedure StrMenuNoHandlerOnModifyOtherPageEndsNormally()
    begin
        D.Card('SM', 'O', 'T', true, true); // cell G_SM_N_O: passes
    end;

    [Test]
    procedure StrMenuNoHandlerOnModifyDirectCloseRaises()
    begin
        asserterror D.Card('SM', 'C', 'T', true, true);
        Check('G_SM_N_C', GetLastErrorText(), 'Unhandled UI: StrMenu one,two');
    end;

    [Test]
    [HandlerFunctions('SMRaise')]
    procedure StrMenuHandlerRaisesOnModifySamePageEndsNormally()
    begin
        D.Card('SM', 'S', 'T', true, true); // cell G_SM_E_S: passes
    end;

    // Page.RunModal in table OnModify
    [Test]
    procedure RunModalNoHandlerOnModifySamePage()
    begin
        Check('PM_N_S', D.Card('PM', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!Unhandled UI: ModalPage 87960|p typed n=1 v=Unhandled UI: ModalPage 87960|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    procedure RunModalNoHandlerOnModifyOtherPage()
    begin
        Check('PM_N_O', D.Card('PM', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!Unhandled UI: ModalPage 87960|p typed n=1 v=Unhandled UI: ModalPage 87960|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    procedure RunModalNoHandlerOnModifyClose()
    begin
        Check('PM_N_C', D.Card('PM', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!Unhandled UI: ModalPage 87960|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    [HandlerFunctions('PMRaise')]
    procedure RunModalHandlerRaisesOnModifySamePage()
    begin
        Check('PM_E_S', D.Card('PM', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!handler raised|p typed n=1 v=handler raised|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    [HandlerFunctions('PMRaise')]
    procedure RunModalHandlerRaisesOnModifyOtherPage()
    begin
        Check('PM_E_O', D.Card('PM', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!handler raised|p typed n=1 v=handler raised|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    [HandlerFunctions('PMRaise')]
    procedure RunModalHandlerRaisesOnModifyClose()
    begin
        Check('PM_E_C', D.Card('PM', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!handler raised|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    [HandlerFunctions('PMOk')]
    procedure RunModalHandledOnModifySamePage()
    begin
        Check('PM_H_S', D.Card('PM', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F R OM(a/t1>typed) SA(typed/t1) after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    [HandlerFunctions('PMOk')]
    procedure RunModalHandledOnModifyOtherPage()
    begin
        Check('PM_H_O', D.Card('PM', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    [HandlerFunctions('PMOk')]
    procedure RunModalHandledOnModifyClose()
    begin
        Check('PM_H_C', D.Card('PM', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F after SA(typed/t1) returned]a/t0!X|after[]a/t0!The TestPage is not open.|C2[]a/t0!The TestPage is not open.');
    end;

    [Test]
    procedure RunModalNoHandlerOnModifyNoWriteSamePage()
    begin
        Check('PM_N_S_nowrite', D.Card('PM', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F]a/t0!Unhandled UI: ModalPage 87960|p typed n=1 v=Unhandled UI: ModalPage 87960|p[]a/t0|2[]a/t0|3[]a/t0');
    end;

    [Test]
    procedure RunModalResultUsedNoHandlerOnModifySamePage()
    begin
        Check('PMR_N_S', D.Card('PMR', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!Unhandled UI: ModalPage 87960|p typed n=1 v=Unhandled UI: ModalPage 87960|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    [HandlerFunctions('PMOk')]
    procedure RunModalResultUsedHandledOnModifySamePage()
    begin
        Check('PMR_H_S', D.Card('PMR', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F R OM(a/t1>typed) SA(typed/t1) notok after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    procedure RunModalResultUsedNoHandlerOnModifyNoWriteSamePage()
    begin
        Check('PMR_N_S_nowrite', D.Card('PMR', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F]a/t0!Unhandled UI: ModalPage 87960|p typed n=1 v=Unhandled UI: ModalPage 87960|p[]a/t0|2[]a/t0|3[]a/t0');
    end;

    [Test]
    [HandlerFunctions('PMOk')]
    procedure RunModalResultUsedHandledOnModifyNoWriteSamePage()
    begin
        Check('PMR_H_S_nowrite', D.Card('PMR', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F R OM(a/t0>typed) SA(typed/t0) notok after SA(typed/t0) A(typed/t0)]typed/t0|p typed n=0|p[]typed/t0|2[A(typed/t0)]typed/t0|3[]typed/t0');
    end;

    [Test]
    procedure RunModalNoHandlerOnModifySamePageEndsNormally()
    begin
        D.Card('PM', 'S', 'T', true, true); // cell G_PM_N_S: passes
    end;

    [Test]
    procedure RunModalNoHandlerOnModifyOtherPageEndsNormally()
    begin
        D.Card('PM', 'O', 'T', true, true); // cell G_PM_N_O: passes
    end;

    [Test]
    procedure RunModalNoHandlerOnModifyDirectCloseRaises()
    begin
        asserterror D.Card('PM', 'C', 'T', true, true);
        Check('G_PM_N_C', GetLastErrorText(), 'Unhandled UI: ModalPage 87960');
    end;

    [Test]
    [HandlerFunctions('PMRaise')]
    procedure RunModalHandlerRaisesOnModifySamePageEndsNormally()
    begin
        D.Card('PM', 'S', 'T', true, true); // cell G_PM_E_S: passes
    end;

    [Test]
    procedure RunModalResultUsedNoHandlerOnModifySamePageEndsNormally()
    begin
        D.Card('PMR', 'S', 'T', true, true); // cell G_PMR_N_S: passes
    end;

    // Report.RunRequestPage and Report.RunModal in table OnModify
    [Test]
    procedure RunRequestPageNoHandlerOnModifySamePage()
    begin
        Check('RR_N_S', D.Card('RR', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    procedure RunRequestPageNoHandlerOnModifyOtherPage()
    begin
        Check('RR_N_O', D.Card('RR', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    procedure RunRequestPageNoHandlerOnModifyClose()
    begin
        Check('RR_N_C', D.Card('RR', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!An error occurred and the transaction is stopped. Contact yo|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    [HandlerFunctions('RepRaise')]
    procedure RunRequestPageHandlerRaisesOnModifySamePage()
    begin
        Check('RR_E_S', D.Card('RR', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[]a/t1|3[]a/t1');
        RunReportAfterRaise();
    end;

    [Test]
    [HandlerFunctions('RepRaise')]
    procedure RunRequestPageHandlerRaisesOnModifyOtherPage()
    begin
        Check('RR_E_O', D.Card('RR', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
        RunReportAfterRaise();
    end;

    [Test]
    [HandlerFunctions('RepRaise')]
    procedure RunRequestPageHandlerRaisesOnModifyClose()
    begin
        Check('RR_E_C', D.Card('RR', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!An error occurred and the transaction is stopped. Contact yo|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
        RunReportAfterRaise();
    end;

    [Test]
    [HandlerFunctions('RepOk')]
    procedure RunRequestPageHandledOnModifySamePage()
    begin
        Check('RR_H_S', D.Card('RR', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[]a/t1|3[]a/t1');
        RunReportAfterOk();
    end;

    [Test]
    [HandlerFunctions('RepOk')]
    procedure RunRequestPageHandledOnModifyOtherPage()
    begin
        Check('RR_H_O', D.Card('RR', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
        RunReportAfterOk();
    end;

    [Test]
    [HandlerFunctions('RepOk')]
    procedure RunRequestPageHandledOnModifyClose()
    begin
        Check('RR_H_C', D.Card('RR', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!An error occurred and the transaction is stopped. Contact yo|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
        RunReportAfterOk();
    end;

    [Test]
    procedure ReportRunModalNoHandlerOnModifySamePage()
    begin
        Check('RM_N_S', D.Card('RM', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    procedure ReportRunModalNoHandlerOnModifyOtherPage()
    begin
        Check('RM_N_O', D.Card('RM', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    procedure ReportRunModalNoHandlerOnModifyClose()
    begin
        Check('RM_N_C', D.Card('RM', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!An error occurred and the transaction is stopped. Contact yo|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    [HandlerFunctions('RepRaise')]
    procedure ReportRunModalHandlerRaisesOnModifySamePage()
    begin
        Check('RM_E_S', D.Card('RM', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[]a/t1|3[]a/t1');
        RunReportAfterRaise();
    end;

    [Test]
    [HandlerFunctions('RepOk')]
    procedure ReportRunModalHandledOnModifySamePage()
    begin
        Check('RM_H_S', D.Card('RM', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!An error occurred and the transaction is stopped. Contact yo|p typed n=1 v=An error occurred and the transaction is stopped. Contact yo|p[]a/t1|2[]a/t1|3[]a/t1');
        RunReportAfterOk();
    end;

    [Test]
    procedure RunRequestPageNoHandlerOnModifyNoWriteSamePage()
    begin
        Check('RR_N_S_nowrite', D.Card('RR', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F]a/t0!Unhandled UI: RequestPage 87960|p typed n=1 v=Unhandled UI: RequestPage 87960|p[]a/t0|2[]a/t0|3[]a/t0');
    end;

    [Test]
    procedure ReportRunModalNoHandlerOnModifyNoWriteSamePage()
    begin
        Check('RM_N_S_nowrite', D.Card('RM', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F]a/t0!Unhandled UI: RequestPage 87960|p typed n=1 v=Unhandled UI: RequestPage 87960|p[]a/t0|2[]a/t0|3[]a/t0');
    end;

    [Test]
    [HandlerFunctions('RepOk')]
    procedure ReportRunModalHandledOnModifyNoWriteSamePage()
    begin
        Check('RM_H_S_nowrite', D.Card('RM', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F R OM(a/t0>typed) SA(typed/t0) PRE after SA(typed/t0) A(typed/t0)]typed/t0|p typed n=0|p[]typed/t0|2[A(typed/t0)]typed/t0|3[]typed/t0');
    end;

    [Test]
    [HandlerFunctions('RepRaise')]
    procedure RunRequestPageHandlerRaisesOnModifyNoWriteSamePage()
    begin
        Check('RR_E_S_nowrite', D.Card('RR', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F]a/t0!handler raised|p typed n=1 v=handler raised|p[]a/t0|2[]a/t0|3[]a/t0');
    end;

    [Test]
    [HandlerFunctions('RepOk')]
    procedure RunRequestPageHandledOnModifyNoWriteSamePage()
    begin
        Check('RR_H_S_nowrite', D.Card('RR', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F R OM(a/t0>typed) SA(typed/t0) params after SA(typed/t0) A(typed/t0)]typed/t0|p typed n=0|p[]typed/t0|2[A(typed/t0)]typed/t0|3[]typed/t0');
    end;

    [Test]
    [HandlerFunctions('RepRaise')]
    procedure ReportRunModalHandlerRaisesOnModifyNoWriteSamePage()
    begin
        Check('RM_E_S_nowrite', D.Card('RM', 'S', 'T', false, false), '|1[R OM(a/t0>typed) F]a/t0!handler raised|p typed n=1 v=handler raised|p[]a/t0|2[]a/t0|3[]a/t0');
    end;

    [Test]
    procedure RunRequestPageNoHandlerOnModifyNoWriteOtherPage()
    begin
        Check('RR_N_O_nowrite', D.Card('RR', 'O', 'T', false, false), '|1[R OM(a/t0>typed) F A(a/t0)]a/t0!Unhandled UI: RequestPage 87960|p typed n=1 v=Unhandled UI: RequestPage 87960|p[]a/t0|2[A(a/t0)]a/t0|3[]a/t0');
    end;

    [Test]
    procedure RunRequestPageNoHandlerOnModifyNoWriteClose()
    begin
        Check('RR_N_C_nowrite', D.Card('RR', 'C', 'T', false, false), '|C[R OM(a/t0>typed) F]a/t0!Unhandled UI: RequestPage 87960|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    procedure RunRequestPageNoHandlerOnModifySamePageEndsNormally()
    begin
        D.Card('RR', 'S', 'T', true, true); // cell G_RR_N_S: passes
    end;

    [Test]
    procedure RunRequestPageNoHandlerOnModifyOtherPageEndsNormally()
    begin
        D.Card('RR', 'O', 'T', true, true); // cell G_RR_N_O: passes
    end;

    [Test]
    procedure RunRequestPageNoHandlerOnModifyDirectCloseRaises()
    begin
        asserterror D.Card('RR', 'C', 'T', true, true);
        Check('G_RR_N_C', GetLastErrorText(), 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
    end;

    [Test]
    procedure ReportRunModalNoHandlerOnModifySamePageEndsNormally()
    begin
        D.Card('RM', 'S', 'T', true, true); // cell G_RM_N_S: passes
    end;

    [Test]
    procedure RunRequestPageNoHandlerOnModifyNoWriteEndsNormally()
    begin
        D.Card('RR', 'S', 'T', false, true); // cell G_RR_N_S_nowrite: passes
    end;

    [Test]
    [HandlerFunctions('RepRaise')]
    procedure RunRequestPageHandlerRaisesOnModifyNoWriteEndsNormally()
    begin
        D.Card('RR', 'S', 'T', false, true); // cell G_RR_E_S_nowrite: passes
    end;

    // Notification.Send and Dialog.Open in table OnModify
    [Test]
    procedure NotificationNoHandlerOnModifySamePage()
    begin
        Check('NS_N_S', D.Card('NS', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    procedure NotificationNoHandlerOnModifyOtherPage()
    begin
        Check('NS_N_O', D.Card('NS', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    procedure NotificationNoHandlerOnModifyClose()
    begin
        Check('NS_N_C', D.Card('NS', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F after SA(typed/t1) returned]a/t0!X|after[]a/t0!The TestPage is not open.|C2[]a/t0!The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('NoteRaise')]
    procedure NotificationHandlerRaisesOnModifySamePage()
    begin
        Check('NS_E_S', D.Card('NS', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!handler raised|p typed n=1 v=handler raised|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    [HandlerFunctions('NoteRaise')]
    procedure NotificationHandlerRaisesOnModifyOtherPage()
    begin
        Check('NS_E_O', D.Card('NS', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!handler raised|p typed n=1 v=handler raised|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    [HandlerFunctions('NoteRaise')]
    procedure NotificationHandlerRaisesOnModifyClose()
    begin
        Check('NS_E_C', D.Card('NS', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!handler raised|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    [HandlerFunctions('NoteOk')]
    procedure NotificationHandledOnModifySamePage()
    begin
        Check('NS_H_S', D.Card('NS', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    [HandlerFunctions('NoteOk')]
    procedure NotificationHandledOnModifyOtherPage()
    begin
        Check('NS_H_O', D.Card('NS', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    [HandlerFunctions('NoteOk')]
    procedure NotificationHandledOnModifyClose()
    begin
        Check('NS_H_C', D.Card('NS', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F after SA(typed/t1) returned]a/t0!X|after[]a/t0!The TestPage is not open.|C2[]a/t0!The TestPage is not open.');
    end;

    [Test]
    procedure DialogWindowOnModifySamePage()
    begin
        Check('DG_N_S', D.Card('DG', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    procedure DialogWindowOnModifyOtherPage()
    begin
        Check('DG_N_O', D.Card('DG', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F after SA(typed/t1) A(typed/t1)]typed/t1|p typed n=0|p[]typed/t1|2[A(typed/t1)]typed/t1|3[]typed/t1');
    end;

    [Test]
    procedure DialogWindowOnModifyClose()
    begin
        Check('DG_N_C', D.Card('DG', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F after SA(typed/t1) returned]a/t0!X|after[]a/t0!The TestPage is not open.|C2[]a/t0!The TestPage is not open.');
    end;

    [Test]
    procedure NotificationNoHandlerOnModifySamePageEndsNormally()
    begin
        D.Card('NS', 'S', 'T', true, true); // cell G_NS_N_S: passes
    end;

    [Test]
    [HandlerFunctions('NoteRaise')]
    procedure NotificationHandlerRaisesOnModifySamePageEndsNormally()
    begin
        D.Card('NS', 'S', 'T', true, true); // cell G_NS_E_S: passes
    end;

    [Test]
    procedure DialogWindowOnModifySamePageEndsNormally()
    begin
        D.Card('DG', 'S', 'T', true, true); // cell G_DG_N_S: passes
    end;

    // Message in a page extension trigger, Message and TestField on a Document page, Message in the action
    [Test]
    procedure MessageNoHandlerPageExtTriggerSamePage()
    begin
        Check('X_S', D.Card('MSG', 'S', 'E', true, false), '|1[R F]a/t1!Unhandled UI: Message hello|p typed n=1 v=Unhandled UI: Message hello|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    procedure MessageNoHandlerPageExtTriggerOtherPage()
    begin
        Check('X_O', D.Card('MSG', 'O', 'E', true, false), '|1[R F A(a/t1)]a/t1!Unhandled UI: Message hello|p typed n=1 v=Unhandled UI: Message hello|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    procedure MessageNoHandlerPageExtTriggerClose()
    begin
        Check('X_C', D.Card('MSG', 'C', 'E', true, false), '|C[R F]a/t0!Unhandled UI: Message hello|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    procedure MessageNoHandlerDocumentOnModifySamePage()
    begin
        Check('DM_S', D.Doc('MSG', 'S', 'T', false), '|1[R OM(a/t0>typed) F]a/t1!Unhandled UI: Message hello|p typed n=1 v=Unhandled UI: Message hello|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    procedure MessageNoHandlerDocumentOnModifyOtherPage()
    begin
        Check('DM_O', D.Doc('MSG', 'O', 'T', false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!Unhandled UI: Message hello|p typed n=1 v=Unhandled UI: Message hello|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    procedure MessageNoHandlerDocumentOnModifyClose()
    begin
        Check('DM_C', D.Doc('MSG', 'C', 'T', false), '|C[R OM(a/t0>typed) F]a/t0!Unhandled UI: Message hello|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    procedure TestFieldDocumentOnModifySamePage()
    begin
        Check('DT_S', D.Doc('TF', 'S', 'T', false), '|1[R OM(a/t0>typed) F]a/t1!DMBE ''zz''|p typed n=1 v=DMBE ''zz''|p[]a/t1|2[]a/t1|3[R OM(a/t1>typed) SA(typed/t1)]typed/t1');
    end;

    [Test]
    procedure TestFieldDocumentOnModifyOtherPage()
    begin
        Check('DT_O', D.Doc('TF', 'O', 'T', false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!DMBE ''zz''|p typed n=1 v=DMBE ''zz''|p[]a/t1|2[A(a/t1)]a/t1|3[R OM(a/t1>typed) SA(typed/t1)]typed/t1');
    end;

    [Test]
    procedure TestFieldDocumentOnModifyClose()
    begin
        Check('DT_C', D.Doc('TF', 'C', 'T', false), '|C[R OM(a/t0>typed) F]a/t0!DMBE ''zz''|after[]a/t0!open typed n=1|C2[R OM(a/t0>typed) SA(typed/t0) returned]a/t0!X');
    end;

    [Test]
    procedure TestFieldDocumentPageTriggerSamePage()
    begin
        Check('DP_S', D.Doc('TF', 'S', 'P', false), '|1[R F]a/t1!DMBE ''zz''|p typed n=1 v=DMBE ''zz''|p[]a/t1|2[]a/t1|3[R OM(a/t1>typed) SA(typed/t1)]typed/t1');
    end;

    [Test]
    procedure MessageNoHandlerInActionWithoutEditRaises()
    begin
        asserterror D.Card('MSG', 'D', 'A', false, false);
        Check('AM_D and G_AM_D', GetLastErrorText(), 'Unhandled UI: Message hello');
    end;

    [Test]
    procedure MessageNoHandlerInActionAfterEditSamePageRaises()
    begin
        asserterror D.Card('MSG', 'S', 'A', false, false);
        Check('AM_S and G_AM_S', GetLastErrorText(), 'Unhandled UI: Message hello');
    end;

    [Test]
    procedure MessageNoHandlerInActionAfterEditOtherPageRaises()
    begin
        asserterror D.Card('MSG', 'O', 'A', false, false);
        Check('AM_O', GetLastErrorText(), 'Unhandled UI: Message hello');
    end;

    [Test]
    procedure MessageNoHandlerPageExtTriggerSamePageEndsNormally()
    begin
        D.Card('MSG', 'S', 'E', true, true); // cell G_X_S: passes
    end;

    [Test]
    procedure MessageNoHandlerPageExtTriggerOtherPageEndsNormally()
    begin
        D.Card('MSG', 'O', 'E', true, true); // cell G_X_O: passes
    end;

    [Test]
    procedure MessageNoHandlerDocumentOnModifySamePageEndsNormally()
    begin
        D.Doc('MSG', 'S', 'T', true); // cell G_DM_S: passes
    end;

    [Test]
    procedure MessageNoHandlerDocumentOnModifyOtherPageEndsNormally()
    begin
        D.Doc('MSG', 'O', 'T', true); // cell G_DM_O: passes
    end;

    [Test]
    procedure TestFieldDocumentOnModifySamePageEndsNormally()
    begin
        D.Doc('TF', 'S', 'T', true); // cell G_DT_S: passes
    end;

    [Test]
    procedure TestFieldDocumentOnModifyOtherPageEndsNormally()
    begin
        D.Doc('TF', 'O', 'T', true); // cell G_DT_O: passes
    end;

    [Test]
    procedure TestFieldDocumentOnModifyDirectCloseRaises()
    begin
        asserterror D.Doc('TF', 'C', 'T', true);
        Check('G_DT_C', GetLastErrorText(), 'DMBE ''zz''. Current value is ''typed''.');
    end;

    // TestField, Error and Message in an OnAfterModify subscriber and in table OnModify
    [Test]
    procedure TestFieldSubscriberSamePage()
    begin
        Check('TFS_S', D.Card('TF', 'S', 'S', true, false), '|1[R OM(a/t0>typed) SA(typed/t0) F]typed/t1!DMBE ''zz''|p typed n=1 v=DMBE ''zz''|p[]typed/t1|2[]typed/t1|3[R OM(typed/t1>typed) SA(typed/t1)]typed/t1');
    end;

    [Test]
    procedure TestFieldSubscriberOtherPage()
    begin
        Check('TFS_O', D.Card('TF', 'O', 'S', true, false), '|1[R OM(a/t0>typed) SA(typed/t0) F A(typed/t1)]typed/t1!DMBE ''zz''|p typed n=1 v=DMBE ''zz''|p[]typed/t1|2[A(typed/t1)]typed/t1|3[R OM(typed/t1>typed) SA(typed/t1)]typed/t1');
    end;

    [Test]
    procedure TestFieldSubscriberClose()
    begin
        Check('TFS_C', D.Card('TF', 'C', 'S', true, false), '|C[R OM(a/t0>typed) SA(typed/t0) F]a/t0!DMBE ''zz''|after[]a/t0!open typed n=1|C2[R OM(a/t0>typed) SA(a/t0) returned]a/t0!X');
    end;

    [Test]
    procedure TestFieldSubscriberNoWriteSamePage()
    begin
        Check('TFS_S_nowrite', D.Card('TF', 'S', 'S', false, false), '|1[R OM(a/t0>typed) SA(typed/t0) F]typed/t0!DMBE ''zz''|p typed n=1 v=DMBE ''zz''|p[]typed/t0|2[]typed/t0|3[R OM(typed/t0>typed) SA(typed/t0)]typed/t0');
    end;

    [Test]
    procedure TestFieldOnModifySamePage()
    begin
        Check('TFT_S', D.Card('TF', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!DMBE ''zz''|p typed n=1 v=DMBE ''zz''|p[]a/t1|2[]a/t1|3[R OM(a/t1>typed) SA(typed/t1)]typed/t1');
    end;

    [Test]
    procedure TestFieldOnModifyClose()
    begin
        Check('TFT_C', D.Card('TF', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!DMBE ''zz''|after[]a/t0!open typed n=1|C2[R OM(a/t0>typed) SA(typed/t0) returned]a/t0!X');
    end;

    [Test]
    procedure ErrorSubscriberSamePage()
    begin
        Check('ERS_S', D.Card('ERR', 'S', 'S', true, false), '|1[R OM(a/t0>typed) SA(typed/t0) F]typed/t1!plain|p typed n=1 v=plain|p[]typed/t1|2[]typed/t1|3[]typed/t1');
    end;

    [Test]
    procedure ErrorSubscriberClose()
    begin
        Check('ERS_C', D.Card('ERR', 'C', 'S', true, false), '|C[R OM(a/t0>typed) SA(typed/t0) F]a/t0!plain|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [Test]
    procedure MessageNoHandlerSubscriberSamePage()
    begin
        Check('MSS_S', D.Card('MSG', 'S', 'S', true, false), '|1[R OM(a/t0>typed) SA(typed/t0) F]typed/t1!Unhandled UI: Message hello|p typed n=1 v=Unhandled UI: Message hello|p[]typed/t1|2[]typed/t1|3[]typed/t1');
    end;

    [Test]
    procedure TestFieldSubscriberSamePageEndsNormally()
    begin
        D.Card('TF', 'S', 'S', true, true); // cell G_TFS_S: passes
    end;

    [Test]
    procedure TestFieldSubscriberDirectCloseRaises()
    begin
        asserterror D.Card('TF', 'C', 'S', true, true);
        Check('G_TFS_C', GetLastErrorText(), 'DMBE ''zz''. Current value is ''typed''.');
    end;

    [Test]
    procedure TestFieldOnModifyDirectCloseRaises()
    begin
        asserterror D.Card('TF', 'C', 'T', true, true);
        Check('G_TFT_C', GetLastErrorText(), 'DMBE ''zz''. Current value is ''typed''.');
    end;

    [Test]
    procedure ErrorOnModifySamePage()
    begin
        Check('ERT_S', D.Card('ERR', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!plain|p typed n=1 v=plain|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    procedure ErrorOnModifyOtherPage()
    begin
        Check('ERT_O', D.Card('ERR', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!plain|p typed n=1 v=plain|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    procedure MessageNoHandlerOnModifySamePage()
    begin
        Check('MST_S', D.Card('MSG', 'S', 'T', true, false), '|1[R OM(a/t0>typed) F]a/t1!Unhandled UI: Message hello|p typed n=1 v=Unhandled UI: Message hello|p[]a/t1|2[]a/t1|3[]a/t1');
    end;

    [Test]
    procedure MessageNoHandlerOnModifyOtherPage()
    begin
        Check('MST_O', D.Card('MSG', 'O', 'T', true, false), '|1[R OM(a/t0>typed) F A(a/t1)]a/t1!Unhandled UI: Message hello|p typed n=1 v=Unhandled UI: Message hello|p[]a/t1|2[A(a/t1)]a/t1|3[]a/t1');
    end;

    [Test]
    procedure MessageNoHandlerOnModifyClose()
    begin
        Check('MST_C', D.Card('MSG', 'C', 'T', true, false), '|C[R OM(a/t0>typed) F]a/t0!Unhandled UI: Message hello|after[]a/t0!open typed n=1|C2[returned]a/t0!X');
    end;

    [StrMenuHandler]
    procedure SMRaise(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Error('handler raised');
    end;

    [StrMenuHandler]
    procedure SMOk(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Choice := 2;
    end;

    [ModalPageHandler]
    procedure PMRaise(var M: TestPage "RD Modal")
    begin
        Error('handler raised');
    end;

    [ModalPageHandler]
    procedure PMOk(var M: TestPage "RD Modal")
    begin
        M.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure RepRaise(var R: TestRequestPage "RD Rep")
    begin
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure RepOk(var R: TestRequestPage "RD Rep")
    begin
        R.OK().Invoke();
    end;

    [SendNotificationHandler]
    procedure NoteRaise(var N: Notification): Boolean
    begin
        Error('handler raised');
    end;

    [SendNotificationHandler]
    procedure NoteOk(var N: Notification): Boolean
    begin
        exit(true);
    end;
}
