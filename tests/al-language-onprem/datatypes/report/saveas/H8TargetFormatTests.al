// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-targetformat-method
// Scope: in-scope (OnPrem only: the Report.SaveAs... methods that take a file name are Scope = OnPrem)
// Fixtures used: H8HtmlSaveMatrixFixtures.al, table "H8 Row" of H8HtmlSaveFixtures.al, Assert
// Probe (al-runner issue 8074): CurrReport.TargetFormat() in every trigger.
// BC versions: 27 - 29
// Observed on BC 28.5 with a standalone app.
// Matrix: save kind (stream, server file; Pdf, Word, Excel, Html, Xml) x trigger (OnInitReport, OnPreReport,
//   OnPreDataItem, OnAfterGetRecord, a procedure called from it, OnPostDataItem, OnPreRendering, OnPostReport) x
//   declaration (one RDLC, RDLC and Word, legacy RDLCLayout). Each trigger writes its name and the first two letters of
//   the format (No = None, Pd, Wo, Ex, Xm).
// Not measured: BC 27 and 29 (corpus CI runs them).

codeunit 98972 "H8 TargetFormat Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "H8 Format Log";

    // OnInitReport reads None; every later trigger reads the format of the save. The Html save fails after OnInitReport.
    local procedure Saved(Name: Text; F: Text): Text
    begin
        exit(Name + StrSubstNo('=T[init=No,pre=%1,predata=%1,rec=%1,proc=%1,postdata=%1,render=%1,post=%1,] ', F));
    end;

    local procedure Expected(P: Text): Text
    begin
        exit(Saved(P + 'Pdf', 'Pd') + Saved(P + 'Word', 'Wo') + Saved(P + 'Excel', 'Ex') +
          P + 'Html=F{ReportUnsupportedFormat}[init=No,] ' + Saved(P + 'Xml', 'Xm'));
    end;

    local procedure NewName(Extension: Text): Text
    var
        FileName: Text;
    begin
        FileName := TemporaryPath() + 'h8-8074-format.' + Extension;
        if File.Exists(FileName) then
            File.Erase(FileName);
        exit(FileName);
    end;

    local procedure Done(Name: Text; Res: Boolean): Text
    var
        Cell: Text;
    begin
        if Res then
            Cell := Name + '=T'
        else
            Cell := Name + '=F';
        if GetLastErrorText() <> '' then
            Cell += '{' + GetLastErrorCode() + '}';
        exit(Cell + '[' + Log.Take() + '] ');
    end;

    local procedure Stream(Name: Text; Id: Integer; F: ReportFormat): Text
    var
        TB: Record "H8 Row" temporary;
        O: OutStream;
    begin
        Commit();
        Log.Take();
        ClearLastError();
        TB.Data.CreateOutStream(O);
        exit(Done(Name, Report.SaveAs(Id, '', F, O)));
    end;

    local procedure ServerFile(Name: Text; Id: Integer; F: ReportFormat): Text
    var
        Res: Boolean;
    begin
        Commit();
        Log.Take();
        ClearLastError();
        case F of
            ReportFormat::Pdf:
                Res := Report.SaveAsPdf(Id, NewName('pdf'));
            ReportFormat::Word:
                Res := Report.SaveAsWord(Id, NewName('docx'));
            ReportFormat::Excel:
                Res := Report.SaveAsExcel(Id, NewName('xlsx'));
            ReportFormat::Html:
                Res := Report.SaveAsHtml(Id, NewName('html'));
            ReportFormat::Xml:
                Res := Report.SaveAsXml(Id, NewName('xml'));
        end;
        exit(Done(Name, Res));
    end;

    local procedure Streams(Id: Integer): Text
    begin
        exit(Stream('sPdf', Id, ReportFormat::Pdf) + Stream('sWord', Id, ReportFormat::Word) + Stream('sExcel', Id, ReportFormat::Excel) +
          Stream('sHtml', Id, ReportFormat::Html) + Stream('sXml', Id, ReportFormat::Xml));
    end;

    local procedure ServerFiles(Id: Integer): Text
    begin
        exit(ServerFile('fPdf', Id, ReportFormat::Pdf) + ServerFile('fWord', Id, ReportFormat::Word) +
          ServerFile('fExcel', Id, ReportFormat::Excel) + ServerFile('fHtml', Id, ReportFormat::Html) +
          ServerFile('fXml', Id, ReportFormat::Xml));
    end;

    [Test]
    procedure Rdlc_Stream()
    begin
        Assert.AreEqual(Expected('s'), Streams(Report::"H8 F Rdlc"), 'cells');
    end;

    [Test]
    procedure Rdlc_ServerFile()
    begin
        Assert.AreEqual(Expected('f'), ServerFiles(Report::"H8 F Rdlc"), 'cells');
    end;

    [Test]
    procedure RdlcWord_Stream()
    begin
        Assert.AreEqual(Expected('s'), Streams(Report::"H8 F RdlcWord"), 'cells');
    end;

    [Test]
    procedure RdlcWord_ServerFile()
    begin
        Assert.AreEqual(Expected('f'), ServerFiles(Report::"H8 F RdlcWord"), 'cells');
    end;

    [Test]
    procedure Legacy_Stream()
    begin
        Assert.AreEqual(Expected('s'), Streams(Report::"H8 F Legacy"), 'cells');
    end;

    [Test]
    procedure Legacy_ServerFile()
    begin
        Assert.AreEqual(Expected('f'), ServerFiles(Report::"H8 F Legacy"), 'cells');
    end;
}
