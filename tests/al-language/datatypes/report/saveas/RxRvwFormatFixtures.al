// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: used by test codeunit 80393 (RXRvwFormatTests.Codeunit.al); tables RX Rvw Row and RX Rvw Kid of RxRvwFixtures.al; layouts
//   RxRvwFmt01 - RxRvwFmt11
// Facts: the data item tree of RX Rvw Fan KidLink (a top item on RX Rvw Row, below it an item on RX Rvw Kid linked by Ref = field(Id) and an item
//   on Integer with Number 1), each report with one more property of a column or of an item, and one report with all of them together (al-runner
//   issue 6924). Every Word layout is a copy of RxRvwStatic03.docx: only static text with rgba(1,2,3,1), rgba(4,5,6,0.5), rgba(7, 8, 9, 1.0) and
//   rgb(1, 2, 3).
// BC versions: 27 - 29

// local object: a Decimal column of the linked item states AutoFormatType = 1 and no expression; the declaration of the report is what the tests check.
report 80382 "RX Rvw F ColType"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt01.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(LineAmt; Amt) { AutoFormatType = 1; }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    var
        Amt: Decimal;
}

// local object: a Decimal column of the linked item states AutoFormatType = 1 and AutoFormatExpression with a blank Code variable; the declaration of the report is what the tests check.
report 80383 "RX Rvw F ColTypeVar"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt02.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(LineAmt; Amt) { AutoFormatExpression = CurrCode; AutoFormatType = 1; }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    var
        CurrCode: Code[10];
        Amt: Decimal;
}

// local object: Decimal columns of the linked item and of the Integer item state AutoFormatType = 1 and AutoFormatExpression with a blank field of the top item; the declaration of the report is what the tests check.
report 80384 "RX Rvw F ColTypeParent"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt03.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(LineAmt; Amt) { AutoFormatExpression = Head.Txt; AutoFormatType = 1; }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteAmt; Amt) { AutoFormatExpression = Head.Txt; AutoFormatType = 1; }
            }
            trigger OnAfterGetRecord()
            begin
                Head.Txt := '';
            end;
        }
    }

    var
        Amt: Decimal;
}

// local object: a Decimal column of the linked item states AutoFormatType = 1 and AutoFormatExpression with a procedure that returns blank; the declaration of the report is what the tests check.
report 80385 "RX Rvw F ColTypeFunction"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt04.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(LineAmt; Amt) { AutoFormatExpression = GetCurrCode(); AutoFormatType = 1; }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    var
        CurrCode: Code[10];
        Amt: Decimal;

    local procedure GetCurrCode(): Code[10]
    begin
        exit(CurrCode);
    end;
}

// local object: a Decimal column of the top item states AutoFormatType = 2 and AutoFormatExpression with a blank field of its own item; the declaration of the report is what the tests check.
report 80386 "RX Rvw F ColUnitAmount"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt05.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadAmt; Amt) { AutoFormatExpression = Txt; AutoFormatType = 2; }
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
            trigger OnAfterGetRecord()
            begin
                Head.Txt := '';
            end;
        }
    }

    var
        Amt: Decimal;
}

// local object: a Decimal column of the linked item states DecimalPlaces = 0 : 5; the declaration of the report is what the tests check.
report 80387 "RX Rvw F ColDecimalPlaces"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt06.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(LineAmt; Amt) { DecimalPlaces = 0 : 5; }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    var
        Amt: Decimal;
}

// local object: the linked item states UseTemporary and OnAfterGetRecord of the top item inserts one row; the declaration of the report is what the tests check.
report 80388 "RX Rvw F LineTemp"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt07.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                UseTemporary = true;
                column(LineCol; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
            trigger OnAfterGetRecord()
            begin
                Line.DeleteAll();
                Line.Init();
                Line.Id := Head.Id;
                Line.Ref := Head.Id;
                Line.Insert();
            end;
        }
    }
}

// local object: the linked item states UseTemporary and nothing inserts a row; the declaration of the report is what the tests check.
report 80389 "RX Rvw F LineTempNoRow"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt08.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                UseTemporary = true;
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

// local object: an item on a table of the app states a view and no DataItemLink; the declaration of the report is what the tests check.
report 80390 "RX Rvw F FreeView"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt09.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Free; "RX Rvw Kid")
            {
                DataItemTableView = sorting(Id);
                column(FreeCol; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }
}

// local object: an item on a table of the app states a view, UseTemporary and no DataItemLink, and its OnPreDataItem inserts one row; the declaration of the report is what the tests check.
report 80391 "RX Rvw F FreeTemp"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt10.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Free; "RX Rvw Kid")
            {
                DataItemTableView = sorting(Id);
                UseTemporary = true;
                column(FreeCol; Id) { }
                trigger OnPreDataItem()
                begin
                    Free.DeleteAll();
                    Free.Init();
                    Free.Id := Head.Id;
                    Free.Ref := 0;
                    Free.Insert();
                end;
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }
}

// local object: seven items with the properties of a sales order together; the declaration of the report is what the tests check.
report 80392 "RX Rvw F SalesOrder"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFmt11.docx';
    Caption = 'RX Rvw sales order';
    EnableHyperlinks = true;
    PreviewMode = PrintLayout;
    WordMergeDataItem = Head;

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            DataItemTableView = sorting(Id) where(Alt = filter(101 ..));
            RequestFilterFields = Id, Alt;
            RequestFilterHeading = 'Row';
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                DataItemLinkReference = Head;
                DataItemTableView = sorting(Id);
                UseTemporary = true;
                column(LineCol; Id) { }
                column(LineAmt; Amt) { AutoFormatExpression = Head.Txt; AutoFormatType = 1; }
                column(LinePrice; Amt) { AutoFormatExpression = Head.Txt; AutoFormatType = 2; }
                column(LineQty; Amt) { DecimalPlaces = 0 : 5; }
                column(LineSum; Amt) { AutoFormatExpression = GetCurrCode(); AutoFormatType = 1; }
            }
            dataitem(Work; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = filter(1 .. 99999));
                column(WorkCol; Number) { }
                trigger OnAfterGetRecord()
                begin
                    if Number = 2 then
                        CurrReport.Break();
                end;
            }
            dataitem(Vat; "RX Rvw Kid")
            {
                DataItemTableView = sorting(Id);
                UseTemporary = true;
                column(VatAmt; Amt) { AutoFormatExpression = Head.Txt; AutoFormatType = 1; }
                trigger OnPreDataItem()
                begin
                    Amt := 0;
                end;
            }
            dataitem(Free; "RX Rvw Kid")
            {
                DataItemTableView = sorting(Id);
                UseTemporary = true;
                column(FreeCol; Id) { }
                trigger OnPreDataItem()
                begin
                    Free.DeleteAll();
                    Free.Init();
                    Free.Id := Head.Id;
                    Free.Ref := 0;
                    Free.Insert();
                end;
            }
            dataitem(Letter; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(LetterCol; Number) { }
            }
            dataitem(Totals; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(TotalsAmt; Amt) { AutoFormatExpression = Head.Txt; AutoFormatType = 1; }
            }
            trigger OnAfterGetRecord()
            begin
                Head.Txt := '';
                Line.DeleteAll();
                Line.Init();
                Line.Id := Head.Id;
                Line.Ref := Head.Id;
                Line.Insert();
                CurrReport.Language := 1033;
            end;
        }
    }

    trigger OnInitReport()
    begin
        Started := true;
    end;

    var
        CurrCode: Code[10];
        Amt: Decimal;
        Started: Boolean;

    local procedure GetCurrCode(): Code[10]
    begin
        exit(CurrCode);
    end;
}
