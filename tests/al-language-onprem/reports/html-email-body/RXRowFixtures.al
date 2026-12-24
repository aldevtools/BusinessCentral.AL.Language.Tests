// Report fixtures; their call logs are in RXRowLogs.al.
report 98772 "RX Row W"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RXAfpOrder.docx';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
            trigger OnPreDataItem() begin Log.Add('predata'); end;
            trigger OnAfterGetRecord() begin Log.Add('row'); end;
        }
    }
    trigger OnInitReport() begin Log.Add('init'); end;
    trigger OnPreReport() begin Log.Add('pre'); end;
    trigger OnPostReport() begin Log.Add('post'); end;
    var
        Log: Codeunit "RX Row Excel Log";
}

report 98773 "RX Row WNone"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RXAfpOrder.docx';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 0));
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
            trigger OnPreDataItem() begin Log.Add('predata'); end;
            trigger OnAfterGetRecord() begin Log.Add('row'); end;
        }
    }
    trigger OnInitReport() begin Log.Add('init'); end;
    trigger OnPreReport() begin Log.Add('pre'); end;
    trigger OnPostReport() begin Log.Add('post'); end;
    var
        Log: Codeunit "RX Row Excel Log";
}

report 98774 "RX Row Both"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/html-email-body/RxCnt.rdl';
    WordLayout = './reports/html-email-body/RXAfpOrder.docx';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
            trigger OnPreDataItem() begin Log.Add('predata'); end;
            trigger OnAfterGetRecord() begin Log.Add('row'); end;
        }
    }
    trigger OnInitReport() begin Log.Add('init'); end;
    trigger OnPreReport() begin Log.Add('pre'); end;
    trigger OnPostReport() begin Log.Add('post'); end;
    var
        Log: Codeunit "RX Row Chosen Log";
}

report 98775 "RX Row RendR"
{
    UsageCategory = None;
    DefaultRenderingLayout = R;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
            trigger OnPreDataItem() begin Log.Add('predata'); end;
            trigger OnAfterGetRecord() begin Log.Add('row'); end;
        }
    }
    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/html-email-body/RxCnt.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/html-email-body/RXAfpOrder.docx'; }
    }
    trigger OnInitReport() begin Log.Add('init'); end;
    trigger OnPreReport() begin Log.Add('pre'); end;
    trigger OnPostReport() begin Log.Add('post'); end;
    var
        Log: Codeunit "RX Row Chosen Log";
}

report 98776 "RX Row RendW"
{
    UsageCategory = None;
    DefaultRenderingLayout = W;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
            trigger OnPreDataItem() begin Log.Add('predata'); end;
            trigger OnAfterGetRecord() begin Log.Add('row'); end;
        }
    }
    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/html-email-body/RxCnt.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/html-email-body/RXAfpOrder.docx'; }
    }
    trigger OnInitReport() begin Log.Add('init'); end;
    trigger OnPreReport() begin Log.Add('pre'); end;
    trigger OnPostReport() begin Log.Add('post'); end;
    var
        Log: Codeunit "RX Row Chosen Log";
}

report 98777 "RX Row NoL"
{
    UsageCategory = None;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
            trigger OnPreDataItem() begin Log.Add('predata'); end;
            trigger OnAfterGetRecord() begin Log.Add('row'); end;
        }
    }
    trigger OnInitReport() begin Log.Add('init'); end;
    trigger OnPreReport() begin Log.Add('pre'); end;
    trigger OnPostReport() begin Log.Add('post'); end;
    var
        Log: Codeunit "RX Row Log";
}

report 98778 "RX Row RpL"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/html-email-body/RxCnt.rdl';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
            trigger OnPreDataItem() begin Log.Add('predata'); end;
            trigger OnAfterGetRecord() begin Log.Add('row'); end;
        }
    }
    trigger OnInitReport() begin Log.Add('init'); end;
    trigger OnPreReport() begin Log.Add('pre'); end;
    trigger OnPostReport() begin Log.Add('post'); end;
    var
        Log: Codeunit "RX Row Log";
}

report 98782 "RX Row ExD"
{
    UsageCategory = None;
    DefaultRenderingLayout = E;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            column(Number; Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    rendering
    {
        layout(E) { Type = Excel; LayoutFile = './reports/html-email-body/RXRowExcel.xlsx'; }
        layout(R) { Type = RDLC; LayoutFile = './reports/html-email-body/RxCnt.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/html-email-body/RXAfpOrder.docx'; }
    }

    var
        Log: Codeunit "RX Row Default Log";
}

report 98783 "RX Row NoFile"
{
    UsageCategory = None;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            column(Number; Number) { }
        }
    }
}
