// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: used by test codeunit 97251 (RXRvwFilledTests.Codeunit.al); tables RX Rvw Row and RX Rvw Kid of RxRvwFixtures.al; layouts
//   RxRvwFld01 - RxRvwFld07
// Facts: a top item on RX Rvw Row, below it one more item on RX Rvw Kid and an item on Integer with Number 1; each report adds one form of a
//   column or of an item (al-runner issue 6924). Every Word layout holds only static text with rgba(1,2,3,1), rgba(4,5,6,0.5),
//   rgba(7, 8, 9, 1.0) and rgb(1, 2, 3).
// BC versions: 27 - 29

// local object: columns with AutoFormatExpression filled by a text constant, with AutoFormatType 0, 1, 2, 10, 11 and without one; the declaration of the report is what the tests check.
report 97250 "RX Rvw FF Constant"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFld01.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Amt) { AutoFormatExpression = 'EUR'; AutoFormatType = 1; }
                column(A2; Amt) { AutoFormatExpression = 'EUR'; AutoFormatType = 2; }
                column(A0; Amt) { AutoFormatExpression = 'EUR'; AutoFormatType = 0; }
                column(A10; Amt) { AutoFormatExpression = '1,EUR'; AutoFormatType = 10; }
                column(A11; Amt) { AutoFormatExpression = '<Precision,0:0><Standard Format,0>'; AutoFormatType = 11; }
                column(ANoType; Amt) { AutoFormatExpression = 'EUR'; }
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

// local object: columns with AutoFormatExpression filled by a field of the own or the parent item (AutoFormatType 1 and 2); the declaration of the report is what the tests check.
report 97251 "RX Rvw FF Field"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFld02.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            column(HeadAmt; Amt) { AutoFormatExpression = Txt; AutoFormatType = 2; }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Amt) { AutoFormatExpression = Head.Txt; AutoFormatType = 1; }
                column(A2; Amt) { AutoFormatExpression = Head.Txt; AutoFormatType = 2; }
                column(AOwn; Amt) { AutoFormatExpression = Line.Txt; AutoFormatType = 1; }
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

// local object: columns with AutoFormatExpression filled by a procedure of the report (AutoFormatType 1 and 2); the declaration of the report is what the tests check.
report 97252 "RX Rvw FF Function"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFld03.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            column(HeadAmt; Amt) { AutoFormatExpression = GetCurrCode(); AutoFormatType = 1; }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Amt) { AutoFormatExpression = GetCurrCode(); AutoFormatType = 1; }
                column(A2; Amt) { AutoFormatExpression = CodeOf(Line.Id); AutoFormatType = 2; }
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

    local procedure GetCurrCode(): Code[10]
    begin
        exit('EUR');
    end;

    local procedure CodeOf(Id: Integer): Text
    begin
        exit('C' + Format(Id));
    end;

}

// local object: a linked item with UseTemporary and a view; the top item inserts one temporary row per row; the declaration of the report is what the tests check.
report 97253 "RX Rvw FF LinkTempView"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFld04.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                DataItemTableView = sorting(Id) where(Id = filter(900 ..));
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
                Line.Id := 900 + Head.Id;
                Line.Ref := Head.Id;
                Line.Insert();
            end;
        }
    }

}

// local object: an item with UseTemporary and a view and no DataItemLink; OnPreDataItem inserts one temporary row; the declaration of the report is what the tests check.
report 97254 "RX Rvw FF FreeTempView"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFld05.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Free; "RX Rvw Kid")
            {
                DataItemTableView = sorting(Id) where(Id = filter(900 ..));
                UseTemporary = true;
                column(FreeCol; Id) { }
                trigger OnPreDataItem()
                begin
                    Free.DeleteAll();
                    Free.Init();
                    Free.Id := 900 + Head.Id;
                    Free.Ref := Head.Id;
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

// local object: an item with UseTemporary, no view and no DataItemLink; nothing inserts a row; the declaration of the report is what the tests check.
report 97255 "RX Rvw FF FreeTempNoView"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFld06.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Free; "RX Rvw Kid")
            {
                UseTemporary = true;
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

// local object: an item on a table with no property; it reads both rows for each row of the top item; the declaration of the report is what the tests check.
report 97256 "RX Rvw FF FreeBare"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwFld07.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Free; "RX Rvw Kid")
            {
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
