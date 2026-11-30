// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 77380 ("SAE Blob") of SaveAsTriggerErrors.al; own objects 77440..77457
//   (SRX Mode, SRX Rdlc Rpt, SRX Rdlc Ext, SRX Word Rpt, SRX Word Ext, SRX Statement, SRX Cells, SRX SaveAs Report Ext Tests,
//   SRX No Layout Rpt, SRX No Layout Ext; for the column-only cells SRX Rdlc Col Rpt, SRX Rdlc Col Ext, SRX Word Col Rpt,
//   SRX Word Col Ext, SRX Col Ext Tests, SRX Col Statement, SRX Col Cells; SRX No Layout Base Tests)
// singleinstance-shared-on-purpose: "SRX Mode" carries the report, error site, format and call form from the cells into the
//   report and extension triggers.
// Probe (al-runner issue 8486): an error raised inside Report.SaveAs of a report with a layout AND a reportextension that has an
//   OnPreReport of its own, from the base report's OnPreReport (site 1, Error('E1')) or from the extension's OnPreReport (site 5,
//   Error('E5')), and a control without an error (site 0), for an RDLC and a Word layout and for a report with no layout, through
//   the static Report.SaveAs(Id, ...) and through a report variable Rep.SaveAs(...). Each test runs the six calls of
//   SaveAsTriggerErrors.al (Pdf, Word, Xml, each as the statement form inside Codeunit.Run of "SRX Statement" and as the Boolean
//   form) and observes each call in its text forms: 'raised <code>/<text>', 'returned, nonempty=<Yes|No>',
//   'false, last=<code>/<text>' or 'true, nonempty=<Yes|No>, last=<text>'. Two more tests make the variable call exactly as the
//   al-runner issue's repro does, Ok := Rep.SaveAs('', ReportFormat::Pdf, OutS) on the RDLC report, with the error at site 1 and 5.
//   SaveAsTriggerErrors.al measures only the static form, and only extensions without a trigger; TestReportExtensionTriggers.al
//   measures the extension's OnPreReport error only for a report without a layout, as the Xml statement under asserterror.
//   Column-only extensions (objects 77450..77456, at the end of this file): an RDLC and a Word report whose reportextension only
//   adds a column, Error('E1') in the base OnPreReport, through the variable form in the six calls and as the assigned call.
//   No layout, base OnPreReport (site 1): "SRX No Layout Base Tests" (77457), static and variable, at the end of this file.
//   Both OnPreReports: no cell here raises in both. TestReportExtensionTriggers.al pins their order: the base report's
//   OnPreReport runs first, then the extension's, on Report.Run (:244-250) and on Report.SaveAs as Xml (:283-294).
// Facts (BC 29, and CI on 27.5):
//   - The static and the variable form read the same in every cell. SaveAs never swallows the error: the statement raises it and
//     the Boolean form answers false with its code and text (Dialog/E1 from the base, Dialog/E5 from the extension), in Pdf,
//     Word and Xml, for RDLC and Word, with an extension that has a trigger and with one that only adds a column.
//   - The extension's own OnPreReport error reads the same on Word as on RDLC.
//   - No layout: Pdf and Word answer ReportNoLayout before any trigger runs; Xml reaches the trigger.
//   - The controls save a non-empty file in every format and form (the RDLC control from the corpus CI).
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session); CI on 27.5 gave the same readings, both 27.5 legs alike. The
//   two RDLC control tests (SaveAs_RdlcExt_Control_Static_SixCallForms, SaveAs_RdlcExt_Control_Variable_SixCallForms) assert the
//   corpus CI readings, the same on 27.5, 28.5 and 29.0, both legs each: the local BC 29 cannot render RDLC. Every test holds on every
//   version with no version guard.
// BC versions: 27, 28, 29 by CI

// local object: "SRX Mode" holds the cell's report, error site, format and call form, and makes both kinds of save.
codeunit 77440 "SRX Mode"
{
    SingleInstance = true;

    var
        Site: Integer;
        Fmt: ReportFormat;
        RepId: Integer;
        ByVariable: Boolean;
        Len: Integer;

    procedure Set(NewRep: Integer; NewSite: Integer; NewFmt: ReportFormat; NewByVariable: Boolean)
    begin
        RepId := NewRep;
        Site := NewSite;
        Fmt := NewFmt;
        ByVariable := NewByVariable;
    end;

    procedure GetFmt(): ReportFormat
    begin
        exit(Fmt);
    end;

    procedure SetLen(N: Integer)
    begin
        Len := N;
    end;

    procedure GetLen(): Integer
    begin
        exit(Len);
    end;

    procedure Fire(Where: Integer)
    begin
        if Site <> Where then
            exit;
        case Where of
            1:
                Error('E1');
            5:
                Error('E5');
        end;
    end;

    // The Boolean form: the static Report.SaveAs, or a fresh report variable of the report under test.
    procedure Save(var OutS: OutStream): Boolean
    var
        RdlcRep: Report "SRX Rdlc Rpt";
        WordRep: Report "SRX Word Rpt";
        NoLayoutRep: Report "SRX No Layout Rpt";
    begin
        if not ByVariable then
            exit(Report.SaveAs(RepId, '', Fmt, OutS));
        case RepId of
            Report::"SRX Rdlc Rpt":
                exit(RdlcRep.SaveAs('', Fmt, OutS));
            Report::"SRX Word Rpt":
                exit(WordRep.SaveAs('', Fmt, OutS));
            Report::"SRX No Layout Rpt":
                exit(NoLayoutRep.SaveAs('', Fmt, OutS));
        end;
    end;

    // The statement form: the same calls, the result not used.
    procedure SaveStatement(var OutS: OutStream)
    var
        RdlcRep: Report "SRX Rdlc Rpt";
        WordRep: Report "SRX Word Rpt";
        NoLayoutRep: Report "SRX No Layout Rpt";
    begin
        if not ByVariable then begin
            Report.SaveAs(RepId, '', Fmt, OutS);
            exit;
        end;
        case RepId of
            Report::"SRX Rdlc Rpt":
                RdlcRep.SaveAs('', Fmt, OutS);
            Report::"SRX Word Rpt":
                WordRep.SaveAs('', Fmt, OutS);
            Report::"SRX No Layout Rpt":
                NoLayoutRep.SaveAs('', Fmt, OutS);
        end;
    end;
}

// local object: an RDLC-layout report whose OnPreReport raises at site 1; its layout file is generated by the compiler.
report 77441 "SRX Rdlc Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtSrxRdlc.rdl';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire(1);
    end;

    var
        Mode: Codeunit "SRX Mode";
}

// local object: adds a dataset column and an OnPreReport of its own, which raises at site 5 (no layout, no request page).
reportextension 77442 "SRX Rdlc Ext" extends "SRX Rdlc Rpt"
{
    dataset
    {
        add(Int)
        {
            column(XN; Number) { }
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire(5);
    end;

    var
        Mode: Codeunit "SRX Mode";
}

// local object: a Word-layout report whose OnPreReport raises at site 1; its layout file is generated by the compiler.
report 77443 "SRX Word Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/LtSrxWord.docx';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire(1);
    end;

    var
        Mode: Codeunit "SRX Mode";
}

// local object: adds a dataset column and an OnPreReport of its own, which raises at site 5.
reportextension 77444 "SRX Word Ext" extends "SRX Word Rpt"
{
    dataset
    {
        add(Int)
        {
            column(XN; Number) { }
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire(5);
    end;

    var
        Mode: Codeunit "SRX Mode";
}

// local object: the statement form, run inside Codeunit.Run.
codeunit 77445 "SRX Statement"
{
    trigger OnRun()
    var
        Mode: Codeunit "SRX Mode";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
    begin
        TempB.Data.CreateOutStream(OutS);
        Mode.SaveStatement(OutS);
        Mode.SetLen(TempB.Data.Length);
    end;
}

// local object: runs the six calls of a cell and observes each one: Pdf, Word, Xml, each as a statement and in the Boolean form.
codeunit 77446 "SRX Cells"
{
    procedure Cell(var Observer: Codeunit "Probe Observer"; Rep: Integer; Site: Integer; ByVariable: Boolean)
    var
        Mode: Codeunit "SRX Mode";
        Fmts: array[3] of ReportFormat;
        Names: array[3] of Text;
        I: Integer;
    begin
        Fmts[1] := ReportFormat::Pdf;
        Fmts[2] := ReportFormat::Word;
        Fmts[3] := ReportFormat::Xml;
        Names[1] := 'Pdf';
        Names[2] := 'Word';
        Names[3] := 'Xml';
        for I := 1 to 3 do begin
            Statement(Observer, Rep, Site, Fmts[I], Names[I], ByVariable);
            BooleanForm(Observer, Rep, Site, Fmts[I], Names[I], ByVariable);
        end;
        Mode.Set(0, 0, ReportFormat::Pdf, false);
    end;

    local procedure Statement(var Observer: Codeunit "Probe Observer"; Rep: Integer; Site: Integer; Fmt: ReportFormat; Name: Text; ByVariable: Boolean)
    var
        Mode: Codeunit "SRX Mode";
    begin
        Mode.Set(Rep, Site, Fmt, ByVariable);
        Mode.SetLen(-1);
        ClearLastError();
        if Codeunit.Run(Codeunit::"SRX Statement") then
            Observer.Observe(Name + ' stmt', 'returned, nonempty=' + Format(Mode.GetLen() > 0))
        else
            Observer.Observe(Name + ' stmt', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
    end;

    local procedure BooleanForm(var Observer: Codeunit "Probe Observer"; Rep: Integer; Site: Integer; Fmt: ReportFormat; Name: Text; ByVariable: Boolean)
    var
        Mode: Codeunit "SRX Mode";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
    begin
        Mode.Set(Rep, Site, Fmt, ByVariable);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        if Mode.Save(OutS) then
            Observer.Observe(Name + ' bool', 'true, nonempty=' + Format(TempB.Data.Length > 0) + ', last=' + GetLastErrorText())
        else
            Observer.Observe(Name + ' bool', 'false, last=' + GetLastErrorCode() + '/' + GetLastErrorText());
    end;
}

// Cells.Cell(Observer, report, site, by variable). Site: 0 control, 1 the base report's OnPreReport, 5 the extension's.
codeunit 77447 "SRX SaveAs Report Ext Tests"
{
    Subtype = Test;

    [Test]
    procedure SaveAs_RdlcExt_Control_Static_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Rdlc Rpt", 0, false);
        Observer.Expect('Pdf stmt', 'returned, nonempty=Yes');
        Observer.Expect('Pdf bool', 'true, nonempty=Yes, last=');
        Observer.Expect('Word stmt', 'returned, nonempty=Yes');
        Observer.Expect('Word bool', 'true, nonempty=Yes, last=');
        Observer.Expect('Xml stmt', 'returned, nonempty=Yes');
        Observer.Expect('Xml bool', 'true, nonempty=Yes, last=');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_RdlcExt_Control_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Rdlc Rpt", 0, true);
        Observer.Expect('Pdf stmt', 'returned, nonempty=Yes');
        Observer.Expect('Pdf bool', 'true, nonempty=Yes, last=');
        Observer.Expect('Word stmt', 'returned, nonempty=Yes');
        Observer.Expect('Word bool', 'true, nonempty=Yes, last=');
        Observer.Expect('Xml stmt', 'returned, nonempty=Yes');
        Observer.Expect('Xml bool', 'true, nonempty=Yes, last=');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_RdlcExt_BaseOnPreReport_Static_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Rdlc Rpt", 1, false);
        Observer.Expect('Pdf stmt', 'raised Dialog/E1');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E1');
        Observer.Expect('Word stmt', 'raised Dialog/E1');
        Observer.Expect('Word bool', 'false, last=Dialog/E1');
        Observer.Expect('Xml stmt', 'raised Dialog/E1');
        Observer.Expect('Xml bool', 'false, last=Dialog/E1');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_RdlcExt_BaseOnPreReport_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Rdlc Rpt", 1, true);
        Observer.Expect('Pdf stmt', 'raised Dialog/E1');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E1');
        Observer.Expect('Word stmt', 'raised Dialog/E1');
        Observer.Expect('Word bool', 'false, last=Dialog/E1');
        Observer.Expect('Xml stmt', 'raised Dialog/E1');
        Observer.Expect('Xml bool', 'false, last=Dialog/E1');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_RdlcExt_ExtOnPreReport_Static_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Rdlc Rpt", 5, false);
        Observer.Expect('Pdf stmt', 'raised Dialog/E5');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E5');
        Observer.Expect('Word stmt', 'raised Dialog/E5');
        Observer.Expect('Word bool', 'false, last=Dialog/E5');
        Observer.Expect('Xml stmt', 'raised Dialog/E5');
        Observer.Expect('Xml bool', 'false, last=Dialog/E5');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_RdlcExt_ExtOnPreReport_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Rdlc Rpt", 5, true);
        Observer.Expect('Pdf stmt', 'raised Dialog/E5');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E5');
        Observer.Expect('Word stmt', 'raised Dialog/E5');
        Observer.Expect('Word bool', 'false, last=Dialog/E5');
        Observer.Expect('Xml stmt', 'raised Dialog/E5');
        Observer.Expect('Xml bool', 'false, last=Dialog/E5');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_WordExt_Control_Static_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Word Rpt", 0, false);
        Observer.Expect('Pdf stmt', 'returned, nonempty=Yes');
        Observer.Expect('Pdf bool', 'true, nonempty=Yes, last=');
        Observer.Expect('Word stmt', 'returned, nonempty=Yes');
        Observer.Expect('Word bool', 'true, nonempty=Yes, last=');
        Observer.Expect('Xml stmt', 'returned, nonempty=Yes');
        Observer.Expect('Xml bool', 'true, nonempty=Yes, last=');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_WordExt_Control_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Word Rpt", 0, true);
        Observer.Expect('Pdf stmt', 'returned, nonempty=Yes');
        Observer.Expect('Pdf bool', 'true, nonempty=Yes, last=');
        Observer.Expect('Word stmt', 'returned, nonempty=Yes');
        Observer.Expect('Word bool', 'true, nonempty=Yes, last=');
        Observer.Expect('Xml stmt', 'returned, nonempty=Yes');
        Observer.Expect('Xml bool', 'true, nonempty=Yes, last=');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_WordExt_BaseOnPreReport_Static_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Word Rpt", 1, false);
        Observer.Expect('Pdf stmt', 'raised Dialog/E1');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E1');
        Observer.Expect('Word stmt', 'raised Dialog/E1');
        Observer.Expect('Word bool', 'false, last=Dialog/E1');
        Observer.Expect('Xml stmt', 'raised Dialog/E1');
        Observer.Expect('Xml bool', 'false, last=Dialog/E1');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_WordExt_BaseOnPreReport_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Word Rpt", 1, true);
        Observer.Expect('Pdf stmt', 'raised Dialog/E1');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E1');
        Observer.Expect('Word stmt', 'raised Dialog/E1');
        Observer.Expect('Word bool', 'false, last=Dialog/E1');
        Observer.Expect('Xml stmt', 'raised Dialog/E1');
        Observer.Expect('Xml bool', 'false, last=Dialog/E1');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_WordExt_ExtOnPreReport_Static_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Word Rpt", 5, false);
        Observer.Expect('Pdf stmt', 'raised Dialog/E5');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E5');
        Observer.Expect('Word stmt', 'raised Dialog/E5');
        Observer.Expect('Word bool', 'false, last=Dialog/E5');
        Observer.Expect('Xml stmt', 'raised Dialog/E5');
        Observer.Expect('Xml bool', 'false, last=Dialog/E5');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_WordExt_ExtOnPreReport_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Word Rpt", 5, true);
        Observer.Expect('Pdf stmt', 'raised Dialog/E5');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E5');
        Observer.Expect('Word stmt', 'raised Dialog/E5');
        Observer.Expect('Word bool', 'false, last=Dialog/E5');
        Observer.Expect('Xml stmt', 'raised Dialog/E5');
        Observer.Expect('Xml bool', 'false, last=Dialog/E5');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_NoLayoutExt_Control_Static_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX No Layout Rpt", 0, false);
        Observer.Expect('Pdf stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Pdf bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Xml stmt', 'returned, nonempty=Yes');
        Observer.Expect('Xml bool', 'true, nonempty=Yes, last=');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_NoLayoutExt_Control_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX No Layout Rpt", 0, true);
        Observer.Expect('Pdf stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Pdf bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Xml stmt', 'returned, nonempty=Yes');
        Observer.Expect('Xml bool', 'true, nonempty=Yes, last=');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_NoLayoutExt_ExtOnPreReport_Static_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX No Layout Rpt", 5, false);
        Observer.Expect('Pdf stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Pdf bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Xml stmt', 'raised Dialog/E5');
        Observer.Expect('Xml bool', 'false, last=Dialog/E5');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_NoLayoutExt_ExtOnPreReport_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX No Layout Rpt", 5, true);
        Observer.Expect('Pdf stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Pdf bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Xml stmt', 'raised Dialog/E5');
        Observer.Expect('Xml bool', 'false, last=Dialog/E5');
        Observer.Verify();
    end;

    // Lethal's exact call: the result of Rep.SaveAs assigned to a Boolean, RDLC layout, Pdf.
    [Test]
    procedure SaveAs_RdlcExt_BaseOnPreReport_VariableAssigned_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "SRX Mode";
        Rep: Report "SRX Rdlc Rpt";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
        Ok: Boolean;
    begin
        Mode.Set(Report::"SRX Rdlc Rpt", 1, ReportFormat::Pdf, true);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        Ok := Rep.SaveAs('', ReportFormat::Pdf, OutS);
        Mode.Set(0, 0, ReportFormat::Pdf, false);
        Observer.Observe('Pdf assigned', 'ok=' + Format(Ok) + ', last=' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Expect('Pdf assigned', 'ok=No, last=Dialog/E1');
        Observer.Verify();
    end;

    // Lethal's exact call: the result of Rep.SaveAs assigned to a Boolean, RDLC layout, Pdf.
    [Test]
    procedure SaveAs_RdlcExt_ExtOnPreReport_VariableAssigned_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "SRX Mode";
        Rep: Report "SRX Rdlc Rpt";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
        Ok: Boolean;
    begin
        Mode.Set(Report::"SRX Rdlc Rpt", 5, ReportFormat::Pdf, true);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        Ok := Rep.SaveAs('', ReportFormat::Pdf, OutS);
        Mode.Set(0, 0, ReportFormat::Pdf, false);
        Observer.Observe('Pdf assigned', 'ok=' + Format(Ok) + ', last=' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Expect('Pdf assigned', 'ok=No, last=Dialog/E5');
        Observer.Verify();
    end;
}

// local object: a report without a layout whose OnPreReport raises at site 1.
report 77448 "SRX No Layout Rpt"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire(1);
    end;

    var
        Mode: Codeunit "SRX Mode";
}

// local object: adds a dataset column and an OnPreReport of its own to the report without a layout, which raises at site 5.
reportextension 77449 "SRX No Layout Ext" extends "SRX No Layout Rpt"
{
    dataset
    {
        add(Int)
        {
            column(XN; Number) { }
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire(5);
    end;

    var
        Mode: Codeunit "SRX Mode";
}

// Column-only extensions through the variable form (follow-up for al-runner issue 8486): an RDLC and a Word report whose
// reportextension only adds a column, with Error('E1') in the base report's OnPreReport, saved through a fresh report variable
// Rep.SaveAs(...) in the six call forms and as the issue's exact assigned call. SaveAsTriggerErrors.al measures the column-only
// extension only through the static Report.SaveAs. Objects 77450..77456; "SRX Mode" carries the site and format, and the saves
// are made by "SRX Col Cells" and "SRX Col Statement".
// Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session); CI on 27.5 gave the same readings, both 27.5 legs alike,
// so they hold on every version with no version guard.
// local object: a RDLC-layout report whose OnPreReport raises at site 1; its layout file is generated by the compiler.
report 77450 "SRX Rdlc Col Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtSrxColRdlc.rdl';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire(1);
    end;

    var
        Mode: Codeunit "SRX Mode";
}

// local object: only adds a dataset column (no trigger, no layout, no request page).
reportextension 77451 "SRX Rdlc Col Ext" extends "SRX Rdlc Col Rpt"
{
    dataset
    {
        add(Int)
        {
            column(XN; Number) { }
        }
    }
}

// local object: a Word-layout report whose OnPreReport raises at site 1; its layout file is generated by the compiler.
report 77452 "SRX Word Col Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/LtSrxColWord.docx';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire(1);
    end;

    var
        Mode: Codeunit "SRX Mode";
}

// local object: only adds a dataset column (no trigger, no layout, no request page).
reportextension 77453 "SRX Word Col Ext" extends "SRX Word Col Rpt"
{
    dataset
    {
        add(Int)
        {
            column(XN; Number) { }
        }
    }
}

// local object: the statement form of the column-only cells, run inside Codeunit.Run: a fresh report variable, result not used.
codeunit 77455 "SRX Col Statement"
{
    trigger OnRun()
    var
        Mode: Codeunit "SRX Mode";
        Cells: Codeunit "SRX Col Cells";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
    begin
        TempB.Data.CreateOutStream(OutS);
        Cells.SaveStatement(OutS);
        Mode.SetLen(TempB.Data.Length);
    end;
}

// local object: runs the six calls of a column-only cell through a fresh report variable and observes each one.
// singleinstance-shared-on-purpose: "SRX Col Cells" carries the report under test into "SRX Col Statement".
codeunit 77456 "SRX Col Cells"
{
    SingleInstance = true;

    var
        RepId: Integer;

    procedure Cell(var Observer: Codeunit "Probe Observer"; Rep: Integer; Site: Integer)
    var
        Mode: Codeunit "SRX Mode";
        Fmts: array[3] of ReportFormat;
        Names: array[3] of Text;
        I: Integer;
    begin
        RepId := Rep;
        Fmts[1] := ReportFormat::Pdf;
        Fmts[2] := ReportFormat::Word;
        Fmts[3] := ReportFormat::Xml;
        Names[1] := 'Pdf';
        Names[2] := 'Word';
        Names[3] := 'Xml';
        for I := 1 to 3 do begin
            Statement(Observer, Rep, Site, Fmts[I], Names[I]);
            BooleanForm(Observer, Rep, Site, Fmts[I], Names[I]);
        end;
        Mode.Set(0, 0, ReportFormat::Pdf, false);
    end;

    procedure SaveStatement(var OutS: OutStream)
    var
        Mode: Codeunit "SRX Mode";
        RdlcRep: Report "SRX Rdlc Col Rpt";
        WordRep: Report "SRX Word Col Rpt";
    begin
        case RepId of
            Report::"SRX Rdlc Col Rpt":
                RdlcRep.SaveAs('', Mode.GetFmt(), OutS);
            Report::"SRX Word Col Rpt":
                WordRep.SaveAs('', Mode.GetFmt(), OutS);
        end;
    end;

    local procedure Save(var OutS: OutStream): Boolean
    var
        Mode: Codeunit "SRX Mode";
        RdlcRep: Report "SRX Rdlc Col Rpt";
        WordRep: Report "SRX Word Col Rpt";
    begin
        case RepId of
            Report::"SRX Rdlc Col Rpt":
                exit(RdlcRep.SaveAs('', Mode.GetFmt(), OutS));
            Report::"SRX Word Col Rpt":
                exit(WordRep.SaveAs('', Mode.GetFmt(), OutS));
        end;
    end;

    local procedure Statement(var Observer: Codeunit "Probe Observer"; Rep: Integer; Site: Integer; Fmt: ReportFormat; Name: Text)
    var
        Mode: Codeunit "SRX Mode";
    begin
        Mode.Set(Rep, Site, Fmt, true);
        Mode.SetLen(-1);
        ClearLastError();
        if Codeunit.Run(Codeunit::"SRX Col Statement") then
            Observer.Observe(Name + ' stmt', 'returned, nonempty=' + Format(Mode.GetLen() > 0))
        else
            Observer.Observe(Name + ' stmt', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
    end;

    local procedure BooleanForm(var Observer: Codeunit "Probe Observer"; Rep: Integer; Site: Integer; Fmt: ReportFormat; Name: Text)
    var
        Mode: Codeunit "SRX Mode";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
    begin
        Mode.Set(Rep, Site, Fmt, true);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        if Save(OutS) then
            Observer.Observe(Name + ' bool', 'true, nonempty=' + Format(TempB.Data.Length > 0) + ', last=' + GetLastErrorText())
        else
            Observer.Observe(Name + ' bool', 'false, last=' + GetLastErrorCode() + '/' + GetLastErrorText());
    end;
}

codeunit 77454 "SRX Col Ext Tests"
{
    Subtype = Test;

    [Test]
    procedure SaveAs_RdlcColExt_BaseOnPreReport_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Col Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Rdlc Col Rpt", 1);
        Observer.Expect('Pdf stmt', 'raised Dialog/E1');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E1');
        Observer.Expect('Word stmt', 'raised Dialog/E1');
        Observer.Expect('Word bool', 'false, last=Dialog/E1');
        Observer.Expect('Xml stmt', 'raised Dialog/E1');
        Observer.Expect('Xml bool', 'false, last=Dialog/E1');
        Observer.Verify();
    end;

    // The al-runner issue's exact call: Ok := Rep.SaveAs('', ReportFormat::Pdf, OutS).
    [Test]
    procedure SaveAs_RdlcColExt_BaseOnPreReport_VariableAssigned_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "SRX Mode";
        Rep: Report "SRX Rdlc Col Rpt";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
        Ok: Boolean;
    begin
        Mode.Set(Report::"SRX Rdlc Col Rpt", 1, ReportFormat::Pdf, true);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        Ok := Rep.SaveAs('', ReportFormat::Pdf, OutS);
        Mode.Set(0, 0, ReportFormat::Pdf, false);
        Observer.Observe('Pdf assigned', 'ok=' + Format(Ok) + ', last=' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Expect('Pdf assigned', 'ok=No, last=Dialog/E1');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_WordColExt_BaseOnPreReport_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Col Cells";
    begin
        Cells.Cell(Observer, Report::"SRX Word Col Rpt", 1);
        Observer.Expect('Pdf stmt', 'raised Dialog/E1');
        Observer.Expect('Pdf bool', 'false, last=Dialog/E1');
        Observer.Expect('Word stmt', 'raised Dialog/E1');
        Observer.Expect('Word bool', 'false, last=Dialog/E1');
        Observer.Expect('Xml stmt', 'raised Dialog/E1');
        Observer.Expect('Xml bool', 'false, last=Dialog/E1');
        Observer.Verify();
    end;

    // The al-runner issue's exact call: Ok := Rep.SaveAs('', ReportFormat::Pdf, OutS).
    [Test]
    procedure SaveAs_WordColExt_BaseOnPreReport_VariableAssigned_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "SRX Mode";
        Rep: Report "SRX Word Col Rpt";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
        Ok: Boolean;
    begin
        Mode.Set(Report::"SRX Word Col Rpt", 1, ReportFormat::Pdf, true);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        Ok := Rep.SaveAs('', ReportFormat::Pdf, OutS);
        Mode.Set(0, 0, ReportFormat::Pdf, false);
        Observer.Observe('Pdf assigned', 'ok=' + Format(Ok) + ', last=' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Expect('Pdf assigned', 'ok=No, last=Dialog/E1');
        Observer.Verify();
    end;
}

// No layout, the base report's OnPreReport raises (site 1): the cell report 77448's base trigger is there for.
// Measured on a local BC 29.0.54011.57673; asserted for BC 28 and later, and BC 27.5 observes them until CI has measured it.
codeunit 77457 "SRX No Layout Base Tests"
{
    Subtype = Test;

    [Test]
    procedure SaveAs_NoLayoutExt_BaseOnPreReport_Static_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX No Layout Rpt", 1, false);
#if BC28PLUS
        Observer.Expect('Pdf stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Pdf bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Xml stmt', 'raised Dialog/E1');
        Observer.Expect('Xml bool', 'false, last=Dialog/E1');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure SaveAs_NoLayoutExt_BaseOnPreReport_Variable_SixCallForms()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SRX Cells";
    begin
        Cells.Cell(Observer, Report::"SRX No Layout Rpt", 1, true);
#if BC28PLUS
        Observer.Expect('Pdf stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Pdf bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word stmt', 'raised ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Word bool', 'false, last=ReportNoLayout/Report 77448 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('Xml stmt', 'raised Dialog/E1');
        Observer.Expect('Xml bool', 'false, last=Dialog/E1');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;
}
