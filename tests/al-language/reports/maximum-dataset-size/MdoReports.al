// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maximumdatasetsize-property
// Scope: in-scope
// Fixtures used: tables of MdsObjects.al
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 28.5; the corpus CI legs run BC 27, 28 and 29.
// Facts:
//   - objects of the outer SaveAs cells (MdoTests.al): reports whose triggers run a report over its limit, or raise an error, at the
//     planned trigger. No layout, an RDLC, a Word and an Excel layout, each also with a reportextension that has triggers only; a
//     processing-only report and a report whose data item finds no row.
// BC versions: 27 - 29
// local object: each outer report needs MaximumDatasetSize, its triggers and its layouts as compiled.

codeunit 61965 "LT MDO Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        PlannedAt: Text;
        PlannedAct: Text;
        Writes: Boolean;
        Commits: Boolean;

    procedure Plan(At: Text; Act: Text; Write: Boolean)
    begin
        Entries := '';
        PlannedAt := At;
        PlannedAct := Act;
        Writes := Write;
        Commits := false;
    end;

    procedure CommitWrite()
    begin
        Commits := true;
    end;

    procedure Add(Tag: Text)
    begin
        Entries += Tag + ' ';
    end;

    procedure Take(): Text
    begin
        exit(Entries);
    end;

    procedure Here(Tag: Text)
    var
        Side: Record "LT MDS Side";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        Add(Tag);
        if Tag <> PlannedAt then
            exit;
        PlannedAt := '';
        if Writes then begin
            Side.Id := 7;
            Side.Insert();
            if Commits then
                Commit();
        end;
        TempBlob.CreateOutStream(OutS);
        case PlannedAct of
            'Run':
                Report.Run(Report::"LT MDO Inner Run", false);
            'SaveSt':
                Report.SaveAs(Report::"LT MDO Inner Save", '', ReportFormat::Xml, OutS);
            'SaveUsed':
                begin
                    Ok := Report.SaveAs(Report::"LT MDO Inner Save", '', ReportFormat::Xml, OutS);
                    Add('inner=' + Format(Ok, 0, 2) + '[' + GetLastErrorCode() + ']');
                end;
            'Err':
                Error('plain');
        end;
        Add('after');
    end;
}

report 61966 "LT MDO Inner Run"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('iPreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('iAG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('iPostDI');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('iInit');
    end;

    trigger OnPreReport()
    begin
        Log.Add('iPre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('iPost');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61967 "LT MDO Inner Save"
{
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('iPreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('iAG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('iPostDI');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('iInit');
    end;

    trigger OnPreReport()
    begin
        Log.Add('iPre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('iPost');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61968 "LT MDO Outer None"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61969 "LT MDO Outer NoneExt"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

reportextension 61970 "LT MDO Ext NoneExt" extends "LT MDO Outer NoneExt"
{
    trigger OnPreReport()
    begin
        Log.Here('xPre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('xPost');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61971 "LT MDO Outer Rdlc"
{
    UseRequestPage = false;
    DefaultRenderingLayout = MainLayout;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    rendering
    {
        layout(MainLayout)
        {
            Type = RDLC;
            LayoutFile = './reports/maximum-dataset-size/LtMdoOuterRdlc.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61972 "LT MDO Outer RdlcExt"
{
    UseRequestPage = false;
    DefaultRenderingLayout = MainLayout;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    rendering
    {
        layout(MainLayout)
        {
            Type = RDLC;
            LayoutFile = './reports/maximum-dataset-size/LtMdoOuterRdlcExt.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

reportextension 61973 "LT MDO Ext RdlcExt" extends "LT MDO Outer RdlcExt"
{
    trigger OnPreReport()
    begin
        Log.Here('xPre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('xPost');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61974 "LT MDO Outer Word"
{
    UseRequestPage = false;
    DefaultRenderingLayout = MainLayout;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    rendering
    {
        layout(MainLayout)
        {
            Type = Word;
            LayoutFile = './reports/maximum-dataset-size/LtMdoOuterWord.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61975 "LT MDO Outer Proc"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61976 "LT MDO Outer Zero"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            DataItemTableView = where(Id = const(99));
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61977 "LT MDO Outer WordExt"
{
    UseRequestPage = false;
    DefaultRenderingLayout = MainLayout;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    rendering
    {
        layout(MainLayout)
        {
            Type = Word;
            LayoutFile = './reports/maximum-dataset-size/LtMdoOuterWordExt.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

reportextension 61978 "LT MDO Ext WordExt" extends "LT MDO Outer WordExt"
{
    trigger OnPreReport()
    begin
        Log.Here('xPre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('xPost');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61980 "LT MDO Outer Excel"
{
    UseRequestPage = false;
    DefaultRenderingLayout = MainLayout;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    rendering
    {
        layout(MainLayout)
        {
            Type = Excel;
            LayoutFile = './reports/maximum-dataset-size/LtMdoOuterExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

report 61981 "LT MDO Outer ExcelExt"
{
    UseRequestPage = false;
    DefaultRenderingLayout = MainLayout;

    dataset
    {
        dataitem(Row; "LT MDS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    rendering
    {
        layout(MainLayout)
        {
            Type = Excel;
            LayoutFile = './reports/maximum-dataset-size/LtMdoOuterExcelExt.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO Log";
}

reportextension 61982 "LT MDO Ext ExcelExt" extends "LT MDO Outer ExcelExt"
{
    trigger OnPreReport()
    begin
        Log.Here('xPre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('xPost');
    end;

    var
        Log: Codeunit "LT MDO Log";
}
