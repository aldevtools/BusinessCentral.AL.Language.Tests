// Fixtures of codeunits 98971 "H8 Html Matrix Tests" and 98972 "H8 TargetFormat Tests" (al-runner issue 8074).
// Reports 98960-98966 differ only in their layouts. Their triggers write one letter to "H8 Matrix Log", and their
// OnInitReport does what the log's mode says: 0 nothing, 1 CurrReport.Quit, 2 Error, 3 and 4 insert a row.
// Reports 98967-98969 write CurrReport.TargetFormat() in every trigger.

report 98960 "H8 M Rdlc"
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
                Log.Add('d');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('r');
            end;
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
    }

    trigger OnInitReport()
    begin
        if Log.Init() then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    trigger OnPostReport()
    begin
        Log.Add('s');
    end;

    var
        Log: Codeunit "H8 Matrix Log";
}

report 98961 "H8 M TwoRdlc"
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
                Log.Add('d');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('r');
            end;
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
        layout(R2) { Type = RDLC; LayoutFile = './reports/H8HtmlSave2.rdl'; }
    }

    trigger OnInitReport()
    begin
        if Log.Init() then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    trigger OnPostReport()
    begin
        Log.Add('s');
    end;

    var
        Log: Codeunit "H8 Matrix Log";
}

report 98962 "H8 M RdlcWord"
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
                Log.Add('d');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('r');
            end;
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/H8HtmlSave.docx'; }
    }

    trigger OnInitReport()
    begin
        if Log.Init() then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    trigger OnPostReport()
    begin
        Log.Add('s');
    end;

    var
        Log: Codeunit "H8 Matrix Log";
}

report 98963 "H8 M RdlcTwoWord"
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
                Log.Add('d');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('r');
            end;
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/H8HtmlSave.docx'; }
        layout(W2) { Type = Word; LayoutFile = './reports/H8HtmlSave2.docx'; }
    }

    trigger OnInitReport()
    begin
        if Log.Init() then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    trigger OnPostReport()
    begin
        Log.Add('s');
    end;

    var
        Log: Codeunit "H8 Matrix Log";
}

report 98964 "H8 M RdlcExcel"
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
                Log.Add('d');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('r');
            end;
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
        layout(E) { Type = Excel; LayoutFile = './reports/H8HtmlSave.xlsx'; }
    }

    trigger OnInitReport()
    begin
        if Log.Init() then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    trigger OnPostReport()
    begin
        Log.Add('s');
    end;

    var
        Log: Codeunit "H8 Matrix Log";
}

report 98965 "H8 M Word"
{
    UseRequestPage = false;
    DefaultRenderingLayout = W;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('d');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('r');
            end;
        }
    }

    rendering
    {
        layout(W) { Type = Word; LayoutFile = './reports/H8HtmlSave.docx'; }
    }

    trigger OnInitReport()
    begin
        if Log.Init() then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    trigger OnPostReport()
    begin
        Log.Add('s');
    end;

    var
        Log: Codeunit "H8 Matrix Log";
}

report 98966 "H8 M Legacy"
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

            trigger OnPreDataItem()
            begin
                Log.Add('d');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('r');
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.Init() then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    trigger OnPostReport()
    begin
        Log.Add('s');
    end;

    var
        Log: Codeunit "H8 Matrix Log";
}

report 98967 "H8 F Rdlc"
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
                Log.Add('predata', CurrReport.TargetFormat());
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec', CurrReport.TargetFormat());
                Sub();
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdata', CurrReport.TargetFormat());
            end;
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
    }

    trigger OnInitReport()
    begin
        Log.Add('init', CurrReport.TargetFormat());
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre', CurrReport.TargetFormat());
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('render', CurrReport.TargetFormat());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post', CurrReport.TargetFormat());
    end;

    local procedure Sub()
    begin
        Log.Add('proc', CurrReport.TargetFormat());
    end;

    var
        Log: Codeunit "H8 Format Log";
}

report 98968 "H8 F RdlcWord"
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
                Log.Add('predata', CurrReport.TargetFormat());
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec', CurrReport.TargetFormat());
                Sub();
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdata', CurrReport.TargetFormat());
            end;
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/H8HtmlSave.docx'; }
    }

    trigger OnInitReport()
    begin
        Log.Add('init', CurrReport.TargetFormat());
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre', CurrReport.TargetFormat());
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('render', CurrReport.TargetFormat());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post', CurrReport.TargetFormat());
    end;

    local procedure Sub()
    begin
        Log.Add('proc', CurrReport.TargetFormat());
    end;

    var
        Log: Codeunit "H8 Format Log";
}

report 98969 "H8 F Legacy"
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

            trigger OnPreDataItem()
            begin
                Log.Add('predata', CurrReport.TargetFormat());
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec', CurrReport.TargetFormat());
                Sub();
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdata', CurrReport.TargetFormat());
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init', CurrReport.TargetFormat());
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre', CurrReport.TargetFormat());
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('render', CurrReport.TargetFormat());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post', CurrReport.TargetFormat());
    end;

    local procedure Sub()
    begin
        Log.Add('proc', CurrReport.TargetFormat());
    end;

    var
        Log: Codeunit "H8 Format Log";
}
