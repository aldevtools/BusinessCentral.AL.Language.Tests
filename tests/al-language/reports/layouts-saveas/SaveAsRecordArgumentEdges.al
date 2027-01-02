// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: SaveAsRecordArgumentEdgesFixtures.al (reports 88873 to 88875 and 88877, tables 88882 and 88883).
// Area: the RecordRef argument of Report.SaveAs to a stream where BC stops the save for it, at the edges: a RecordRef of a table no data
//   item of the report reads, and a Variant that holds another value. Codeunit 88057 has the plain cells. Crossed here: OnInitReport or the
//   OnInit of the request page raises an error (Error with and without a text, a missing record, a division by zero, TestField);
//   OnInitReport quits; a RecordRef of another company, on MarkedOnly or of a virtual table; a report without a data item and one without a
//   layout and a request page; an Enum and a RecordId in the Variant; a request page with SaveValues.
// Each test reads the static form and a report variable, each as a statement and with its result used, as Pdf and Xml.
// Skipped: Word, Html and Excel (88057 shows the five formats answer alike), event subscribers, and CurrReport.Quit in
//   the request page's OnInit: the save then ends the test with an unexpected CLR exception.
// A line: the raise or the answer with the last error, '(bytes)' where the stream got output, then the triggers that ran. The output is
//   not checked for a save that raises. 'both: ' stands for the same reading as Pdf and as Xml.
// local object: see the fixtures file.
// BC versions: 27 - 29 by CI

codeunit 88848 "SRE SaveAs Record Edge Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        CompanyTok: Label 'My Company', Locked = true;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
        Row: Record "SRE Row";
        Other: Record "SRE Other";
        Log: Codeunit "SRE Log";
    begin
        FixtureCleanup.Initialize();
        Row.DeleteAll();
        Other.DeleteAll();
        // The Boolean result of Codeunit.Run is not allowed in a write transaction.
        Commit();
        Log.SetMode('');
        Log.Take();
        ClearLastError();
    end;

    local procedure Reading(ReportId: Integer; Fmt: ReportFormat; Arg: Text; ByVariable: Boolean; ResultUsed: Boolean) Result: Text
    var
        AnySave: Codeunit "SRE Any Save";
        Log: Codeunit "SRE Log";
    begin
        AnySave.Prepare(ReportId, Fmt, Arg, ByVariable, ResultUsed);
        if AnySave.Run() then
            Result := AnySave.GetResult()
        else
            Result := 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText();
        Result += ' [' + Log.Take() + ']';
    end;

    local procedure Both(ReportId: Integer; Arg: Text; ByVariable: Boolean; ResultUsed: Boolean): Text
    var
        PdfReading: Text;
        XmlReading: Text;
    begin
        PdfReading := Reading(ReportId, ReportFormat::Pdf, Arg, ByVariable, ResultUsed);
        XmlReading := Reading(ReportId, ReportFormat::Xml, Arg, ByVariable, ResultUsed);
        if PdfReading = XmlReading then
            exit('both: ' + PdfReading);
        exit('Pdf: ' + PdfReading + ' Xml: ' + XmlReading);
    end;

    local procedure Cells(var Observer: Codeunit "Probe Observer"; ReportId: Integer; Mode: Text; Arg: Text)
    var
        Log: Codeunit "SRE Log";
    begin
        Log.SetMode(Mode);
        Observer.Observe('static statement', Both(ReportId, Arg, false, false));
        Observer.Observe('static used', Both(ReportId, Arg, false, true));
        Observer.Observe('variable statement', Both(ReportId, Arg, true, false));
        Observer.Observe('variable used', Both(ReportId, Arg, true, true));
        Log.SetMode('');
    end;

    // The second company of the demo database.
    local procedure RequireCompany()
    var
        Company: Record Company;
    begin
        Company.Get(CompanyTok);
        if CompanyName() = CompanyTok then
            Error('the tests must run in another company than %1', CompanyTok);
    end;

    [Test]
    procedure SaveAs_OtherTable_OnInitReportRaisesError_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the Error of OnInitReport; only the static form turns it into false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'error', 'other');
        Observer.Expect('static statement', 'both: raised Dialog/init failed [init;]');
        Observer.Expect('static used', 'both: false Dialog/init failed [init;]');
        Observer.Expect('variable statement', 'both: raised Dialog/init failed [init;]');
        Observer.Expect('variable used', 'both: raised Dialog/init failed [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_OnInitReportRaisesRecordError_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the database error of OnInitReport.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'record error', 'other');
        Observer.Expect('static statement', 'both: raised DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4711'' [init;]');
        Observer.Expect('static used', 'both: false DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4711'' [init;]');
        Observer.Expect('variable statement', 'both: raised DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4711'' [init;]');
        Observer.Expect('variable used', 'both: raised DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4711'' [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OwnTable_OnInitReportRaisesError_Control()
    // CLAIM: the control for the Error of OnInitReport: a RecordRef of the table the report reads.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'error', 'own');
        Observer.Expect('static statement', 'both: raised Dialog/init failed [init;]');
        Observer.Expect('static used', 'both: false Dialog/init failed [init;]');
        Observer.Expect('variable statement', 'both: raised Dialog/init failed [init;]');
        Observer.Expect('variable used', 'both: raised Dialog/init failed [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_NoLayoutNoPage_OnInitReportRaisesError_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read, without a layout, answers the Error of OnInitReport.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE No Page Rpt", 'error', 'other');
        Observer.Expect('static statement', 'both: raised Dialog/init failed [init;]');
        Observer.Expect('static used', 'both: false Dialog/init failed [init;]');
        Observer.Expect('variable statement', 'both: raised Dialog/init failed [init;]');
        Observer.Expect('variable used', 'both: raised Dialog/init failed [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfRecord_OnInitReportRaisesError_StaticTypeConversion_VariableThatError()
    // CLAIM: a save with a Variant that holds a record raises TypeConversion before OnInitReport in the static form; the variable form raises the Error of OnInitReport.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'error', 'variant record');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised Dialog/init failed [init;]');
        Observer.Expect('variable used', 'both: raised Dialog/init failed [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_OnInitReportQuits_StopsWithoutAnError()
    // CLAIM: a save with a RecordRef of a table the report does not read stops without an error when OnInitReport quits.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'quit', 'other');
        Observer.Expect('static statement', 'both: returned [init;pageinit;]');
        Observer.Expect('static used', 'both: false / [init;pageinit;]');
        Observer.Expect('variable statement', 'both: returned [init;pageinit;]');
        Observer.Expect('variable used', 'both: false / [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_NoLayoutNoPage_OnInitReportQuits_StopsWithoutAnError()
    // CLAIM: a save with a RecordRef of a table the report does not read, without a layout and a request page, stops without an error when OnInitReport quits.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE No Page Rpt", 'quit', 'other');
        Observer.Expect('static statement', 'both: returned [init;]');
        Observer.Expect('static used', 'both: false / [init;]');
        Observer.Expect('variable statement', 'both: returned [init;]');
        Observer.Expect('variable used', 'both: false / [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OwnTable_OnInitReportQuits_Control()
    // CLAIM: the control for CurrReport.Quit in OnInitReport: a RecordRef of the table the report reads.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'quit', 'own');
        Observer.Expect('static statement', 'both: returned [init;pageinit;]');
        Observer.Expect('static used', 'both: false / [init;pageinit;]');
        Observer.Expect('variable statement', 'both: returned [init;pageinit;]');
        Observer.Expect('variable used', 'both: false / [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfRecord_OnInitReportQuits_RaisesTypeConversion()
    // CLAIM: a save with a Variant that holds a record raises TypeConversion also when OnInitReport quits; the variable form runs the request page's OnInit first.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'quit', 'variant record');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfRecord_NoLayoutNoPage_OnInitReportQuits_RaisesTypeConversion()
    // CLAIM: a save with a Variant that holds a record raises TypeConversion also when OnInitReport of a report without a request page quits.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE No Page Rpt", 'quit', 'variant record');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variable used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_OpenedInAnotherCompany_RaisesNoDataItem()
    // CLAIM: a save with a RecordRef of a table the report does not read, opened in another company, answers as one of the own company.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RequireCompany();
        Cells(Observer, Report::"SRE Word Rpt", '', 'other, opened in another company');
        Observer.Expect('static statement', 'both: raised ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('static used', 'both: false ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variable used', 'both: false ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_ChangedCompany_RaisesNoDataItem()
    // CLAIM: a save with a RecordRef of a table the report does not read, after ChangeCompany, answers as one of the own company.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RequireCompany();
        Cells(Observer, Report::"SRE Word Rpt", '', 'other, changed company');
        Observer.Expect('static statement', 'both: raised ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('static used', 'both: false ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variable used', 'both: false ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_MarkedOnly_RaisesNoDataItem()
    // CLAIM: a save with a RecordRef of a table the report does not read, on MarkedOnly, answers as an unmarked one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", '', 'other, marked only');
        Observer.Expect('static statement', 'both: raised ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('static used', 'both: false ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variable used', 'both: false ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VirtualTable_RaisesNoDataItem()
    // CLAIM: a save with a RecordRef of a virtual table the report does not read answers as one of an ordinary table.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", '', 'virtual table');
        Observer.Expect('static statement', 'both: raised ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 2000000026 Integer) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('static used', 'both: false ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 2000000026 Integer) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 2000000026 Integer) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variable used', 'both: false ReportNoDataItem/The SRE Word Rpt report does not have a DataItem that uses the table (Table 2000000026 Integer) specified in the function SetTableView. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_NoDataItem_OtherTable_RaisesNoDataItem()
    // CLAIM: a save of a report without a data item, with a RecordRef, answers that no data item uses the table.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE No Item Rpt", '', 'other');
        Observer.Expect('static statement', 'both: raised ReportNoDataItem/The SRE No Item Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;]');
        Observer.Expect('static used', 'both: false ReportNoDataItem/The SRE No Item Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;]');
        Observer.Expect('variable statement', 'both: raised ReportNoDataItem/The SRE No Item Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;]');
        Observer.Expect('variable used', 'both: false ReportNoDataItem/The SRE No Item Rpt report does not have a DataItem that uses the table (Table 88883 SRE Other) specified in the function SetTableView. [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_NoDataItem_VariantOfRecord_RaisesTypeConversion()
    // CLAIM: a save of a report without a data item, with a Variant that holds a record, raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE No Item Rpt", '', 'variant record');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variable used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfEnum_RaisesTypeConversion()
    // CLAIM: a save with a Variant that holds an Enum raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", '', 'variant enum');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfRecordId_RaisesTypeConversion()
    // CLAIM: a save with a Variant that holds a RecordId raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", '', 'variant recordid');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StoreChoice')]
    procedure SaveAs_SaveValues_VariantOfRecord_ThenASave_ReadsTheStoredValue()
    // CLAIM: on a report whose request page has SaveValues, a save stopped for its Variant leaves the variable usable, and the next save reads
    //   the stored value as a save on a fresh variable does.
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRE Log";
        StoreRpt: Report "SRE Save Values Rpt";
        FreshRpt: Report "SRE Save Values Rpt";
        StoppedRpt: Report "SRE Save Values Rpt";
        TempOut: Record "SRE Other" temporary;
        Row: Record "SRE Row";
        V: Variant;
        OutS: OutStream;
        Saved: Boolean;
    begin
        Initialize();
        Row.Id := 1;
        Row.Insert();
        Commit();
        StoreRpt.RunModal();
        Observer.Observe('store', '[' + Log.Take() + ']');
        TempOut.Data.CreateOutStream(OutS);
        Saved := FreshRpt.SaveAs('', ReportFormat::Xml, OutS);
        Observer.Observe('fresh save', Format(Saved, 0, 9) + ' [' + Log.Take() + ']');
        V := Row;
        asserterror StoppedRpt.SaveAs('', ReportFormat::Xml, OutS, V);
        Observer.Observe('stopped save', GetLastErrorCode() + ' [' + Log.Take() + ']');
        Saved := StoppedRpt.SaveAs('', ReportFormat::Xml, OutS);
        Observer.Observe('save after it', Format(Saved, 0, 9) + ' [' + Log.Take() + ']');
        Observer.Expect('store', '[init=;pageinit=;pre=stored;]');
        Observer.Expect('fresh save', 'true [init=;pageinit=;pre=stored;]');
        Observer.Expect('stopped save', 'TypeConversion [init=;pageinit=;]');
        Observer.Expect('save after it', 'true [pre=stored;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_OnInitReportRaisesEmptyError_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the error of OnInitReport (an Error('')); only the static form turns it into false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'empty error', 'other');
        Observer.Expect('static statement', 'both: raised Dialog/ [init;]');
        Observer.Expect('static used', 'both: false Dialog/ [init;]');
        Observer.Expect('variable statement', 'both: raised Dialog/ [init;]');
        Observer.Expect('variable used', 'both: raised Dialog/ [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_PageOnInitRaisesError_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the error of the request page's OnInit (an Error); only the static form turns it into false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page error', 'other');
        Observer.Expect('static statement', 'both: raised Dialog/page init failed [init;pageinit;]');
        Observer.Expect('static used', 'both: false Dialog/page init failed [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised Dialog/page init failed [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised Dialog/page init failed [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_PageOnInitRaisesEmptyError_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the error of the request page's OnInit (an Error('')); only the static form turns it into false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page empty error', 'other');
        Observer.Expect('static statement', 'both: raised Dialog/ [init;pageinit;]');
        Observer.Expect('static used', 'both: false Dialog/ [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised Dialog/ [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised Dialog/ [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_PageOnInitRaisesRecordError_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the error of the request page's OnInit (a database error); only the static form turns it into false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page record error', 'other');
        Observer.Expect('static statement', 'both: raised DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4712'' [init;pageinit;]');
        Observer.Expect('static used', 'both: false DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4712'' [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4712'' [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4712'' [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfRecord_PageOnInitRaisesError_StaticTypeConversion_VariableThatError()
    // CLAIM: a save with a Variant that holds a record raises TypeConversion before the request page's OnInit in the static form; the variable form raises the error of the request page's OnInit (an Error).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page error', 'variant record');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised Dialog/page init failed [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised Dialog/page init failed [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfRecord_PageOnInitRaisesEmptyError_StaticTypeConversion_VariableThatError()
    // CLAIM: a save with a Variant that holds a record raises TypeConversion before the request page's OnInit in the static form; the variable form raises the error of the request page's OnInit (an Error('')).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page empty error', 'variant record');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised Dialog/ [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised Dialog/ [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfRecord_PageOnInitRaisesRecordError_StaticTypeConversion_VariableThatError()
    // CLAIM: a save with a Variant that holds a record raises TypeConversion before the request page's OnInit in the static form; the variable form raises the error of the request page's OnInit (a database error).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page record error', 'variant record');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4712'' [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised DB:RecordNotFound/The SRE Row does not exist. Identification fields and values: Id=''4712'' [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OwnTable_PageOnInitRaisesError_Control()
    // CLAIM: the control for an Error in the request page's OnInit: a RecordRef of the table the report reads.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page error', 'own');
        Observer.Expect('static statement', 'both: raised Dialog/page init failed [init;pageinit;]');
        Observer.Expect('static used', 'both: false Dialog/page init failed [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised Dialog/page init failed [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised Dialog/page init failed [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_OnInitReportDividesByZero_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the error of OnInitReport (a division by zero); only the static form turns it into false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'zero', 'other');
        Observer.Expect('static statement', 'both: raised AL:DivideByZero/Attempted to divide by zero. [init;]');
        Observer.Expect('static used', 'both: false AL:DivideByZero/Attempted to divide by zero. [init;]');
        Observer.Expect('variable statement', 'both: raised AL:DivideByZero/Attempted to divide by zero. [init;]');
        Observer.Expect('variable used', 'both: raised AL:DivideByZero/Attempted to divide by zero. [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_OnInitReportTestField_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the error of OnInitReport (a TestField error); only the static form turns it into false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'testfield', 'other');
        Observer.Expect('static statement', 'both: raised TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;]');
        Observer.Expect('static used', 'both: false TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;]');
        Observer.Expect('variable statement', 'both: raised TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;]');
        Observer.Expect('variable used', 'both: raised TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_PageOnInitDividesByZero_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the error of the request page's OnInit (a division by zero); only the static form turns it into false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page zero', 'other');
        Observer.Expect('static statement', 'both: raised AL:DivideByZero/Attempted to divide by zero. [init;pageinit;]');
        Observer.Expect('static used', 'both: false AL:DivideByZero/Attempted to divide by zero. [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised AL:DivideByZero/Attempted to divide by zero. [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised AL:DivideByZero/Attempted to divide by zero. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_PageOnInitTestField_AnswersThatError()
    // CLAIM: a save with a RecordRef of a table the report does not read answers the error of the request page's OnInit (a TestField error); only the static form turns it into false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page testfield', 'other');
        Observer.Expect('static statement', 'both: raised TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;pageinit;]');
        Observer.Expect('static used', 'both: false TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;pageinit;]');
        Observer.Expect('variable statement', 'both: raised TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfRecord_PageOnInitDividesByZero_StaticTypeConversion_VariableThatError()
    // CLAIM: a save with a Variant that holds a record raises TypeConversion before the request page's OnInit in the static form; the variable form raises the error of the request page's OnInit (a division by zero).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page zero', 'variant record');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised AL:DivideByZero/Attempted to divide by zero. [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised AL:DivideByZero/Attempted to divide by zero. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_VariantOfRecord_PageOnInitTestField_StaticTypeConversion_VariableThatError()
    // CLAIM: a save with a Variant that holds a record raises TypeConversion before the request page's OnInit in the static form; the variable form raises the error of the request page's OnInit (a TestField error).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, Report::"SRE Word Rpt", 'page testfield', 'variant record');
        Observer.Expect('static statement', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static used', 'both: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variable statement', 'both: raised TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;pageinit;]');
        Observer.Expect('variable used', 'both: raised TestField/Id must have a value in SRE Row: Id=0. It cannot be zero or empty. [init;pageinit;]');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure StoreChoice(var RequestPage: TestRequestPage "SRE Save Values Rpt")
    begin
        RequestPage.ChoiceField.SetValue('stored');
        RequestPage.SaveAsXml('SreParameters.xml', 'SreDataset.xml');
    end;
}
