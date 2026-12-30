// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveashtml-method
// Scope: in-scope (OnPrem only: the Report.SaveAs... methods that take a file name are Scope = OnPrem)
// Fixtures used: H8HtmlSaveFixtures.al, Assert
// Probe (al-runner issue 8074): saving a report as Html when its layouts cannot produce Html, and CurrReport.TargetFormat()
//   on a save to a file name.
// BC versions: 27 - 29
// Observed on BC 28.5 with a standalone app. An outside reporter measured the same values on 27.5 and 29.2 for the cells
//   both measured.
// Each expected value is: result | error code | error text | triggers that ran | the row of "H8 Row" exists | output written.
// Facts:
//  - The Html save of a report with only an RDLC layout runs OnInitReport and then fails; OnPreReport does not run.
//    The same holds with a Word layout next to the RDLC default layout.
//  - An error in OnInitReport replaces the unsupported-format error. CurrReport.Quit in OnInitReport ends the save without
//    an error. A row that OnInitReport inserted is still there after the failed save.
//  - A report without any layout runs OnInitReport and then fails with ReportNoLayout, for Pdf too.
//  - CurrReport.TargetFormat() is None in OnInitReport and the save format in the later triggers.
// Not measured: a row inserted by OnInitReport when the save is called inside a TryFunction (the insert itself is refused
//   there); request page; ProcessingOnly.

codeunit 98950 "H8 Html Save Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "H8 Log";
        UnsupportedTxt: Label 'ReportUnsupportedFormat|The Html output format is not supported by the current report layout format.', Locked = true;
        NoLayoutTxt: Label 'ReportNoLayout|Report 98956 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.', Locked = true;
        BoomTxt: Label 'Dialog|init boom', Locked = true;
        NoErrorTxt: Label '|', Locked = true;
        PdfTriggersTxt: Label 'init=None;pre=Pdf;predata=Pdf;rec=Pdf;postdata=Pdf;render=Pdf;post=Pdf;', Locked = true;

    local procedure Start()
    var
        Row: Record "H8 Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
    end;

    local procedure Check(Result: Text; Error: Text; Triggers: Text; RowExists: Boolean; Written: Boolean; ActualResult: Text; ActualWritten: Boolean)
    var
        Row: Record "H8 Row";
        ActualError: Text;
    begin
        ActualError := GetLastErrorCode() + '|' + GetLastErrorText();
        Assert.AreEqual(
            Result + '|' + Error + '|' + Triggers + '|' + Format(RowExists, 0, 9) + '|' + Format(Written, 0, 9),
            ActualResult + '|' + ActualError + '|' + Log.Take() + '|' + Format(Row.Get('INIT'), 0, 9) + '|' + Format(ActualWritten, 0, 9),
            'result|code|text|triggers|row|written');
    end;

    local procedure Stream(Id: Integer; F: ReportFormat; Result: Text; Error: Text; Triggers: Text; RowExists: Boolean; Written: Boolean)
    var
        TB: Record "H8 Row" temporary;
        O: OutStream;
        Res: Text;
    begin
        Start();
        TB.Data.CreateOutStream(O);
        Res := Format(Report.SaveAs(Id, '', F, O), 0, 9);
        Check(Result, Error, Triggers, RowExists, Written, Res, TB.Data.HasValue());
    end;

    // The save is a statement, so a failure raises an error here.
    local procedure Statement(Id: Integer; Error: Text; Triggers: Text)
    var
        TB: Record "H8 Row" temporary;
        O: OutStream;
    begin
        Start();
        TB.Data.CreateOutStream(O);
        asserterror Report.SaveAs(Id, '', ReportFormat::Html, O);
        Check('raised', Error, Triggers, false, false, 'raised', TB.Data.HasValue());
    end;

    [TryFunction]
    local procedure TryStream(Id: Integer; var O: OutStream)
    begin
        Report.SaveAs(Id, '', ReportFormat::Html, O);
    end;

    local procedure InTry(Id: Integer; Result: Text; Error: Text; Triggers: Text)
    var
        TB: Record "H8 Row" temporary;
        O: OutStream;
        Res: Text;
    begin
        Start();
        TB.Data.CreateOutStream(O);
        Res := Format(TryStream(Id, O), 0, 9);
        Check(Result, Error, Triggers, false, false, Res, TB.Data.HasValue());
    end;

    local procedure NewName(Name: Text): Text
    var
        FileName: Text;
    begin
        FileName := TemporaryPath() + 'h8-8074-' + Name;
        if File.Exists(FileName) then
            File.Erase(FileName);
        exit(FileName);
    end;

    local procedure HtmlFile(Id: Integer; Error: Text; Triggers: Text; RowExists: Boolean)
    var
        F: Text;
        Res: Text;
    begin
        Start();
        F := NewName('a.html');
        Res := Format(Report.SaveAsHtml(Id, F), 0, 9);
        Check('false', Error, Triggers, RowExists, false, Res, File.Exists(F));
    end;

    local procedure PdfFile(Id: Integer; Triggers: Text)
    var
        F: Text;
        Res: Text;
    begin
        Start();
        F := NewName('a.pdf');
        Res := Format(Report.SaveAsPdf(Id, F), 0, 9);
        Check('true', NoErrorTxt, Triggers, false, true, Res, File.Exists(F));
    end;

    local procedure WordFile(Id: Integer; Triggers: Text)
    var
        F: Text;
        Res: Text;
    begin
        Start();
        F := NewName('a.docx');
        Res := Format(Report.SaveAsWord(Id, F), 0, 9);
        Check('true', NoErrorTxt, Triggers, false, true, Res, File.Exists(F));
    end;

    local procedure ExcelFile(Id: Integer; Triggers: Text)
    var
        F: Text;
        Res: Text;
    begin
        Start();
        F := NewName('a.xlsx');
        Res := Format(Report.SaveAsExcel(Id, F), 0, 9);
        Check('true', NoErrorTxt, Triggers, false, true, Res, File.Exists(F));
    end;

    [Test]
    procedure Rdlc_Stream_Html()
    begin
        Stream(Report::"H8 Rdlc", ReportFormat::Html, 'false', UnsupportedTxt, 'init=None;', false, false);
    end;

    [Test]
    procedure Rdlc_Statement_Html()
    begin
        Statement(Report::"H8 Rdlc", UnsupportedTxt, 'init=None;');
    end;

    [Test]
    procedure Rdlc_TryFunction_Html()
    begin
        InTry(Report::"H8 Rdlc", 'false', UnsupportedTxt, 'init=None;');
    end;

    [Test]
    procedure Rdlc_RecordRef_Html()
    var
        TB: Record "H8 Row" temporary;
        I: Record Integer;
        RR: RecordRef;
        O: OutStream;
        Res: Text;
    begin
        Start();
        TB.Data.CreateOutStream(O);
        I.SetRange(Number, 1);
        RR.GetTable(I);
        Res := Format(Report.SaveAs(Report::"H8 Rdlc", '', ReportFormat::Html, O, RR), 0, 9);
        Check('false', UnsupportedTxt, 'init=None;', false, false, Res, TB.Data.HasValue());
    end;

    [Test]
    procedure Rdlc_RecordRefStatement_Html()
    var
        TB: Record "H8 Row" temporary;
        I: Record Integer;
        RR: RecordRef;
        O: OutStream;
    begin
        Start();
        TB.Data.CreateOutStream(O);
        I.SetRange(Number, 1);
        RR.GetTable(I);
        asserterror Report.SaveAs(Report::"H8 Rdlc", '', ReportFormat::Html, O, RR);
        Check('raised', UnsupportedTxt, 'init=None;', false, false, 'raised', TB.Data.HasValue());
    end;

    [Test]
    procedure Rdlc_Variable_Html()
    var
        TB: Record "H8 Row" temporary;
        Rep: Report "H8 Rdlc";
        O: OutStream;
        Res: Text;
    begin
        Start();
        TB.Data.CreateOutStream(O);
        Res := Format(Rep.SaveAs('', ReportFormat::Html, O), 0, 9);
        Check('false', UnsupportedTxt, 'init=None;', false, false, Res, TB.Data.HasValue());
    end;

    [Test]
    procedure Rdlc_VariableStatement_Html()
    var
        TB: Record "H8 Row" temporary;
        Rep: Report "H8 Rdlc";
        O: OutStream;
    begin
        Start();
        TB.Data.CreateOutStream(O);
        asserterror Rep.SaveAs('', ReportFormat::Html, O);
        Check('raised', UnsupportedTxt, 'init=None;', false, false, 'raised', TB.Data.HasValue());
    end;

    [Test]
    procedure Rdlc_SaveAsHtml()
    begin
        HtmlFile(Report::"H8 Rdlc", UnsupportedTxt, 'init=None;', false);
    end;

    [Test]
    procedure Rdlc_SaveAsHtmlStatement()
    var
        F: Text;
    begin
        Start();
        F := NewName('a.html');
        asserterror Report.SaveAsHtml(Report::"H8 Rdlc", F);
        Check('raised', UnsupportedTxt, 'init=None;', false, false, 'raised', File.Exists(F));
    end;

    [Test]
    procedure Rdlc_SaveAsHtmlRecord()
    var
        I: Record Integer;
        F: Text;
        Res: Text;
    begin
        Start();
        F := NewName('a.html');
        I.SetRange(Number, 1);
        Res := Format(Report.SaveAsHtml(Report::"H8 Rdlc", F, I), 0, 9);
        Check('false', UnsupportedTxt, 'init=None;', false, false, Res, File.Exists(F));
    end;

    [Test]
    procedure Rdlc_VariableSaveAsHtml()
    var
        Rep: Report "H8 Rdlc";
        F: Text;
        Res: Text;
    begin
        Start();
        F := NewName('a.html');
        Res := Format(Rep.SaveAsHtml(F), 0, 9);
        Check('false', UnsupportedTxt, 'init=None;', false, false, Res, File.Exists(F));
    end;

    [Test]
    procedure Rdlc_Stream_Pdf()
    begin
        Stream(Report::"H8 Rdlc", ReportFormat::Pdf, 'true', NoErrorTxt, PdfTriggersTxt, false, true);
    end;

    [Test]
    procedure Rdlc_SaveAsPdf()
    begin
        PdfFile(Report::"H8 Rdlc", PdfTriggersTxt);
    end;

    [Test]
    procedure Rdlc_SaveAsPdfRecord()
    var
        I: Record Integer;
        F: Text;
        Res: Text;
    begin
        Start();
        F := NewName('a.pdf');
        I.SetRange(Number, 1);
        Res := Format(Report.SaveAsPdf(Report::"H8 Rdlc", F, I), 0, 9);
        Check('true', NoErrorTxt, PdfTriggersTxt, false, true, Res, File.Exists(F));
    end;

    [Test]
    procedure Rdlc_VariableSaveAsPdf()
    var
        Rep: Report "H8 Rdlc";
        F: Text;
        Res: Text;
    begin
        Start();
        F := NewName('a.pdf');
        Res := Format(Rep.SaveAsPdf(F), 0, 9);
        Check('true', NoErrorTxt, PdfTriggersTxt, false, true, Res, File.Exists(F));
    end;

    [Test]
    procedure Rdlc_SaveAsWord()
    begin
        WordFile(Report::"H8 Rdlc", 'init=None;pre=Word;predata=Word;rec=Word;postdata=Word;render=Word;post=Word;');
    end;

    [Test]
    procedure Rdlc_SaveAsExcel()
    begin
        ExcelFile(Report::"H8 Rdlc", 'init=None;pre=Excel;predata=Excel;rec=Excel;postdata=Excel;render=Excel;post=Excel;');
    end;

    [Test]
    procedure Word_SaveAsWord()
    begin
        WordFile(Report::"H8 Word", 'init=None;pre=Word;rec=Word;render=Word;post=Word;');
    end;

    [Test]
    procedure Excel_SaveAsExcel()
    begin
        ExcelFile(Report::"H8 Excel", 'init=None;pre=Excel;rec=Excel;render=Excel;post=Excel;');
    end;

    [Test]
    procedure Legacy_Stream_Html()
    begin
        Stream(Report::"H8 Legacy", ReportFormat::Html, 'false', UnsupportedTxt, 'init;', false, false);
    end;

    [Test]
    procedure Legacy_Statement_Html()
    begin
        Statement(Report::"H8 Legacy", UnsupportedTxt, 'init;');
    end;

    [Test]
    procedure Legacy_SaveAsHtml()
    begin
        HtmlFile(Report::"H8 Legacy", UnsupportedTxt, 'init;', false);
    end;

    [Test]
    procedure RdlcWord_Stream_Html()
    begin
        Stream(Report::"H8 RdlcWord", ReportFormat::Html, 'false', UnsupportedTxt, 'init;', false, false);
    end;

    [Test]
    procedure RdlcWord_Statement_Html()
    begin
        Statement(Report::"H8 RdlcWord", UnsupportedTxt, 'init;');
    end;

    [Test]
    procedure RdlcWord_SaveAsHtml()
    begin
        HtmlFile(Report::"H8 RdlcWord", UnsupportedTxt, 'init;', false);
    end;

    [Test]
    procedure RdlcWord_Stream_Pdf()
    begin
        Stream(Report::"H8 RdlcWord", ReportFormat::Pdf, 'true', NoErrorTxt, 'init;pre=Pdf;post=Pdf;', false, true);
    end;

    [Test]
    procedure RdlcWord_SaveAsPdf()
    begin
        PdfFile(Report::"H8 RdlcWord", 'init;pre=Pdf;post=Pdf;');
    end;

    [Test]
    procedure RdlcWord_SaveAsWord()
    begin
        WordFile(Report::"H8 RdlcWord", 'init;pre=Word;post=Word;');
    end;

    [Test]
    procedure InitError_Stream_Html()
    begin
        Stream(Report::"H8 InitError", ReportFormat::Html, 'false', BoomTxt, 'init;', false, false);
    end;

    [Test]
    procedure InitError_Statement_Html()
    begin
        Statement(Report::"H8 InitError", BoomTxt, 'init;');
    end;

    [Test]
    procedure InitError_SaveAsHtml()
    begin
        HtmlFile(Report::"H8 InitError", BoomTxt, 'init;', false);
    end;

    [Test]
    procedure InitError_Stream_Pdf()
    begin
        Stream(Report::"H8 InitError", ReportFormat::Pdf, 'false', BoomTxt, 'init;', false, false);
    end;

    [Test]
    procedure InitQuit_Stream_Html()
    begin
        Stream(Report::"H8 InitQuit", ReportFormat::Html, 'false', NoErrorTxt, 'init;', false, false);
    end;

    // The TryFunction answers true: the save that Quit ends raises no error.
    [Test]
    procedure InitQuit_TryFunction_Html()
    begin
        InTry(Report::"H8 InitQuit", 'true', NoErrorTxt, 'init;');
    end;

    [Test]
    procedure InitQuit_SaveAsHtml()
    begin
        HtmlFile(Report::"H8 InitQuit", NoErrorTxt, 'init;', false);
    end;

    [Test]
    procedure InitQuit_Stream_Pdf()
    begin
        Stream(Report::"H8 InitQuit", ReportFormat::Pdf, 'false', NoErrorTxt, 'init;', false, false);
    end;

    [Test]
    procedure InitWrite_Stream_Html()
    begin
        Stream(Report::"H8 InitWrite", ReportFormat::Html, 'false', UnsupportedTxt, 'init;', true, false);
    end;

    // asserterror rolls the row back.
    [Test]
    procedure InitWrite_Statement_Html()
    begin
        Statement(Report::"H8 InitWrite", UnsupportedTxt, 'init;');
    end;

    [Test]
    procedure InitWrite_SaveAsHtml()
    begin
        HtmlFile(Report::"H8 InitWrite", UnsupportedTxt, 'init;', true);
    end;

    [Test]
    procedure InitWrite_Stream_Pdf()
    begin
        Stream(Report::"H8 InitWrite", ReportFormat::Pdf, 'true', NoErrorTxt, 'init;pre;post;', true, true);
    end;

    [Test]
    procedure NoLayout_Stream_Html()
    begin
        Stream(Report::"H8 NoLayout", ReportFormat::Html, 'false', NoLayoutTxt, 'init;', false, false);
    end;

    [Test]
    procedure NoLayout_Statement_Html()
    begin
        Statement(Report::"H8 NoLayout", NoLayoutTxt, 'init;');
    end;

    [Test]
    procedure NoLayout_SaveAsHtml()
    begin
        HtmlFile(Report::"H8 NoLayout", NoLayoutTxt, 'init;', false);
    end;

    [Test]
    procedure NoLayout_Stream_Pdf()
    begin
        Stream(Report::"H8 NoLayout", ReportFormat::Pdf, 'false', NoLayoutTxt, 'init;', false, false);
    end;

    [Test]
    procedure Ext_Stream_Html()
    begin
        Stream(Report::"H8 ExtBase", ReportFormat::Html, 'false', UnsupportedTxt, 'init;', false, false);
    end;

    [Test]
    procedure Ext_SaveAsHtml()
    begin
        HtmlFile(Report::"H8 ExtBase", UnsupportedTxt, 'init;', false);
    end;

    [Test]
    procedure Ext_Stream_Pdf()
    begin
        Stream(Report::"H8 ExtBase", ReportFormat::Pdf, 'true', NoErrorTxt, 'init;pre;extpre;post;extpost;', false, true);
    end;
}
