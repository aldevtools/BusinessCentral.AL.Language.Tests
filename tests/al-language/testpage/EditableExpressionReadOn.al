// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope (Cloud)
// local object: the page shapes (an Editable expression in a repeater, the number of rows, OnAfterGetCurrRecord) and their triggers are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 69856, trigger log codeunit 69857, pages 69854, 69858 to 69868 and 67142 to
//   67144, test codeunit 69853
// Probe (al-runner issue 10751, neighbours of RowEditableAfterGetCurrRecord.al): what a TestPage reads, and which page triggers run,
//   when it opens a list whose repeater has a control with Editable = IsOrderRow (a page variable set in OnAfterGetRecord), and
//   what the moves and writes after that open read. RowEditableAfterGetCurrRecord.al measured the open of 30, 60 and 102 rows,
//   and Last and First after it. Here: views of 19, 20, 21, 40 and 41 rows; every move and write after an open of 60 rows (the
//   open reads one block past the window and stops before the end of the view); writes after the open of 30 rows; and the
//   neighbours of the page that flip one fact of the Editable expression or of the view.
//   Rows (table 69856): row i of N has Line No. i, Code H<G>, O<G> or C<G> for G = (i + 2) div 3 and the kind (i - 1) mod 3
//   (Header, Order, Comment), Indentation 0 on a header row and 1 on the others, Quantity i, Rank 1000 - i. IsOrderRow is true on
//   the O rows only.
//   69858 the flat page: a Worksheet over the stored table, InsertAllowed = false, OnAfterGetRecord and OnAfterGetCurrRecord,
//   Editable = IsOrderRow on Quantity and Enabled = IsOrderRow on Description; the test inserts the rows before the open.
//   Each neighbour flips one fact of it: 69859 no OnAfterGetCurrRecord; 69860 InsertAllowed left on; 69861 a temporary tree
//   (ShowAsTree, ExpandAll) filled in OnOpenPage; 69862 that tree without OnAfterGetCurrRecord; 69863 PageType List; 69864
//   Editable = Rec.Kind = Rec.Kind::Order (a field of Rec, no page variable); 69865 Enabled = IsOrderRow only (no Editable
//   expression); 69866 a temporary flat Worksheet filled in OnOpenPage; 69867 Editable = AllowEdit, a page variable OnOpenPage
//   sets and OnAfterGetRecord does not touch; 69868 the Editable expression on a field outside the repeater only; 69854 the view
//   set in OnOpenPage (a range of Line No., Ascending(false), or the key Rank); 67142 StyleExpr, 67143 Visible = a page variable,
//   67144 Editable = false, each on Quantity with no Editable or Enabled expression.
//   The trigger log (codeunit 69857): R<code> for OnAfterGetRecord, C<code> for OnAfterGetCurrRecord, in order. A move's read is
//   <return value>|<code of the row it lands on>|<log of the triggers it ran>; a walk joins its steps with /.
// Result (27.5, 28.5 and 29.0 alike, runs 48941062100 and 48945132351):
//   What decides the read past the window is a repeater control with an Editable or Enabled property that is an expression: of a
//   page variable OnAfterGetRecord sets (69858), of a field of Rec (69864), Enabled only (69865), of a page variable only
//   OnOpenPage sets (69867); or with a StyleExpr of a Text variable OnAfterGetRecord sets (67142). The Editable expression on a
//   field outside the repeater only (69868), a Visible expression (67143) and Editable = false (67144) read the window and the
//   row it opens on only. The view does not change it: a range of Line No. (69854, the open lands on its first row), descending,
//   another key (where each landing reads its row once more), nor a page that TestPage.Trap caught.
//   Around one window: 19 and 20 rows read the window and the row it opens on only (the open then knows the end of the view, and
//   Last reads its last row as a move over the rows held); 21 rows read on to the end; 40 and 41 rows read one block of 20 after
//   the last row of the window and stop. Last then reads the last row held again and the rest of the view; when that finds no new
//   row (40), it reads the last row as a move over the rows held (twice), else once more, then OnAfterGetCurrRecord.
//   After the open of 60 rows (rows 1 to 40 held): a move onto a held row reads it twice and runs OnAfterGetCurrRecord; Next onto
//   the last row held reads it again and up to 20 rows after it first; GoToKey, GoToRecord, FindFirstField and FindNextField are
//   First and then Next until the row, FindPreviousField Previous until it; GoToKey of a key past the view walks to its end
//   (reading the last row once more where the view ends) and back to the row it was on, and Last then reads the last row as a
//   move over the rows held; SetValue and the reads of properties run no trigger; Filter.SetFilter reads the new view as the open
//   does; New runs OnAfterGetCurrRecord on the new line only, and Previous goes back to the row it was on. Without
//   OnAfterGetCurrRecord a move runs no trigger, and Last, and Next onto the last row held, read the row it stands on first. With
//   InsertAllowed, Last runs OnAfterGetCurrRecord on the new line between the read on and the move to the last row.
// Not measured: a StyleExpr of a field of Rec or of a variable of another type; on a tree, a property other than Editable =
//   IsOrderRow, a view other than its own, Trap and Filter.SetFilter; a filter on a field outside the primary key or in a filter
//   group other than 0; a part, a modal or lookup page, a page with OnFindRecord or OnNextRecord; views of more than 60 rows
//   after the open; moves other than Next and Last after OpenView.
// BC versions: 27, 28, 29

table 69856 "TP RN Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Code"; Code[10]) { }
        field(3; Kind; Option) { OptionMembers = Header,Order,Comment; }
        field(4; Indentation; Integer) { }
        field(5; Quantity; Integer) { }
        field(6; Description; Text[30]) { }
        field(7; Rank; Integer) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
        key(ByRank; Rank) { }
    }

    // Fills this instance (the page's temporary Rec or the stored table) with rows 1 to RowCount and leaves it on the first.
    procedure FillRows(RowCount: Integer)
    var
        i: Integer;
        G: Integer;
    begin
        Rec.DeleteAll();
        for i := 1 to RowCount do begin
            G := (i + 2) div 3;
            Rec.Init();
            Rec."Line No." := i;
            Rec.Kind := (i - 1) mod 3;
            case Rec.Kind of
                Rec.Kind::Header:
                    Rec."Code" := 'H' + Format(G);
                Rec.Kind::Order:
                    Rec."Code" := 'O' + Format(G);
                Rec.Kind::Comment:
                    Rec."Code" := 'C' + Format(G);
            end;
            if Rec.Kind = Rec.Kind::Header then
                Rec.Indentation := 0
            else
                Rec.Indentation := 1;
            Rec.Quantity := i;
            Rec.Description := 'Row';
            Rec.Rank := 1000 - i;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;
}

// The page triggers that ran (R<code> for OnAfterGetRecord, C<code> for OnAfterGetCurrRecord, in order), and the settings the
// pages that fill or set their own view read in OnOpenPage.
codeunit 69857 "TP RN Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        ViewMode: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    // The entries since the last Take or Reset.
    procedure Take() Taken: Text
    begin
        Taken := Entries;
        Entries := '';
    end;

    procedure Reset()
    begin
        Entries := '';
        RowCount := 0;
        ViewMode := 0;
    end;

    procedure SetRows(NewRowCount: Integer)
    begin
        RowCount := NewRowCount;
    end;

    procedure Rows(): Integer
    begin
        exit(RowCount);
    end;

    // 1: Line No. 11 to 40; 2: Ascending(false); 3: the key Rank.
    procedure SetView(NewViewMode: Integer)
    begin
        ViewMode := NewViewMode;
    end;

    procedure View(): Integer
    begin
        exit(ViewMode);
    end;
}

// The flat page: a Worksheet over the stored table, the test inserts the rows.
page 69858 "TP RN Flat"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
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
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// 69858 without OnAfterGetCurrRecord.
page 69859 "TP RN Flat NoAgcr"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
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
        TriggerLog.Add('R' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// 69858 with InsertAllowed left on.
page 69860 "TP RN Flat Insert"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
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
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// A temporary tree (ExpandAll) of TriggerLog.Rows() rows filled in OnOpenPage.
page 69861 "TP RN Tree"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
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
                IndentationControls = CodeCtl;
                ShowAsTree = true;
                TreeInitialState = ExpandAll;

                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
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
        Rec.FillRows(TriggerLog.Rows());
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// 69861 without OnAfterGetCurrRecord.
page 69862 "TP RN Tree NoAgcr"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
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
                IndentationControls = CodeCtl;
                ShowAsTree = true;
                TreeInitialState = ExpandAll;

                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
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
        Rec.FillRows(TriggerLog.Rows());
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// 69858 as PageType List.
page 69863 "TP RN List"
{
    PageType = List;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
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
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// 69858 with Editable = Rec.Kind = Rec.Kind::Order and no Enabled expression.
page 69864 "TP RN Rec Expr"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
}

// 69858 with no Editable expression: Enabled = IsOrderRow only.
page 69865 "TP RN Enabled Only"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; }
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
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// A temporary flat Worksheet of TriggerLog.Rows() rows filled in OnOpenPage.
page 69866 "TP RN Flat Temp"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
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
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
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
        Rec.FillRows(TriggerLog.Rows());
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// 69858 with Editable = AllowEdit, set in OnOpenPage only, and no Enabled expression.
page 69867 "TP RN Var Not Row"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = AllowEdit;
                }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        AllowEdit := true;
    end;

    trigger OnAfterGetRecord()
    begin
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        AllowEdit: Boolean;
}

// 69858 with the Editable expression on a field below the repeater only.
page 69868 "TP RN Outside"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
            group(Below)
            {
                field(OutQtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// 69858 with the view TriggerLog.View() sets in OnOpenPage.
page 69854 "TP RN Flat Viewed"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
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
        case TriggerLog.View() of
            1:
                Rec.SetRange("Line No.", 11, 40);
            2:
                Rec.Ascending(false);
            3:
                Rec.SetCurrentKey(Rank);
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        IsOrderRow: Boolean;
}

// 69858 with no Editable or Enabled expression: StyleExpr = RowStyle on Quantity, set in OnAfterGetRecord.
page 67142 "TP RN Style Expr"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    StyleExpr = RowStyle;
                }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec.Kind = Rec.Kind::Order then
            RowStyle := 'Strong'
        else
            RowStyle := 'Standard';
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        RowStyle: Text;
}

// 69858 with no Editable or Enabled expression: Visible = ShowQty on Quantity, set in OnOpenPage.
page 67143 "TP RN Visible Expr"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Visible = ShowQty;
                }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        ShowQty := true;
    end;

    trigger OnAfterGetRecord()
    begin
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
        ShowQty: Boolean;
}

// 69858 with no Editable or Enabled expression: Editable = false on Quantity.
page 67144 "TP RN Editable Literal"
{
    PageType = Worksheet;
    SourceTable = "TP RN Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(DescCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "TP RN Log";
}

codeunit 69853 "TP RN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        TriggerLog: Codeunit "TP RN Log";

    // Deletes the rows of the stored table and resets the log: at the start of a test and before its Verify.
    local procedure Initialize()
    var
        Row: Record "TP RN Row";
    begin
        Row.DeleteAll();
        TriggerLog.Reset();
    end;

    // A record that names row LineNo by its key only.
    local procedure KeyOf(LineNo: Integer) Row: Record "TP RN Row"
    begin
        Row."Line No." := LineNo;
    end;

    // <return value>|<code of the row page TP RN Flat lands on>|<the triggers it ran>.
    local procedure ReadFlat(Moved: Boolean; var P: TestPage "TP RN Flat"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadFlat, joined by /.
    local procedure WalkFlat(var P: TestPage "TP RN Flat"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadFlat(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Flat NoAgcr lands on>|<the triggers it ran>.
    local procedure ReadFlatNoAgcr(Moved: Boolean; var P: TestPage "TP RN Flat NoAgcr"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadFlatNoAgcr, joined by /.
    local procedure WalkFlatNoAgcr(var P: TestPage "TP RN Flat NoAgcr"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadFlatNoAgcr(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Flat Insert lands on>|<the triggers it ran>.
    local procedure ReadFlatInsert(Moved: Boolean; var P: TestPage "TP RN Flat Insert"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadFlatInsert, joined by /.
    local procedure WalkFlatInsert(var P: TestPage "TP RN Flat Insert"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadFlatInsert(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Tree lands on>|<the triggers it ran>.
    local procedure ReadTree(Moved: Boolean; var P: TestPage "TP RN Tree"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadTree, joined by /.
    local procedure WalkTree(var P: TestPage "TP RN Tree"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadTree(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Tree NoAgcr lands on>|<the triggers it ran>.
    local procedure ReadTreeNoAgcr(Moved: Boolean; var P: TestPage "TP RN Tree NoAgcr"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadTreeNoAgcr, joined by /.
    local procedure WalkTreeNoAgcr(var P: TestPage "TP RN Tree NoAgcr"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadTreeNoAgcr(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN List lands on>|<the triggers it ran>.
    local procedure ReadList(Moved: Boolean; var P: TestPage "TP RN List"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadList, joined by /.
    local procedure WalkList(var P: TestPage "TP RN List"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadList(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Rec Expr lands on>|<the triggers it ran>.
    local procedure ReadRecExpr(Moved: Boolean; var P: TestPage "TP RN Rec Expr"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadRecExpr, joined by /.
    local procedure WalkRecExpr(var P: TestPage "TP RN Rec Expr"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadRecExpr(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Enabled Only lands on>|<the triggers it ran>.
    local procedure ReadEnabledOnly(Moved: Boolean; var P: TestPage "TP RN Enabled Only"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadEnabledOnly, joined by /.
    local procedure WalkEnabledOnly(var P: TestPage "TP RN Enabled Only"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadEnabledOnly(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Flat Temp lands on>|<the triggers it ran>.
    local procedure ReadFlatTemp(Moved: Boolean; var P: TestPage "TP RN Flat Temp"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadFlatTemp, joined by /.
    local procedure WalkFlatTemp(var P: TestPage "TP RN Flat Temp"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadFlatTemp(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Var Not Row lands on>|<the triggers it ran>.
    local procedure ReadVarNotRow(Moved: Boolean; var P: TestPage "TP RN Var Not Row"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadVarNotRow, joined by /.
    local procedure WalkVarNotRow(var P: TestPage "TP RN Var Not Row"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadVarNotRow(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Outside lands on>|<the triggers it ran>.
    local procedure ReadOutside(Moved: Boolean; var P: TestPage "TP RN Outside"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadOutside, joined by /.
    local procedure WalkOutside(var P: TestPage "TP RN Outside"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadOutside(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Flat Viewed lands on>|<the triggers it ran>.
    local procedure ReadViewed(Moved: Boolean; var P: TestPage "TP RN Flat Viewed"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadViewed, joined by /.
    local procedure WalkViewed(var P: TestPage "TP RN Flat Viewed"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadViewed(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Style Expr lands on>|<the triggers it ran>.
    local procedure ReadStyleExpr(Moved: Boolean; var P: TestPage "TP RN Style Expr"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadStyleExpr, joined by /.
    local procedure WalkStyleExpr(var P: TestPage "TP RN Style Expr"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadStyleExpr(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Visible Expr lands on>|<the triggers it ran>.
    local procedure ReadVisibleExpr(Moved: Boolean; var P: TestPage "TP RN Visible Expr"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadVisibleExpr, joined by /.
    local procedure WalkVisibleExpr(var P: TestPage "TP RN Visible Expr"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadVisibleExpr(P.Next(), P) + '/';
    end;

    // <return value>|<code of the row page TP RN Editable Literal lands on>|<the triggers it ran>.
    local procedure ReadEditableLiteral(Moved: Boolean; var P: TestPage "TP RN Editable Literal"): Text
    begin
        exit(Format(Moved) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
    end;

    // Next Steps times, each step read as ReadEditableLiteral, joined by /.
    local procedure WalkEditableLiteral(var P: TestPage "TP RN Editable Literal"; Steps: Integer) Walked: Text
    var
        i: Integer;
    begin
        for i := 1 to Steps do
            Walked += ReadEditableLiteral(P.Next(), P) + '/';
    end;

    // OpenEdit of 69858 over 19 rows, then Last and First.
    [Test]
    procedure Flat19_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(19);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|H7|RH7;RH7;CH7;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Expect('editable first', 'No/No/1');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 20 rows, then Last and First.
    [Test]
    procedure Flat20_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(20);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|O7|RO7;RO7;CO7;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Expect('editable first', 'No/No/1');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 21 rows, then Last and First.
    [Test]
    procedure Flat21_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(21);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C7|RC7;RC7;CC7;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Expect('editable first', 'No/No/1');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 40 rows, then Last and First.
    [Test]
    procedure Flat40_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(40);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|H14|RH14;RH14;RH14;CH14;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Expect('editable first', 'No/No/1');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 41 rows, then Last and First.
    [Test]
    procedure Flat41_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(41);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|O14|RH14;RO14;RO14;CO14;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Expect('editable first', 'No/No/1');
        Observer.Verify();
    end;

    // OpenEdit of 69859 over 20 rows, then Last and First.
    [Test]
    procedure FlatNoAgcr20_OpenLastFirst()
    var
        P: TestPage "TP RN Flat NoAgcr";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(20);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatNoAgcr(true, P));
        Observer.Observe('last', ReadFlatNoAgcr(P.Last(), P));
        Observer.Observe('first', ReadFlatNoAgcr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;');
        Observer.Expect('last', 'Yes|O7|');
        Observer.Expect('first', 'Yes|H1|');
        Observer.Verify();
    end;

    // OpenEdit of 69861 over 20 rows, then Last and First.
    [Test]
    procedure Tree20_OpenLastFirst()
    var
        P: TestPage "TP RN Tree";
    begin
        Initialize();
        Clear(Observer);
        TriggerLog.SetRows(20);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadTree(true, P));
        Observer.Observe('last', ReadTree(P.Last(), P));
        Observer.Observe('first', ReadTree(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|H7|RH7;RH7;CH7;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69859 over 21 rows, then Last and First.
    [Test]
    procedure FlatNoAgcr21_OpenLastFirst()
    var
        P: TestPage "TP RN Flat NoAgcr";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(21);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatNoAgcr(true, P));
        Observer.Observe('last', ReadFlatNoAgcr(P.Last(), P));
        Observer.Observe('first', ReadFlatNoAgcr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;');
        Observer.Expect('last', 'Yes|C7|');
        Observer.Expect('first', 'Yes|H1|');
        Observer.Verify();
    end;

    // OpenEdit of 69861 over 21 rows, then Last and First.
    [Test]
    procedure Tree21_OpenLastFirst()
    var
        P: TestPage "TP RN Tree";
    begin
        Initialize();
        Clear(Observer);
        TriggerLog.SetRows(21);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadTree(true, P));
        Observer.Observe('last', ReadTree(P.Last(), P));
        Observer.Observe('first', ReadTree(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;RO7;RC7;');
        Observer.Expect('last', 'Yes|H7|RH7;RH7;CH7;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, then Next to row 23.
    [Test]
    procedure Flat60_NextTo23()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('walk', WalkFlat(P, 22));
        Observer.Observe('editable C8', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('walk', 'Yes|O1|RO1;RO1;CO1;/Yes|C1|RC1;RC1;CC1;/Yes|H2|RH2;RH2;CH2;/Yes|O2|RO2;RO2;CO2;/Yes|C2|RC2;RC2;CC2;/Yes|H3|RH3;RH3;CH3;/Yes|O3|RO3;RO3;CO3;/Yes|C3|RC3;RC3;CC3;/Yes|H4|RH4;RH4;CH4;/Yes|O4|RO4;RO4;CO4;/Yes|C4|RC4;RC4;CC4;/Yes|H5|RH5;RH5;CH5;/Yes|O5|RO5;RO5;CO5;/Yes|C5|RC5;RC5;CC5;/Yes|H6|RH6;RH6;CH6;/Yes|O6|RO6;RO6;CO6;/Yes|C6|RC6;RC6;CC6;/Yes|H7|RH7;RH7;CH7;/Yes|O7|RO7;RO7;CO7;/Yes|C7|RC7;RC7;CC7;/Yes|H8|RH8;RH8;CH8;/Yes|O8|RO8;RO8;CO8;/');
        Observer.Expect('editable C8', 'Yes/Yes/23');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, GoToKey row 36, then Next to row 45.
    [Test]
    procedure Flat60_NextFrom36To45()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey36', ReadFlat(P.GoToKey(36), P));
        Observer.Observe('walk', WalkFlat(P, 9));
        Observer.Observe('editable C15', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('gotokey36', 'Yes|C12|RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;RO4;RO4;CO4;RC4;RC4;CC4;RH5;RH5;CH5;RO5;RO5;CO5;RC5;RC5;CC5;RH6;RH6;CH6;RO6;RO6;CO6;RC6;RC6;CC6;RH7;RH7;CH7;RO7;RO7;CO7;RC7;RC7;CC7;RH8;RH8;CH8;RO8;RO8;CO8;RC8;RC8;CC8;RH9;RH9;CH9;RO9;RO9;CO9;RC9;RC9;CC9;RH10;RH10;CH10;RO10;RO10;CO10;RC10;RC10;CC10;RH11;RH11;CH11;RO11;RO11;CO11;RC11;RC11;CC11;RH12;RH12;CH12;RO12;RO12;CO12;RC12;RC12;CC12;');
        Observer.Expect('walk', 'Yes|H13|RH13;RH13;CH13;/Yes|O13|RO13;RO13;CO13;/Yes|C13|RC13;RC13;CC13;/Yes|H14|RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RH14;RH14;CH14;/Yes|O14|RO14;RO14;CO14;/Yes|C14|RC14;RC14;CC14;/Yes|H15|RH15;RH15;CH15;/Yes|O15|RO15;RO15;CO15;/Yes|C15|RC15;RC15;CC15;/');
        Observer.Expect('editable C15', 'No/No/45');
        Observer.Expect('previous', 'Yes|O15|RO15;RO15;CO15;');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, then Previous, Next and Previous.
    [Test]
    procedure Flat60_PreviousAndNext()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('previous at open', ReadFlat(P.Previous(), P));
        Observer.Observe('next', ReadFlat(P.Next(), P));
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('previous at open', 'No|H1|');
        Observer.Expect('next', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('previous', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, then First, Last, Previous, Next and First.
    [Test]
    procedure Flat60_FirstLastAround()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        Observer.Observe('next', ReadFlat(P.Next(), P));
        Observer.Observe('next at end', ReadFlat(P.Next(), P));
        Observer.Observe('first again', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('first', 'Yes|H1|');
        Observer.Expect('last', 'Yes|C20|RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RC20;CC20;');
        Observer.Expect('previous', 'Yes|O20|RO20;RO20;CO20;');
        Observer.Expect('next', 'Yes|C20|RC20;RC20;CC20;');
        Observer.Expect('next at end', 'No|C20|');
        Observer.Expect('first again', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, then GoToKey rows 30 and 50.
    [Test]
    procedure Flat60_GoToKey()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey30', ReadFlat(P.GoToKey(30), P));
        Observer.Observe('editable C10', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        Observer.Observe('gotokey50', ReadFlat(P.GoToKey(50), P));
        Observer.Observe('editable O17', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('gotokey30', 'Yes|C10|RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;RO4;RO4;CO4;RC4;RC4;CC4;RH5;RH5;CH5;RO5;RO5;CO5;RC5;RC5;CC5;RH6;RH6;CH6;RO6;RO6;CO6;RC6;RC6;CC6;RH7;RH7;CH7;RO7;RO7;CO7;RC7;RC7;CC7;RH8;RH8;CH8;RO8;RO8;CO8;RC8;RC8;CC8;RH9;RH9;CH9;RO9;RO9;CO9;RC9;RC9;CC9;RH10;RH10;CH10;RO10;RO10;CO10;RC10;RC10;CC10;');
        Observer.Expect('editable C10', 'No/No/30');
        Observer.Expect('gotokey50', 'Yes|O17|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;RO4;RO4;CO4;RC4;RC4;CC4;RH5;RH5;CH5;RO5;RO5;CO5;RC5;RC5;CC5;RH6;RH6;CH6;RO6;RO6;CO6;RC6;RC6;CC6;RH7;RH7;CH7;RO7;RO7;CO7;RC7;RC7;CC7;RH8;RH8;CH8;RO8;RO8;CO8;RC8;RC8;CC8;RH9;RH9;CH9;RO9;RO9;CO9;RC9;RC9;CC9;RH10;RH10;CH10;RO10;RO10;CO10;RC10;RC10;CC10;RH11;RH11;CH11;RO11;RO11;CO11;RC11;RC11;CC11;RH12;RH12;CH12;RO12;RO12;CO12;RC12;RC12;CC12;RH13;RH13;CH13;RO13;RO13;CO13;RC13;RC13;CC13;RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RH14;RH14;CH14;RO14;RO14;CO14;RC14;RC14;CC14;RH15;RH15;CH15;RO15;RO15;CO15;RC15;RC15;CC15;RH16;RH16;CH16;RO16;RO16;CO16;RC16;RC16;CC16;RH17;RH17;CH17;RO17;RO17;CO17;');
        Observer.Expect('editable O17', 'Yes/Yes/50');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, GoToKey row 50, then GoToKey rows 35 and 61, then Last.
    [Test]
    procedure Flat60_GoToKeyBack()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey50', Format(P.GoToKey(50)) + '|' + P.CodeCtl.Value());
        TriggerLog.Take();
        Observer.Observe('gotokey35', ReadFlat(P.GoToKey(35), P));
        Observer.Observe('gotokey61', ReadFlat(P.GoToKey(61), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('gotokey50', 'Yes|O17');
        Observer.Expect('gotokey35', 'Yes|O12|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;RO4;RO4;CO4;RC4;RC4;CC4;RH5;RH5;CH5;RO5;RO5;CO5;RC5;RC5;CC5;RH6;RH6;CH6;RO6;RO6;CO6;RC6;RC6;CC6;RH7;RH7;CH7;RO7;RO7;CO7;RC7;RC7;CC7;RH8;RH8;CH8;RO8;RO8;CO8;RC8;RC8;CC8;RH9;RH9;CH9;RO9;RO9;CO9;RC9;RC9;CC9;RH10;RH10;CH10;RO10;RO10;CO10;RC10;RC10;CC10;RH11;RH11;CH11;RO11;RO11;CO11;RC11;RC11;CC11;RH12;RH12;CH12;RO12;RO12;CO12;');
        Observer.Expect('gotokey61', 'No|O12|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;RO4;RO4;CO4;RC4;RC4;CC4;RH5;RH5;CH5;RO5;RO5;CO5;RC5;RC5;CC5;RH6;RH6;CH6;RO6;RO6;CO6;RC6;RC6;CC6;RH7;RH7;CH7;RO7;RO7;CO7;RC7;RC7;CC7;RH8;RH8;CH8;RO8;RO8;CO8;RC8;RC8;CC8;RH9;RH9;CH9;RO9;RO9;CO9;RC9;RC9;CC9;RH10;RH10;CH10;RO10;RO10;CO10;RC10;RC10;CC10;RH11;RH11;CH11;RO11;RO11;CO11;RC11;RC11;CC11;RH12;RH12;CH12;RO12;RO12;CO12;RC12;RC12;CC12;RH13;RH13;CH13;RO13;RO13;CO13;RC13;RC13;CC13;RH14;RH14;CH14;RO14;RO14;CO14;RC14;RC14;CC14;RH15;RH15;CH15;RO15;RO15;CO15;RC15;RC15;CC15;RH16;RH16;CH16;RO16;RO16;CO16;RC16;RC16;CC16;RH17;RH17;CH17;RO17;RO17;CO17;RC17;RC17;CC17;RH18;RH18;CH18;RO18;RO18;CO18;RC18;RC18;CC18;RH19;RH19;CH19;RO19;RO19;CO19;RC19;RC19;CC19;RH20;RH20;CH20;RO20;RO20;CO20;RC20;RC20;RC20;CC20;RO12;RO12;CO12;');
        Observer.Expect('last', 'Yes|C20|RC20;RC20;CC20;');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, then FindFirstField of O15 (row 44) and Previous.
    [Test]
    procedure Flat60_FindFirstField()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('findfirst O15', ReadFlat(P.FindFirstField(P.CodeCtl, 'O15'), P));
        Observer.Observe('editable O15', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('findfirst O15', 'Yes|O15|RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;RO4;RO4;CO4;RC4;RC4;CC4;RH5;RH5;CH5;RO5;RO5;CO5;RC5;RC5;CC5;RH6;RH6;CH6;RO6;RO6;CO6;RC6;RC6;CC6;RH7;RH7;CH7;RO7;RO7;CO7;RC7;RC7;CC7;RH8;RH8;CH8;RO8;RO8;CO8;RC8;RC8;CC8;RH9;RH9;CH9;RO9;RO9;CO9;RC9;RC9;CC9;RH10;RH10;CH10;RO10;RO10;CO10;RC10;RC10;CC10;RH11;RH11;CH11;RO11;RO11;CO11;RC11;RC11;CC11;RH12;RH12;CH12;RO12;RO12;CO12;RC12;RC12;CC12;RH13;RH13;CH13;RO13;RO13;CO13;RC13;RC13;CC13;RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RH14;RH14;CH14;RO14;RO14;CO14;RC14;RC14;CC14;RH15;RH15;CH15;RO15;RO15;CO15;');
        Observer.Expect('editable O15', 'Yes/Yes/44');
        Observer.Expect('previous', 'Yes|H15|RH15;RH15;CH15;');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, then FindNextField of O3 and FindPreviousField of H1.
    [Test]
    procedure Flat60_FindNextPrevious()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('findnext O3', ReadFlat(P.FindNextField(P.CodeCtl, 'O3'), P));
        Observer.Observe('findprevious H1', ReadFlat(P.FindPreviousField(P.CodeCtl, 'H1'), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('findnext O3', 'Yes|O3|RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;');
        Observer.Expect('findprevious H1', 'Yes|H1|RH3;RH3;CH3;RC2;RC2;CC2;RO2;RO2;CO2;RH2;RH2;CH2;RC1;RC1;CC1;RO1;RO1;CO1;RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69859 over 60 rows, GoToKey row 36, then Next to row 45 and Last.
    [Test]
    procedure FlatNoAgcr60_NextFrom36To45()
    var
        P: TestPage "TP RN Flat NoAgcr";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatNoAgcr(true, P));
        Observer.Observe('gotokey36', ReadFlatNoAgcr(P.GoToKey(36), P));
        Observer.Observe('walk', WalkFlatNoAgcr(P, 9));
        Observer.Observe('last', ReadFlatNoAgcr(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;');
        Observer.Expect('gotokey36', 'Yes|C12|');
        Observer.Expect('walk', 'Yes|H13|/Yes|O13|/Yes|C13|/Yes|H14|RC13;RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;/Yes|O14|/Yes|C14|/Yes|H15|/Yes|O15|/Yes|C15|/');
        Observer.Expect('last', 'Yes|C20|RC15;RC20;');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, then GoToRecord rows 10 and 55, then First.
    [Test]
    procedure Flat60_GoToRecord()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotorecord10', ReadFlat(P.GoToRecord(KeyOf(10)), P));
        Observer.Observe('gotorecord55', ReadFlat(P.GoToRecord(KeyOf(55)), P));
        Observer.Observe('editable O19', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        Observer.Observe('first', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('gotorecord10', 'Yes|H4|RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;');
        Observer.Expect('gotorecord55', 'Yes|H19|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;RO4;RO4;CO4;RC4;RC4;CC4;RH5;RH5;CH5;RO5;RO5;CO5;RC5;RC5;CC5;RH6;RH6;CH6;RO6;RO6;CO6;RC6;RC6;CC6;RH7;RH7;CH7;RO7;RO7;CO7;RC7;RC7;CC7;RH8;RH8;CH8;RO8;RO8;CO8;RC8;RC8;CC8;RH9;RH9;CH9;RO9;RO9;CO9;RC9;RC9;CC9;RH10;RH10;CH10;RO10;RO10;CO10;RC10;RC10;CC10;RH11;RH11;CH11;RO11;RO11;CO11;RC11;RC11;CC11;RH12;RH12;CH12;RO12;RO12;CO12;RC12;RC12;CC12;RH13;RH13;CH13;RO13;RO13;CO13;RC13;RC13;CC13;RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RH14;RH14;CH14;RO14;RO14;CO14;RC14;RC14;CC14;RH15;RH15;CH15;RO15;RO15;CO15;RC15;RC15;CC15;RH16;RH16;CH16;RO16;RO16;CO16;RC16;RC16;CC16;RH17;RH17;CH17;RO17;RO17;CO17;RC17;RC17;CC17;RH18;RH18;CH18;RO18;RO18;CO18;RC18;RC18;CC18;RH19;RH19;CH19;');
        Observer.Expect('editable O19', 'No/No/55');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, SetValue on row 2, Next, Previous, Close.
    [Test]
    procedure Flat60_SetValueThenNext()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('next', ReadFlat(P.Next(), P));
        P.QtyCtl.SetValue(777);
        Observer.Observe('setvalue', TriggerLog.Take());
        Observer.Observe('next after setvalue', ReadFlat(P.Next(), P));
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        Observer.Observe('value', P.QtyCtl.Value());
        P.Close();
        Observer.Observe('close', TriggerLog.Take());
        Row.Get(2);
        Observer.Observe('stored', Format(Row.Quantity));
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('next', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('setvalue', '');
        Observer.Expect('next after setvalue', 'Yes|C1|RC1;RC1;CC1;');
        Observer.Expect('previous', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('value', '777');
        Observer.Expect('close', '');
        Observer.Expect('stored', '777');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, GoToKey row 50, SetValue, Next, Close.
    [Test]
    procedure Flat60_SetValuePastTheBlock()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey50', ReadFlat(P.GoToKey(50), P));
        P.QtyCtl.SetValue(888);
        Observer.Observe('setvalue', TriggerLog.Take());
        Observer.Observe('next after setvalue', ReadFlat(P.Next(), P));
        P.Close();
        Observer.Observe('close', TriggerLog.Take());
        Row.Get(50);
        Observer.Observe('stored', Format(Row.Quantity));
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('gotokey50', 'Yes|O17|RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;RO4;RO4;CO4;RC4;RC4;CC4;RH5;RH5;CH5;RO5;RO5;CO5;RC5;RC5;CC5;RH6;RH6;CH6;RO6;RO6;CO6;RC6;RC6;CC6;RH7;RH7;CH7;RO7;RO7;CO7;RC7;RC7;CC7;RH8;RH8;CH8;RO8;RO8;CO8;RC8;RC8;CC8;RH9;RH9;CH9;RO9;RO9;CO9;RC9;RC9;CC9;RH10;RH10;CH10;RO10;RO10;CO10;RC10;RC10;CC10;RH11;RH11;CH11;RO11;RO11;CO11;RC11;RC11;CC11;RH12;RH12;CH12;RO12;RO12;CO12;RC12;RC12;CC12;RH13;RH13;CH13;RO13;RO13;CO13;RC13;RC13;CC13;RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RH14;RH14;CH14;RO14;RO14;CO14;RC14;RC14;CC14;RH15;RH15;CH15;RO15;RO15;CO15;RC15;RC15;CC15;RH16;RH16;CH16;RO16;RO16;CO16;RC16;RC16;CC16;RH17;RH17;CH17;RO17;RO17;CO17;');
        Observer.Expect('setvalue', '');
        Observer.Expect('next after setvalue', 'Yes|C17|RC17;RC17;CC17;');
        Observer.Expect('close', '');
        Observer.Expect('stored', '888');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, then Filter.SetFilter Line No. 31.., First and Last.
    [Test]
    procedure Flat60_Filter()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.Filter.SetFilter("Line No.", '31..');
        Observer.Observe('filter', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('filter', 'H11|RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RH11;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RH11;RH11;CH11;');
        Observer.Expect('first', 'Yes|H11|');
        Observer.Expect('last', 'Yes|C20|RC20;RC20;CC20;');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 60 rows, then reads of the page and control properties.
    [Test]
    procedure Flat60_PropertyReads()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('reads', Format(P.Editable()) + '/' + Format(P.QtyCtl.Visible()) + '/' + P.QtyCtl.Caption() + '/' + TriggerLog.Take());
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('reads', 'Yes/Yes/Quantity/');
        Observer.Expect('last', 'Yes|C20|RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RC20;CC20;');
        Observer.Verify();
    end;

    // OpenView of 69858 over 60 rows, then Next to row 23 and Last.
    [Test]
    procedure Flat60View_NextTo23()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenView();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('walk', WalkFlat(P, 22));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('walk', 'Yes|O1|RO1;RO1;CO1;/Yes|C1|RC1;RC1;CC1;/Yes|H2|RH2;RH2;CH2;/Yes|O2|RO2;RO2;CO2;/Yes|C2|RC2;RC2;CC2;/Yes|H3|RH3;RH3;CH3;/Yes|O3|RO3;RO3;CO3;/Yes|C3|RC3;RC3;CC3;/Yes|H4|RH4;RH4;CH4;/Yes|O4|RO4;RO4;CO4;/Yes|C4|RC4;RC4;CC4;/Yes|H5|RH5;RH5;CH5;/Yes|O5|RO5;RO5;CO5;/Yes|C5|RC5;RC5;CC5;/Yes|H6|RH6;RH6;CH6;/Yes|O6|RO6;RO6;CO6;/Yes|C6|RC6;RC6;CC6;/Yes|H7|RH7;RH7;CH7;/Yes|O7|RO7;RO7;CO7;/Yes|C7|RC7;RC7;CC7;/Yes|H8|RH8;RH8;CH8;/Yes|O8|RO8;RO8;CO8;/');
        Observer.Expect('last', 'Yes|C20|RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RC20;CC20;');
        Observer.Verify();
    end;

    // OpenEdit of 69860 over 60 rows (InsertAllowed), then Last and First.
    [Test]
    procedure FlatInsert60_LastFirst()
    var
        P: TestPage "TP RN Flat Insert";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatInsert(true, P));
        Observer.Observe('last', ReadFlatInsert(P.Last(), P));
        Observer.Observe('first', ReadFlatInsert(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C20|RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;C;RC20;RC20;CC20;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69860 over 60 rows (InsertAllowed), then New and Previous.
    [Test]
    procedure FlatInsert60_New()
    var
        P: TestPage "TP RN Flat Insert";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatInsert(true, P));
        P.New();
        Observer.Observe('new', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('previous', ReadFlatInsert(P.Previous(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('new', '|C;');
        Observer.Expect('previous', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69859 over 60 rows, then Last and First.
    [Test]
    procedure FlatNoAgcr60_LastFirst()
    var
        P: TestPage "TP RN Flat NoAgcr";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatNoAgcr(true, P));
        Observer.Observe('last', ReadFlatNoAgcr(P.Last(), P));
        Observer.Observe('first', ReadFlatNoAgcr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;');
        Observer.Expect('last', 'Yes|C20|RH1;RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;');
        Observer.Expect('first', 'Yes|H1|');
        Observer.Verify();
    end;

    // OpenEdit of 69859 over 60 rows, then Next to row 23.
    [Test]
    procedure FlatNoAgcr60_NextTo23()
    var
        P: TestPage "TP RN Flat NoAgcr";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatNoAgcr(true, P));
        Observer.Observe('walk', WalkFlatNoAgcr(P, 22));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;');
        Observer.Expect('walk', 'Yes|O1|/Yes|C1|/Yes|H2|/Yes|O2|/Yes|C2|/Yes|H3|/Yes|O3|/Yes|C3|/Yes|H4|/Yes|O4|/Yes|C4|/Yes|H5|/Yes|O5|/Yes|C5|/Yes|H6|/Yes|O6|/Yes|C6|/Yes|H7|/Yes|O7|/Yes|C7|/Yes|H8|/Yes|O8|/');
        Observer.Verify();
    end;

    // OpenEdit of 69863 over 60 rows, then Last and First.
    [Test]
    procedure List60_LastFirst()
    var
        P: TestPage "TP RN List";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadList(true, P));
        Observer.Observe('last', ReadList(P.Last(), P));
        Observer.Observe('first', ReadList(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C20|RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RC20;CC20;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69863 over 60 rows, then Next to row 23.
    [Test]
    procedure List60_NextTo23()
    var
        P: TestPage "TP RN List";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadList(true, P));
        Observer.Observe('walk', WalkList(P, 22));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('walk', 'Yes|O1|RO1;RO1;CO1;/Yes|C1|RC1;RC1;CC1;/Yes|H2|RH2;RH2;CH2;/Yes|O2|RO2;RO2;CO2;/Yes|C2|RC2;RC2;CC2;/Yes|H3|RH3;RH3;CH3;/Yes|O3|RO3;RO3;CO3;/Yes|C3|RC3;RC3;CC3;/Yes|H4|RH4;RH4;CH4;/Yes|O4|RO4;RO4;CO4;/Yes|C4|RC4;RC4;CC4;/Yes|H5|RH5;RH5;CH5;/Yes|O5|RO5;RO5;CO5;/Yes|C5|RC5;RC5;CC5;/Yes|H6|RH6;RH6;CH6;/Yes|O6|RO6;RO6;CO6;/Yes|C6|RC6;RC6;CC6;/Yes|H7|RH7;RH7;CH7;/Yes|O7|RO7;RO7;CO7;/Yes|C7|RC7;RC7;CC7;/Yes|H8|RH8;RH8;CH8;/Yes|O8|RO8;RO8;CO8;/');
        Observer.Verify();
    end;

    // OpenEdit of 69866 over 60 rows, then Last and First.
    [Test]
    procedure FlatTemp60_LastFirst()
    var
        P: TestPage "TP RN Flat Temp";
    begin
        Initialize();
        Clear(Observer);
        TriggerLog.SetRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatTemp(true, P));
        Observer.Observe('last', ReadFlatTemp(P.Last(), P));
        Observer.Observe('first', ReadFlatTemp(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C20|RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RC20;CC20;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69866 over 60 rows, then Next to row 23.
    [Test]
    procedure FlatTemp60_NextTo23()
    var
        P: TestPage "TP RN Flat Temp";
    begin
        Initialize();
        Clear(Observer);
        TriggerLog.SetRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatTemp(true, P));
        Observer.Observe('walk', WalkFlatTemp(P, 22));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('walk', 'Yes|O1|RO1;RO1;CO1;/Yes|C1|RC1;RC1;CC1;/Yes|H2|RH2;RH2;CH2;/Yes|O2|RO2;RO2;CO2;/Yes|C2|RC2;RC2;CC2;/Yes|H3|RH3;RH3;CH3;/Yes|O3|RO3;RO3;CO3;/Yes|C3|RC3;RC3;CC3;/Yes|H4|RH4;RH4;CH4;/Yes|O4|RO4;RO4;CO4;/Yes|C4|RC4;RC4;CC4;/Yes|H5|RH5;RH5;CH5;/Yes|O5|RO5;RO5;CO5;/Yes|C5|RC5;RC5;CC5;/Yes|H6|RH6;RH6;CH6;/Yes|O6|RO6;RO6;CO6;/Yes|C6|RC6;RC6;CC6;/Yes|H7|RH7;RH7;CH7;/Yes|O7|RO7;RO7;CO7;/Yes|C7|RC7;RC7;CC7;/Yes|H8|RH8;RH8;CH8;/Yes|O8|RO8;RO8;CO8;/');
        Observer.Verify();
    end;

    // OpenEdit of 69862 over 60 rows, then Last and First.
    [Test]
    procedure TreeNoAgcr60_LastFirst()
    var
        P: TestPage "TP RN Tree NoAgcr";
    begin
        Initialize();
        Clear(Observer);
        TriggerLog.SetRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadTreeNoAgcr(true, P));
        Observer.Observe('last', ReadTreeNoAgcr(P.Last(), P));
        Observer.Observe('first', ReadTreeNoAgcr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;');
        Observer.Expect('last', 'Yes|H20|');
        Observer.Expect('first', 'Yes|H1|');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 30 rows, GoToKey row 26, SetValue, Next, Previous, Close.
    [Test]
    procedure Flat30_SetValuePastRow20()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey26', ReadFlat(P.GoToKey(26), P));
        P.QtyCtl.SetValue(999);
        Observer.Observe('setvalue', TriggerLog.Take());
        Observer.Observe('next after setvalue', ReadFlat(P.Next(), P));
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        Observer.Observe('value', P.QtyCtl.Value());
        P.Close();
        Observer.Observe('close', TriggerLog.Take());
        Row.Get(26);
        Observer.Observe('stored', Format(Row.Quantity));
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('gotokey26', 'Yes|O9|RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;RO2;RO2;CO2;RC2;RC2;CC2;RH3;RH3;CH3;RO3;RO3;CO3;RC3;RC3;CC3;RH4;RH4;CH4;RO4;RO4;CO4;RC4;RC4;CC4;RH5;RH5;CH5;RO5;RO5;CO5;RC5;RC5;CC5;RH6;RH6;CH6;RO6;RO6;CO6;RC6;RC6;CC6;RH7;RH7;CH7;RO7;RO7;CO7;RC7;RC7;CC7;RH8;RH8;CH8;RO8;RO8;CO8;RC8;RC8;CC8;RH9;RH9;CH9;RO9;RO9;CO9;');
        Observer.Expect('setvalue', '');
        Observer.Expect('next after setvalue', 'Yes|C9|RC9;RC9;CC9;');
        Observer.Expect('previous', 'Yes|O9|RO9;RO9;CO9;');
        Observer.Expect('value', '999');
        Observer.Expect('close', '');
        Observer.Expect('stored', '999');
        Observer.Verify();
    end;

    // OpenEdit of 69858 over 30 rows, then Filter.SetFilter Line No. 11.., First and Last.
    [Test]
    procedure Flat30_Filter()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        P.Filter.SetFilter("Line No.", '11..');
        Observer.Observe('filter', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('filter', 'O4|RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RO4;RO4;CO4;');
        Observer.Expect('first', 'Yes|O4|');
        Observer.Expect('last', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Verify();
    end;

    // OpenEdit of 69860 over 30 rows (InsertAllowed), then New and Previous.
    [Test]
    procedure FlatInsert30_New()
    var
        P: TestPage "TP RN Flat Insert";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatInsert(true, P));
        P.New();
        Observer.Observe('new', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('previous', ReadFlatInsert(P.Previous(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('new', '|C;');
        Observer.Expect('previous', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69861 over 30 rows, GoToKey row 26, SetValue, Next, Previous.
    [Test]
    procedure Tree30_SetValuePastRow20()
    var
        P: TestPage "TP RN Tree";
    begin
        Initialize();
        Clear(Observer);
        TriggerLog.SetRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadTree(true, P));
        Observer.Observe('gotokey26', ReadTree(P.GoToKey(26), P));
        P.QtyCtl.SetValue(999);
        Observer.Observe('setvalue', TriggerLog.Take());
        Observer.Observe('next after setvalue', ReadTree(P.Next(), P));
        Observer.Observe('previous', ReadTree(P.Previous(), P));
        Observer.Observe('value', P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('gotokey26', 'No|H1|RH2;RH2;CH2;RH3;RH3;CH3;RH4;RH4;CH4;RH5;RH5;CH5;RH6;RH6;CH6;RH7;RH7;CH7;RH8;RH8;CH8;RH9;RH9;CH9;RH10;RH10;CH10;RH1;RH1;CH1;');
        Observer.Expect('setvalue', '');
        Observer.Expect('next after setvalue', 'Yes|H2|RH2;RH2;CH2;');
        Observer.Expect('previous', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Expect('value', '999');
        Observer.Verify();
    end;

    // OpenEdit of 69864 over 30 rows, then Last and First.
    [Test]
    procedure RecExpr30_OpenLastFirst()
    var
        P: TestPage "TP RN Rec Expr";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadRecExpr(true, P));
        Observer.Observe('last', ReadRecExpr(P.Last(), P));
        Observer.Observe('first', ReadRecExpr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69865 over 30 rows, then Last and First.
    [Test]
    procedure EnabledOnly30_OpenLastFirst()
    var
        P: TestPage "TP RN Enabled Only";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadEnabledOnly(true, P));
        Observer.Observe('last', ReadEnabledOnly(P.Last(), P));
        Observer.Observe('first', ReadEnabledOnly(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69867 over 30 rows, then Last and First.
    [Test]
    procedure VarNotRow30_OpenLastFirst()
    var
        P: TestPage "TP RN Var Not Row";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadVarNotRow(true, P));
        Observer.Observe('last', ReadVarNotRow(P.Last(), P));
        Observer.Observe('first', ReadVarNotRow(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69868 over 30 rows, then Last and First.
    [Test]
    procedure Outside30_OpenLastFirst()
    var
        P: TestPage "TP RN Outside";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadOutside(true, P));
        Observer.Observe('last', ReadOutside(P.Last(), P));
        Observer.Observe('first', ReadOutside(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C10|RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RC10;CC10;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 67142 over 30 rows, then Last and First.
    [Test]
    procedure StyleExpr30_OpenLastFirst()
    var
        P: TestPage "TP RN Style Expr";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadStyleExpr(true, P));
        Observer.Observe('last', ReadStyleExpr(P.Last(), P));
        Observer.Observe('first', ReadStyleExpr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 67143 over 30 rows, then Last and First.
    [Test]
    procedure VisibleExpr30_OpenLastFirst()
    var
        P: TestPage "TP RN Visible Expr";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadVisibleExpr(true, P));
        Observer.Observe('last', ReadVisibleExpr(P.Last(), P));
        Observer.Observe('first', ReadVisibleExpr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C10|RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RC10;CC10;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 67144 over 30 rows, then Last and First.
    [Test]
    procedure EditableLiteral30_OpenLastFirst()
    var
        P: TestPage "TP RN Editable Literal";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadEditableLiteral(true, P));
        Observer.Observe('last', ReadEditableLiteral(P.Last(), P));
        Observer.Observe('first', ReadEditableLiteral(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C10|RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RC10;CC10;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of 69854 over 60 rows with view 1, then Last and First.
    [Test]
    procedure ViewedRange_OpenLastFirst()
    var
        P: TestPage "TP RN Flat Viewed";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(60);
        TriggerLog.SetView(1);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadViewed(true, P));
        Observer.Observe('last', ReadViewed(P.Last(), P));
        Observer.Observe('first', ReadViewed(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|O4|RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RO4;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RO4;RO4;CO4;');
        Observer.Expect('last', 'Yes|H14|RH14;RH14;CH14;');
        Observer.Expect('first', 'Yes|O4|RO4;RO4;CO4;');
        Observer.Verify();
    end;

    // OpenEdit of 69854 over 30 rows with view 2, then Last and First.
    [Test]
    procedure ViewedDescending_OpenLastFirst()
    var
        P: TestPage "TP RN Flat Viewed";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.SetView(2);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadViewed(true, P));
        Observer.Observe('last', ReadViewed(P.Last(), P));
        Observer.Observe('first', ReadViewed(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|C10|RC10;RO10;RH10;RC9;RO9;RH9;RC8;RO8;RH8;RC7;RO7;RH7;RC6;RO6;RH6;RC5;RO5;RH5;RC4;RO4;RC10;RO4;RH4;RC3;RO3;RH3;RC2;RO2;RH2;RC1;RO1;RH1;RC10;RC10;CC10;');
        Observer.Expect('last', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Expect('first', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Verify();
    end;

    // OpenEdit of 69854 over 30 rows with view 3, then Last and First.
    [Test]
    procedure ViewedRankKey_OpenLastFirst()
    var
        P: TestPage "TP RN Flat Viewed";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.SetView(3);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadViewed(true, P));
        Observer.Observe('last', ReadViewed(P.Last(), P));
        Observer.Observe('first', ReadViewed(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|C10|RC10;RO10;RH10;RC9;RO9;RH9;RC8;RO8;RH8;RC7;RO7;RH7;RC6;RO6;RH6;RC5;RO5;RH5;RC4;RO4;RC10;RO4;RH4;RC3;RO3;RH3;RC2;RO2;RH2;RC1;RO1;RH1;RC10;RC10;RC10;CC10;');
        Observer.Expect('last', 'Yes|H1|RH1;RH1;RH1;CH1;');
        Observer.Expect('first', 'Yes|C10|RC10;RC10;RC10;CC10;');
        Observer.Verify();
    end;

    // PAGE.Run of 69858 over 30 rows, caught by TestPage.Trap, then Last and First.
    [Test]
    procedure FlatTrapped30_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Initialize();
        Clear(Observer);
        Row.FillRows(30);
        TriggerLog.Take();
        P.Trap();
        Page.Run(Page::"TP RN Flat");
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'Yes|H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('last', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;
}
