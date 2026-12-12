// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope (Cloud)
// local object: the page shapes (an Editable expression in a repeater, the number of rows, OnAfterGetCurrRecord) and their triggers are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 69856, trigger log codeunit 69857, pages 69854 and 69858 to 69868, test codeunit 69853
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
//   set in OnOpenPage (a range of Line No., Ascending(false), or the key Rank).
//   The trigger log (codeunit 69857): R<code> for OnAfterGetRecord, C<code> for OnAfterGetCurrRecord, in order. A move's read is
//   <return value>|<code of the row it lands on>|<log of the triggers it ran>; a walk joins its steps with /.
// Result: observe round.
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

    // OpenEdit of 69858 over 19 rows, then Last and First.
    [Test]
    procedure Flat19_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(19);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 20 rows, then Last and First.
    [Test]
    procedure Flat20_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(20);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 21 rows, then Last and First.
    [Test]
    procedure Flat21_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(21);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 40 rows, then Last and First.
    [Test]
    procedure Flat40_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(40);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 41 rows, then Last and First.
    [Test]
    procedure Flat41_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(41);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        Observer.Observe('editable first', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69859 over 20 rows, then Last and First.
    [Test]
    procedure FlatNoAgcr20_OpenLastFirst()
    var
        P: TestPage "TP RN Flat NoAgcr";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(20);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatNoAgcr(true, P));
        Observer.Observe('last', ReadFlatNoAgcr(P.Last(), P));
        Observer.Observe('first', ReadFlatNoAgcr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69861 over 20 rows, then Last and First.
    [Test]
    procedure Tree20_OpenLastFirst()
    var
        P: TestPage "TP RN Tree";
    begin
        Clear(Observer);
        Initialize();
        TriggerLog.SetRows(20);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadTree(true, P));
        Observer.Observe('last', ReadTree(P.Last(), P));
        Observer.Observe('first', ReadTree(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69859 over 21 rows, then Last and First.
    [Test]
    procedure FlatNoAgcr21_OpenLastFirst()
    var
        P: TestPage "TP RN Flat NoAgcr";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(21);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatNoAgcr(true, P));
        Observer.Observe('last', ReadFlatNoAgcr(P.Last(), P));
        Observer.Observe('first', ReadFlatNoAgcr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69861 over 21 rows, then Last and First.
    [Test]
    procedure Tree21_OpenLastFirst()
    var
        P: TestPage "TP RN Tree";
    begin
        Clear(Observer);
        Initialize();
        TriggerLog.SetRows(21);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadTree(true, P));
        Observer.Observe('last', ReadTree(P.Last(), P));
        Observer.Observe('first', ReadTree(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, then Next to row 23.
    [Test]
    procedure Flat60_NextTo23()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('walk', WalkFlat(P, 22));
        Observer.Observe('editable C8', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, GoToKey row 36, then Next to row 45.
    [Test]
    procedure Flat60_NextFrom36To45()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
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
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, then Previous, Next and Previous.
    [Test]
    procedure Flat60_PreviousAndNext()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('previous at open', ReadFlat(P.Previous(), P));
        Observer.Observe('next', ReadFlat(P.Next(), P));
        Observer.Observe('previous', ReadFlat(P.Previous(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, then First, Last, Previous, Next and First.
    [Test]
    procedure Flat60_FirstLastAround()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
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
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, then GoToKey rows 30, 50, 35, then Last.
    [Test]
    procedure Flat60_GoToKey()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('gotokey30', ReadFlat(P.GoToKey(30), P));
        Observer.Observe('editable C10', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        Observer.Observe('gotokey50', ReadFlat(P.GoToKey(50), P));
        Observer.Observe('editable O17', Format(P.QtyCtl.Editable()) + '/' + Format(P.DescCtl.Enabled()) + '/' + P.QtyCtl.Value());
        Observer.Observe('gotokey35', ReadFlat(P.GoToKey(35), P));
        Observer.Observe('gotokey61', ReadFlat(P.GoToKey(61), P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, then GoToRecord rows 10 and 55, then First.
    [Test]
    procedure Flat60_GoToRecord()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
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
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, SetValue on row 2, Next, Previous, Close.
    [Test]
    procedure Flat60_SetValueThenNext()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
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
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, GoToKey row 50, SetValue, Next, Close.
    [Test]
    procedure Flat60_SetValuePastTheBlock()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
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
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, then Filter.SetFilter Line No. 31.., First and Last.
    [Test]
    procedure Flat60_Filter()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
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
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 60 rows, then reads of the page and control properties.
    [Test]
    procedure Flat60_PropertyReads()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('reads', Format(P.Editable()) + '/' + Format(P.QtyCtl.Visible()) + '/' + P.QtyCtl.Caption() + '/' + TriggerLog.Take());
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenView of 69858 over 60 rows, then Next to row 23 and Last.
    [Test]
    procedure Flat60View_NextTo23()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenView();
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('walk', WalkFlat(P, 22));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69860 over 60 rows (InsertAllowed), then Last and First.
    [Test]
    procedure FlatInsert60_LastFirst()
    var
        P: TestPage "TP RN Flat Insert";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatInsert(true, P));
        Observer.Observe('last', ReadFlatInsert(P.Last(), P));
        Observer.Observe('first', ReadFlatInsert(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69860 over 60 rows (InsertAllowed), then New and Previous.
    [Test]
    procedure FlatInsert60_New()
    var
        P: TestPage "TP RN Flat Insert";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatInsert(true, P));
        P.New();
        Observer.Observe('new', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('previous', ReadFlatInsert(P.Previous(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69859 over 60 rows, then Last and First.
    [Test]
    procedure FlatNoAgcr60_LastFirst()
    var
        P: TestPage "TP RN Flat NoAgcr";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatNoAgcr(true, P));
        Observer.Observe('last', ReadFlatNoAgcr(P.Last(), P));
        Observer.Observe('first', ReadFlatNoAgcr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69859 over 60 rows, then Next to row 23.
    [Test]
    procedure FlatNoAgcr60_NextTo23()
    var
        P: TestPage "TP RN Flat NoAgcr";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatNoAgcr(true, P));
        Observer.Observe('walk', WalkFlatNoAgcr(P, 22));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69863 over 60 rows, then Last and First.
    [Test]
    procedure List60_LastFirst()
    var
        P: TestPage "TP RN List";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadList(true, P));
        Observer.Observe('last', ReadList(P.Last(), P));
        Observer.Observe('first', ReadList(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69863 over 60 rows, then Next to row 23.
    [Test]
    procedure List60_NextTo23()
    var
        P: TestPage "TP RN List";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadList(true, P));
        Observer.Observe('walk', WalkList(P, 22));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69866 over 60 rows, then Last and First.
    [Test]
    procedure FlatTemp60_LastFirst()
    var
        P: TestPage "TP RN Flat Temp";
    begin
        Clear(Observer);
        Initialize();
        TriggerLog.SetRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatTemp(true, P));
        Observer.Observe('last', ReadFlatTemp(P.Last(), P));
        Observer.Observe('first', ReadFlatTemp(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69866 over 60 rows, then Next to row 23.
    [Test]
    procedure FlatTemp60_NextTo23()
    var
        P: TestPage "TP RN Flat Temp";
    begin
        Clear(Observer);
        Initialize();
        TriggerLog.SetRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatTemp(true, P));
        Observer.Observe('walk', WalkFlatTemp(P, 22));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69862 over 60 rows, then Last and First.
    [Test]
    procedure TreeNoAgcr60_LastFirst()
    var
        P: TestPage "TP RN Tree NoAgcr";
    begin
        Clear(Observer);
        Initialize();
        TriggerLog.SetRows(60);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadTreeNoAgcr(true, P));
        Observer.Observe('last', ReadTreeNoAgcr(P.Last(), P));
        Observer.Observe('first', ReadTreeNoAgcr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 30 rows, GoToKey row 26, SetValue, Next, Previous, Close.
    [Test]
    procedure Flat30_SetValuePastRow20()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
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
        Observer.Finish();
    end;

    // OpenEdit of 69858 over 30 rows, then Filter.SetFilter Line No. 11.., First and Last.
    [Test]
    procedure Flat30_Filter()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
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
        Observer.Finish();
    end;

    // OpenEdit of 69860 over 30 rows (InsertAllowed), then New and Previous.
    [Test]
    procedure FlatInsert30_New()
    var
        P: TestPage "TP RN Flat Insert";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadFlatInsert(true, P));
        P.New();
        Observer.Observe('new', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('previous', ReadFlatInsert(P.Previous(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69861 over 30 rows, GoToKey row 26, SetValue, Next, Previous.
    [Test]
    procedure Tree30_SetValuePastRow20()
    var
        P: TestPage "TP RN Tree";
    begin
        Clear(Observer);
        Initialize();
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
        Observer.Finish();
    end;

    // OpenEdit of 69864 over 30 rows, then Last and First.
    [Test]
    procedure RecExpr30_OpenLastFirst()
    var
        P: TestPage "TP RN Rec Expr";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadRecExpr(true, P));
        Observer.Observe('last', ReadRecExpr(P.Last(), P));
        Observer.Observe('first', ReadRecExpr(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69865 over 30 rows, then Last and First.
    [Test]
    procedure EnabledOnly30_OpenLastFirst()
    var
        P: TestPage "TP RN Enabled Only";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadEnabledOnly(true, P));
        Observer.Observe('last', ReadEnabledOnly(P.Last(), P));
        Observer.Observe('first', ReadEnabledOnly(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69867 over 30 rows, then Last and First.
    [Test]
    procedure VarNotRow30_OpenLastFirst()
    var
        P: TestPage "TP RN Var Not Row";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadVarNotRow(true, P));
        Observer.Observe('last', ReadVarNotRow(P.Last(), P));
        Observer.Observe('first', ReadVarNotRow(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69868 over 30 rows, then Last and First.
    [Test]
    procedure Outside30_OpenLastFirst()
    var
        P: TestPage "TP RN Outside";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(30);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadOutside(true, P));
        Observer.Observe('last', ReadOutside(P.Last(), P));
        Observer.Observe('first', ReadOutside(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69854 over 60 rows with view 1, then Last and First.
    [Test]
    procedure ViewedRange_OpenLastFirst()
    var
        P: TestPage "TP RN Flat Viewed";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(60);
        TriggerLog.SetView(1);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadViewed(true, P));
        Observer.Observe('last', ReadViewed(P.Last(), P));
        Observer.Observe('first', ReadViewed(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69854 over 30 rows with view 2, then Last and First.
    [Test]
    procedure ViewedDescending_OpenLastFirst()
    var
        P: TestPage "TP RN Flat Viewed";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(30);
        TriggerLog.SetView(2);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadViewed(true, P));
        Observer.Observe('last', ReadViewed(P.Last(), P));
        Observer.Observe('first', ReadViewed(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // OpenEdit of 69854 over 30 rows with view 3, then Last and First.
    [Test]
    procedure ViewedRankKey_OpenLastFirst()
    var
        P: TestPage "TP RN Flat Viewed";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(30);
        TriggerLog.SetView(3);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open', ReadViewed(true, P));
        Observer.Observe('last', ReadViewed(P.Last(), P));
        Observer.Observe('first', ReadViewed(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;

    // PAGE.Run of 69858 over 30 rows, caught by TestPage.Trap, then Last and First.
    [Test]
    procedure FlatTrapped30_OpenLastFirst()
    var
        P: TestPage "TP RN Flat";
        Row: Record "TP RN Row";
    begin
        Clear(Observer);
        Initialize();
        Row.FillRows(30);
        TriggerLog.Take();
        P.Trap();
        Page.Run(Page::"TP RN Flat");
        Observer.Observe('open', ReadFlat(true, P));
        Observer.Observe('last', ReadFlat(P.Last(), P));
        Observer.Observe('first', ReadFlat(P.First(), P));
        P.Close();
        Initialize();
        Observer.Finish();
    end;
}
