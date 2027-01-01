// Reports for "Test Report Event Order" (TestReportEventOrder.al). Their triggers log into the same trail
// as the event subscribers. The layout files are the ones of ../report-events.

table 59460 "LT RptOrd Row"
{
    DataClassification = SystemMetadata;

    fields { field(1; No; Integer) { } }
    keys { key(PK; No) { } }
}

report 59460 "LT RptOrd Rdlc"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; "LT RptOrd Row")
        {
            column(N; No) { }

            trigger OnPreDataItem()
            begin
                Log.Trig('di');
                if Log.Mode('breakdi') then
                    CurrReport.Break();
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Trig('agr');
                if Log.Mode('quitagr') then
                    CurrReport.Quit();
                if Log.Mode('skip') then
                    CurrReport.Skip();
            end;
        }
    }

    requestpage { layout { area(Content) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptOrdRdlc.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Trig('pre');
        if Log.Mode('quitpre') then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Log.Trig('post');
    end;

    var
        Log: Codeunit "LT RptOrd Log";
}

report 59461 "LT RptOrd Word"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; "LT RptOrd Row")
        {
            column(N; No) { }

            trigger OnPreDataItem()
            begin
                Log.Trig('di');
                if Log.Mode('breakdi') then
                    CurrReport.Break();
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Trig('agr');
                if Log.Mode('quitagr') then
                    CurrReport.Quit();
                if Log.Mode('skip') then
                    CurrReport.Skip();
            end;
        }
    }

    requestpage { layout { area(Content) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = Word;
            LayoutFile = './reports/report-events/LtRptOrdWord.docx';
        }
    }

    trigger OnPreReport()
    begin
        Log.Trig('pre');
        if Log.Mode('quitpre') then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Log.Trig('post');
    end;

    var
        Log: Codeunit "LT RptOrd Log";
}

report 59462 "LT RptOrd Excel"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; "LT RptOrd Row")
        {
            column(Number; No) { }

            trigger OnPreDataItem()
            begin
                Log.Trig('di');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Trig('agr');
            end;
        }
    }

    requestpage { layout { area(Content) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = Excel;
            LayoutFile = './reports/report-events/LtRptOrdExcel.xlsx';
        }
    }

    trigger OnPreReport()
    begin
        Log.Trig('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Trig('post');
    end;

    var
        Log: Codeunit "LT RptOrd Log";
}

report 59463 "LT RptOrd NoPage"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; "LT RptOrd Row")
        {
            column(N; No) { }
        }
    }

    requestpage { layout { area(Content) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptOrdNoPage.rdlc';
        }
    }
}

report 59464 "LT RptOrd Ext Col"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; "LT RptOrd Row")
        {
            column(N; No) { }
        }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptOrdCol.rdlc';
        }
    }
}

reportextension 59464 "LT RptOrd Ext Col X" extends "LT RptOrd Ext Col"
{
    dataset
    {
        add(I)
        {
            column(N2; No) { }
        }
    }
}

report 59465 "LT RptOrd Ext Item"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; "LT RptOrd Row")
        {
            column(N; No) { }
        }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptOrdItem.rdlc';
        }
    }
}

reportextension 59465 "LT RptOrd Ext Item X" extends "LT RptOrd Ext Item"
{
    dataset
    {
        addlast(I)
        {
            dataitem(Child; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(N2; Number) { }

                trigger OnPreDataItem()
                begin
                    Log.Add('Xdi');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT RptOrd Log";
}

report 59466 "LT RptOrd Ext Trig"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; "LT RptOrd Row")
        {
            column(N; No) { }
        }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = Word;
            LayoutFile = './reports/report-events/LtRptOrdTrig.docx';
        }
    }
}

reportextension 59466 "LT RptOrd Ext Trig X" extends "LT RptOrd Ext Trig"
{
    trigger OnPreReport()
    begin
        Log.Add('Xpre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Xpost');
    end;

    var
        Log: Codeunit "LT RptOrd Log";
}
