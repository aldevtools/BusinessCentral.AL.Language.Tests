// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-data-items
// Scope: in-scope
// Fixtures used: used by test codeunit 97001 (RXRvwStatedTests.Codeunit.al); the tables and helper of RxRvwFixtures.al; Word layouts
//   reports/html-email-body/RxRvwStd01.docx - RxRvwStd05.docx, each with the four static colors of RX Word Rgba.
// Facts: five reports with one item tree (a child item on RX Rvw Kid linked by Ref = field(Id) and one on Integer) and one property or
//   trigger each: OnInitReport inserts a row, OnPreReport inserts a row, PrintOnlyIfDetail, CalcFields, a request page with OnOpenPage.
// BC versions: 27 - 29

// local object: one of the five reports of RX Rvw Stated Tests.
report 97001 "RX Rvw St InitInsert"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwStd01.docx';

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

    trigger OnInitReport()
    var
        Row: Record "RX Rvw Row";
    begin
        Row.Init();
        Row.Id := 1000;
        Row.Insert();
    end;
}

// local object: one of the five reports of RX Rvw Stated Tests.
report 97002 "RX Rvw St PreInsert"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwStd02.docx';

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

    trigger OnPreReport()
    var
        Row: Record "RX Rvw Row";
    begin
        Row.Init();
        Row.Id := 1000;
        Row.Insert();
    end;
}

// local object: one of the five reports of RX Rvw Stated Tests.
report 97003 "RX Rvw St PrintIfDetail"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwStd03.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            PrintOnlyIfDetail = true;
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
}

// local object: one of the five reports of RX Rvw Stated Tests.
report 97004 "RX Rvw St CalcFields"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwStd04.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            CalcFields = Cnt;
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
}

// local object: one of the five reports of RX Rvw Stated Tests.
report 97005 "RX Rvw St PageOpen"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwStd05.docx';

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

    requestpage
    {
        layout { area(Content) { field(TextField; PageText) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            PageText := 'open';
        end;
    }

    var
        PageText: Text;
}
