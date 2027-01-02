// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-targetformat-method
// Scope: in-scope
// Fixtures used: TargetFormatRendering.al (log 74154, reports 74154-74159, report extensions 74154-74156), Assert
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app); the three gave the same values.
//  The ExtBaseProc_* cases (a report extension reads through a procedure of the report) were measured on 28.5 only.
// BC versions: 27, 28, 29
// Facts:
//  - CurrReport.TargetFormat() is the SaveAs format in OnPreReport, OnAfterGetRecord, OnPreRendering and OnPostReport, in a report and in a
//    report extension.
//  - It is None under Run, RunModal and Execute without a request page.
//  - A layout that does not support the format fails before the first trigger: RDLC with Html, Excel with Pdf.
//  - An Excel layout report cannot be started with Run, RunModal or Execute.
//  - On BC 27 the Run, RunModal and Execute cases assert only the triggers up to OnPreRendering: after it the report sends the PDF to a
//    client, and a test session without one fails there.
codeunit 74155 "TF8 TargetFormat Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Trace: Codeunit "TF8 Log";

    [TryFunction]
    local procedure TrySaveAs(ReportId: Integer; OutputFormat: ReportFormat)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(ReportId, '', OutputFormat, OutStr);
    end;

    [TryFunction]
    local procedure TryRun(ReportId: Integer)
    begin
        Report.Run(ReportId, false, false);
    end;

    [TryFunction]
    local procedure TryRunModal(ReportId: Integer)
    begin
        Report.RunModal(ReportId, false, false);
    end;

    [TryFunction]
    local procedure TryExecute(ReportId: Integer)
    begin
        Report.Execute(ReportId, '');
    end;

    [TryFunction]
    local procedure TryInstanceSaveAs()
    var
        Rep: Report "TF8 Rdlc Rpt";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Pdf, OutStr);
    end;

    [TryFunction]
    local procedure TryInstanceRun()
    var
        Rep: Report "TF8 Rdlc Rpt";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Start()
    begin
        Trace.Reset();
        ClearLastError();
        Commit();
    end;

    local procedure CheckOk(Ok: Boolean; ExpectedLog: Text)
    begin
        Assert.IsTrue(Ok, GetLastErrorText());
        Assert.AreEqual(ExpectedLog, Trace.All(), 'trigger log');
    end;

    local procedure CheckError(Ok: Boolean; ExpectedError: Text)
    begin
        Assert.IsFalse(Ok, 'the report start must fail');
        Assert.AreEqual(ExpectedError, GetLastErrorText(), 'error text');
        Assert.AreEqual('', Trace.All(), 'trigger log');
    end;

    // Run, RunModal and Execute: what happens after OnPreRendering on BC 27 depends on whether the session has a client.
    local procedure CheckNoRequestPageRun(Ok: Boolean; LogUpToRendering: Text; FullLog: Text)
    begin
#if BC28PLUS
        CheckOk(Ok, FullLog);
#else
        Assert.AreEqual(LogUpToRendering, CopyStr(Trace.All(), 1, StrLen(LogUpToRendering)), 'trigger log up to OnPreRendering');
#endif
    end;

    local procedure SaveAsOk(ReportId: Integer; OutputFormat: ReportFormat; ExpectedLog: Text)
    begin
        Start();
        CheckOk(TrySaveAs(ReportId, OutputFormat), ExpectedLog);
    end;

    local procedure SaveAsError(ReportId: Integer; OutputFormat: ReportFormat; ExpectedError: Text)
    begin
        Start();
        CheckError(TrySaveAs(ReportId, OutputFormat), ExpectedError);
    end;

    local procedure RunIt(ReportId: Integer; LogUpToRendering: Text; FullLog: Text)
    begin
        Start();
        CheckNoRequestPageRun(TryRun(ReportId), LogUpToRendering, FullLog);
    end;

    local procedure RunModalIt(ReportId: Integer; LogUpToRendering: Text; FullLog: Text)
    begin
        Start();
        CheckNoRequestPageRun(TryRunModal(ReportId), LogUpToRendering, FullLog);
    end;

    local procedure ExecuteIt(ReportId: Integer; LogUpToRendering: Text; FullLog: Text)
    begin
        Start();
        CheckNoRequestPageRun(TryExecute(ReportId), LogUpToRendering, FullLog);
    end;

    [Test]
    procedure Rdlc_SaveAsPdf()
    begin
        SaveAsOk(Report::"TF8 Rdlc Rpt", ReportFormat::Pdf, 'pre=Pdf;rec=Pdf;render=Pdf;post=Pdf;');
    end;

    [Test]
    procedure Rdlc_SaveAsWord()
    begin
        SaveAsOk(Report::"TF8 Rdlc Rpt", ReportFormat::Word, 'pre=Word;rec=Word;render=Word;post=Word;');
    end;

    [Test]
    procedure Rdlc_SaveAsExcel()
    begin
        SaveAsOk(Report::"TF8 Rdlc Rpt", ReportFormat::Excel, 'pre=Excel;rec=Excel;render=Excel;post=Excel;');
    end;

    [Test]
    procedure Rdlc_SaveAsXml()
    begin
        SaveAsOk(Report::"TF8 Rdlc Rpt", ReportFormat::Xml, 'pre=Xml;rec=Xml;render=Xml;post=Xml;');
    end;

    [Test]
    procedure Rdlc_SaveAsHtml()
    begin
        SaveAsError(Report::"TF8 Rdlc Rpt", ReportFormat::Html, 'The Html output format is not supported by the current report layout format.');
    end;

    [Test]
    procedure Rdlc_Run()
    begin
        RunIt(Report::"TF8 Rdlc Rpt", 'pre=None;rec=None;render=None;', 'pre=None;rec=None;render=None;post=None;');
    end;

    [Test]
    procedure Rdlc_RunModal()
    begin
        RunModalIt(Report::"TF8 Rdlc Rpt", 'pre=None;rec=None;render=None;', 'pre=None;rec=None;render=None;post=None;');
    end;

    [Test]
    procedure Rdlc_Execute()
    begin
        ExecuteIt(Report::"TF8 Rdlc Rpt", 'pre=None;rec=None;render=None;', 'pre=None;rec=None;render=None;post=None;');
    end;

    [Test]
    procedure Rdlc_InstanceSaveAsPdf()
    begin
        Start();
        CheckOk(TryInstanceSaveAs(), 'pre=Pdf;rec=Pdf;render=Pdf;post=Pdf;');
    end;

    [Test]
    procedure Rdlc_InstanceRun()
    begin
        Start();
        CheckNoRequestPageRun(TryInstanceRun(), 'pre=None;rec=None;render=None;', 'pre=None;rec=None;render=None;post=None;');
    end;

    [Test]
    procedure Word_SaveAsPdf()
    begin
        SaveAsOk(Report::"TF8 Word Rpt", ReportFormat::Pdf, 'pre=Pdf;rec=Pdf;render=Pdf;post=Pdf;');
    end;

    [Test]
    procedure Word_SaveAsWord()
    begin
        SaveAsOk(Report::"TF8 Word Rpt", ReportFormat::Word, 'pre=Word;rec=Word;render=Word;post=Word;');
    end;

    [Test]
    procedure Word_SaveAsHtml()
    begin
        SaveAsOk(Report::"TF8 Word Rpt", ReportFormat::Html, 'pre=Html;rec=Html;render=Html;post=Html;');
    end;

    [Test]
    procedure Word_SaveAsXml()
    begin
        SaveAsOk(Report::"TF8 Word Rpt", ReportFormat::Xml, 'pre=Xml;rec=Xml;render=Xml;post=Xml;');
    end;

    [Test]
    procedure Word_Run()
    begin
        RunIt(Report::"TF8 Word Rpt", 'pre=None;rec=None;render=None;', 'pre=None;rec=None;render=None;post=None;');
    end;

    [Test]
    procedure Word_RunModal()
    begin
        RunModalIt(Report::"TF8 Word Rpt", 'pre=None;rec=None;render=None;', 'pre=None;rec=None;render=None;post=None;');
    end;

    [Test]
    procedure Word_Execute()
    begin
        ExecuteIt(Report::"TF8 Word Rpt", 'pre=None;rec=None;render=None;', 'pre=None;rec=None;render=None;post=None;');
    end;

    [Test]
    procedure Excel_SaveAsExcel()
    begin
        SaveAsOk(Report::"TF8 Excel Rpt", ReportFormat::Excel, 'pre=Excel;rec=Excel;render=Excel;post=Excel;');
    end;

    [Test]
    procedure Excel_SaveAsXml()
    begin
        SaveAsOk(Report::"TF8 Excel Rpt", ReportFormat::Xml, 'pre=Xml;rec=Xml;render=Xml;post=Xml;');
    end;

    [Test]
    procedure Excel_SaveAsPdf()
    begin
        SaveAsError(Report::"TF8 Excel Rpt", ReportFormat::Pdf, 'The Pdf output format is not supported by the current report layout format.');
    end;

    [Test]
    procedure Excel_Run()
    begin
        Start();
        CheckError(TryRun(Report::"TF8 Excel Rpt"), 'The current report operation is not supported for Excel Layout reports.');
    end;

    [Test]
    procedure Excel_RunModal()
    begin
        Start();
        CheckError(TryRunModal(Report::"TF8 Excel Rpt"), 'The current report operation is not supported for Excel Layout reports.');
    end;

    [Test]
    procedure Excel_Execute()
    begin
        Start();
        CheckError(TryExecute(Report::"TF8 Excel Rpt"), 'The current report operation is not supported for Excel Layout reports.');
    end;

    [Test]
    procedure ExtGuard_SaveAsPdf()
    begin
        SaveAsOk(Report::"TF8 Guard Rpt", ReportFormat::Pdf, 'ext.pre=Pdf;ext.render=Pdf;ext.passed;ext.post=Pdf;');
    end;

    [Test]
    procedure ExtGuard_SaveAsWord()
    begin
        SaveAsOk(Report::"TF8 Guard Rpt", ReportFormat::Word, 'ext.pre=Word;ext.render=Word;ext.post=Word;');
    end;

    [Test]
    procedure ExtGuard_SaveAsExcel()
    begin
        SaveAsOk(Report::"TF8 Guard Rpt", ReportFormat::Excel, 'ext.pre=Excel;ext.render=Excel;ext.post=Excel;');
    end;

    [Test]
    procedure ExtGuard_SaveAsXml()
    begin
        SaveAsOk(Report::"TF8 Guard Rpt", ReportFormat::Xml, 'ext.pre=Xml;ext.render=Xml;ext.post=Xml;');
    end;

    [Test]
    procedure ExtGuard_Run()
    begin
        RunIt(Report::"TF8 Guard Rpt", 'ext.pre=None;ext.render=None;', 'ext.pre=None;ext.render=None;ext.post=None;');
    end;

    [Test]
    procedure ExtGuard_RunModal()
    begin
        RunModalIt(Report::"TF8 Guard Rpt", 'ext.pre=None;ext.render=None;', 'ext.pre=None;ext.render=None;ext.post=None;');
    end;

    [Test]
    procedure ExtGuard_Execute()
    begin
        ExecuteIt(Report::"TF8 Guard Rpt", 'ext.pre=None;ext.render=None;', 'ext.pre=None;ext.render=None;ext.post=None;');
    end;

    [Test]
    procedure ExtInList_SaveAsPdf()
    begin
        SaveAsOk(Report::"TF8 InList Rpt", ReportFormat::Pdf, 'ext.render=Pdf;ext.passed;');
    end;

    [Test]
    procedure ExtInList_SaveAsWord()
    begin
        SaveAsOk(Report::"TF8 InList Rpt", ReportFormat::Word, 'ext.render=Word;');
    end;

    [Test]
    procedure ExtInList_SaveAsExcel()
    begin
        SaveAsOk(Report::"TF8 InList Rpt", ReportFormat::Excel, 'ext.render=Excel;');
    end;

    [Test]
    procedure ExtInList_SaveAsXml()
    begin
        SaveAsOk(Report::"TF8 InList Rpt", ReportFormat::Xml, 'ext.render=Xml;');
    end;

    [Test]
    procedure ExtInList_Run()
    begin
        RunIt(Report::"TF8 InList Rpt", 'ext.render=None;ext.passed;', 'ext.render=None;ext.passed;');
    end;

    [Test]
    procedure ExtInList_Execute()
    begin
        ExecuteIt(Report::"TF8 InList Rpt", 'ext.render=None;ext.passed;', 'ext.render=None;ext.passed;');
    end;

    [Test]
    procedure ExtBaseProc_SaveAsPdf()
    begin
        SaveAsOk(Report::"TF8 BaseProc Rpt", ReportFormat::Pdf, 'ext.pre=Pdf;ext.render=Pdf;ext.post=Pdf;');
    end;

    [Test]
    procedure ExtBaseProc_SaveAsXml()
    begin
        SaveAsOk(Report::"TF8 BaseProc Rpt", ReportFormat::Xml, 'ext.pre=Xml;ext.render=Xml;ext.post=Xml;');
    end;

    [Test]
    procedure ExtBaseProc_Run()
    begin
        RunIt(Report::"TF8 BaseProc Rpt", 'ext.pre=None;ext.render=None;', 'ext.pre=None;ext.render=None;ext.post=None;');
    end;
}
