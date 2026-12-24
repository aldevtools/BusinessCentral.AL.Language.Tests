// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: used by test codeunit 80344 (RXRvwTempTypeTests.Codeunit.al); tables RX Rvw Row and RX Rvw Kid of RxRvwFixtures.al; layouts
//   RxRvwTmp01 - RxRvwTmp08
// Facts: the data item tree of RX Rvw Fan KidLink (a top item on RX Rvw Row, below it a linked item and an item
//   on Integer with Number 1) with the linked item on a table with TableType = Temporary; seven reports state its properties one way each and one
//   has the seven items of a sales order (al-runner issue 6924). Every Word layout is a copy of RxRvwStatic03.docx: only static text with
//   rgba(1,2,3,1), rgba(4,5,6,0.5), rgba(7, 8, 9, 1.0) and rgb(1, 2, 3).
// BC versions: 27 - 29

table 80335 "RX Rvw Tmp"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Ref; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: an item on a table with TableType = Temporary states a view and UseTemporary, and its OnPreDataItem inserts one row; the declaration of the report is what the tests check.
report 80336 "RX Rvw T ViewTemp"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwTmp01.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Typ; "RX Rvw Tmp")
            {
                DataItemTableView = sorting(Id);
                UseTemporary = true;
                column(TypCol; Id) { }
                trigger OnPreDataItem()
                begin
                    Typ.DeleteAll();
                    Typ.Init();
                    Typ.Id := Head.Id;
                    Typ.Ref := 0;
                    Typ.Insert();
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

// local object: an item on a table with TableType = Temporary states a view and UseTemporary, and nothing inserts a row; the declaration of the report is what the tests check.
report 80337 "RX Rvw T ViewTempNoRow"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwTmp02.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Typ; "RX Rvw Tmp")
            {
                DataItemTableView = sorting(Id);
                UseTemporary = true;
                column(TypCol; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }
}

// local object: an item on a table with TableType = Temporary states a view and not UseTemporary, and its OnPreDataItem inserts one row; the declaration of the report is what the tests check.
report 80338 "RX Rvw T ViewOnly"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwTmp03.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Typ; "RX Rvw Tmp")
            {
                DataItemTableView = sorting(Id);
                column(TypCol; Id) { }
                trigger OnPreDataItem()
                begin
                    Typ.DeleteAll();
                    Typ.Init();
                    Typ.Id := Head.Id;
                    Typ.Ref := 0;
                    Typ.Insert();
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

// local object: an item on a table with TableType = Temporary states a DataItemLink and UseTemporary, and OnAfterGetRecord of the top item inserts one row; the declaration of the report is what the tests check.
report 80339 "RX Rvw T LinkTemp"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwTmp04.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Typ; "RX Rvw Tmp")
            {
                DataItemLink = Ref = field(Id);
                UseTemporary = true;
                column(TypCol; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
            trigger OnAfterGetRecord()
            begin
                Typ.DeleteAll();
                Typ.Init();
                Typ.Id := Head.Id;
                Typ.Ref := Head.Id;
                Typ.Insert();
            end;
        }
    }
}

// local object: an item on a table with TableType = Temporary states a DataItemLink and not UseTemporary, and OnAfterGetRecord of the top item inserts one row; the declaration of the report is what the tests check.
report 80340 "RX Rvw T LinkOnly"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwTmp05.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Typ; "RX Rvw Tmp")
            {
                DataItemLink = Ref = field(Id);
                column(TypCol; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
            trigger OnAfterGetRecord()
            begin
                Typ.DeleteAll();
                Typ.Init();
                Typ.Id := Head.Id;
                Typ.Ref := Head.Id;
                Typ.Insert();
            end;
        }
    }
}

// local object: an item on a table with TableType = Temporary states only UseTemporary, and its OnPreDataItem inserts one row; the declaration of the report is what the tests check.
report 80341 "RX Rvw T TempOnly"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwTmp06.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Typ; "RX Rvw Tmp")
            {
                UseTemporary = true;
                column(TypCol; Id) { }
                trigger OnPreDataItem()
                begin
                    Typ.DeleteAll();
                    Typ.Init();
                    Typ.Id := Head.Id;
                    Typ.Ref := 0;
                    Typ.Insert();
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

// local object: an item on a table with TableType = Temporary states no property, and its OnPreDataItem inserts one row; the declaration of the report is what the tests check.
report 80342 "RX Rvw T Bare"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwTmp07.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Typ; "RX Rvw Tmp")
            {
                column(TypCol; Id) { }
                trigger OnPreDataItem()
                begin
                    Typ.DeleteAll();
                    Typ.Init();
                    Typ.Id := Head.Id;
                    Typ.Ref := 0;
                    Typ.Insert();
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

// local object: seven items with the properties of a sales order together, one of them on the TableType = Temporary table with a view, UseTemporary and no row; the declaration of the report is what the tests check.
report 80343 "RX Rvw T SalesOrder"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwTmp08.docx';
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
            dataitem(Vat; "RX Rvw Tmp")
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
