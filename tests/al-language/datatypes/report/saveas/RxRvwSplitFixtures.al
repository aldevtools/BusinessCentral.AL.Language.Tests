// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-data-items
// Scope: in-scope
// Fixtures used: used by test codeunit 96898 (RXRvwSplitTests.Codeunit.al); tables of RxRvwFixtures.al; layouts RxRvwSplit* of reports/html-email-body
// Facts: four reports for further shapes of the rgba cells of the e-mail body (al-runner issue 10585): an item on RX Rvw Kid linked by
//   Ref = field(Id) with a rendering layout and with a legacy WordLayout, and a Word rendering layout beside a second layout of Type Excel
//   or Custom. Each Word layout holds the same static text as the other RxRvwStatic layouts, in a file of its own.
// BC versions: 27 - 29

// local object: a report whose data item tree and layouts are the report shape of its cells.
report 96891 "RX Rvw KidLink Render"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(LineCol; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }
    rendering
    {
        layout(L) { Type = Word; LayoutFile = './reports/html-email-body/RxRvwSplit22.docx'; }
    }
}

// local object: a report whose data item tree and layouts are the report shape of its cells.
report 96892 "RX Rvw PC KidLink"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwSplit23.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(LineCol; Id) { }
            }
        }
    }
}

// local object: a report whose data item tree and layouts are the report shape of its cells.
report 96893 "RX Rvw Fan RenderExtraExcel"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Row")
            {
                DataItemLink = Id = field(Id);
                column(LineCol; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }
    rendering
    {
        layout(L) { Type = Word; LayoutFile = './reports/html-email-body/RxRvwSplit24.docx'; }
        layout(X) { Type = Excel; LayoutFile = './reports/html-email-body/RxRvwSplit24.xlsx'; }
    }
}

// local object: a report whose data item tree and layouts are the report shape of its cells.
report 96894 "RX Rvw Fan RenderExtraCustom"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Row")
            {
                DataItemLink = Id = field(Id);
                column(LineCol; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }
    rendering
    {
        layout(L) { Type = Word; LayoutFile = './reports/html-email-body/RxRvwSplit25.docx'; }
        layout(X) { Type = Custom; LayoutFile = './reports/html-email-body/RxRvwSplit25.txt'; MimeType = 'Application/Report/Custom'; }
    }
}
