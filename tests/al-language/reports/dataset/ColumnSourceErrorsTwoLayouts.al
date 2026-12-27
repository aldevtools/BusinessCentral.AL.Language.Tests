// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), table RPT ColErr Row (82740) of ColumnSourceErrors.al, codeunit RPT ColErr Meth2 (64070) of ColumnSourceErrorsMore.al
// local object: the layout declarations of the reports 80271-80277, 80279 and 80280 are the thing under test
//   (the report layouts RceColErrL*.rdlc and RceColErrL*.docx are written by the AL compiler when missing).
// Probe (al-runner issue 6924, a partner suite): follow-up of ColumnSourceErrorsFormats.al, whose reports declare no layout or one
//   RDLC layout. This file measures an error raised while a dataset column source is evaluated for reports that declare two layouts, an RDLC
//   and a Word layout, and for a report with only a Word layout.
// Area: Report.SaveAs of nine reports in the formats Xml, Pdf, Excel, Word and Html, without and with a RecordRef, each as a statement and
//   as Ok := Report.SaveAs, in a TryFunction. Cells <Report>_<Format>_<NoRecordRef or RecordRef>_<Outcome>. Reports:
//   - RdlcWord (80271): RDLCLayout and WordLayout, DefaultLayout = RDLC.
//   - WordRdlc (80272): RDLCLayout and WordLayout, DefaultLayout = Word.
//   - BothNoDefault (80273): RDLCLayout and WordLayout, no DefaultLayout.
//   - WordOnly (80274): WordLayout only, DefaultLayout = Word.
//   - RenderRdlc (80275): a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout.
//   - RenderWord (80276): a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout.
//   - Partner (80277): as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit, and the column on an Integer item inside the top item.
//   - WordFirst (80279): WordLayout and then RDLCLayout, no DefaultLayout.
//   - WordFirstRdlc (80280): WordLayout and then RDLCLayout, DefaultLayout = RDLC.
// Not measured: an Excel layout beside the others, a layout selected by a Report Layout Selection row, two layouts of one kind, a report
//   extension, Report.Run and Report.Execute, a report variable.
// Results (80271-80277 measured on BC 27.5, 28.5 and 29.0, 80279 and 80280 on BC 28.5): the default layout decides, that is DefaultRenderingLayout, else DefaultLayout, else RDLC.
//   - RDLC default: Xml, Pdf, Excel and Word raise the column error (ReportSourceExpression), Html raises ReportUnsupportedFormat.
//   - Word default: Xml, Pdf, Word and Html raise the column error, Excel raises ReportUnsupportedFormat.
//   - The other layout, the order of the two layout properties and the RecordRef change nothing. No output is written, and Ok := Report.SaveAs answers false.
// BC versions: 27-29

report 80271 "RPT ColErr L RdlcWord"
{
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/RceColErrL1.rdlc';
    WordLayout = './reports/dataset/RceColErrL1.docx';
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ColErr Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Fail(Row.Mode, Row.Id)) { }
        }
    }

    var
        Meth: Codeunit "RPT ColErr Meth2";
}

report 80272 "RPT ColErr L WordRdlc"
{
    DefaultLayout = Word;
    RDLCLayout = './_fixtures/layouts/RceColErrL2.rdlc';
    WordLayout = './reports/dataset/RceColErrL2.docx';
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ColErr Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Fail(Row.Mode, Row.Id)) { }
        }
    }

    var
        Meth: Codeunit "RPT ColErr Meth2";
}

report 80273 "RPT ColErr L BothNoDefault"
{
    RDLCLayout = './_fixtures/layouts/RceColErrL3.rdlc';
    WordLayout = './reports/dataset/RceColErrL3.docx';
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ColErr Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Fail(Row.Mode, Row.Id)) { }
        }
    }

    var
        Meth: Codeunit "RPT ColErr Meth2";
}

report 80274 "RPT ColErr L WordOnly"
{
    DefaultLayout = Word;
    WordLayout = './reports/dataset/RceColErrL4.docx';
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ColErr Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Fail(Row.Mode, Row.Id)) { }
        }
    }

    var
        Meth: Codeunit "RPT ColErr Meth2";
}

report 80275 "RPT ColErr L RenderRdlc"
{
    DefaultRenderingLayout = RdlcLay;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ColErr Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Fail(Row.Mode, Row.Id)) { }
        }
    }

    rendering
    {
        layout(RdlcLay)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/RceColErrL5.rdlc';
        }
        layout(WordLay)
        {
            Type = Word;
            LayoutFile = './reports/dataset/RceColErrL5.docx';
        }
    }

    var
        Meth: Codeunit "RPT ColErr Meth2";
}

report 80276 "RPT ColErr L RenderWord"
{
    DefaultRenderingLayout = WordLay;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ColErr Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Fail(Row.Mode, Row.Id)) { }
        }
    }

    rendering
    {
        layout(RdlcLay)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/RceColErrL6.rdlc';
        }
        layout(WordLay)
        {
            Type = Word;
            LayoutFile = './reports/dataset/RceColErrL6.docx';
        }
    }

    var
        Meth: Codeunit "RPT ColErr Meth2";
}

report 80277 "RPT ColErr L Partner"
{
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/RceColErrL7.rdlc';
    WordLayout = './reports/dataset/RceColErrL7.docx';
    EnableExternalImages = true;
    PreviewMode = PrintLayout;
    WordMergeDataItem = Row;

    dataset
    {
        dataitem(Row; "RPT ColErr Row")
        {
            RequestFilterFields = Id;
            dataitem(CopyLoop; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(Id; Row.Id) { }
                column(Val; Meth.Fail(Row.Mode, Row.Id)) { }
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(CopiesField; Copies) { ApplicationArea = All; Caption = 'Copies'; }
            }
        }

        trigger OnInit()
        begin
            Copies := 1;
        end;
    }

    trigger OnInitReport()
    begin
        Copies := 0;
    end;

    var
        Meth: Codeunit "RPT ColErr Meth2";
        Copies: Integer;
}

report 80279 "RPT ColErr L WordFirst"
{
    WordLayout = './reports/dataset/RceColErrL8.docx';
    RDLCLayout = './_fixtures/layouts/RceColErrL8.rdlc';
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ColErr Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Fail(Row.Mode, Row.Id)) { }
        }
    }

    var
        Meth: Codeunit "RPT ColErr Meth2";
}

report 80280 "RPT ColErr L WordFirstRdlc"
{
    DefaultLayout = RDLC;
    WordLayout = './reports/dataset/RceColErrL9.docx';
    RDLCLayout = './_fixtures/layouts/RceColErrL9.rdlc';
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ColErr Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Fail(Row.Mode, Row.Id)) { }
        }
    }

    var
        Meth: Codeunit "RPT ColErr Meth2";
}

codeunit 80278 "RPT ColErr Layouts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // One row, Id 1, Mode 2: the column source of every report here raises Error('Literal failure').
    local procedure Initialize()
    var
        Row: Record "RPT ColErr Row";
    begin
        Row.DeleteAll();
        Observer.Discard();
        Row.Init();
        Row.Id := 1;
        Row.Mode := 2;
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryStmt(ReportId: Integer; Fmt: ReportFormat; WithRef: Boolean; var TempBlob: Codeunit "Temp Blob")
    var
        Row: Record "RPT ColErr Row";
        RecRef: RecordRef;
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        RecRef.GetTable(Row);
        if WithRef then
            Report.SaveAs(ReportId, '', Fmt, OutStr, RecRef)
        else
            Report.SaveAs(ReportId, '', Fmt, OutStr);
    end;

    [TryFunction]
    local procedure TryBool(ReportId: Integer; Fmt: ReportFormat; WithRef: Boolean; var Ok: Boolean; var TempBlob: Codeunit "Temp Blob")
    var
        Row: Record "RPT ColErr Row";
        RecRef: RecordRef;
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        RecRef.GetTable(Row);
        if WithRef then
            Ok := Report.SaveAs(ReportId, '', Fmt, OutStr, RecRef)
        else
            Ok := Report.SaveAs(ReportId, '', Fmt, OutStr);
    end;

    local procedure Tail(var TempBlob: Codeunit "Temp Blob"; Name: Text; Done: Boolean)
    begin
        Observer.Observe(Name + '|try', Format(Done));
        Observer.ObserveError(Name);
        Observer.Observe(Name + '|output', Format(TempBlob.HasValue()));
    end;

    // Report.SaveAs as a statement, then as Ok := Report.SaveAs, each in a TryFunction.
    local procedure Both(ReportId: Integer; Fmt: ReportFormat; WithRef: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        TempBlob2: Codeunit "Temp Blob";
        Ok: Boolean;
    begin
        ClearLastError();
        Tail(TempBlob, 'stmt', TryStmt(ReportId, Fmt, WithRef, TempBlob));
        ClearLastError();
        Tail(TempBlob2, 'bool', TryBool(ReportId, Fmt, WithRef, Ok, TempBlob2));
        Observer.Observe('bool|ok', Format(Ok));
    end;

    [Test]
    procedure RdlcWord_Xml_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Xml, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcWord_Xml_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Xml, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcWord_Pdf_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Pdf, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcWord_Pdf_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Pdf, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcWord_Excel_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Excel, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcWord_Excel_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Excel, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcWord_Word_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Word, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcWord_Word_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Word, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcWord_Html_NoRecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Html, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcWord_Html_RecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = RDLC, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RdlcWord", ReportFormat::Html, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Xml_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Xml, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Xml_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Xml, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Pdf_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Pdf, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Pdf_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Pdf, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Excel_NoRecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Excel without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Excel, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Excel_RecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Excel with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Excel, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Word_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Word, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Word_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Word, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Html_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Html without a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Html, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordRdlc_Html_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Html with a RecordRef of a report with RDLCLayout and WordLayout, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordRdlc", ReportFormat::Html, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Xml_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml without a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Xml, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Xml_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml with a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Xml, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Pdf_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf without a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Pdf, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Pdf_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf with a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Pdf, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Excel_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel without a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Excel, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Excel_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel with a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Excel, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Word_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word without a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Word, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Word_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word with a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Word, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Html_NoRecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html without a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Html, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothNoDefault_Html_RecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html with a RecordRef of a report with RDLCLayout and WordLayout, no DefaultLayout, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L BothNoDefault", ReportFormat::Html, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Xml_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml without a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Xml, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Xml_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml with a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Xml, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Pdf_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf without a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Pdf, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Pdf_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf with a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Pdf, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Excel_NoRecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Excel without a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Excel, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Excel_RecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Excel with a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Excel, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Word_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word without a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Word, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Word_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word with a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Word, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Html_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Html without a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Html, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordOnly_Html_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Html with a RecordRef of a report with WordLayout only, DefaultLayout = Word, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordOnly", ReportFormat::Html, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Xml_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Xml, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Xml_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Xml, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Pdf_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Pdf, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Pdf_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Pdf, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Excel_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Excel, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Excel_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Excel, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Word_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Word, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Word_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Word, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Html_NoRecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Html, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderRdlc_Html_RecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the RDLC layout, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderRdlc", ReportFormat::Html, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Xml_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Xml, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Xml_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Xml, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Pdf_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Pdf, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Pdf_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Pdf, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Excel_NoRecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Excel without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Excel, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Excel_RecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Excel with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Excel, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Word_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Word, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Word_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Word, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Html_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Html without a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Html, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenderWord_Html_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Html with a RecordRef of a report with a rendering section with an RDLC and a Word layout, DefaultRenderingLayout names the Word layout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L RenderWord", ReportFormat::Html, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Xml_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml without a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Xml, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Xml_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml with a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Xml, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Pdf_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf without a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Pdf, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Pdf_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf with a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Pdf, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Excel_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel without a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Excel, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Excel_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel with a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Excel, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Word_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word without a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Word, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Word_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word with a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Word, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Html_NoRecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html without a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Html, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Partner_Html_RecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html with a RecordRef of a report with as RdlcWord, with EnableExternalImages, WordMergeDataItem, OnInitReport, a request page with OnInit and the column on an Integer item inside the top item, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L Partner", ReportFormat::Html, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Xml_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml without a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Xml, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Xml_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml with a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Xml, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Pdf_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf without a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Pdf, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Pdf_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf with a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Pdf, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Excel_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel without a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Excel, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Excel_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel with a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Excel, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Word_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word without a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Word, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Word_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word with a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Word, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Html_NoRecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html without a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Html, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirst_Html_RecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html with a RecordRef of a report with WordLayout and then RDLCLayout, no DefaultLayout, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirst", ReportFormat::Html, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Xml_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml without a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Xml, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Xml_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Xml with a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Xml, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Pdf_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf without a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Pdf, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Pdf_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Pdf with a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Pdf, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Excel_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel without a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Excel, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Excel_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Excel with a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Excel, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Word_NoRecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word without a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Word, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Word_RecordRef_ColumnError()
    // CLAIM: Report.SaveAs as Word with a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the column error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Word, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal failure');
        Observer.Expect('bool|code', 'ReportSourceExpression');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Html_NoRecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html without a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Html, false);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure WordFirstRdlc_Html_RecordRef_UnsupportedFormat()
    // CLAIM: Report.SaveAs as Html with a RecordRef of a report with WordLayout and then RDLCLayout, DefaultLayout = RDLC, whose column source raises an error, raises the unsupported format error; Ok := Report.SaveAs answers false with the same last error.
    begin
        Initialize();
        Both(Report::"RPT ColErr L WordFirstRdlc", ReportFormat::Html, true);
        Observer.Expect('stmt|try', 'No');
        Observer.Expect('stmt|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('stmt|code', 'ReportUnsupportedFormat');
        Observer.Expect('stmt|output', 'No');
        Observer.Expect('bool|try', 'Yes');
        Observer.Expect('bool|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('bool|code', 'ReportUnsupportedFormat');
        Observer.Expect('bool|output', 'No');
        Observer.Expect('bool|ok', 'No');
        Observer.Verify();
    end;
}
