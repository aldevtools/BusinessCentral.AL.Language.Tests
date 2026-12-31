// Reports of H8UseTests.al (al-runner issue 8074): the Html file save and the Language property of a report variable.
// OnInitReport logs i, then does what the log's mode says: 0 returns, 1 Error, 2 CurrReport.Quit after it wrote a
// row, 3 CurrReport.Quit without a row, 4 writes a row and returns. OnPreReport logs p.
report 98973 "H8 U PO"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnInitReport()
    begin
        Hook.Init();
        if (Log.Mode() = 2) or (Log.Mode() = 3) then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    var
        Log: Codeunit "H8 Use Log";
        Hook: Codeunit "H8 Use Hook";

    procedure Touch()
    begin
    end;
}

report 98974 "H8 U Rdlc"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Rd;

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
        layout(Rd) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
    }

    trigger OnInitReport()
    begin
        Hook.Init();
        if (Log.Mode() = 2) or (Log.Mode() = 3) then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    var
        Log: Codeunit "H8 Use Log";
        Hook: Codeunit "H8 Use Hook";

    procedure Touch()
    begin
    end;
}

report 98975 "H8 U RdlcPage"
{
    DefaultRenderingLayout = Rd;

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
        layout(Rd) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
    }

    trigger OnInitReport()
    begin
        Hook.Init();
        if (Log.Mode() = 2) or (Log.Mode() = 3) then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    var
        Log: Codeunit "H8 Use Log";
        Hook: Codeunit "H8 Use Hook";

    procedure Touch()
    begin
    end;
}

report 98976 "H8 U Page"
{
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
        Hook.Init();
        if (Log.Mode() = 2) or (Log.Mode() = 3) then
            CurrReport.Quit();
    end;

    trigger OnPreReport()
    begin
        Log.Add('p');
    end;

    var
        Log: Codeunit "H8 Use Log";
        Hook: Codeunit "H8 Use Hook";

    procedure Touch()
    begin
    end;
}
