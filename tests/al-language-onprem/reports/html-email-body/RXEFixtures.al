// A report column whose source or AutoFormatExpression raises an error, per layout set and layout selection
// (al-runner 6924). Each test seeds its selection, so a held design-time layout name is there for its one save.
// Measured on the 28 series, minor 5. The log: 's' the column source ran, 'f' the format procedure ran, 'd' the
// request page handler returned.

report 98793 "RXE RP"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/html-email-body/RxCnt.rdl';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    var
        Log: Codeunit "RXE Log Prop";
}

report 98794 "RXE RO"
{
    UsageCategory = None;
    RDLCLayout = './reports/html-email-body/RxCnt.rdl';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    var
        Log: Codeunit "RXE Log Prop";
}

report 98795 "RXE WP"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RXEOrder.docx';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    var
        Log: Codeunit "RXE Log Prop";
}

report 98796 "RXE WO"
{
    UsageCategory = None;
    WordLayout = './reports/html-email-body/RXEOrder.docx';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    var
        Log: Codeunit "RXE Log Prop";
}

report 98797 "RXE BR"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/html-email-body/RxCnt.rdl';
    WordLayout = './reports/html-email-body/RXEOrder.docx';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    var
        Log: Codeunit "RXE Log Prop";
}

report 98798 "RXE BW"
{
    UsageCategory = None;
    DefaultLayout = Word;
    RDLCLayout = './reports/html-email-body/RxCnt.rdl';
    WordLayout = './reports/html-email-body/RXEOrder.docx';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    var
        Log: Codeunit "RXE Log Prop";
}

report 98799 "RXE LR"
{
    UsageCategory = None;
    DefaultRenderingLayout = R;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }
    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/html-email-body/RxCnt.rdl'; }
    }

    var
        Log: Codeunit "RXE Log Single";
}

report 98800 "RXE LW"
{
    UsageCategory = None;
    DefaultRenderingLayout = W;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }
    rendering
    {
        layout(W) { Type = Word; LayoutFile = './reports/html-email-body/RXEOrder.docx'; }
    }

    var
        Log: Codeunit "RXE Log Single";
}

report 98801 "RXE LE"
{
    UsageCategory = None;
    DefaultRenderingLayout = E;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }
    rendering
    {
        layout(E) { Type = Excel; LayoutFile = './reports/html-email-body/RXRowExcel.xlsx'; }
    }

    var
        Log: Codeunit "RXE Log Single";
}

report 98802 "RXE LC"
{
    UsageCategory = None;
    DefaultRenderingLayout = C;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }
    rendering
    {
        layout(C) { Type = Custom; MimeType = 'application/xml'; LayoutFile = './reports/html-email-body/RXAfpCust.xml'; }
    }

    var
        Log: Codeunit "RXE Log Single";
}

report 98803 "RXE MR"
{
    UsageCategory = None;
    DefaultRenderingLayout = R;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }
    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/html-email-body/RxCnt.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/html-email-body/RXEOrder.docx'; }
        layout(E) { Type = Excel; LayoutFile = './reports/html-email-body/RXRowExcel.xlsx'; }
        layout(C) { Type = Custom; MimeType = 'application/xml'; LayoutFile = './reports/html-email-body/RXAfpCust.xml'; }
        layout(U) { Type = Word; LayoutFile = './reports/html-email-body/RxSelUser.docx'; }
    }

    var
        Log: Codeunit "RXE Log MR";
}

report 98804 "RXE MW"
{
    UsageCategory = None;
    DefaultRenderingLayout = W;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }
    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/html-email-body/RxCnt.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/html-email-body/RXEOrder.docx'; }
        layout(E) { Type = Excel; LayoutFile = './reports/html-email-body/RXRowExcel.xlsx'; }
        layout(C) { Type = Custom; MimeType = 'application/xml'; LayoutFile = './reports/html-email-body/RXAfpCust.xml'; }
        layout(U) { Type = Word; LayoutFile = './reports/html-email-body/RxSelUser.docx'; }
    }

    var
        Log: Codeunit "RXE Log MW";
}

report 98805 "RXE ME"
{
    UsageCategory = None;
    DefaultRenderingLayout = E;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }
    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/html-email-body/RxCnt.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/html-email-body/RXEOrder.docx'; }
        layout(E) { Type = Excel; LayoutFile = './reports/html-email-body/RXRowExcel.xlsx'; }
        layout(C) { Type = Custom; MimeType = 'application/xml'; LayoutFile = './reports/html-email-body/RXAfpCust.xml'; }
        layout(U) { Type = Word; LayoutFile = './reports/html-email-body/RxSelUser.docx'; }
    }

    var
        Log: Codeunit "RXE Log ME";
}

report 98806 "RXE MC"
{
    UsageCategory = None;
    DefaultRenderingLayout = C;
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }
    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/html-email-body/RxCnt.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/html-email-body/RXEOrder.docx'; }
        layout(E) { Type = Excel; LayoutFile = './reports/html-email-body/RXRowExcel.xlsx'; }
        layout(C) { Type = Custom; MimeType = 'application/xml'; LayoutFile = './reports/html-email-body/RXAfpCust.xml'; }
        layout(U) { Type = Word; LayoutFile = './reports/html-email-body/RxSelUser.docx'; }
    }

    var
        Log: Codeunit "RXE Log MC";
}

report 98807 "RXE EP"
{
    UsageCategory = None;
    DefaultLayout = Excel;
    ExcelLayout = './reports/html-email-body/RXRowExcel.xlsx';
    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    var
        Log: Codeunit "RXE Log Prop";
}

codeunit 98791 "RXE Log Prop"
{
    SingleInstance = true;

    var
        All: TextBuilder;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        All.Clear();
        Mode := NewMode;
    end;

    procedure Add(T: Text)
    begin
        All.Append(T);
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        All.Append('s');
        if Mode = 'SRC' then
            Error('SRC ERR');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        All.Append('f');
        if Mode = 'FMT' then
            Error('FMT ERR');
        exit('EUR');
    end;
}

codeunit 98800 "RXE Log Single"
{
    SingleInstance = true;

    var
        All: TextBuilder;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        All.Clear();
        Mode := NewMode;
    end;

    procedure Add(T: Text)
    begin
        All.Append(T);
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        All.Append('s');
        if Mode = 'SRC' then
            Error('SRC ERR');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        All.Append('f');
        if Mode = 'FMT' then
            Error('FMT ERR');
        exit('EUR');
    end;
}

codeunit 98801 "RXE Log MR"
{
    SingleInstance = true;

    var
        All: TextBuilder;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        All.Clear();
        Mode := NewMode;
    end;

    procedure Add(T: Text)
    begin
        All.Append(T);
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        All.Append('s');
        if Mode = 'SRC' then
            Error('SRC ERR');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        All.Append('f');
        if Mode = 'FMT' then
            Error('FMT ERR');
        exit('EUR');
    end;
}

codeunit 98802 "RXE Log MW"
{
    SingleInstance = true;

    var
        All: TextBuilder;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        All.Clear();
        Mode := NewMode;
    end;

    procedure Add(T: Text)
    begin
        All.Append(T);
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        All.Append('s');
        if Mode = 'SRC' then
            Error('SRC ERR');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        All.Append('f');
        if Mode = 'FMT' then
            Error('FMT ERR');
        exit('EUR');
    end;
}

codeunit 98803 "RXE Log ME"
{
    SingleInstance = true;

    var
        All: TextBuilder;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        All.Clear();
        Mode := NewMode;
    end;

    procedure Add(T: Text)
    begin
        All.Append(T);
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        All.Append('s');
        if Mode = 'SRC' then
            Error('SRC ERR');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        All.Append('f');
        if Mode = 'FMT' then
            Error('FMT ERR');
        exit('EUR');
    end;
}

codeunit 98804 "RXE Log MC"
{
    SingleInstance = true;

    var
        All: TextBuilder;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        All.Clear();
        Mode := NewMode;
    end;

    procedure Add(T: Text)
    begin
        All.Append(T);
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    begin
        All.Append('s');
        if Mode = 'SRC' then
            Error('SRC ERR');
        exit(2.5);
    end;

    procedure Fmt(): Text
    begin
        All.Append('f');
        if Mode = 'FMT' then
            Error('FMT ERR');
        exit('EUR');
    end;
}
