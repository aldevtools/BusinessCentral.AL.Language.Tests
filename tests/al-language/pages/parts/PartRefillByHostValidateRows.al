// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 67940..67944
// local object: a ListPart on a temporary table and the host page shapes over it are what is under test.
// Probe (follow-up of PartRefillByHostValidate.al; al-runner issue 13065): a Card host's control over a page variable fills the
//   temporary rows of its ListPart again with another number of rows. Which rows does the part show next?
// Cells: a host whose OnAfterGetRecord fills the part and a host with a SubPageLink; row counts 3 to 0, 0 to 2, 3 to 2,
//   3 to 25, 25 to 2, 25 to 30, and a lookup instead of SetValue.
// Not measured: CurrPage.Update, a stored part, a part with other read triggers, a host that is not a Card, a fill from an
//   action, a part standing on another row than the first when it is filled, a fill that leaves the rows as they were, a host with both an
//   OnAfterGetRecord and a SubPageLink at these counts, a read of the part between two fills of one test.

table 67940 "PAG RN Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 67941 "PAG RN Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Header No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Num; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Computed; Integer) { }
    }

    keys
    {
        key(PK; "Header No.", "Line No.") { Clustered = true; }
    }
}

page 67940 "PAG RN Lines"
{
    PageType = ListPart;
    SourceTable = "PAG RN Line";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Num; Rec.Num) { ApplicationArea = All; }
                field(Computed; Rec.Computed) { ApplicationArea = All; }
            }
        }
    }

    // Computed is never stored: only the page's read of a row sets it.
    trigger OnAfterGetRecord()
    begin
        Rec.Computed := Rec.Qty * 10;
    end;

    // Rows 1..Count, Qty = Count * 100 + row number, so another count changes every value.
    procedure Fill(Count: Integer)
    var
        i: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll(false);
        for i := 1 to Count do begin
            Rec.Init();
            Rec."Header No." := 'H';
            Rec."Line No." := i * 10000;
            Rec.Num := i;
            Rec.Qty := Count * 100 + i;
            Rec.Insert(false);
        end;
        if Rec.FindSet() then;
    end;
}

page 67941 "PAG RN Read Card"
{
    PageType = Card;
    SourceTable = "PAG RN Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowCount; RowCount)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := '2';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(RowCount);
                    end;
                }
            }
            part(Lines; "PAG RN Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        RowCount := 3;
    end;

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Fill(RowCount);
    end;

    var
        RowCount: Integer;
}

page 67942 "PAG RN Linked Card"
{
    PageType = Card;
    SourceTable = "PAG RN Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowCount; RowCount)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := '25';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(RowCount);
                    end;
                }
            }
            part(Lines; "PAG RN Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        RowCount := 3;
        CurrPage.Lines.Page.Fill(RowCount);
    end;

    var
        RowCount: Integer;
}

page 67943 "PAG RN Lookup None Card"
{
    PageType = Card;
    SourceTable = "PAG RN Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowCount; RowCount)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := '0';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(RowCount);
                    end;
                }
            }
            part(Lines; "PAG RN Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        RowCount := 3;
        CurrPage.Lines.Page.Fill(RowCount);
    end;

    var
        RowCount: Integer;
}

codeunit 67944 "PAG RN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Read_NoRows_PartRows()
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(0);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Read_NoneThenTwo_PartRows()
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(0);
        Card.RowCount.SetValue(2);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Read_TwoRows_PartRows()
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(2);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Read_Many_PartRows()
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Read_ManyThenTwo_PartRows()
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        Card.RowCount.SetValue(2);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Read_ManyThenMore_PartRows()
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        Card.RowCount.SetValue(30);
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Linked_NoRows_PartRows()
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(0);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Linked_NoneThenTwo_PartRows()
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(0);
        Card.RowCount.SetValue(2);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Linked_TwoRows_PartRows()
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(2);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Linked_Many_PartRows()
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Linked_ManyThenTwo_PartRows()
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        Card.RowCount.SetValue(2);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Linked_ManyThenMore_PartRows()
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.SetValue(25);
        Card.RowCount.SetValue(30);
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Read_LookupTwo_PartRows()
    var
        Card: TestPage "PAG RN Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.Lookup();
        Observer.Observe('count', Card.RowCount.Value());
        if not TryRowsRead(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Linked_LookupMany_PartRows()
    var
        Card: TestPage "PAG RN Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.Lookup();
        Observer.Observe('count', Card.RowCount.Value());
        if not TryRowsLinked(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure None_LookupNoRows_PartRows()
    var
        Card: TestPage "PAG RN Lookup None Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RowCount.Lookup();
        Observer.Observe('count', Card.RowCount.Value());
        if not TryRowsNone(Card) then
            Observer.ObserveError('error');
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Header: Record "PAG RN Header";
    begin
        Header.DeleteAll();
        Header."No." := 'H';
        Header.Insert();
        // The pages of one test run in transactions of their own.
        Commit();
    end;

    // Skips the blank new line an editable part offers after its last row.
    [TryFunction]
    local procedure TryRowsRead(var Card: TestPage "PAG RN Read Card")
    var
        Result: Text;
    begin
        if Card.Lines.First() then
            repeat
                if not (Card.Lines.Num.Value() in ['', '0']) then
                    Result += Card.Lines.Num.Value() + '=' + Card.Lines.Computed.Value() + ' ';
            until not Card.Lines.Next();
        Observer.Observe('rows', Result);
    end;

    // Skips the blank new line an editable part offers after its last row.
    [TryFunction]
    local procedure TryRowsLinked(var Card: TestPage "PAG RN Linked Card")
    var
        Result: Text;
    begin
        if Card.Lines.First() then
            repeat
                if not (Card.Lines.Num.Value() in ['', '0']) then
                    Result += Card.Lines.Num.Value() + '=' + Card.Lines.Computed.Value() + ' ';
            until not Card.Lines.Next();
        Observer.Observe('rows', Result);
    end;

    // Skips the blank new line an editable part offers after its last row.
    [TryFunction]
    local procedure TryRowsNone(var Card: TestPage "PAG RN Lookup None Card")
    var
        Result: Text;
    begin
        if Card.Lines.First() then
            repeat
                if not (Card.Lines.Num.Value() in ['', '0']) then
                    Result += Card.Lines.Num.Value() + '=' + Card.Lines.Computed.Value() + ' ';
            until not Card.Lines.Next();
        Observer.Observe('rows', Result);
    end;
}
