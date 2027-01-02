// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-preview-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope (Cloud-compatible)
// Fixtures used: W3 Row (67698); the reports of ReportPreviewPrintShapes.al
// Claim: after the Preview or Print action of its request page a report with a Word layout raises ReportResultEmpty when no row of a
// data item that has a column, or holds an item that has one, is left, and OnPostReport does not run. The CloseAction the page gets is
// Preview (12) or Print (11) wherever it is handed on: copies, parameters, lists, a Variant, a FieldRef.
// Each test notes the triggers in order with CurrReport.Preview. Codeunit 89687 "RPT ReqPreview Tests" measures the page and the call.

codeunit 89913 "RPT ReqShape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RPT ReqShape Log";
        Act: Text;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_Parameter_RunsReport()
    begin
        Initialize('Preview', 'parameter');
        Report.Run(Report::"RPT ReqShape Main");
        Check('by var Preview Yes;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_Parameter_RunsReport()
    begin
        Initialize('Print', 'parameter');
        Report.Run(Report::"RPT ReqShape Main");
        Check('by var Print Yes;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_FunctionResult_RunsReport()
    begin
        Initialize('Preview', 'result');
        Report.Run(Report::"RPT ReqShape Main");
        Check('result Preview;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_FunctionResult_RunsReport()
    begin
        Initialize('Print', 'result');
        Report.Run(Report::"RPT ReqShape Main");
        Check('result Print;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_ArrayElement_RunsReport()
    begin
        Initialize('Preview', 'array');
        Report.Run(Report::"RPT ReqShape Main");
        Check('array None Preview;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_ArrayElement_RunsReport()
    begin
        Initialize('Print', 'array');
        Report.Run(Report::"RPT ReqShape Main");
        Check('array None Print;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_ListElement_RunsReport()
    begin
        Initialize('Preview', 'list');
        Report.Run(Report::"RPT ReqShape Main");
        Check('list Preview Yes No;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_ListElement_RunsReport()
    begin
        Initialize('Print', 'list');
        Report.Run(Report::"RPT ReqShape Main");
        Check('list Print Yes No;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_Variant_RunsReport()
    begin
        Initialize('Preview', 'variant');
        Report.Run(Report::"RPT ReqShape Main");
        Check('variant Yes No Preview;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_Variant_RunsReport()
    begin
        Initialize('Print', 'variant');
        Report.Run(Report::"RPT ReqShape Main");
        Check('variant Yes No Print;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_ClearedAndOverwritten_RunsReport()
    begin
        Initialize('Preview', 'cleared');
        Report.Run(Report::"RPT ReqShape Main");
        Check('cleared None;overwritten No;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_ClearedAndOverwritten_RunsReport()
    begin
        Initialize('Print', 'cleared');
        Report.Run(Report::"RPT ReqShape Main");
        Check('cleared None;overwritten No;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('SkipHandler')]
    procedure Preview_SkipInARow_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Skip");
        Check('query Preview;pre=Yes;Row 1=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('SkipHandler')]
    procedure Print_SkipInARow_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Skip");
        Check('query Print;pre=No;Row 1=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('BreakHandler')]
    procedure Preview_BreakInARow_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Break");
        Check('query Preview;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('BreakHandler')]
    procedure Print_BreakInARow_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Break");
        Check('query Print;pre=No;Row 1=No;column c=No;Row 2=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('QuitHandler')]
    procedure Preview_QuitInARow_EndsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Quit");
        Check('query Preview;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;');
    end;

    [Test]
    [HandlerFunctions('QuitHandler')]
    procedure Print_QuitInARow_EndsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Quit");
        Check('query Print;pre=No;Row 1=No;column c=No;Row 2=No;');
    end;

    [Test]
    [HandlerFunctions('NestedFieldsHandler')]
    procedure Preview_NestedItemsWithFields_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Nested Fields");
        Check('query Preview;pre=Yes;Row 1=Yes;Child 1=Yes;Child 2=Yes;Row 2=Yes;Child 1=Yes;Child 2=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('NestedFieldsHandler')]
    procedure Print_NestedItemsWithFields_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Nested Fields");
        Check('query Print;pre=No;Row 1=No;Child 1=No;Child 2=No;Row 2=No;Child 1=No;Child 2=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('ItemColumnHandler')]
    procedure Preview_FieldsAndExpressions_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Item Column");
        Check('query Preview;pre=Yes;Row 1=Yes;Row 2=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('ItemColumnHandler')]
    procedure Print_FieldsAndExpressions_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Item Column");
        Check('query Print;pre=No;Row 1=No;Row 2=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('OuterHandler')]
    procedure Preview_ReportRunsAnother_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Outer");
        Check('query Preview;pre=Yes;pre=No;Row 1=No;Row 2=No;post=No;pre goes on=Yes;Row 1=Yes;Row 2=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('OuterHandler')]
    procedure Print_ReportRunsAnother_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Outer");
        Check('query Print;pre=No;pre=No;Row 1=No;Row 2=No;post=No;pre goes on=No;Row 1=No;Row 2=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_InsideCodeunitRun_RunsReport()
    begin
        Initialize('Preview', '');
        Codeunit.Run(Codeunit::"RPT ReqShape Start");
        Check('query Preview;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_InsideCodeunitRun_RunsReport()
    begin
        Initialize('Print', '');
        Codeunit.Run(Codeunit::"RPT ReqShape Start");
        Check('query Print;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_Twice_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Main");
        Report.Run(Report::"RPT ReqShape Main");
        Check('query Preview;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;query Preview;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_Twice_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Main");
        Report.Run(Report::"RPT ReqShape Main");
        Check('query Print;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;query Print;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('NoRowHandler')]
    procedure Preview_NoRow_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Report.Run(Report::"RPT ReqShape No Row");
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('NoRowHandler')]
    procedure Print_NoRow_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Report.Run(Report::"RPT ReqShape No Row");
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('AllSkippedHandler')]
    procedure Preview_EveryRowSkipped_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Report.Run(Report::"RPT ReqShape All Skipped");
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;Row 1=Yes;Row 2=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('AllSkippedHandler')]
    procedure Print_EveryRowSkipped_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Report.Run(Report::"RPT ReqShape All Skipped");
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;Row 1=No;Row 2=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('FirstBreakHandler')]
    procedure Preview_BreakInTheFirstRow_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Report.Run(Report::"RPT ReqShape First Break");
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;Row 1=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('FirstBreakHandler')]
    procedure Print_BreakInTheFirstRow_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Report.Run(Report::"RPT ReqShape First Break");
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;Row 1=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('NoColumnHandler')]
    procedure Preview_LayoutWithoutColumn_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Report.Run(Report::"RPT ReqShape No Column");
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;Row 1=Yes;Row 2=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('NoColumnHandler')]
    procedure Print_LayoutWithoutColumn_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Report.Run(Report::"RPT ReqShape No Column");
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;Row 1=No;Row 2=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_EmptyTableView_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Filtered(false);
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_EmptyTableView_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Filtered(false);
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_EmptyTableViewModal_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Filtered(true);
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_EmptyTableViewModal_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Filtered(true);
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('SecondOnlyHandler')]
    procedure Preview_SecondItemOnly_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Second Only");
        Check('query Preview;pre=Yes;Other 1=Yes;Other 2=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('SecondOnlyHandler')]
    procedure Print_SecondItemOnly_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Second Only");
        Check('query Print;pre=No;Other 1=No;Other 2=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('NoItemHandler')]
    procedure Preview_NoItemWithARow_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Report.Run(Report::"RPT ReqShape No Item");
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('NoItemHandler')]
    procedure Print_NoItemWithARow_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Report.Run(Report::"RPT ReqShape No Item");
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('InnerOnlyHandler')]
    procedure Preview_OuterWithoutColumn_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Inner Only");
        Check('query Preview;pre=Yes;Row 1=Yes;Child 1=Yes;Child 2=Yes;Row 2=Yes;Child 1=Yes;Child 2=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('InnerOnlyHandler')]
    procedure Print_OuterWithoutColumn_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Inner Only");
        Check('query Print;pre=No;Row 1=No;Child 1=No;Child 2=No;Row 2=No;Child 1=No;Child 2=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('InnerEmptyHandler')]
    procedure Preview_InnerWithoutRow_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Inner Empty");
        Check('query Preview;pre=Yes;Row 1=Yes;Row 2=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('InnerEmptyHandler')]
    procedure Print_InnerWithoutRow_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Inner Empty");
        Check('query Print;pre=No;Row 1=No;Row 2=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('FirstQuitHandler')]
    procedure Preview_QuitInTheFirstRow_EndsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape First Quit");
        Log.Add('end');
        Check('query Preview;pre=Yes;Row 1=Yes;end;');
    end;

    [Test]
    [HandlerFunctions('FirstQuitHandler')]
    procedure Print_QuitInTheFirstRow_EndsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape First Quit");
        Log.Add('end');
        Check('query Print;pre=No;Row 1=No;end;');
    end;

    [Test]
    [HandlerFunctions('NoRowNoColumnHandler')]
    procedure Preview_NoRowNoColumn_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Report.Run(Report::"RPT ReqShape No Row No Column");
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('NoRowNoColumnHandler')]
    procedure Print_NoRowNoColumn_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Report.Run(Report::"RPT ReqShape No Row No Column");
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('ProcessingHandler')]
    procedure Preview_ProcessingOnlyModal_IsNotFound()
    begin
        Initialize('Preview', '');
        asserterror Report.RunModal(Report::"RPT ReqShape Processing");
        Log.Add(GetLastErrorText());
        Check('query Cancel;The built-in action = Preview is not found on the page.;');
    end;

    [Test]
    [HandlerFunctions('ProcessingHandler')]
    procedure Print_ProcessingOnlyModal_IsNotFound()
    begin
        Initialize('Print', '');
        asserterror Report.RunModal(Report::"RPT ReqShape Processing");
        Log.Add(GetLastErrorText());
        Check('query Cancel;The built-in action = Print is not found on the page.;');
    end;

    [Test]
    [HandlerFunctions('NoRowHandler')]
    procedure Preview_NoRowModal_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Report.RunModal(Report::"RPT ReqShape No Row");
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('NoRowHandler')]
    procedure Print_NoRowModal_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Report.RunModal(Report::"RPT ReqShape No Row");
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_VisibleModal_AnswersNo()
    begin
        Initialize('Preview Visible', '');
        Report.RunModal(Report::"RPT ReqShape Main");
        Check('visible No;query Cancel;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_VisibleModal_AnswersYes()
    begin
        Initialize('Print Visible', '');
        Report.RunModal(Report::"RPT ReqShape Main");
        Check('visible Yes;query Cancel;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_Visible_AnswersNo()
    begin
        Initialize('Preview Visible', '');
        Report.Run(Report::"RPT ReqShape Main");
        Check('visible No;query Cancel;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_Visible_AnswersYes()
    begin
        Initialize('Print Visible', '');
        Report.Run(Report::"RPT ReqShape Main");
        Check('visible Yes;query Cancel;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_VariantToInteger_IsItsNumber()
    begin
        Initialize('Preview', 'variant to integer');
        Report.Run(Report::"RPT ReqShape Main");
        Check('integer 12;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_VariantToInteger_IsItsNumber()
    begin
        Initialize('Print', 'variant to integer');
        Report.Run(Report::"RPT ReqShape Main");
        Check('integer 11;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_VariantToDecimal_IsItsNumber()
    begin
        Initialize('Preview', 'variant to decimal');
        Report.Run(Report::"RPT ReqShape Main");
        Check('decimal 12;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_VariantToDecimal_IsItsNumber()
    begin
        Initialize('Print', 'variant to decimal');
        Report.Run(Report::"RPT ReqShape Main");
        Check('decimal 11;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_VariantToOption_IsItsNumber()
    begin
        Initialize('Preview', 'variant to option');
        Report.Run(Report::"RPT ReqShape Main");
        Check('option 12;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_VariantToOption_IsItsNumber()
    begin
        Initialize('Print', 'variant to option');
        Report.Run(Report::"RPT ReqShape Main");
        Check('option 11;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_IntegerField_IsItsNumber()
    begin
        Initialize('Preview', 'integer field');
        Report.Run(Report::"RPT ReqShape Main");
        Check('field 12;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_IntegerField_IsItsNumber()
    begin
        Initialize('Print', 'integer field');
        Report.Run(Report::"RPT ReqShape Main");
        Check('field 11;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_DecimalField_IsItsNumber()
    begin
        Initialize('Preview', 'decimal field');
        Report.Run(Report::"RPT ReqShape Main");
        Check('field 12;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_DecimalField_IsItsNumber()
    begin
        Initialize('Print', 'decimal field');
        Report.Run(Report::"RPT ReqShape Main");
        Check('field 11;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_FieldFilter_IsItsNumber()
    begin
        Initialize('Preview', 'field filter');
        Report.Run(Report::"RPT ReqShape Main");
        Check('filter 12;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_FieldFilter_IsItsNumber()
    begin
        Initialize('Print', 'field filter');
        Report.Run(Report::"RPT ReqShape Main");
        Check('filter 11;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_Get_RunsReport()
    begin
        Initialize('Preview', 'get');
        Report.Run(Report::"RPT ReqShape Main");
        Check('get No;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_Get_RunsReport()
    begin
        Initialize('Print', 'get');
        Report.Run(Report::"RPT ReqShape Main");
        Check('get No;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_IndexOf_RunsReport()
    begin
        Initialize('Preview', 'index of');
        Report.Run(Report::"RPT ReqShape Main");
        Check('index 2;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_IndexOf_RunsReport()
    begin
        Initialize('Print', 'index of');
        Report.Run(Report::"RPT ReqShape Main");
        Check('index 2;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_DictionaryKey_RunsReport()
    begin
        Initialize('Preview', 'dictionary key');
        Report.Run(Report::"RPT ReqShape Main");
        Check('key 5 No;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_DictionaryKey_RunsReport()
    begin
        Initialize('Print', 'dictionary key');
        Report.Run(Report::"RPT ReqShape Main");
        Check('key 5 No;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('InnerOnlyEmptyHandler')]
    procedure Preview_InnerColumnsWithoutRow_RunsReport()
    begin
        Initialize('Preview', '');
        Report.Run(Report::"RPT ReqShape Inner Only Empty");
        Check('query Preview;pre=Yes;Row 1=Yes;Row 2=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('InnerOnlyEmptyHandler')]
    procedure Print_InnerColumnsWithoutRow_RunsReport()
    begin
        Initialize('Print', '');
        Report.Run(Report::"RPT ReqShape Inner Only Empty");
        Check('query Print;pre=No;Row 1=No;Row 2=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('TopColumnEmptyHandler')]
    procedure Preview_RowOfAnItemWithoutColumn_RaisesReportResultEmpty()
    begin
        Initialize('Preview', '');
        asserterror Report.Run(Report::"RPT ReqShape Top Column Empty");
        Log.Add(GetLastErrorCode());
        Check('query Preview;pre=Yes;Row 1=Yes;Row 2=Yes;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('TopColumnEmptyHandler')]
    procedure Print_RowOfAnItemWithoutColumn_RaisesReportResultEmpty()
    begin
        Initialize('Print', '');
        asserterror Report.Run(Report::"RPT ReqShape Top Column Empty");
        Log.Add(GetLastErrorCode());
        Check('query Print;pre=No;Row 1=No;Row 2=No;ReportResultEmpty;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_Ternary_RunsReport()
    begin
        Initialize('Preview', 'ternary');
        Report.Run(Report::"RPT ReqShape Main");
        Check('ternary Preview;pre=Yes;Row 1=Yes;column c=Yes;Row 2=Yes;column c=Yes;post=Yes;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_Ternary_RunsReport()
    begin
        Initialize('Print', 'ternary');
        Report.Run(Report::"RPT ReqShape Main");
        Check('ternary Print;pre=No;Row 1=No;column c=No;Row 2=No;column c=No;post=No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Preview_Get_KeyIs12()
    // CLAIM: Get(CloseAction) on a table with an Integer key reads the row 12 when the page closed with Preview, and not the row 11.
    var
        Row: Record "W3 Row";
    begin
        Initialize('Preview', 'get');
        Row.Id := 12;
        Row.Insert();
        Commit();
        Report.Run(Report::"RPT ReqShape Main");
        CheckStart('get Yes;');
        Row.Delete();
        Row.Id := 11;
        Row.Insert();
        Commit();
        Log.Reset('get');
        Report.Run(Report::"RPT ReqShape Main");
        CheckStart('get No;');
    end;

    [Test]
    [HandlerFunctions('MainHandler')]
    procedure Print_Get_KeyIs11()
    // CLAIM: Get(CloseAction) on a table with an Integer key reads the row 11 when the page closed with Print, and not the row 12.
    var
        Row: Record "W3 Row";
    begin
        Initialize('Print', 'get');
        Row.Id := 11;
        Row.Insert();
        Commit();
        Report.Run(Report::"RPT ReqShape Main");
        CheckStart('get Yes;');
        Row.Delete();
        Row.Id := 12;
        Row.Insert();
        Commit();
        Log.Reset('get');
        Report.Run(Report::"RPT ReqShape Main");
        CheckStart('get No;');
    end;

    local procedure Initialize(NewAct: Text; Shape: Text)
    var
        Row: Record "W3 Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Commit();
        Act := NewAct;
        Log.Reset(Shape);
    end;

    local procedure Filtered(Modal: Boolean)
    var
        Row: Record "W3 Row";
        Main: Report "RPT ReqShape Main";
    begin
        Row.SetRange(Id, 99);
        Main.SetTableView(Row);
        if Modal then
            Main.RunModal()
        else
            Main.Run();
    end;

    local procedure CheckStart(Expected: Text)
    begin
        if not Log.Take().StartsWith(Expected) then
            Error('expected a log that starts with <%1> got <%2>', Expected, Log.Take());
    end;

    local procedure Check(Expected: Text)
    begin
        if Log.Take() <> Expected then
            Error('expected <%1> got <%2>', Expected, Log.Take());
    end;

    [RequestPageHandler]
    procedure MainHandler(var RP: TestRequestPage "RPT ReqShape Main")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure SkipHandler(var RP: TestRequestPage "RPT ReqShape Skip")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure BreakHandler(var RP: TestRequestPage "RPT ReqShape Break")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure QuitHandler(var RP: TestRequestPage "RPT ReqShape Quit")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure NestedFieldsHandler(var RP: TestRequestPage "RPT ReqShape Nested Fields")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure ItemColumnHandler(var RP: TestRequestPage "RPT ReqShape Item Column")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure OuterHandler(var RP: TestRequestPage "RPT ReqShape Outer")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure NoRowHandler(var RP: TestRequestPage "RPT ReqShape No Row")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure AllSkippedHandler(var RP: TestRequestPage "RPT ReqShape All Skipped")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure FirstBreakHandler(var RP: TestRequestPage "RPT ReqShape First Break")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure NoColumnHandler(var RP: TestRequestPage "RPT ReqShape No Column")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure SecondOnlyHandler(var RP: TestRequestPage "RPT ReqShape Second Only")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure NoItemHandler(var RP: TestRequestPage "RPT ReqShape No Item")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure InnerOnlyHandler(var RP: TestRequestPage "RPT ReqShape Inner Only")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure InnerEmptyHandler(var RP: TestRequestPage "RPT ReqShape Inner Empty")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure FirstQuitHandler(var RP: TestRequestPage "RPT ReqShape First Quit")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure NoRowNoColumnHandler(var RP: TestRequestPage "RPT ReqShape No Row No Column")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure ProcessingHandler(var RP: TestRequestPage "RPT ReqShape Processing")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure InnerOnlyEmptyHandler(var RP: TestRequestPage "RPT ReqShape Inner Only Empty")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure TopColumnEmptyHandler(var RP: TestRequestPage "RPT ReqShape Top Column Empty")
    begin
        case Act of
            'Preview':
                RP.Preview().Invoke();
            'Print':
                RP.Print().Invoke();
            'Preview Visible':
                begin
                    Log.Add('visible ' + Format(RP.Preview().Visible()));
                    RP.Cancel().Invoke();
                end;
            'Print Visible':
                begin
                    Log.Add('visible ' + Format(RP.Print().Visible()));
                    RP.Cancel().Invoke();
                end;
        end;
    end;
}
