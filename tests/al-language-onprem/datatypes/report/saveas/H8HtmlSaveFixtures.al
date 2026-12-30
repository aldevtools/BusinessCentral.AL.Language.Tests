// Fixtures of codeunit 98800 "H8 Html Save Tests" (al-runner issue 8074): one report per cell of the matrix, so that each
// report differs from "H8 Rdlc" in one fact. Every trigger writes its name, and in some reports CurrReport.TargetFormat(),
// to the log. A report extension cannot declare OnInitReport (compiler error AL0162), so "H8 Ext" has OnPreReport and OnPostReport.

codeunit 98801 "H8 Log"
{
    SingleInstance = true;

    var
        Txt: Text;

    procedure Add(V: Text)
    begin
        Txt += V + ';';
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := Txt;
        Txt := '';
        exit(R);
    end;
}

table 98800 "H8 Row"
{
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Data; Blob) { }
    }
    keys
    {
        key(PK; "Code") { }
    }
}

report 98800 "H8 Rdlc"
{
    UseRequestPage = false;
    DefaultRenderingLayout = R;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata=' + Format(CurrReport.TargetFormat()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec=' + Format(CurrReport.TargetFormat()));
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdata=' + Format(CurrReport.TargetFormat()));
            end;
        }
    }

    rendering
    {
        layout(R)
        {
            Type = RDLC;
            LayoutFile = './reports/H8HtmlSave.rdl';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('render=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPostReport()
    begin
        Log.Add('post=' + Format(CurrReport.TargetFormat()));
    end;

    var
        Log: Codeunit "H8 Log";
}

report 98801 "H8 Legacy"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/H8HtmlSave.rdl';

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "H8 Log";
}

report 98802 "H8 RdlcWord"
{
    UseRequestPage = false;
    DefaultRenderingLayout = R;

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
        layout(R)
        {
            Type = RDLC;
            LayoutFile = './reports/H8HtmlSave.rdl';
        }
        layout(W)
        {
            Type = Word;
            LayoutFile = './reports/H8HtmlSave.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPostReport()
    begin
        Log.Add('post=' + Format(CurrReport.TargetFormat()));
    end;

    var
        Log: Codeunit "H8 Log";
}

report 98803 "H8 InitError"
{
    UseRequestPage = false;
    DefaultRenderingLayout = R;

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
        layout(R)
        {
            Type = RDLC;
            LayoutFile = './reports/H8HtmlSave.rdl';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
        Error('init boom');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "H8 Log";
}

report 98804 "H8 InitQuit"
{
    UseRequestPage = false;
    DefaultRenderingLayout = R;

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
        layout(R)
        {
            Type = RDLC;
            LayoutFile = './reports/H8HtmlSave.rdl';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
        CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "H8 Log";
}

report 98805 "H8 InitWrite"
{
    UseRequestPage = false;
    DefaultRenderingLayout = R;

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
        layout(R)
        {
            Type = RDLC;
            LayoutFile = './reports/H8HtmlSave.rdl';
        }
    }

    trigger OnInitReport()
    var
        Row: Record "H8 Row";
    begin
        Log.Add('init');
        Row."Code" := 'INIT';
        Row.Insert();
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "H8 Log";
}

report 98806 "H8 NoLayout"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "H8 Log";
}

report 98807 "H8 Word"
{
    UseRequestPage = false;
    DefaultRenderingLayout = W;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec=' + Format(CurrReport.TargetFormat()));
            end;
        }
    }

    rendering
    {
        layout(W)
        {
            Type = Word;
            LayoutFile = './reports/H8HtmlSave.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('render=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPostReport()
    begin
        Log.Add('post=' + Format(CurrReport.TargetFormat()));
    end;

    var
        Log: Codeunit "H8 Log";
}

report 98808 "H8 Excel"
{
    UseRequestPage = false;
    DefaultRenderingLayout = E;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec=' + Format(CurrReport.TargetFormat()));
            end;
        }
    }

    rendering
    {
        layout(E)
        {
            Type = Excel;
            LayoutFile = './reports/H8HtmlSave.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('render=' + Format(CurrReport.TargetFormat()));
    end;

    trigger OnPostReport()
    begin
        Log.Add('post=' + Format(CurrReport.TargetFormat()));
    end;

    var
        Log: Codeunit "H8 Log";
}

report 98809 "H8 ExtBase"
{
    UseRequestPage = false;
    DefaultRenderingLayout = R;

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
        layout(R)
        {
            Type = RDLC;
            LayoutFile = './reports/H8HtmlSave.rdl';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "H8 Log";
}

reportextension 98800 "H8 Ext" extends "H8 ExtBase"
{
    trigger OnPreReport()
    begin
        ExtLog.Add('extpre');
    end;

    trigger OnPostReport()
    begin
        ExtLog.Add('extpost');
    end;

    var
        ExtLog: Codeunit "H8 Log";
}
