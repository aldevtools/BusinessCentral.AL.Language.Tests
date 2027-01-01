// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope (Cloud)
// local object: the page shapes around a repeater control with an Editable expression, and their triggers, are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 53910, log codeunit 53911, pages 53912 to 53915, 53917, 53918,
//   53920, 53922 to 53924, page extensions 53916 and 53919, subscriber codeunit 53921, test codeunit 53960
// Probe (al-runner issue 10751, the edges of EditableExpressionReadOn.al): when a TestPage opens a list whose repeater has a
//   control with Editable = IsOrderRow (a page variable OnAfterGetRecord sets), the client reads past its window of 20 rows: up
//   to 20 rows after the window, then on when a move reaches the last row it holds. Here, each fact flipped on its own:
//   - the expression: a compound expression of a page variable and a field of Rec, a field hidden by Visible = false, a field
//     a page extension adds, a compound expression on a tree (53913, 53914, 53916, 53917);
//   - the code that runs with each row read: OnAfterGetRecord of a page extension, a subscriber of OnAfterGetRecordEvent (53919,
//     53921);
//   - how the page opens: a PageHandler of Page.Run, TestPage.Trap of Page.Run with a record on the first or a middle row, a
//     Page variable after SetRecord, OnOpenPage that gets a middle row (53922);
//   - the filters TestPage.Filter sets: two in a row, one cleared, an OR expression, one after the test wrote a row;
//   - the boundaries: views of 40, 45, 60, 70, 80 and 99 rows, Next onto the last row held, GoToKey onto the last row of the
//     view and past it, and Last;
//   - an action that inserts a row before, among or after the rows held, with and without CurrPage.Update; an action that flips
//     IsOrderRow without a fetch, on the flat page and on the tree (53923, 53924).
//   Rows (table 53910): row i of N has Line No. 10 * i, Kind (i - 1) mod 3 (Header, Order, Comment), Indentation 0 on a header
//   row and 1 on the others, Quantity i. IsOrderRow is true on the Order rows only.
//   The log (codeunit 53911): R<line no> for OnAfterGetRecord, C<line no> for OnAfterGetCurrRecord, X<line no> for the
//   extension's OnAfterGetRecord, S<line no> for the subscriber, in order. Take() writes a move R n;R n;C n as M n, and a run of
//   one kind of entry (R or M) over rows that follow each other (Line No. + 10) as <kind><first>-<last>.
//   A move's read is <return value>|<line no of the row it lands on>|<log of the triggers it ran>.
// Result (27.5, 28.5 and 29.0 alike: observed in run 48965770194, asserted and green on each in run 48984739024):
//   - the compound expression and the field the extension adds read on as Editable = IsOrderRow does (open
//     R10-200;R10;R200-300;M10); the field hidden by Visible = false reads the window only (R10-200;M10); the compound
//     expression on the tree reads every row after the open (R10-200;M10;R200-300);
//   - the extension's OnAfterGetRecord and the subscriber run after the page's own with every row the read on reads;
//   - Page.Run read in a PageHandler opens as OpenEdit does; TestPage.Trap of Page.Run with the record of the first row reads on
//     as OpenEdit does; with a middle row, and with a Page variable after SetRecord, the open reads from that row to the end of
//     the view, then the rows above it back to the first (R150-300;R150;R140;...;R10;M150), as OnOpenPage that gets the row
//     does, and Previous, First and Last move over the rows held;
//   - TestPage.Filter.SetFilter reads the new view as the open does: a second filter, a cleared one, an OR filter and a filter
//     after the test wrote a row alike;
//   - Next onto the last row held reads that row again and up to 20 rows after it, from row 40 and from row 60 alike; Last
//     reads from the last row held to the end of the view and moves onto the last row (R400-590;M600 from row 40); when the
//     read before it stopped short of 21 rows, Last moves over the rows held; Last and First on the row the page stands on,
//     the last or the first of the view, run no trigger;
//   - GoToKey walks with Next block by block (M20-390;R400-600;M400-590;...); a key past the end walks to the end and moves
//     back to the first row;
//   - an action, with and without CurrPage.Update, reads the view again from the row the page stands on with the read on of
//     the open (R10-200;R10;R200-400;M10); a row it inserted before or among the rows held is then held (GoToKey M5,
//     M20-150;M155); on the tree the read on follows OnAfterGetCurrRecord (R10-200;M10;R200-300); OnAfterGetRecord runs again,
//     so Editable reads the same before and after an action that flips IsOrderRow.
// Not measured: Visible = true or a Visible expression on the control with the Editable expression; a StyleExpr on a field a page
//   extension adds; an OnAfterGetRecord that moves Rec; Page.Run with a record on a tree; views of more than 99 rows.
// BC versions: 27, 28, 29

table 53910 "TP RO Row"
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
codeunit 53911 "TP RO Log"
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

    // The Line No. of the row the insert actions of 53923 insert.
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
page 53912 "TP RO Flat"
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

// 53912 with Editable = IsOrderRow and (Rec.Quantity > 0), and no other expression.
page 53913 "TP RO Flat Compound"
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

// 53912 with the Editable expression on a field hidden by Visible = false, and no other expression.
page 53914 "TP RO Hidden"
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

// 53912 with no expression; page extension 53916 adds a field with one.
page 53915 "TP RO Ext Base"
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
page 53917 "TP RO Tree Compound"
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

// 53912; page extension 53919 adds OnAfterGetRecord, which logs X<line no>.
page 53918 "TP RO Flat ExtLog"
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

// 53912; codeunit 53921 subscribes to its OnAfterGetRecordEvent and logs S<line no>.
page 53920 "TP RO Flat Sub"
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

// 53912 whose OnOpenPage gets row 15 (Line No. 150).
page 53922 "TP RO Flat OnOpenGet"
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

// 53912 with actions: InsertRow inserts the row TriggerLog.PendingLine() names, InsertRowUpdate then calls CurrPage.Update(false),
// FlipEdit flips IsOrderRow.
page 53923 "TP RO Flat Actions"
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
page 53924 "TP RO Tree Action"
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

// 53915 with a field whose Editable expression reads a variable of the extension, which its OnAfterGetRecord sets.
pageextension 53916 "TP RO Ext Field" extends "TP RO Ext Base"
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

// The OnAfterGetRecord of an extension of 53918: it logs X<line no>.
pageextension 53919 "TP RO ExtLog" extends "TP RO Flat ExtLog"
{
    trigger OnAfterGetRecord()
    begin
        TriggerLog.Add('X', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RO Log";
}

// A subscriber of OnAfterGetRecordEvent of 53920: it logs S<line no>.
codeunit 53921 "TP RO Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"TP RO Flat Sub", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnAfterGetRecordEvent(var Rec: Record "TP RO Row")
    var
        TriggerLog: Codeunit "TP RO Log";
    begin
        TriggerLog.Add('S', Rec."Line No.");
    end;
}

codeunit 53960 "TP RO Edge Tests"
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

    // OpenEdit of 53913 over 30 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-300;M10;');
        Observer.Expect('last', 'Yes|300|M300;');
        Observer.Expect('editable last', 'No/30');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of 53914 over 30 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;M10;');
        Observer.Expect('last', 'Yes|300|R200-290;M300;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of 53916 over 30 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-300;M10;');
        Observer.Expect('last', 'Yes|300|M300;');
        Observer.Expect('editable last', 'No/30');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of 53917 over 30 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;M10;R200-300;');
        Observer.Expect('last', 'Yes|280|M280;');
        Observer.Expect('editable last', 'No/28');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of the page 53919 extends or subscribes to, over 30 rows, then Last.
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
        Observer.Expect('open', 'Yes|10|R10;X10;R20;X20;R30;X30;R40;X40;R50;X50;R60;X60;R70;X70;R80;X80;R90;X90;R100;X100;R110;X110;R120;X120;R130;X130;R140;X140;R150;X150;R160;X160;R170;X170;R180;X180;R190;X190;R200;X200;R10;X10;R200;X200;R210;X210;R220;X220;R230;X230;R240;X240;R250;X250;R260;X260;R270;X270;R280;X280;R290;X290;R300;X300;R10;X10;R10;X10;C10;');
        Observer.Expect('last', 'Yes|300|R300;X300;R300;X300;C300;');
        Observer.Verify();
    end;

    // OpenEdit of the page 53921 extends or subscribes to, over 30 rows, then Last.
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
        Observer.Expect('open', 'Yes|10|R10;S10;R20;S20;R30;S30;R40;S40;R50;S50;R60;S60;R70;S70;R80;S80;R90;S90;R100;S100;R110;S110;R120;S120;R130;S130;R140;S140;R150;S150;R160;S160;R170;S170;R180;S180;R190;S190;R200;S200;R10;S10;R200;S200;R210;S210;R220;S220;R230;S230;R240;S240;R250;S250;R260;S260;R270;S270;R280;S280;R290;S290;R300;S300;R10;S10;R10;S10;C10;');
        Observer.Expect('last', 'Yes|300|R300;S300;R300;S300;C300;');
        Observer.Verify();
    end;

    // Page.Run of 53912 over 30 rows, read in a PageHandler: open, Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-300;M10;');
        Observer.Expect('last', 'Yes|300|M300;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // PAGE.Run of 53912 with the record of Line No. 10, caught by TestPage.Trap: open, Previous, First, Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-300;M10;');
        Observer.Expect('previous', 'No|10|');
        Observer.Expect('first', 'Yes|10|');
        Observer.Expect('last', 'Yes|300|M300;');
        Observer.Verify();
    end;

    // PAGE.Run of 53912 with the record of Line No. 150, caught by TestPage.Trap: open, Previous, First, Last.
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
        Observer.Expect('open', 'Yes|150|R150-300;R150;R140;R130;R120;R110;R100;R90;R80;R70;R60;R50;R40;R30;R20;R10;M150;');
        Observer.Expect('previous', 'Yes|140|M140;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Expect('last', 'Yes|300|M300;');
        Observer.Verify();
    end;

    // A Page variable of 53912 after SetRecord of Line No. 150, Run, caught by TestPage.Trap: open, Previous, First, Last.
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
        Observer.Expect('open', 'Yes|150|R150-300;R150;R140;R130;R120;R110;R100;R90;R80;R70;R60;R50;R40;R30;R20;R10;M150;');
        Observer.Expect('previous', 'Yes|140|M140;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Expect('last', 'Yes|300|M300;');
        Observer.Verify();
    end;

    // OpenEdit of 53922 over 30 rows (OnOpenPage gets Line No. 150): open, Previous, First, Last.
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
        Observer.Expect('open', 'Yes|150|R150-300;R150;R140;R130;R120;R110;R100;R90;R80;R70;R60;R50;R40;R30;R20;R10;M150;');
        Observer.Expect('previous', 'Yes|140|M140;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Expect('last', 'Yes|300|M300;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 60 rows, Filter.SetFilter Line No. 310.., then 210.., then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('filter 310..', '310|R310-500;R310;R500-600;M310;');
        Observer.Expect('filter 210..', '210|R210-400;R210;R400-600;M210;');
        Observer.Expect('last', 'Yes|600|R600;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 60 rows, Filter.SetFilter Line No. 310.., then '', then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('filter 310..', '310|R310-500;R310;R500-600;M310;');
        Observer.Expect('filter cleared', '10|R10-200;R10;R200-400;M10;');
        Observer.Expect('last', 'Yes|600|R400-590;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 60 rows, Filter.SetFilter Line No. 110..300|410..600, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('filter or', '110|R110-300;R110;R300;R410-600;M110;');
        Observer.Expect('last', 'Yes|600|R600;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 60 rows, a read, the test inserts Line No. 605, Filter.SetFilter Line No. 310.., then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('read', '10');
        Observer.Expect('filter 310..', '310|R310-500;R310;R500-600;R605;M310;');
        Observer.Expect('last', 'Yes|605|M605;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 40 rows, Next onto Line No. 400, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('next onto 400', 'Yes|400|R400;M400;');
        Observer.Expect('last', 'Yes|400|');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 40 rows, GoToKey of its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey last', 'Yes|400|M20-390;R400;M400;');
        Observer.Expect('last', 'Yes|400|');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 40 rows, GoToKey of a key past its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey miss', 'No|10|M20-390;R400;M400;M10;');
        Observer.Expect('last', 'Yes|400|M400;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 40 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('last', 'Yes|400|R400;M400;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 45 rows, Next onto Line No. 400, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('next onto 400', 'Yes|400|R400-450;M400;');
        Observer.Expect('last', 'Yes|450|M450;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 45 rows, GoToKey of its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey last', 'Yes|450|M20-390;R400-450;M400-450;');
        Observer.Expect('last', 'Yes|450|');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 45 rows, GoToKey of a key past its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey miss', 'No|10|M20-390;R400-450;M400-450;M10;');
        Observer.Expect('last', 'Yes|450|M450;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 45 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('last', 'Yes|450|R400-440;M450;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 60 rows, Next onto Line No. 400, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('next onto 400', 'Yes|400|R400-600;M400;');
        Observer.Expect('last', 'Yes|600|R600;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 60 rows, GoToKey of its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey last', 'Yes|600|M20-390;R400-600;M400-590;R600;M600;');
        Observer.Expect('last', 'Yes|600|');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 60 rows, GoToKey of a key past its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey miss', 'No|10|M20-390;R400-600;M400-590;R600;M600;M10;');
        Observer.Expect('last', 'Yes|600|M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 60 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('last', 'Yes|600|R400-590;M600;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 70 rows, Next onto Line No. 400 and 600, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('next onto 400', 'Yes|400|R400-600;M400;');
        Observer.Expect('next onto 600', 'Yes|600|R600-700;M600;');
        Observer.Expect('last', 'Yes|700|M700;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 70 rows, GoToKey of its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey last', 'Yes|700|M20-390;R400-600;M400-590;R600-700;M600-700;');
        Observer.Expect('last', 'Yes|700|');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 70 rows, GoToKey of a key past its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey miss', 'No|10|M20-390;R400-600;M400-590;R600-700;M600-700;M10;');
        Observer.Expect('last', 'Yes|700|M700;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 70 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('last', 'Yes|700|R400-690;M700;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 80 rows, Next onto Line No. 400 and 600, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('next onto 400', 'Yes|400|R400-600;M400;');
        Observer.Expect('next onto 600', 'Yes|600|R600-800;M600;');
        Observer.Expect('last', 'Yes|800|R800;M800;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 80 rows, GoToKey of its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey last', 'Yes|800|M20-390;R400-600;M400-590;R600-800;M600-790;R800;M800;');
        Observer.Expect('last', 'Yes|800|');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 80 rows, GoToKey of a key past its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey miss', 'No|10|M20-390;R400-600;M400-590;R600-800;M600-790;R800;M800;M10;');
        Observer.Expect('last', 'Yes|800|M800;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 80 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('last', 'Yes|800|R400-790;M800;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 99 rows, Next onto Line No. 400 and 600, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('next onto 400', 'Yes|400|R400-600;M400;');
        Observer.Expect('next onto 600', 'Yes|600|R600-800;M600;');
        Observer.Expect('last', 'Yes|990|R800-980;M990;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 99 rows, GoToKey of its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey last', 'Yes|990|M20-390;R400-600;M400-590;R600-800;M600-790;R800-990;M800-990;');
        Observer.Expect('last', 'Yes|990|');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 99 rows, GoToKey of a key past its last row, then Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey miss', 'No|10|M20-390;R400-600;M400-590;R600-800;M600-790;R800-990;M800-990;M10;');
        Observer.Expect('last', 'Yes|990|M990;');
        Observer.Verify();
    end;

    // OpenEdit of 53912 over 99 rows, then Last and First.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('last', 'Yes|990|R400-980;M990;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Verify();
    end;

    // OpenEdit of 53923 over 60 rows, InsertRow of Line No. 5, then GoToKey of it, First and Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('action', '10|R10;R10;R10-200;R10;R5;R10;R200-400;M10;');
        Observer.Expect('gotokey inserted', 'Yes|5|M5;');
        Observer.Expect('first', 'Yes|5|');
        Observer.Expect('last', 'Yes|600|R400-590;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53923 over 60 rows, InsertRowUpdate of Line No. 5, then GoToKey of it, First and Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('action', '10|R10;R10;R10-200;R10;R5;R10;R200-400;M10;');
        Observer.Expect('gotokey inserted', 'Yes|5|M5;');
        Observer.Expect('first', 'Yes|5|');
        Observer.Expect('last', 'Yes|600|R400-590;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53923 over 60 rows, InsertRow of Line No. 155, then GoToKey of it, First and Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('action', '10|R10;R10;R10-150;R155;R160-190;R10;R190-390;M10;');
        Observer.Expect('gotokey inserted', 'Yes|155|M20-150;M155;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Expect('last', 'Yes|600|R390-590;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53923 over 60 rows, InsertRowUpdate of Line No. 155, then GoToKey of it, First and Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('action', '10|R10;R10;R10-150;R155;R160-190;R10;R190-390;M10;');
        Observer.Expect('gotokey inserted', 'Yes|155|M20-150;M155;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Expect('last', 'Yes|600|R390-590;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53923 over 60 rows, InsertRow of Line No. 505, then GoToKey of it, First and Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('action', '10|R10;R10;R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey inserted', 'Yes|505|M20-390;R400-500;R505;R510-590;M400-500;M505;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Expect('last', 'Yes|600|R590;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53923 over 60 rows, InsertRowUpdate of Line No. 505, then GoToKey of it, First and Last.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-400;M10;');
        Observer.Expect('action', '10|R10;R10;R10-200;R10;R200-400;M10;');
        Observer.Expect('gotokey inserted', 'Yes|505|M20-390;R400-500;R505;R510-590;M400-500;M505;');
        Observer.Expect('first', 'Yes|10|M10;');
        Observer.Expect('last', 'Yes|600|R590;M600;');
        Observer.Verify();
    end;

    // OpenEdit of 53923 over 30 rows, GoToKey Line No. 20, FlipEdit, Editable before and after.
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
        Observer.Expect('open', 'Yes|10|R10-200;R10;R200-300;M10;');
        Observer.Expect('gotokey 20', 'Yes|20|M20;');
        Observer.Expect('editable', 'Yes/2');
        Observer.Expect('action', '20|R20;R20;R20-210;R20;R10-20;R210-300;M20;');
        Observer.Expect('editable after', 'Yes/2');
        Observer.Verify();
    end;

    // OpenEdit of 53924 over 30 rows, GoToKey Line No. 20, FlipEdit, Editable before and after.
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
        Observer.Expect('open', 'Yes|10|R10-200;M10;R200-300;');
        Observer.Expect('gotokey 20', 'No|10|M40;M70;M100;M130;M160;M190;M220;M250;M280;M10;');
        Observer.Expect('editable', 'No/1');
        Observer.Expect('action', '10|R10;R10;R10-200;M10;R200-300;');
        Observer.Expect('editable after', 'No/1');
        Observer.Verify();
    end;
}
