// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-data-items
// Scope: in-scope
// Fixtures used: table RX Row (80012) of RxHtmlBodyFixtures.al; used by test codeunit 80024 (RxTenantLayoutBodyTests.al)
// Facts: the reports of the data item tree cells of the e-mail body rgba replace (al-runner issue 6924). Six data item trees, each
//   declared twice: with DefaultLayout = Word and WordLayout (Legacy), and with DefaultRenderingLayout naming a Word layout of the
//   rendering section (Render). The top-level item reads RX Row; an item on Integer reads Number 1 only; an item on RX Row inside
//   it is linked by Id (to the top-level item through DataItemLinkReference where it is deeper). Every item has one column.
//   PC: one inside one.
//   Fan2: one with two items inside it.
//   Chain3: one inside one inside one.
//   Fan7: one with seven items inside it.
//   Mid2: one, inside it one with two items inside it.
//   Mid7: one, inside it one with seven items inside it.
//   No report trigger, no data item trigger, no request page, no report extension.
//   Each Word layout (RxTree*.docx, hand-built from the docx the AL compiler generates for the report: the same custom XML parts)
//   has only static text: 'MARK RXTREE<report id> END', 'RGBA1 rgba(1,2,3,1) END', 'RGBA2 rgba(4,5,6,0.5) END',
//   'RGBA3 rgba(7, 8, 9, 1.0) END' and 'RGB4 rgb(1, 2, 3) END' (the static texts of RX Word Rgba), no content control.
// local object: the data item trees and the declaration of the reports are what the tests check.
// BC versions: 27 - 29

report 80046 "RX Tree PC Legacy"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxTreePCLegacy.docx';

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }
}

report 80047 "RX Tree PC Render"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RxTreePCRender;

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    rendering
    {
        layout(RxTreePCRender)
        {
            Type = Word;
            LayoutFile = './reports/html-email-body/RxTreePCRender.docx';
        }
    }
}

report 80048 "RX Tree Fan2 Legacy"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxTreeFan2Legacy.docx';

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Line; "RX Row")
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
}

report 80049 "RX Tree Fan2 Render"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RxTreeFan2Render;

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Line; "RX Row")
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
        layout(RxTreeFan2Render)
        {
            Type = Word;
            LayoutFile = './reports/html-email-body/RxTreeFan2Render.docx';
        }
    }
}

report 80050 "RX Tree Chain3 Legacy"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxTreeChain3Legacy.docx';

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Mid; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(MidCol; Number) { }

                dataitem(Leaf; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(LeafCol; Number) { }
                }
            }
        }
    }
}

report 80051 "RX Tree Chain3 Render"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RxTreeChain3Render;

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Mid; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(MidCol; Number) { }

                dataitem(Leaf; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(LeafCol; Number) { }
                }
            }
        }
    }

    rendering
    {
        layout(RxTreeChain3Render)
        {
            Type = Word;
            LayoutFile = './reports/html-email-body/RxTreeChain3Render.docx';
        }
    }
}

report 80052 "RX Tree Fan7 Legacy"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxTreeFan7Legacy.docx';

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Line; "RX Row")
            {
                DataItemLink = Id = field(Id);
                column(LineCol; Id) { }
            }

            dataitem(Total; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(TotalCol; Number) { }
            }

            dataitem(Vat; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(VatCol; Number) { }
            }

            dataitem(VatLcy; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(VatLcyCol; Number) { }
            }

            dataitem(Prep; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(PrepCol; Number) { }
            }

            dataitem(PrepVat; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(PrepVatCol; Number) { }
            }

            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }
}

report 80053 "RX Tree Fan7 Render"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RxTreeFan7Render;

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Line; "RX Row")
            {
                DataItemLink = Id = field(Id);
                column(LineCol; Id) { }
            }

            dataitem(Total; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(TotalCol; Number) { }
            }

            dataitem(Vat; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(VatCol; Number) { }
            }

            dataitem(VatLcy; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(VatLcyCol; Number) { }
            }

            dataitem(Prep; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(PrepCol; Number) { }
            }

            dataitem(PrepVat; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(PrepVatCol; Number) { }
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
        layout(RxTreeFan7Render)
        {
            Type = Word;
            LayoutFile = './reports/html-email-body/RxTreeFan7Render.docx';
        }
    }
}

report 80054 "RX Tree Mid2 Legacy"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxTreeMid2Legacy.docx';

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Mid; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(MidCol; Number) { }

                dataitem(Dim; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(DimCol; Number) { }
                }

                dataitem(Line; "RX Row")
                {
                    DataItemLink = Id = field(Id);
                    DataItemLinkReference = Head;
                    column(LineCol; Id) { }
                }
            }
        }
    }
}

report 80055 "RX Tree Mid2 Render"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RxTreeMid2Render;

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Mid; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(MidCol; Number) { }

                dataitem(Dim; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(DimCol; Number) { }
                }

                dataitem(Line; "RX Row")
                {
                    DataItemLink = Id = field(Id);
                    DataItemLinkReference = Head;
                    column(LineCol; Id) { }
                }
            }
        }
    }

    rendering
    {
        layout(RxTreeMid2Render)
        {
            Type = Word;
            LayoutFile = './reports/html-email-body/RxTreeMid2Render.docx';
        }
    }
}

report 80056 "RX Tree Mid7 Legacy"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxTreeMid7Legacy.docx';

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Mid; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(MidCol; Number) { }

                dataitem(Dim; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(DimCol; Number) { }
                }

                dataitem(Line; "RX Row")
                {
                    DataItemLink = Id = field(Id);
                    DataItemLinkReference = Head;
                    column(LineCol; Id) { }
                }

                dataitem(Line2; "RX Row")
                {
                    DataItemLink = Id = field(Id);
                    DataItemLinkReference = Head;
                    column(Line2Col; Id) { }
                }

                dataitem(Vat; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(VatCol; Number) { }
                }

                dataitem(VatClause; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(VatClauseCol; Number) { }
                }

                dataitem(VatLcy; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(VatLcyCol; Number) { }
                }

                dataitem(Note; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(NoteCol; Number) { }
                }
            }
        }
    }
}

report 80057 "RX Tree Mid7 Render"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RxTreeMid7Render;

    dataset
    {
        dataitem(Head; "RX Row")
        {
            column(HeadCol; Id) { }

            dataitem(Mid; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(MidCol; Number) { }

                dataitem(Dim; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(DimCol; Number) { }
                }

                dataitem(Line; "RX Row")
                {
                    DataItemLink = Id = field(Id);
                    DataItemLinkReference = Head;
                    column(LineCol; Id) { }
                }

                dataitem(Line2; "RX Row")
                {
                    DataItemLink = Id = field(Id);
                    DataItemLinkReference = Head;
                    column(Line2Col; Id) { }
                }

                dataitem(Vat; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(VatCol; Number) { }
                }

                dataitem(VatClause; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(VatClauseCol; Number) { }
                }

                dataitem(VatLcy; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(VatLcyCol; Number) { }
                }

                dataitem(Note; Integer)
                {
                    DataItemTableView = sorting(Number) where(Number = const(1));
                    column(NoteCol; Number) { }
                }
            }
        }
    }

    rendering
    {
        layout(RxTreeMid7Render)
        {
            Type = Word;
            LayoutFile = './reports/html-email-body/RxTreeMid7Render.docx';
        }
    }
}
