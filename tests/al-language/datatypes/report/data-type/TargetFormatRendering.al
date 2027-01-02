// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-targetformat-method
// Scope: in-scope
// Fixtures used: self-contained log 74154, reports 74154-74158, report extensions 74154-74155
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app). The asserted values are in TargetFormatRenderingTests.al.
// BC versions: 27, 28, 29
// Facts: what CurrReport.TargetFormat() returns in OnPreReport, OnAfterGetRecord, OnPreRendering and OnPostReport, in a report and in a report extension, per way of starting the report.
codeunit 74154 "TF8 Log"
{
    SingleInstance = true;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure All(): Text
    begin
        exit(Entries);
    end;

    var
        Entries: Text;
}

report 74154 "TF8 Rdlc Rpt"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Tf8Rdlc;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnAfterGetRecord()
            begin
                Trace.Add('rec=' + Format(CurrReport.TargetFormat()));
            end;
        }
    }

    rendering
    {
        layout(Tf8Rdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtCiRdlcOnly.rdl';
        }
    }

    trigger OnPreReport()
    begin
        Trace.Add('pre=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Trace.Add('render=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPostReport()
    begin
        Trace.Add('post=' + Format(CurrReport.TargetFormat()));
    end;

    var
        Trace: Codeunit "TF8 Log";
}

report 74155 "TF8 Word Rpt"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Tf8Word;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnAfterGetRecord()
            begin
                Trace.Add('rec=' + Format(CurrReport.TargetFormat()));
            end;
        }
    }

    rendering
    {
        layout(Tf8Word)
        {
            Type = Word;
            LayoutFile = './reports/LtCiLayoutsWord.docx';
        }
    }

    trigger OnPreReport()
    begin
        Trace.Add('pre=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Trace.Add('render=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPostReport()
    begin
        Trace.Add('post=' + Format(CurrReport.TargetFormat()));
    end;

    var
        Trace: Codeunit "TF8 Log";
}

report 74156 "TF8 Excel Rpt"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Tf8Excel;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnAfterGetRecord()
            begin
                Trace.Add('rec=' + Format(CurrReport.TargetFormat()));
            end;
        }
    }

    rendering
    {
        layout(Tf8Excel)
        {
            Type = Excel;
            LayoutFile = './reports/LtCiExcelOnly.xlsx';
        }
    }

    trigger OnPreReport()
    begin
        Trace.Add('pre=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Trace.Add('render=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPostReport()
    begin
        Trace.Add('post=' + Format(CurrReport.TargetFormat()));
    end;

    var
        Trace: Codeunit "TF8 Log";
}

// Base of the extension with the "<> Pdf" guard. No TargetFormat call of its own.
report 74157 "TF8 Guard Rpt"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Tf8Guard;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(Tf8Guard)
        {
            Type = RDLC;
            LayoutFile = './reports/LtCiRdlcOnly.rdl';
        }
    }
}

reportextension 74154 "TF8 Guard Ext" extends "TF8 Guard Rpt"
{
    trigger OnPreReport()
    begin
        Trace.Add('ext.pre=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Trace.Add('ext.render=' + Format(CurrReport.TargetFormat()));
        if CurrReport.TargetFormat() <> ReportFormat::Pdf then
            exit;
        Trace.Add('ext.passed');
    end;

    trigger OnPostReport()
    begin
        Trace.Add('ext.post=' + Format(CurrReport.TargetFormat()));
    end;

    var
        Trace: Codeunit "TF8 Log";
}

// Base of the extension with the "in [...]" guard.
report 74158 "TF8 InList Rpt"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Tf8InList;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(Tf8InList)
        {
            Type = RDLC;
            LayoutFile = './reports/LtCiRdlcOnly.rdl';
        }
    }
}

reportextension 74155 "TF8 InList Ext" extends "TF8 InList Rpt"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Trace.Add('ext.render=' + Format(CurrReport.TargetFormat()));
        if CurrReport.TargetFormat() in [ReportFormat::Excel, ReportFormat::Html, ReportFormat::Word, ReportFormat::Xml] then
            exit;
        Trace.Add('ext.passed');
    end;

    var
        Trace: Codeunit "TF8 Log";
}

// Base of the extension that reads through a procedure of the report. No trigger of its own.
report 74159 "TF8 BaseProc Rpt"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Tf8BaseProc;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(Tf8BaseProc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtCiRdlcOnly.rdl';
        }
    }

    procedure FromBase(): Text
    begin
        exit(Format(CurrReport.TargetFormat()));
    end;
}

reportextension 74156 "TF8 BaseProc Ext" extends "TF8 BaseProc Rpt"
{
    trigger OnPreReport()
    begin
        Trace.Add('ext.pre=' + FromBase());
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Trace.Add('ext.render=' + FromBase());
    end;

    trigger OnPostReport()
    begin
        Trace.Add('ext.post=' + FromBase());
    end;

    var
        Trace: Codeunit "TF8 Log";
}
