// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope (Cloud)
// local object: the page shapes around a repeater control with an Editable expression, and their triggers, are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 56400, log codeunit 56401, pages 56402 to 56405, 56407, 56408,
//   56410, 56412 to 56414, page extensions 56406 and 56409, subscriber codeunit 56411, test codeunit 56450
// Probe (al-runner issue 10751, the edges of EditableExpressionReadOn.al): when a TestPage opens a list whose repeater has a
//   control with Editable = IsOrderRow (a page variable OnAfterGetRecord sets), the client reads past its window of 20 rows: up
//   to 20 rows after the window, then on when a move reaches the last row it holds. Here, each fact flipped on its own:
//   - the expression: a compound expression of a page variable and a field of Rec, a field hidden by Visible = false, a field a page extension adds, a compound expression
//     on a tree (56403, 56404, 56406, 56407);
//   - the code that runs with each row read: OnAfterGetRecord of a page extension, a subscriber of OnAfterGetRecordEvent (56409,
//     56411);
//   - how the page opens: a PageHandler of Page.Run, TestPage.Trap of Page.Run with a record on the first or a middle row, a
//     Page variable after SetRecord, OnOpenPage that gets a middle row (56412);
//   - the filters TestPage.Filter sets: two in a row, one cleared, an OR expression, one after the test wrote a row;
//   - the boundaries: views of 40, 45, 60, 70, 80 and 99 rows, Next onto the last row held, GoToKey onto the last row of the
//     view and past it, and Last;
//   - an action that inserts a row before, among or after the rows held, with and without CurrPage.Update; an action that flips
//     IsOrderRow without a fetch, on the flat page and on the tree (56413, 56414).
//   Rows (table 56400): row i of N has Line No. 10 * i, Kind (i - 1) mod 3 (Header, Order, Comment), Indentation 0 on a header
//   row and 1 on the others, Quantity i. IsOrderRow is true on the Order rows only.
//   The log (codeunit 56401): R<line no> for OnAfterGetRecord, C<line no> for OnAfterGetCurrRecord, X<line no> for the
//   extension's OnAfterGetRecord, S<line no> for the subscriber, in order. Take() writes a move R n;R n;C n as M n, and a run of
//   one kind of entry (R or M) over rows that follow each other (Line No. + 10) as <kind><first>-<last>.
//   A move's read is <return value>|<line no of the row it lands on>|<log of the triggers it ran>.
// BC versions: 27, 28, 29

table 56400 "TP RO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(3; Kind; Option) { OptionMembers = Header,Order,Comment; }
        field(4; Indentation; Integer) { }
        field(5; Quantity; Integer) { }
        field(6; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }

    // Fills this instance (the page's temporary Rec or the stored table) with rows 1 to RowCount and leaves it on the first.
    procedure FillRows(RowCount: Integer)
    var
        i: Integer;
    begin
        Rec.DeleteAll();
        for i := 1 to RowCount do
            AddRow(10 * i, i);
        if Rec.FindFirst() then;
    end;

    // Inserts the row with Line No. LineNo, of kind (Index - 1) mod 3.
    procedure AddRow(LineNo: Integer; Index: Integer)
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec.Kind := (Index - 1) mod 3;
        if Rec.Kind = Rec.Kind::Header then
            Rec.Indentation := 0
        else
            Rec.Indentation := 1;
        Rec.Quantity := Index;
        Rec.Description := 'Row';
        Rec.Insert();
    end;
}

// The page triggers that ran, and the settings the pages that fill their own rows or insert one read.
codeunit 56401 "TP RO Log"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];
        RowCount: Integer;
        PendingLineNo: Integer;

    procedure Add(Kind: Text; LineNo: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(LineNo);
    end;

    // The entries since the last Take or Reset: R n;R n;C n as M n, then a run of R or of M over rows that follow each other
    // as <kind><first>-<last>.
    procedure Take() Taken: Text
    var
        K: List of [Text];
        N: List of [Integer];
        i: Integer;
        j: Integer;
        Kind: Text;
        First: Integer;
        Last: Integer;
    begin
        i := 1;
        while i <= Kinds.Count() do
            if IsMove(i) then begin
                K.Add('M');
                N.Add(Nums.Get(i));
                i += 3;
            end else begin
                K.Add(Kinds.Get(i));
                N.Add(Nums.Get(i));
                i += 1;
            end;
        i := 1;
        while i <= K.Count() do begin
            Kind := K.Get(i);
            First := N.Get(i);
            Last := First;
            j := i + 1;
            if (Kind = 'R') or (Kind = 'M') then
                while Follows(K, N, j, Kind, Last) do begin
                    Last := N.Get(j);
                    j += 1;
                end;
            if Last = First then
                Taken += Kind + Format(First, 0, 9) + ';'
            else
                Taken += Kind + Format(First, 0, 9) + '-' + Format(Last, 0, 9) + ';';
            i := j;
        end;
        Clear(Kinds);
        Clear(Nums);
    end;

    // Whether entry j exists, is of Kind and is on the row after Last (AL evaluates both sides of and).
    local procedure Follows(K: List of [Text]; N: List of [Integer]; j: Integer; Kind: Text; Last: Integer): Boolean
    begin
        if j > K.Count() then
            exit(false);
        exit((K.Get(j) = Kind) and (N.Get(j) = Last + 10));
    end;

    local procedure IsMove(i: Integer): Boolean
    begin
        if i + 2 > Kinds.Count() then
            exit(false);
        exit((Kinds.Get(i) = 'R') and (Kinds.Get(i + 1) = 'R') and (Kinds.Get(i + 2) = 'C') and
            (Nums.Get(i + 1) = Nums.Get(i)) and (Nums.Get(i + 2) = Nums.Get(i)));
    end;

    procedure Reset()
    begin
        Clear(Kinds);
        Clear(Nums);
        RowCount := 0;
        PendingLineNo := 0;
    end;

    procedure SetRows(NewRowCount: Integer)
    begin
        RowCount := NewRowCount;
    end;

    procedure Rows(): Integer
    begin
        exit(RowCount);
    end;

    // The Line No. of the row the insert actions of 56413 insert.
    procedure SetPendingLineNo(LineNo: Integer)
    begin
        PendingLineNo := LineNo;
    end;

    procedure PendingLine(): Integer
    begin
        exit(PendingLineNo);
    end;
}

// The flat page: a Worksheet over the stored table, the test inserts the rows.
page 56402 "TP RO Flat"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow;
                }
                field(DescCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
}

// 56402 with Editable = IsOrderRow and (Rec.Quantity > 0), and no other expression.
page 56403 "TP RO Flat Compound"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow and (Rec.Quantity > 0);
                }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
}

// 56402 with the Editable expression on a field hidden by Visible = false, and no other expression.
page 56404 "TP RO Hidden"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Visible = false;
                    Editable = IsOrderRow;
                }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
}

// 56402 with no expression; page extension 56406 adds a field with one.
page 56405 "TP RO Ext Base"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
}

// A temporary tree filled in OnOpenPage, with Editable = IsOrderRow and AllowEdit.
page 56407 "TP RO Tree Compound"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Rec.Indentation;
                IndentationControls = LineCtl;
                ShowAsTree = true;
                TreeInitialState = ExpandAll;

                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow and AllowEdit;
                }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillRows(TriggerLog.Rows());
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        AllowEdit := true;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
        AllowEdit: Boolean;
}

// 56402; page extension 56409 adds OnAfterGetRecord, which logs X<line no>.
page 56408 "TP RO Flat ExtLog"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow;
                }
                field(DescCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
}

// 56402; codeunit 56411 subscribes to its OnAfterGetRecordEvent and logs S<line no>.
page 56410 "TP RO Flat Sub"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow;
                }
                field(DescCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
}

// 56402 whose OnOpenPage gets row 15 (Line No. 150).
page 56412 "TP RO Flat OnOpenGet"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow;
                }
                field(DescCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Rec.Get(150) then;
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
}

// 56402 with actions: InsertRow inserts the row TriggerLog.PendingLine() names, InsertRowUpdate then calls CurrPage.Update(false), FlipEdit flips IsOrderRow.
page 56413 "TP RO Flat Actions"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow;
                }
                field(DescCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRow)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    InsertPending(false);
                end;
            }
            action(InsertRowUpdate)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    InsertPending(true);
                end;
            }
            action(FlipEdit)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    IsOrderRow := not IsOrderRow;
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    local procedure InsertPending(Update: Boolean)
    var
        Row: Record "TP RO Row";
    begin
        Row.AddRow(TriggerLog.PendingLine(), 2);
        if Update then
            CurrPage.Update(false);
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
}

// A temporary tree filled in OnOpenPage, Editable = IsOrderRow, an action FlipEdit flips IsOrderRow.
page 56414 "TP RO Tree Action"
{
    PageType = Worksheet;
    SourceTable = "TP RO Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Rec.Indentation;
                IndentationControls = LineCtl;
                ShowAsTree = true;
                TreeInitialState = ExpandAll;

                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow;
                }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(FlipEdit)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    IsOrderRow := not IsOrderRow;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillRows(TriggerLog.Rows());
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
        IsOrderRow: Boolean;
}

// 56405 with a field whose Editable expression reads a variable of the extension, which its OnAfterGetRecord sets.
pageextension 56406 "TP RO Ext Field" extends "TP RO Ext Base"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtQtyCtl; Rec.Quantity)
            {
                ApplicationArea = All;
                Editable = ExtIsOrderRow;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtIsOrderRow := Rec.Kind = Rec.Kind::Order;
    end;

    var
        ExtIsOrderRow: Boolean;
}

// The OnAfterGetRecord of an extension of 56408: it logs X<line no>.
pageextension 56409 "TP RO ExtLog" extends "TP RO Flat ExtLog"
{
    trigger OnAfterGetRecord()
    begin
        TriggerLog.Add('X', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
}

// A subscriber of OnAfterGetRecordEvent of 56410: it logs S<line no>.
codeunit 56411 "TP RO Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"TP RO Flat Sub", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnAfterGetRecordEvent(var Rec: Record "TP RO Row")
    var
        TriggerLog: Codeunit "TP RO Log";
    begin
        TriggerLog.Add('S', Rec."Line No.");
    end;
}

codeunit 56450 "TP RO Edge Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        TriggerLog: Codeunit "TP RO Log";

    // Deletes the rows of the stored table and resets the log: at the start of a test and before its Verify.
    local procedure Initialize()
    var
        Row: Record "TP RO Row";
    begin
        Row.DeleteAll();
        TriggerLog.Reset();
    end;

    // <return value>|<line no of the row TP RO Flat lands on>|<the triggers it ran>.
    local procedure ReadFlat(Moved: Boolean; var P: TestPage "TP RO Flat"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // <return value>|<line no of the row TP RO Flat Compound lands on>|<the triggers it ran>.
    local procedure ReadFlatCompound(Moved: Boolean; var P: TestPage "TP RO Flat Compound"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // <return value>|<line no of the row TP RO Hidden lands on>|<the triggers it ran>.
    local procedure ReadHidden(Moved: Boolean; var P: TestPage "TP RO Hidden"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // <return value>|<line no of the row TP RO Ext Base lands on>|<the triggers it ran>.
    local procedure ReadExtBase(Moved: Boolean; var P: TestPage "TP RO Ext Base"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // <return value>|<line no of the row TP RO Tree Compound lands on>|<the triggers it ran>.
    local procedure ReadTreeCompound(Moved: Boolean; var P: TestPage "TP RO Tree Compound"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // <return value>|<line no of the row TP RO Flat ExtLog lands on>|<the triggers it ran>.
    local procedure ReadExtLog(Moved: Boolean; var P: TestPage "TP RO Flat ExtLog"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // <return value>|<line no of the row TP RO Flat Sub lands on>|<the triggers it ran>.
    local procedure ReadSub(Moved: Boolean; var P: TestPage "TP RO Flat Sub"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // <return value>|<line no of the row TP RO Flat OnOpenGet lands on>|<the triggers it ran>.
    local procedure ReadOnOpenGet(Moved: Boolean; var P: TestPage "TP RO Flat OnOpenGet"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // <return value>|<line no of the row TP RO Flat Actions lands on>|<the triggers it ran>.
    local procedure ReadActions(Moved: Boolean; var P: TestPage "TP RO Flat Actions"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // <return value>|<line no of the row TP RO Tree Action lands on>|<the triggers it ran>.
    local procedure ReadTreeAction(Moved: Boolean; var P: TestPage "TP RO Tree Action"): Text
    begin
        exit(Format(Moved) + '|' + P.LineCtl.Value() + '|' + TriggerLog.Take());
    end;

    // The PageHandler of Flat30_PageHandlerRun: the page Page.Run runs.
    [PageHandler]
    procedure FlatHandler(var P: TestPage "TP RO Flat")
    begin
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
    end;

    // OpenEdit of 56403 over 30 rows, then Last and First.
    [Test]
    procedure FlatCompound30_OpenLastFirst()
    var
        P: TestPage "TP RO Flat Compound";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatCompound(true, P));
        Observer.Observe('last', ReadFlatCompound(P.Last(), P));
        Observer.Observe('editable last', Format(P.QtyCtl.Editable()) + '/' + P.QtyCtl.Value());
        Observer.Observe('first', ReadFlatCompound(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56404 over 30 rows, then Last and First.
    [Test]
    procedure Hidden30_OpenLastFirst()
    var
        P: TestPage "TP RO Hidden";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadHidden(true, P));
        Observer.Observe('last', ReadHidden(P.Last(), P));
        Observer.Observe('first', ReadHidden(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56406 over 30 rows, then Last and First.
    [Test]
    procedure ExtBase30_OpenLastFirst()
    var
        P: TestPage "TP RO Ext Base";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadExtBase(true, P));
        Observer.Observe('last', ReadExtBase(P.Last(), P));
        Observer.Observe('editable last', Format(P.ExtQtyCtl.Editable()) + '/' + P.ExtQtyCtl.Value());
        Observer.Observe('first', ReadExtBase(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56407 over 30 rows, then Last and First.
    [Test]
    procedure TreeCompound30_OpenLastFirst()
    var
        P: TestPage "TP RO Tree Compound";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        TriggerLog.SetRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadTreeCompound(true, P));
        Observer.Observe('last', ReadTreeCompound(P.Last(), P));
        Observer.Observe('editable last', Format(P.QtyCtl.Editable()) + '/' + P.QtyCtl.Value());
        Observer.Observe('first', ReadTreeCompound(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of the page 56409 extends or subscribes to, over 30 rows, then Last.
    [Test]
    procedure ExtLog30_OpenLast()
    var
        P: TestPage "TP RO Flat ExtLog";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadExtLog(true, P));
        Observer.Observe('last', ReadExtLog(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of the page 56411 extends or subscribes to, over 30 rows, then Last.
    [Test]
    procedure Sub30_OpenLast()
    var
        P: TestPage "TP RO Flat Sub";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadSub(true, P));
        Observer.Observe('last', ReadSub(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // Page.Run of 56402 over 30 rows, read in a PageHandler: open, Last and First.
    [Test]
    [HandlerFunctions('FlatHandler')]
    procedure Flat30_PageHandlerRun()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        Page.Run(Page::"TP RO Flat");
        Initialize();
        Observer.Finish();
    end;

    // PAGE.Run of 56402 with the record of Line No. 10, caught by TestPage.Trap: open, Previous, First, Last.
    [Test]
    procedure Flat30_TrapRecordFirst()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        Row.Get(10);
        TriggerLog.Take();
        P.Trap();
        Page.Run(Page::"TP RO Flat", Row);
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // PAGE.Run of 56402 with the record of Line No. 150, caught by TestPage.Trap: open, Previous, First, Last.
    [Test]
    procedure Flat30_TrapRecordMiddle()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        Row.Get(150);
        TriggerLog.Take();
        P.Trap();
        Page.Run(Page::"TP RO Flat", Row);
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // A Page variable of 56402 after SetRecord of Line No. 150, Run, caught by TestPage.Trap: open, Previous, First, Last.
    [Test]
    procedure Flat30_TrapVariableSetRecord()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
        FlatPage: Page "TP RO Flat";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        Row.Get(150);
        TriggerLog.Take();
        FlatPage.SetRecord(Row);
        P.Trap();
        FlatPage.Run();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56412 over 30 rows (OnOpenPage gets Line No. 150): open, Previous, First, Last.
    [Test]
    procedure OnOpenGet30_OpenPreviousFirstLast()
    var
        P: TestPage "TP RO Flat OnOpenGet";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadOnOpenGet(true, P));
        Observer.Observe('previous', ReadOnOpenGet(P.Previous(), P));
        Observer.Observe('first', ReadOnOpenGet(P.First(), P));
        Observer.Observe('last', ReadOnOpenGet(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 60 rows, Filter.SetFilter Line No. 310.., then 210.., then Last.
    [Test]
    procedure Flat60_FilterTwice()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.Filter.SetFilter("Line No.", '310..');
        Observer.Observe('filter 310..', P.LineCtl.Value() + '|' + TriggerLog.Take());
        P.Filter.SetFilter("Line No.", '210..');
        Observer.Observe('filter 210..', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 60 rows, Filter.SetFilter Line No. 310.., then '', then Last.
    [Test]
    procedure Flat60_FilterCleared()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.Filter.SetFilter("Line No.", '310..');
        Observer.Observe('filter 310..', P.LineCtl.Value() + '|' + TriggerLog.Take());
        P.Filter.SetFilter("Line No.", '');
        Observer.Observe('filter cleared', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 60 rows, Filter.SetFilter Line No. 110..300|410..600, then Last.
    [Test]
    procedure Flat60_FilterOr()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.Filter.SetFilter("Line No.", '110..300|410..600');
        Observer.Observe('filter or', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 60 rows, a read, the test inserts Line No. 605, Filter.SetFilter Line No. 310.., then Last.
    [Test]
    procedure Flat60_FilterAfterWrite()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('read', P.LineCtl.Value());
        Row.AddRow(605, 2);
        P.Filter.SetFilter("Line No.", '310..');
        Observer.Observe('filter 310..', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 40 rows, Next onto Line No. 400, then Last.
    [Test]
    procedure Flat40_NextOntoTheLastRowHeld()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(40);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.GoToKey(390);
        TriggerLog.Take();
        Observer.Observe('next onto 400', ReadFlat(P.Next(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 40 rows, GoToKey of its last row, then Last.
    [Test]
    procedure Flat40_GoToKeyLastRow()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(40);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey last', ReadFlat(P.GoToKey(400), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 40 rows, GoToKey of a key past its last row, then Last.
    [Test]
    procedure Flat40_GoToKeyMiss()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(40);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey miss', ReadFlat(P.GoToKey(405), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 40 rows, then Last and First.
    [Test]
    procedure Flat40_LastFirst()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(40);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 45 rows, Next onto Line No. 400, then Last.
    [Test]
    procedure Flat45_NextOntoTheLastRowHeld()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(45);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.GoToKey(390);
        TriggerLog.Take();
        Observer.Observe('next onto 400', ReadFlat(P.Next(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 45 rows, GoToKey of its last row, then Last.
    [Test]
    procedure Flat45_GoToKeyLastRow()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(45);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey last', ReadFlat(P.GoToKey(450), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 45 rows, GoToKey of a key past its last row, then Last.
    [Test]
    procedure Flat45_GoToKeyMiss()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(45);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey miss', ReadFlat(P.GoToKey(455), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 45 rows, then Last and First.
    [Test]
    procedure Flat45_LastFirst()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(45);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 60 rows, Next onto Line No. 400, then Last.
    [Test]
    procedure Flat60_NextOntoTheLastRowHeld()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.GoToKey(390);
        TriggerLog.Take();
        Observer.Observe('next onto 400', ReadFlat(P.Next(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 60 rows, GoToKey of its last row, then Last.
    [Test]
    procedure Flat60_GoToKeyLastRow()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey last', ReadFlat(P.GoToKey(600), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 60 rows, GoToKey of a key past its last row, then Last.
    [Test]
    procedure Flat60_GoToKeyMiss()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey miss', ReadFlat(P.GoToKey(605), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 60 rows, then Last and First.
    [Test]
    procedure Flat60_LastFirst()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 70 rows, Next onto Line No. 400 and 600, then Last.
    [Test]
    procedure Flat70_NextOntoTheLastRowHeld()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(70);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.GoToKey(390);
        TriggerLog.Take();
        Observer.Observe('next onto 400', ReadFlat(P.Next(), P));
        P.GoToKey(590);
        TriggerLog.Take();
        Observer.Observe('next onto 600', ReadFlat(P.Next(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 70 rows, GoToKey of its last row, then Last.
    [Test]
    procedure Flat70_GoToKeyLastRow()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(70);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey last', ReadFlat(P.GoToKey(700), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 70 rows, GoToKey of a key past its last row, then Last.
    [Test]
    procedure Flat70_GoToKeyMiss()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(70);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey miss', ReadFlat(P.GoToKey(705), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 70 rows, then Last and First.
    [Test]
    procedure Flat70_LastFirst()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(70);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 80 rows, Next onto Line No. 400 and 600, then Last.
    [Test]
    procedure Flat80_NextOntoTheLastRowHeld()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(80);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.GoToKey(390);
        TriggerLog.Take();
        Observer.Observe('next onto 400', ReadFlat(P.Next(), P));
        P.GoToKey(590);
        TriggerLog.Take();
        Observer.Observe('next onto 600', ReadFlat(P.Next(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 80 rows, GoToKey of its last row, then Last.
    [Test]
    procedure Flat80_GoToKeyLastRow()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(80);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey last', ReadFlat(P.GoToKey(800), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 80 rows, GoToKey of a key past its last row, then Last.
    [Test]
    procedure Flat80_GoToKeyMiss()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(80);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey miss', ReadFlat(P.GoToKey(805), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 80 rows, then Last and First.
    [Test]
    procedure Flat80_LastFirst()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(80);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 99 rows, Next onto Line No. 400 and 600, then Last.
    [Test]
    procedure Flat99_NextOntoTheLastRowHeld()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(99);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.GoToKey(390);
        TriggerLog.Take();
        Observer.Observe('next onto 400', ReadFlat(P.Next(), P));
        P.GoToKey(590);
        TriggerLog.Take();
        Observer.Observe('next onto 600', ReadFlat(P.Next(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 99 rows, GoToKey of its last row, then Last.
    [Test]
    procedure Flat99_GoToKeyLastRow()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(99);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey last', ReadFlat(P.GoToKey(990), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 99 rows, GoToKey of a key past its last row, then Last.
    [Test]
    procedure Flat99_GoToKeyMiss()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(99);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey miss', ReadFlat(P.GoToKey(995), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56402 over 99 rows, then Last and First.
    [Test]
    procedure Flat99_LastFirst()
    var
        P: TestPage "TP RO Flat";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(99);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56413 over 60 rows, InsertRow of Line No. 5, then GoToKey of it, First and Last.
    [Test]
    procedure Actions60_InsertBefore()
    var
        P: TestPage "TP RO Flat Actions";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadActions(true, P));
        TriggerLog.SetPendingLineNo(5);
        P.InsertRow.Invoke();
        Observer.Observe('action', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('gotokey inserted', ReadActions(P.GoToKey(5), P));
        Observer.Observe('first', ReadActions(P.First(), P));
        Observer.Observe('last', ReadActions(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56413 over 60 rows, InsertRowUpdate of Line No. 5, then GoToKey of it, First and Last.
    [Test]
    procedure Actions60_InsertBeforeUpdate()
    var
        P: TestPage "TP RO Flat Actions";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadActions(true, P));
        TriggerLog.SetPendingLineNo(5);
        P.InsertRowUpdate.Invoke();
        Observer.Observe('action', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('gotokey inserted', ReadActions(P.GoToKey(5), P));
        Observer.Observe('first', ReadActions(P.First(), P));
        Observer.Observe('last', ReadActions(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56413 over 60 rows, InsertRow of Line No. 155, then GoToKey of it, First and Last.
    [Test]
    procedure Actions60_InsertAmong()
    var
        P: TestPage "TP RO Flat Actions";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadActions(true, P));
        TriggerLog.SetPendingLineNo(155);
        P.InsertRow.Invoke();
        Observer.Observe('action', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('gotokey inserted', ReadActions(P.GoToKey(155), P));
        Observer.Observe('first', ReadActions(P.First(), P));
        Observer.Observe('last', ReadActions(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56413 over 60 rows, InsertRowUpdate of Line No. 155, then GoToKey of it, First and Last.
    [Test]
    procedure Actions60_InsertAmongUpdate()
    var
        P: TestPage "TP RO Flat Actions";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadActions(true, P));
        TriggerLog.SetPendingLineNo(155);
        P.InsertRowUpdate.Invoke();
        Observer.Observe('action', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('gotokey inserted', ReadActions(P.GoToKey(155), P));
        Observer.Observe('first', ReadActions(P.First(), P));
        Observer.Observe('last', ReadActions(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56413 over 60 rows, InsertRow of Line No. 505, then GoToKey of it, First and Last.
    [Test]
    procedure Actions60_InsertAfter()
    var
        P: TestPage "TP RO Flat Actions";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadActions(true, P));
        TriggerLog.SetPendingLineNo(505);
        P.InsertRow.Invoke();
        Observer.Observe('action', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('gotokey inserted', ReadActions(P.GoToKey(505), P));
        Observer.Observe('first', ReadActions(P.First(), P));
        Observer.Observe('last', ReadActions(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56413 over 60 rows, InsertRowUpdate of Line No. 505, then GoToKey of it, First and Last.
    [Test]
    procedure Actions60_InsertAfterUpdate()
    var
        P: TestPage "TP RO Flat Actions";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadActions(true, P));
        TriggerLog.SetPendingLineNo(505);
        P.InsertRowUpdate.Invoke();
        Observer.Observe('action', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('gotokey inserted', ReadActions(P.GoToKey(505), P));
        Observer.Observe('first', ReadActions(P.First(), P));
        Observer.Observe('last', ReadActions(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56413 over 30 rows, GoToKey Line No. 20, FlipEdit, Editable before and after.
    [Test]
    procedure Actions30_FlipEdit()
    var
        P: TestPage "TP RO Flat Actions";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadActions(true, P));
        Observer.Observe('gotokey 20', ReadActions(P.GoToKey(20), P));
        Observer.Observe('editable', Format(P.QtyCtl.Editable()) + '/' + P.QtyCtl.Value());
        P.FlipEdit.Invoke();
        Observer.Observe('action', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('editable after', Format(P.QtyCtl.Editable()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 56414 over 30 rows, GoToKey Line No. 20, FlipEdit, Editable before and after.
    [Test]
    procedure TreeAction30_FlipEdit()
    var
        P: TestPage "TP RO Tree Action";
        Row: Record "TP RO Row";
    begin
        Initialize();
        Clear(Observer);
        TriggerLog.SetRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadTreeAction(true, P));
        Observer.Observe('gotokey 20', ReadTreeAction(P.GoToKey(20), P));
        Observer.Observe('editable', Format(P.QtyCtl.Editable()) + '/' + P.QtyCtl.Value());
        P.FlipEdit.Invoke();
        Observer.Observe('action', P.LineCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('editable after', Format(P.QtyCtl.Editable()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Finish();
    end;
}
