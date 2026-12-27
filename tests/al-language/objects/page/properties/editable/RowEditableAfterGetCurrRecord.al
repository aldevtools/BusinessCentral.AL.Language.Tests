// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope (Cloud)
// local object: the page shapes (OnAfterGetCurrRecord, ShowAsTree, a temporary source table) and their triggers are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 69890, pages 69891 to 69898, 69871 to 69879, 69887, 69888 and 69869, test codeunit 69899,; SH Trace (codeunit 53001)
//   trigger log codeunit 53001
// Probe (al-runner issue 5808, follow-up): a repeater control with Editable = IsOrderRow (and a second one with Enabled = IsOrderRow), the page
//   variable set in OnAfterGetRecord from the row (true on an order row). What TestPage <control>.Editable() and Enabled() answer, and the
//   control's value, on the row the TestPage lands on after First, Next, Previous, Last, GoToKey, GoToRecord and Expand, when the page ALSO
//   declares OnAfterGetCurrRecord. Already pinned without OnAfterGetCurrRecord: RtRowEditable.al (a stored flat Worksheet and List).
//   The reported shape is page 69891: a Worksheet over a temporary table (filled in OnOpenPage), ShowAsTree = true (ExpandAll), and an
//   OnAfterGetCurrRecord that sets another page variable. Each neighbor flips one fact of it:
//     69892 no OnAfterGetCurrRecord; 69893 OnAfterGetCurrRecord sets IsOrderRow to the opposite of the row's value; 69894 it sets IsOrderRow
//     as OnAfterGetRecord does; 69895 a flat list (no ShowAsTree); 69896 a stored source table; 69897 flat and stored; 69898 CollapseAll.
//   Rows: 30, more than the 20 rows a TestPage window holds; ten groups G = 1..10 of three rows (Line No., Code, Kind, Indentation,
//   Quantity): 3G-2 H<G> Header 0 100G; 3G-1 O<G> Order 1 100G+1; 3G C<G> Comment 1 100G+2. IsOrderRow is true on the O rows only.
//   The walk cells walk the page as the reported test does: First, then Next until the row, calling Expand(true) on each header
//   row that is not expanded (a flat page: First and Next only); reaching O9 passes row 20, and the walk back to H1 starts with First.
//   Each read is <code>:<Editable of Quantity>/<Enabled of Description>/<Quantity>; a move's read starts with its return value.
//   The _WalkLog_ tests read no Editable: they log the page triggers (codeunit 53001: R<code> for OnAfterGetRecord, C<code> for
//   OnAfterGetCurrRecord) of the open, the first Next, and the moves after the walk back to H1.
//   The _OpenLog_ tests log the open, Last and First of neighbors that flip one fact of the open of 69897 (flat, stored, rows
//   filled in OnOpenPage through Rec, OpenEdit): 69871 the test inserts the rows before the open (no OnOpenPage); 69872
//   PageType List; 69873 OnOpenPage fills the rows through another record variable; 69874 no OnAfterGetCurrRecord; 69875 60
//   rows; 69876 102 rows; 69877 a tree (ExpandAll) whose rows the test inserts; and 69897 opened with OpenView. From 69871 (rows
//   inserted by the test, no OnOpenPage) with no OnAfterGetCurrRecord either: 69878; then InsertAllowed left on (69879); no
//   Editable expression (69887); a List with neither, opened with OpenView (69888, the shape of corpus:"PNL Last On Long List").
//   69869: a temporary tree (ExpandAll) of 60 rows filled in OnOpenPage.
// Result (27.5, 28.5 and 29.0 alike, every test asserted and passing in run 48878669346): on every page
//   Editable() and Enabled() answer the value of the row the TestPage landed on,
//   after every move, Expand, and the walk past row 20 and back with First: IsOrderRow as OnAfterGetRecord and then
//   OnAfterGetCurrRecord left it for that row (69893 answers the opposite of the row's kind on every row, the others the row's kind).
//   With or without OnAfterGetCurrRecord, tree or flat, temporary or stored, ExpandAll or CollapseAll: the same. A tree page shows
//   its level-0 rows only until Expand(true); GoToKey and GoToRecord of a row it does not show answer No and stay on the row.
//   Last on a tree page lands on its last level-0 row, H10.
//   The open reads the whole view of 30 rows: the window of 20, the row it opens on, then rows 20 to 30 (a tree runs
//   OnAfterGetCurrRecord on the row it opens on before it reads on, a flat page after). Every later move reads the row it lands
//   on twice, then runs OnAfterGetCurrRecord (`RO1;RO1;CO1;`), also after the walk past row 20 and back; Expand runs no trigger.
//   The open of each flat neighbor 69871 to 69876 and of 69897 with OpenView reads the same rows: the window, the row it opens
//   on, the last row of the window again and up to 20 rows after it (60 rows: up to row 40). A page with OnAfterGetCurrRecord
//   then reads the row it opens on twice and runs OnAfterGetCurrRecord; Last reads the last row it holds again and every row
//   after it, then the last row once more and OnAfterGetCurrRecord. 69874 (no OnAfterGetCurrRecord) ends the open with the
//   rows read on, and its Last and First read nothing.
//   What decides the read on: a repeater control with an Editable expression. 69878 (no OnOpenPage, no OnAfterGetCurrRecord) and
//   69879 (InsertAllowed left on) read on as 69871 does; 69887 (no Editable expression) and 69888 (a List with no Editable
//   expression, OpenView) read the window and the row they open on only, and Last reads the last row of the window again and
//   every row after it. A tree reads its whole view when it opens: 69869 (60 rows) reads every row after the window, and Last
//   reads the last level-0 row twice and runs OnAfterGetCurrRecord.
// BC versions: 27, 28, 29

table 69890 "TP RE Agcr Row"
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
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }

    // Fills this instance (the page's temporary Rec or the stored table) with the 30 rows and leaves it on the first.
    procedure FillProbeRows()
    begin
        FillProbeGroups(10);
    end;

    // The same with Groups groups of three rows.
    procedure FillProbeGroups(Groups: Integer)
    var
        G: Integer;
    begin
        Rec.DeleteAll();
        for G := 1 to Groups do begin
            AddProbeRow(G * 3 - 2, 'H' + Format(G), Rec.Kind::Header, 0, G * 100, 'Head');
            AddProbeRow(G * 3 - 1, 'O' + Format(G), Rec.Kind::Order, 1, G * 100 + 1, 'Order');
            AddProbeRow(G * 3, 'C' + Format(G), Rec.Kind::Comment, 1, G * 100 + 2, 'Comment');
        end;
        Rec.FindFirst();
    end;

    local procedure AddProbeRow(LineNo: Integer; RowCode: Code[10]; RowKind: Option; Indent: Integer; Qty: Integer; Desc: Text[30])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Code" := RowCode;
        Rec.Kind := RowKind;
        Rec.Indentation := Indent;
        Rec.Quantity := Qty;
        Rec.Description := Desc;
        Rec.Insert();
    end;
}

page 69891 "TP RE Agcr Tree Temp"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
                field(DescriptionCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeRows();
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69892 "TP RE NoAgcr Tree Temp"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
                field(DescriptionCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeRows();
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
}

page 69893 "TP RE AgcrInv Tree Temp"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
                field(DescriptionCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeRows();
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        IsOrderRow := Rec.Kind <> Rec.Kind::Order;
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
}

page 69894 "TP RE AgcrSame Tree Temp"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
                field(DescriptionCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeRows();
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
}

page 69895 "TP RE Agcr Flat Temp"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
                field(DescriptionCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeRows();
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69896 "TP RE Agcr Tree Stored"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
                field(DescriptionCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeRows();
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69897 "TP RE Agcr Flat Stored"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
                field(DescriptionCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeRows();
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69898 "TP RE Agcr Collapsed Temp"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
                TreeInitialState = CollapseAll;

                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = IsOrderRow;
                }
                field(DescriptionCtl; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = IsOrderRow;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeRows();
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69871 "TP RE Open By Test"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69872 "TP RE Open List"
{
    PageType = List;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeGroups(10);
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69873 "TP RE Open Aside"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnOpenPage()
    var
        Row: Record "TP RE Agcr Row";
    begin
        Row.FillProbeGroups(10);
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69874 "TP RE Open NoAgcr Flat"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeGroups(10);
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
}

page 69875 "TP RE Open 60 Rows"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeGroups(20);
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69876 "TP RE Open 102 Rows"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeGroups(34);
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69877 "TP RE Open By Test Tree"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

page 69878 "TP RE Open Bare"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
}

page 69879 "TP RE Open Bare Insert"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
}

page 69887 "TP RE Open Bare Plain"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
}

page 69888 "TP RE Open Bare List"
{
    PageType = List;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
}

page 69869 "TP RE Open Tree 60 Rows"
{
    PageType = Worksheet;
    SourceTable = "TP RE Agcr Row";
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
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FillProbeGroups(20);
    end;

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.Add('R' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrentLineNo := Rec."Line No.";
        TriggerLog.Add('C' + Rec."Code");
    end;

    var
        TriggerLog: Codeunit "SH Trace";
        IsOrderRow: Boolean;
        CurrentLineNo: Integer;
}

codeunit 69899 "TP RE Agcr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        TriggerLog: Codeunit "SH Trace";

    // Deletes the rows of the stored table: at the start of a test and before its Verify.
    local procedure Initialize()
    var
        Row: Record "TP RE Agcr Row";
    begin
        Row.DeleteAll();
        TriggerLog.Reset();
    end;

    // A record that names row LineNo by its key only (GoToRecord finds the row the page holds with that key).
    local procedure KeyOf(LineNo: Integer) Row: Record "TP RE Agcr Row"
    begin
        Row."Line No." := LineNo;
    end;

    local procedure ReadAgcrTreeTemp(var P: TestPage "TP RE Agcr Tree Temp"): Text
    begin
        exit(P.CodeCtl.Value() + ':' + Format(P.QtyCtl.Editable()) + '/' + Format(P.DescriptionCtl.Enabled()) + '/' + P.QtyCtl.Value());
    end;

    // First, then Next until the row with code RowCode, calling Expand(true) on each header row that is not expanded; the rows passed.
    local procedure WalkToAgcrTreeTemp(var P: TestPage "TP RE Agcr Tree Temp"; RowCode: Code[10]) Passed: Text
    begin
        if P.First() then
            repeat
                Passed += P.CodeCtl.Value() + ',';
                if P.CodeCtl.Value() = RowCode then
                    exit(Passed);
                if (CopyStr(P.CodeCtl.Value(), 1, 1) = 'H') and not P.IsExpanded() then
                    P.Expand(true);
            until not P.Next();
        exit(Passed + 'not found');
    end;

    // Expand(true) on the row the TestPage is on, then the read of that row and whether it is expanded.
    local procedure ExpandAndReadAgcrTreeTemp(var P: TestPage "TP RE Agcr Tree Temp"): Text
    begin
        P.Expand(true);
        exit(ReadAgcrTreeTemp(P) + '|' + Format(P.IsExpanded()));
    end;

    local procedure ReadNoAgcrTreeTemp(var P: TestPage "TP RE NoAgcr Tree Temp"): Text
    begin
        exit(P.CodeCtl.Value() + ':' + Format(P.QtyCtl.Editable()) + '/' + Format(P.DescriptionCtl.Enabled()) + '/' + P.QtyCtl.Value());
    end;

    // First, then Next until the row with code RowCode, calling Expand(true) on each header row that is not expanded; the rows passed.
    local procedure WalkToNoAgcrTreeTemp(var P: TestPage "TP RE NoAgcr Tree Temp"; RowCode: Code[10]) Passed: Text
    begin
        if P.First() then
            repeat
                Passed += P.CodeCtl.Value() + ',';
                if P.CodeCtl.Value() = RowCode then
                    exit(Passed);
                if (CopyStr(P.CodeCtl.Value(), 1, 1) = 'H') and not P.IsExpanded() then
                    P.Expand(true);
            until not P.Next();
        exit(Passed + 'not found');
    end;

    // Expand(true) on the row the TestPage is on, then the read of that row and whether it is expanded.
    local procedure ExpandAndReadNoAgcrTreeTemp(var P: TestPage "TP RE NoAgcr Tree Temp"): Text
    begin
        P.Expand(true);
        exit(ReadNoAgcrTreeTemp(P) + '|' + Format(P.IsExpanded()));
    end;

    local procedure ReadAgcrInverseTreeTemp(var P: TestPage "TP RE AgcrInv Tree Temp"): Text
    begin
        exit(P.CodeCtl.Value() + ':' + Format(P.QtyCtl.Editable()) + '/' + Format(P.DescriptionCtl.Enabled()) + '/' + P.QtyCtl.Value());
    end;

    // First, then Next until the row with code RowCode, calling Expand(true) on each header row that is not expanded; the rows passed.
    local procedure WalkToAgcrInverseTreeTemp(var P: TestPage "TP RE AgcrInv Tree Temp"; RowCode: Code[10]) Passed: Text
    begin
        if P.First() then
            repeat
                Passed += P.CodeCtl.Value() + ',';
                if P.CodeCtl.Value() = RowCode then
                    exit(Passed);
                if (CopyStr(P.CodeCtl.Value(), 1, 1) = 'H') and not P.IsExpanded() then
                    P.Expand(true);
            until not P.Next();
        exit(Passed + 'not found');
    end;

    // Expand(true) on the row the TestPage is on, then the read of that row and whether it is expanded.
    local procedure ExpandAndReadAgcrInverseTreeTemp(var P: TestPage "TP RE AgcrInv Tree Temp"): Text
    begin
        P.Expand(true);
        exit(ReadAgcrInverseTreeTemp(P) + '|' + Format(P.IsExpanded()));
    end;

    local procedure ReadAgcrSameTreeTemp(var P: TestPage "TP RE AgcrSame Tree Temp"): Text
    begin
        exit(P.CodeCtl.Value() + ':' + Format(P.QtyCtl.Editable()) + '/' + Format(P.DescriptionCtl.Enabled()) + '/' + P.QtyCtl.Value());
    end;

    // First, then Next until the row with code RowCode, calling Expand(true) on each header row that is not expanded; the rows passed.
    local procedure WalkToAgcrSameTreeTemp(var P: TestPage "TP RE AgcrSame Tree Temp"; RowCode: Code[10]) Passed: Text
    begin
        if P.First() then
            repeat
                Passed += P.CodeCtl.Value() + ',';
                if P.CodeCtl.Value() = RowCode then
                    exit(Passed);
                if (CopyStr(P.CodeCtl.Value(), 1, 1) = 'H') and not P.IsExpanded() then
                    P.Expand(true);
            until not P.Next();
        exit(Passed + 'not found');
    end;

    // Expand(true) on the row the TestPage is on, then the read of that row and whether it is expanded.
    local procedure ExpandAndReadAgcrSameTreeTemp(var P: TestPage "TP RE AgcrSame Tree Temp"): Text
    begin
        P.Expand(true);
        exit(ReadAgcrSameTreeTemp(P) + '|' + Format(P.IsExpanded()));
    end;

    local procedure ReadAgcrFlatTemp(var P: TestPage "TP RE Agcr Flat Temp"): Text
    begin
        exit(P.CodeCtl.Value() + ':' + Format(P.QtyCtl.Editable()) + '/' + Format(P.DescriptionCtl.Enabled()) + '/' + P.QtyCtl.Value());
    end;

    // First, then Next until the row with code RowCode (a flat list: no Expand); the rows passed.
    local procedure WalkToAgcrFlatTemp(var P: TestPage "TP RE Agcr Flat Temp"; RowCode: Code[10]) Passed: Text
    begin
        if P.First() then
            repeat
                Passed += P.CodeCtl.Value() + ',';
                if P.CodeCtl.Value() = RowCode then
                    exit(Passed);
            until not P.Next();
        exit(Passed + 'not found');
    end;

    local procedure ReadAgcrTreeStored(var P: TestPage "TP RE Agcr Tree Stored"): Text
    begin
        exit(P.CodeCtl.Value() + ':' + Format(P.QtyCtl.Editable()) + '/' + Format(P.DescriptionCtl.Enabled()) + '/' + P.QtyCtl.Value());
    end;

    // First, then Next until the row with code RowCode, calling Expand(true) on each header row that is not expanded; the rows passed.
    local procedure WalkToAgcrTreeStored(var P: TestPage "TP RE Agcr Tree Stored"; RowCode: Code[10]) Passed: Text
    begin
        if P.First() then
            repeat
                Passed += P.CodeCtl.Value() + ',';
                if P.CodeCtl.Value() = RowCode then
                    exit(Passed);
                if (CopyStr(P.CodeCtl.Value(), 1, 1) = 'H') and not P.IsExpanded() then
                    P.Expand(true);
            until not P.Next();
        exit(Passed + 'not found');
    end;

    // Expand(true) on the row the TestPage is on, then the read of that row and whether it is expanded.
    local procedure ExpandAndReadAgcrTreeStored(var P: TestPage "TP RE Agcr Tree Stored"): Text
    begin
        P.Expand(true);
        exit(ReadAgcrTreeStored(P) + '|' + Format(P.IsExpanded()));
    end;

    local procedure ReadAgcrFlatStored(var P: TestPage "TP RE Agcr Flat Stored"): Text
    begin
        exit(P.CodeCtl.Value() + ':' + Format(P.QtyCtl.Editable()) + '/' + Format(P.DescriptionCtl.Enabled()) + '/' + P.QtyCtl.Value());
    end;

    // First, then Next until the row with code RowCode (a flat list: no Expand); the rows passed.
    local procedure WalkToAgcrFlatStored(var P: TestPage "TP RE Agcr Flat Stored"; RowCode: Code[10]) Passed: Text
    begin
        if P.First() then
            repeat
                Passed += P.CodeCtl.Value() + ',';
                if P.CodeCtl.Value() = RowCode then
                    exit(Passed);
            until not P.Next();
        exit(Passed + 'not found');
    end;

    local procedure ReadAgcrCollapsedTemp(var P: TestPage "TP RE Agcr Collapsed Temp"): Text
    begin
        exit(P.CodeCtl.Value() + ':' + Format(P.QtyCtl.Editable()) + '/' + Format(P.DescriptionCtl.Enabled()) + '/' + P.QtyCtl.Value());
    end;

    // First, then Next until the row with code RowCode, calling Expand(true) on each header row that is not expanded; the rows passed.
    local procedure WalkToAgcrCollapsedTemp(var P: TestPage "TP RE Agcr Collapsed Temp"; RowCode: Code[10]) Passed: Text
    begin
        if P.First() then
            repeat
                Passed += P.CodeCtl.Value() + ',';
                if P.CodeCtl.Value() = RowCode then
                    exit(Passed);
                if (CopyStr(P.CodeCtl.Value(), 1, 1) = 'H') and not P.IsExpanded() then
                    P.Expand(true);
            until not P.Next();
        exit(Passed + 'not found');
    end;

    // Expand(true) on the row the TestPage is on, then the read of that row and whether it is expanded.
    local procedure ExpandAndReadAgcrCollapsedTemp(var P: TestPage "TP RE Agcr Collapsed Temp"): Text
    begin
        P.Expand(true);
        exit(ReadAgcrCollapsedTemp(P) + '|' + Format(P.IsExpanded()));
    end;

    // First, Next, Previous, Last, GoToKey and GoToRecord on page 69891.
    [Test]
    procedure AgcrTreeTemp_Moves_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrTreeTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('gotokey5', Format(P.GoToKey(5)) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('gotorecord29', Format(P.GoToRecord(KeyOf(29))) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('gotorecord2', Format(P.GoToRecord(KeyOf(2))) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('gotokey26', Format(P.GoToKey(26)) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('previous2', Format(P.Previous()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('next2', 'Yes|H3:No/No/300');
        Observer.Expect('previous', 'Yes|H2:No/No/200');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('gotokey5', 'No|H1:No/No/100');
        Observer.Expect('gotorecord29', 'No|H1:No/No/100');
        Observer.Expect('gotorecord2', 'No|H1:No/No/100');
        Observer.Expect('gotokey26', 'No|H1:No/No/100');
        Observer.Expect('previous2', 'No|H1:No/No/100');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // First, Next, Previous, Last, GoToKey and GoToRecord on page 69892.
    [Test]
    procedure NoAgcrTreeTemp_Moves_EditableOfLandedRow()
    var
        P: TestPage "TP RE NoAgcr Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadNoAgcrTreeTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('gotokey5', Format(P.GoToKey(5)) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('gotorecord29', Format(P.GoToRecord(KeyOf(29))) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('gotorecord2', Format(P.GoToRecord(KeyOf(2))) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('gotokey26', Format(P.GoToKey(26)) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('previous2', Format(P.Previous()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadNoAgcrTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('next2', 'Yes|H3:No/No/300');
        Observer.Expect('previous', 'Yes|H2:No/No/200');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('gotokey5', 'No|H1:No/No/100');
        Observer.Expect('gotorecord29', 'No|H1:No/No/100');
        Observer.Expect('gotorecord2', 'No|H1:No/No/100');
        Observer.Expect('gotokey26', 'No|H1:No/No/100');
        Observer.Expect('previous2', 'No|H1:No/No/100');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // First, Next, Previous, Last, GoToKey and GoToRecord on page 69893.
    [Test]
    procedure AgcrInverseTreeTemp_Moves_EditableOfLandedRow()
    var
        P: TestPage "TP RE AgcrInv Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrInverseTreeTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('gotokey5', Format(P.GoToKey(5)) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('gotorecord29', Format(P.GoToRecord(KeyOf(29))) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('gotorecord2', Format(P.GoToRecord(KeyOf(2))) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('gotokey26', Format(P.GoToKey(26)) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('previous2', Format(P.Previous()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrInverseTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:Yes/Yes/100');
        Observer.Expect('next', 'Yes|H2:Yes/Yes/200');
        Observer.Expect('next2', 'Yes|H3:Yes/Yes/300');
        Observer.Expect('previous', 'Yes|H2:Yes/Yes/200');
        Observer.Expect('last', 'Yes|H10:Yes/Yes/1000');
        Observer.Expect('first', 'Yes|H1:Yes/Yes/100');
        Observer.Expect('gotokey5', 'No|H1:Yes/Yes/100');
        Observer.Expect('gotorecord29', 'No|H1:Yes/Yes/100');
        Observer.Expect('gotorecord2', 'No|H1:Yes/Yes/100');
        Observer.Expect('gotokey26', 'No|H1:Yes/Yes/100');
        Observer.Expect('previous2', 'No|H1:Yes/Yes/100');
        Observer.Expect('first2', 'Yes|H1:Yes/Yes/100');
        Observer.Verify();
    end;

    // First, Next, Previous, Last, GoToKey and GoToRecord on page 69894.
    [Test]
    procedure AgcrSameTreeTemp_Moves_EditableOfLandedRow()
    var
        P: TestPage "TP RE AgcrSame Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrSameTreeTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('gotokey5', Format(P.GoToKey(5)) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('gotorecord29', Format(P.GoToRecord(KeyOf(29))) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('gotorecord2', Format(P.GoToRecord(KeyOf(2))) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('gotokey26', Format(P.GoToKey(26)) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('previous2', Format(P.Previous()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrSameTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('next2', 'Yes|H3:No/No/300');
        Observer.Expect('previous', 'Yes|H2:No/No/200');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('gotokey5', 'No|H1:No/No/100');
        Observer.Expect('gotorecord29', 'No|H1:No/No/100');
        Observer.Expect('gotorecord2', 'No|H1:No/No/100');
        Observer.Expect('gotokey26', 'No|H1:No/No/100');
        Observer.Expect('previous2', 'No|H1:No/No/100');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // First, Next, Previous, Last, GoToKey and GoToRecord on page 69895.
    [Test]
    procedure AgcrFlatTemp_Moves_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Flat Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrFlatTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('gotokey5', Format(P.GoToKey(5)) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('gotorecord29', Format(P.GoToRecord(KeyOf(29))) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('gotorecord2', Format(P.GoToRecord(KeyOf(2))) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('gotokey26', Format(P.GoToKey(26)) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('previous2', Format(P.Previous()) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrFlatTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('next', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('next2', 'Yes|C1:No/No/102');
        Observer.Expect('previous', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('last', 'Yes|C10:No/No/1002');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('gotokey5', 'Yes|O2:Yes/Yes/201');
        Observer.Expect('gotorecord29', 'Yes|O10:Yes/Yes/1001');
        Observer.Expect('gotorecord2', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('gotokey26', 'Yes|O9:Yes/Yes/901');
        Observer.Expect('previous2', 'Yes|H9:No/No/900');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // First, Next, Previous, Last, GoToKey and GoToRecord on page 69896.
    [Test]
    procedure AgcrTreeStored_Moves_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Tree Stored";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrTreeStored(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('gotokey5', Format(P.GoToKey(5)) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('gotorecord29', Format(P.GoToRecord(KeyOf(29))) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('gotorecord2', Format(P.GoToRecord(KeyOf(2))) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('gotokey26', Format(P.GoToKey(26)) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('previous2', Format(P.Previous()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrTreeStored(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('next2', 'Yes|H3:No/No/300');
        Observer.Expect('previous', 'Yes|H2:No/No/200');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('gotokey5', 'No|H1:No/No/100');
        Observer.Expect('gotorecord29', 'No|H1:No/No/100');
        Observer.Expect('gotorecord2', 'No|H1:No/No/100');
        Observer.Expect('gotokey26', 'No|H1:No/No/100');
        Observer.Expect('previous2', 'No|H1:No/No/100');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // First, Next, Previous, Last, GoToKey and GoToRecord on page 69897.
    [Test]
    procedure AgcrFlatStored_Moves_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Flat Stored";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrFlatStored(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('gotokey5', Format(P.GoToKey(5)) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('gotorecord29', Format(P.GoToRecord(KeyOf(29))) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('gotorecord2', Format(P.GoToRecord(KeyOf(2))) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('gotokey26', Format(P.GoToKey(26)) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('previous2', Format(P.Previous()) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrFlatStored(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('next', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('next2', 'Yes|C1:No/No/102');
        Observer.Expect('previous', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('last', 'Yes|C10:No/No/1002');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('gotokey5', 'Yes|O2:Yes/Yes/201');
        Observer.Expect('gotorecord29', 'Yes|O10:Yes/Yes/1001');
        Observer.Expect('gotorecord2', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('gotokey26', 'Yes|O9:Yes/Yes/901');
        Observer.Expect('previous2', 'Yes|H9:No/No/900');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // First, Next, Previous, Last, GoToKey and GoToRecord on page 69898.
    [Test]
    procedure AgcrCollapsedTemp_Moves_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Collapsed Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrCollapsedTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('gotokey5', Format(P.GoToKey(5)) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('gotorecord29', Format(P.GoToRecord(KeyOf(29))) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('gotorecord2', Format(P.GoToRecord(KeyOf(2))) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('gotokey26', Format(P.GoToKey(26)) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('previous2', Format(P.Previous()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrCollapsedTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('next2', 'Yes|H3:No/No/300');
        Observer.Expect('previous', 'Yes|H2:No/No/200');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('gotokey5', 'No|H1:No/No/100');
        Observer.Expect('gotorecord29', 'No|H1:No/No/100');
        Observer.Expect('gotorecord2', 'No|H1:No/No/100');
        Observer.Expect('gotokey26', 'No|H1:No/No/100');
        Observer.Expect('previous2', 'No|H1:No/No/100');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // The reported walk on page 69891: to O9 (past row 20), to O10, back to H1 (First), Next, to H2, Last and First.
    [Test]
    procedure AgcrTreeTemp_Walk_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrTreeTemp(P));
        Observer.Observe('walkO9', WalkToAgcrTreeTemp(P, 'O9') + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('walkO10', WalkToAgcrTreeTemp(P, 'O10') + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('walkH1', WalkToAgcrTreeTemp(P, 'H1') + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('walkH2', WalkToAgcrTreeTemp(P, 'H2') + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('walkO9', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,|O9:Yes/Yes/901');
        Observer.Expect('walkO10', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,C9,H10,O10,|O10:Yes/Yes/1001');
        Observer.Expect('walkH1', 'H1,|H1:No/No/100');
        Observer.Expect('next', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('walkH2', 'H1,O1,C1,H2,|H2:No/No/200');
        Observer.Expect('last', 'Yes|C10:No/No/1002');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // The reported walk on page 69892: to O9 (past row 20), to O10, back to H1 (First), Next, to H2, Last and First.
    [Test]
    procedure NoAgcrTreeTemp_Walk_EditableOfLandedRow()
    var
        P: TestPage "TP RE NoAgcr Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadNoAgcrTreeTemp(P));
        Observer.Observe('walkO9', WalkToNoAgcrTreeTemp(P, 'O9') + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('walkO10', WalkToNoAgcrTreeTemp(P, 'O10') + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('walkH1', WalkToNoAgcrTreeTemp(P, 'H1') + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('walkH2', WalkToNoAgcrTreeTemp(P, 'H2') + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadNoAgcrTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('walkO9', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,|O9:Yes/Yes/901');
        Observer.Expect('walkO10', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,C9,H10,O10,|O10:Yes/Yes/1001');
        Observer.Expect('walkH1', 'H1,|H1:No/No/100');
        Observer.Expect('next', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('walkH2', 'H1,O1,C1,H2,|H2:No/No/200');
        Observer.Expect('last', 'Yes|C10:No/No/1002');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // The reported walk on page 69893: to O9 (past row 20), to O10, back to H1 (First), Next, to H2, Last and First.
    [Test]
    procedure AgcrInverseTreeTemp_Walk_EditableOfLandedRow()
    var
        P: TestPage "TP RE AgcrInv Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrInverseTreeTemp(P));
        Observer.Observe('walkO9', WalkToAgcrInverseTreeTemp(P, 'O9') + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('walkO10', WalkToAgcrInverseTreeTemp(P, 'O10') + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('walkH1', WalkToAgcrInverseTreeTemp(P, 'H1') + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('walkH2', WalkToAgcrInverseTreeTemp(P, 'H2') + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrInverseTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:Yes/Yes/100');
        Observer.Expect('walkO9', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,|O9:No/No/901');
        Observer.Expect('walkO10', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,C9,H10,O10,|O10:No/No/1001');
        Observer.Expect('walkH1', 'H1,|H1:Yes/Yes/100');
        Observer.Expect('next', 'Yes|O1:No/No/101');
        Observer.Expect('walkH2', 'H1,O1,C1,H2,|H2:Yes/Yes/200');
        Observer.Expect('last', 'Yes|C10:Yes/Yes/1002');
        Observer.Expect('first', 'Yes|H1:Yes/Yes/100');
        Observer.Verify();
    end;

    // The reported walk on page 69894: to O9 (past row 20), to O10, back to H1 (First), Next, to H2, Last and First.
    [Test]
    procedure AgcrSameTreeTemp_Walk_EditableOfLandedRow()
    var
        P: TestPage "TP RE AgcrSame Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrSameTreeTemp(P));
        Observer.Observe('walkO9', WalkToAgcrSameTreeTemp(P, 'O9') + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('walkO10', WalkToAgcrSameTreeTemp(P, 'O10') + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('walkH1', WalkToAgcrSameTreeTemp(P, 'H1') + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('walkH2', WalkToAgcrSameTreeTemp(P, 'H2') + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrSameTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('walkO9', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,|O9:Yes/Yes/901');
        Observer.Expect('walkO10', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,C9,H10,O10,|O10:Yes/Yes/1001');
        Observer.Expect('walkH1', 'H1,|H1:No/No/100');
        Observer.Expect('next', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('walkH2', 'H1,O1,C1,H2,|H2:No/No/200');
        Observer.Expect('last', 'Yes|C10:No/No/1002');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // The reported walk on page 69895: to O9 (past row 20), to O10, back to H1 (First), Next, to H2, Last and First.
    [Test]
    procedure AgcrFlatTemp_Walk_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Flat Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrFlatTemp(P));
        Observer.Observe('walkO9', WalkToAgcrFlatTemp(P, 'O9') + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('walkO10', WalkToAgcrFlatTemp(P, 'O10') + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('walkH1', WalkToAgcrFlatTemp(P, 'H1') + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('walkH2', WalkToAgcrFlatTemp(P, 'H2') + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrFlatTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrFlatTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('walkO9', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,|O9:Yes/Yes/901');
        Observer.Expect('walkO10', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,C9,H10,O10,|O10:Yes/Yes/1001');
        Observer.Expect('walkH1', 'H1,|H1:No/No/100');
        Observer.Expect('next', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('walkH2', 'H1,O1,C1,H2,|H2:No/No/200');
        Observer.Expect('last', 'Yes|C10:No/No/1002');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // The reported walk on page 69896: to O9 (past row 20), to O10, back to H1 (First), Next, to H2, Last and First.
    [Test]
    procedure AgcrTreeStored_Walk_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Tree Stored";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrTreeStored(P));
        Observer.Observe('walkO9', WalkToAgcrTreeStored(P, 'O9') + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('walkO10', WalkToAgcrTreeStored(P, 'O10') + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('walkH1', WalkToAgcrTreeStored(P, 'H1') + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('walkH2', WalkToAgcrTreeStored(P, 'H2') + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrTreeStored(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('walkO9', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,|O9:Yes/Yes/901');
        Observer.Expect('walkO10', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,C9,H10,O10,|O10:Yes/Yes/1001');
        Observer.Expect('walkH1', 'H1,|H1:No/No/100');
        Observer.Expect('next', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('walkH2', 'H1,O1,C1,H2,|H2:No/No/200');
        Observer.Expect('last', 'Yes|C10:No/No/1002');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // The reported walk on page 69897: to O9 (past row 20), to O10, back to H1 (First), Next, to H2, Last and First.
    [Test]
    procedure AgcrFlatStored_Walk_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Flat Stored";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrFlatStored(P));
        Observer.Observe('walkO9', WalkToAgcrFlatStored(P, 'O9') + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('walkO10', WalkToAgcrFlatStored(P, 'O10') + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('walkH1', WalkToAgcrFlatStored(P, 'H1') + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('walkH2', WalkToAgcrFlatStored(P, 'H2') + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrFlatStored(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrFlatStored(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('walkO9', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,|O9:Yes/Yes/901');
        Observer.Expect('walkO10', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,C9,H10,O10,|O10:Yes/Yes/1001');
        Observer.Expect('walkH1', 'H1,|H1:No/No/100');
        Observer.Expect('next', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('walkH2', 'H1,O1,C1,H2,|H2:No/No/200');
        Observer.Expect('last', 'Yes|C10:No/No/1002');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // The reported walk on page 69898: to O9 (past row 20), to O10, back to H1 (First), Next, to H2, Last and First.
    [Test]
    procedure AgcrCollapsedTemp_Walk_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Collapsed Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrCollapsedTemp(P));
        Observer.Observe('walkO9', WalkToAgcrCollapsedTemp(P, 'O9') + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('walkO10', WalkToAgcrCollapsedTemp(P, 'O10') + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('walkH1', WalkToAgcrCollapsedTemp(P, 'H1') + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('walkH2', WalkToAgcrCollapsedTemp(P, 'H2') + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrCollapsedTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100');
        Observer.Expect('walkO9', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,|O9:Yes/Yes/901');
        Observer.Expect('walkO10', 'H1,O1,C1,H2,O2,C2,H3,O3,C3,H4,O4,C4,H5,O5,C5,H6,O6,C6,H7,O7,C7,H8,O8,C8,H9,O9,C9,H10,O10,|O10:Yes/Yes/1001');
        Observer.Expect('walkH1', 'H1,|H1:No/No/100');
        Observer.Expect('next', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('walkH2', 'H1,O1,C1,H2,|H2:No/No/200');
        Observer.Expect('last', 'Yes|C10:No/No/1002');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Verify();
    end;

    // Expand(false) and Expand(true) on the first row, with moves between, on page 69891.
    [Test]
    procedure AgcrTreeTemp_Expand_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrTreeTemp(P) + '|' + Format(P.IsExpanded()));
        P.Expand(false);
        Observer.Observe('collapse', ReadAgcrTreeTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrTreeTemp(P));
        P.Expand(true);
        Observer.Observe('expand', ReadAgcrTreeTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('next3', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('next4', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('next5', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('next6', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('expand2', ExpandAndReadAgcrTreeTemp(P));
        Observer.Observe('next7', Format(P.Next()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100|No');
        Observer.Expect('collapse', 'H1:No/No/100|No');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('expand', 'H1:No/No/100|Yes');
        Observer.Expect('next2', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('next3', 'Yes|C1:No/No/102');
        Observer.Expect('next4', 'Yes|H2:No/No/200');
        Observer.Expect('previous', 'Yes|C1:No/No/102');
        Observer.Expect('next5', 'Yes|H2:No/No/200');
        Observer.Expect('next6', 'Yes|H3:No/No/300');
        Observer.Expect('expand2', 'H3:No/No/300|Yes');
        Observer.Expect('next7', 'Yes|O3:Yes/Yes/301');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Verify();
    end;

    // Expand(false) and Expand(true) on the first row, with moves between, on page 69892.
    [Test]
    procedure NoAgcrTreeTemp_Expand_EditableOfLandedRow()
    var
        P: TestPage "TP RE NoAgcr Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadNoAgcrTreeTemp(P) + '|' + Format(P.IsExpanded()));
        P.Expand(false);
        Observer.Observe('collapse', ReadNoAgcrTreeTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadNoAgcrTreeTemp(P));
        P.Expand(true);
        Observer.Observe('expand', ReadNoAgcrTreeTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('next3', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('next4', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('next5', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('next6', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('expand2', ExpandAndReadNoAgcrTreeTemp(P));
        Observer.Observe('next7', Format(P.Next()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadNoAgcrTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadNoAgcrTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100|No');
        Observer.Expect('collapse', 'H1:No/No/100|No');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('expand', 'H1:No/No/100|Yes');
        Observer.Expect('next2', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('next3', 'Yes|C1:No/No/102');
        Observer.Expect('next4', 'Yes|H2:No/No/200');
        Observer.Expect('previous', 'Yes|C1:No/No/102');
        Observer.Expect('next5', 'Yes|H2:No/No/200');
        Observer.Expect('next6', 'Yes|H3:No/No/300');
        Observer.Expect('expand2', 'H3:No/No/300|Yes');
        Observer.Expect('next7', 'Yes|O3:Yes/Yes/301');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Verify();
    end;

    // Expand(false) and Expand(true) on the first row, with moves between, on page 69893.
    [Test]
    procedure AgcrInverseTreeTemp_Expand_EditableOfLandedRow()
    var
        P: TestPage "TP RE AgcrInv Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrInverseTreeTemp(P) + '|' + Format(P.IsExpanded()));
        P.Expand(false);
        Observer.Observe('collapse', ReadAgcrInverseTreeTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrInverseTreeTemp(P));
        P.Expand(true);
        Observer.Observe('expand', ReadAgcrInverseTreeTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('next3', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('next4', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('next5', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('next6', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('expand2', ExpandAndReadAgcrInverseTreeTemp(P));
        Observer.Observe('next7', Format(P.Next()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrInverseTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrInverseTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:Yes/Yes/100|No');
        Observer.Expect('collapse', 'H1:Yes/Yes/100|No');
        Observer.Expect('next', 'Yes|H2:Yes/Yes/200');
        Observer.Expect('first', 'Yes|H1:Yes/Yes/100');
        Observer.Expect('expand', 'H1:Yes/Yes/100|Yes');
        Observer.Expect('next2', 'Yes|O1:No/No/101');
        Observer.Expect('next3', 'Yes|C1:Yes/Yes/102');
        Observer.Expect('next4', 'Yes|H2:Yes/Yes/200');
        Observer.Expect('previous', 'Yes|C1:Yes/Yes/102');
        Observer.Expect('next5', 'Yes|H2:Yes/Yes/200');
        Observer.Expect('next6', 'Yes|H3:Yes/Yes/300');
        Observer.Expect('expand2', 'H3:Yes/Yes/300|Yes');
        Observer.Expect('next7', 'Yes|O3:No/No/301');
        Observer.Expect('first2', 'Yes|H1:Yes/Yes/100');
        Observer.Expect('last', 'Yes|H10:Yes/Yes/1000');
        Observer.Verify();
    end;

    // Expand(false) and Expand(true) on the first row, with moves between, on page 69894.
    [Test]
    procedure AgcrSameTreeTemp_Expand_EditableOfLandedRow()
    var
        P: TestPage "TP RE AgcrSame Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrSameTreeTemp(P) + '|' + Format(P.IsExpanded()));
        P.Expand(false);
        Observer.Observe('collapse', ReadAgcrSameTreeTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrSameTreeTemp(P));
        P.Expand(true);
        Observer.Observe('expand', ReadAgcrSameTreeTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('next3', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('next4', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('next5', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('next6', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('expand2', ExpandAndReadAgcrSameTreeTemp(P));
        Observer.Observe('next7', Format(P.Next()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrSameTreeTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrSameTreeTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100|No');
        Observer.Expect('collapse', 'H1:No/No/100|No');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('expand', 'H1:No/No/100|Yes');
        Observer.Expect('next2', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('next3', 'Yes|C1:No/No/102');
        Observer.Expect('next4', 'Yes|H2:No/No/200');
        Observer.Expect('previous', 'Yes|C1:No/No/102');
        Observer.Expect('next5', 'Yes|H2:No/No/200');
        Observer.Expect('next6', 'Yes|H3:No/No/300');
        Observer.Expect('expand2', 'H3:No/No/300|Yes');
        Observer.Expect('next7', 'Yes|O3:Yes/Yes/301');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Verify();
    end;

    // Expand(false) and Expand(true) on the first row, with moves between, on page 69896.
    [Test]
    procedure AgcrTreeStored_Expand_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Tree Stored";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrTreeStored(P) + '|' + Format(P.IsExpanded()));
        P.Expand(false);
        Observer.Observe('collapse', ReadAgcrTreeStored(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrTreeStored(P));
        P.Expand(true);
        Observer.Observe('expand', ReadAgcrTreeStored(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('next3', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('next4', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('next5', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('next6', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('expand2', ExpandAndReadAgcrTreeStored(P));
        Observer.Observe('next7', Format(P.Next()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrTreeStored(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrTreeStored(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100|No');
        Observer.Expect('collapse', 'H1:No/No/100|No');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('expand', 'H1:No/No/100|Yes');
        Observer.Expect('next2', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('next3', 'Yes|C1:No/No/102');
        Observer.Expect('next4', 'Yes|H2:No/No/200');
        Observer.Expect('previous', 'Yes|C1:No/No/102');
        Observer.Expect('next5', 'Yes|H2:No/No/200');
        Observer.Expect('next6', 'Yes|H3:No/No/300');
        Observer.Expect('expand2', 'H3:No/No/300|Yes');
        Observer.Expect('next7', 'Yes|O3:Yes/Yes/301');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Verify();
    end;

    // Expand(false) and Expand(true) on the first row, with moves between, on page 69898.
    [Test]
    procedure AgcrCollapsedTemp_Expand_EditableOfLandedRow()
    var
        P: TestPage "TP RE Agcr Collapsed Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', ReadAgcrCollapsedTemp(P) + '|' + Format(P.IsExpanded()));
        P.Expand(false);
        Observer.Observe('collapse', ReadAgcrCollapsedTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('first', Format(P.First()) + '|' + ReadAgcrCollapsedTemp(P));
        P.Expand(true);
        Observer.Observe('expand', ReadAgcrCollapsedTemp(P) + '|' + Format(P.IsExpanded()));
        Observer.Observe('next2', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('next3', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('next4', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('previous', Format(P.Previous()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('next5', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('next6', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('expand2', ExpandAndReadAgcrCollapsedTemp(P));
        Observer.Observe('next7', Format(P.Next()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('first2', Format(P.First()) + '|' + ReadAgcrCollapsedTemp(P));
        Observer.Observe('last', Format(P.Last()) + '|' + ReadAgcrCollapsedTemp(P));
        P.Close();
        Initialize();
        Observer.Expect('open', 'H1:No/No/100|No');
        Observer.Expect('collapse', 'H1:No/No/100|No');
        Observer.Expect('next', 'Yes|H2:No/No/200');
        Observer.Expect('first', 'Yes|H1:No/No/100');
        Observer.Expect('expand', 'H1:No/No/100|Yes');
        Observer.Expect('next2', 'Yes|O1:Yes/Yes/101');
        Observer.Expect('next3', 'Yes|C1:No/No/102');
        Observer.Expect('next4', 'Yes|H2:No/No/200');
        Observer.Expect('previous', 'Yes|C1:No/No/102');
        Observer.Expect('next5', 'Yes|H2:No/No/200');
        Observer.Expect('next6', 'Yes|H3:No/No/300');
        Observer.Expect('expand2', 'H3:No/No/300|Yes');
        Observer.Expect('next7', 'Yes|O3:Yes/Yes/301');
        Observer.Expect('first2', 'Yes|H1:No/No/100');
        Observer.Expect('last', 'Yes|H10:No/No/1000');
        Observer.Verify();
    end;

    // The page triggers on page 69891: the open, Expand(true) on H1 and Next; then, after the walk to O10, the walk back to H1 (First),
    // Next, the walk to H2, Last and First. Each cell is the move's return value, the code of the row landed on and the triggers.
    [Test]
    procedure AgcrTreeTemp_WalkLog_TriggersOfLandedRow()
    var
        P: TestPage "TP RE Agcr Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Expand(true);
        Observer.Observe('expand log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('next log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        WalkToAgcrTreeTemp(P, 'O10');
        TriggerLog.Take();
        Observer.Observe('walkH1 log', WalkToAgcrTreeTemp(P, 'H1') + '|' + TriggerLog.Take());
        Observer.Observe('next after walk log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('walkH2 log', WalkToAgcrTreeTemp(P, 'H2') + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('expand log', 'H1|');
        Observer.Expect('next log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH1 log', 'H1,|RH1;RH1;CH1;');
        Observer.Expect('next after walk log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH2 log', 'H1,O1,C1,H2,|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // The page triggers on page 69892: the open, Expand(true) on H1 and Next; then, after the walk to O10, the walk back to H1 (First),
    // Next, the walk to H2, Last and First. Each cell is the move's return value, the code of the row landed on and the triggers.
    [Test]
    procedure NoAgcrTreeTemp_WalkLog_TriggersOfLandedRow()
    var
        P: TestPage "TP RE NoAgcr Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Expand(true);
        Observer.Observe('expand log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('next log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        WalkToNoAgcrTreeTemp(P, 'O10');
        TriggerLog.Take();
        Observer.Observe('walkH1 log', WalkToNoAgcrTreeTemp(P, 'H1') + '|' + TriggerLog.Take());
        Observer.Observe('next after walk log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('walkH2 log', WalkToNoAgcrTreeTemp(P, 'H2') + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('expand log', 'H1|');
        Observer.Expect('next log', 'Yes|O1|');
        Observer.Expect('walkH1 log', 'H1,|');
        Observer.Expect('next after walk log', 'Yes|O1|');
        Observer.Expect('walkH2 log', 'H1,O1,C1,H2,|');
        Observer.Expect('last log', 'Yes|C10|');
        Observer.Expect('first log', 'Yes|H1|');
        Observer.Verify();
    end;

    // The page triggers on page 69893: the open, Expand(true) on H1 and Next; then, after the walk to O10, the walk back to H1 (First),
    // Next, the walk to H2, Last and First. Each cell is the move's return value, the code of the row landed on and the triggers.
    [Test]
    procedure AgcrInverseTreeTemp_WalkLog_TriggersOfLandedRow()
    var
        P: TestPage "TP RE AgcrInv Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Expand(true);
        Observer.Observe('expand log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('next log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        WalkToAgcrInverseTreeTemp(P, 'O10');
        TriggerLog.Take();
        Observer.Observe('walkH1 log', WalkToAgcrInverseTreeTemp(P, 'H1') + '|' + TriggerLog.Take());
        Observer.Observe('next after walk log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('walkH2 log', WalkToAgcrInverseTreeTemp(P, 'H2') + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('expand log', 'H1|');
        Observer.Expect('next log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH1 log', 'H1,|RH1;RH1;CH1;');
        Observer.Expect('next after walk log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH2 log', 'H1,O1,C1,H2,|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // The page triggers on page 69894: the open, Expand(true) on H1 and Next; then, after the walk to O10, the walk back to H1 (First),
    // Next, the walk to H2, Last and First. Each cell is the move's return value, the code of the row landed on and the triggers.
    [Test]
    procedure AgcrSameTreeTemp_WalkLog_TriggersOfLandedRow()
    var
        P: TestPage "TP RE AgcrSame Tree Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Expand(true);
        Observer.Observe('expand log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('next log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        WalkToAgcrSameTreeTemp(P, 'O10');
        TriggerLog.Take();
        Observer.Observe('walkH1 log', WalkToAgcrSameTreeTemp(P, 'H1') + '|' + TriggerLog.Take());
        Observer.Observe('next after walk log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('walkH2 log', WalkToAgcrSameTreeTemp(P, 'H2') + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('expand log', 'H1|');
        Observer.Expect('next log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH1 log', 'H1,|RH1;RH1;CH1;');
        Observer.Expect('next after walk log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH2 log', 'H1,O1,C1,H2,|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // The page triggers on page 69895: the open, Next; then, after the walk to O10, the walk back to H1 (First),
    // Next, the walk to H2, Last and First. Each cell is the move's return value, the code of the row landed on and the triggers.
    [Test]
    procedure AgcrFlatTemp_WalkLog_TriggersOfLandedRow()
    var
        P: TestPage "TP RE Agcr Flat Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('next log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        WalkToAgcrFlatTemp(P, 'O10');
        TriggerLog.Take();
        Observer.Observe('walkH1 log', WalkToAgcrFlatTemp(P, 'H1') + '|' + TriggerLog.Take());
        Observer.Observe('next after walk log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('walkH2 log', WalkToAgcrFlatTemp(P, 'H2') + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('next log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH1 log', 'H1,|RH1;RH1;CH1;');
        Observer.Expect('next after walk log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH2 log', 'H1,O1,C1,H2,|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // The page triggers on page 69896: the open, Expand(true) on H1 and Next; then, after the walk to O10, the walk back to H1 (First),
    // Next, the walk to H2, Last and First. Each cell is the move's return value, the code of the row landed on and the triggers.
    [Test]
    procedure AgcrTreeStored_WalkLog_TriggersOfLandedRow()
    var
        P: TestPage "TP RE Agcr Tree Stored";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Expand(true);
        Observer.Observe('expand log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('next log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        WalkToAgcrTreeStored(P, 'O10');
        TriggerLog.Take();
        Observer.Observe('walkH1 log', WalkToAgcrTreeStored(P, 'H1') + '|' + TriggerLog.Take());
        Observer.Observe('next after walk log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('walkH2 log', WalkToAgcrTreeStored(P, 'H2') + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('expand log', 'H1|');
        Observer.Expect('next log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH1 log', 'H1,|RH1;RH1;CH1;');
        Observer.Expect('next after walk log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH2 log', 'H1,O1,C1,H2,|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // The page triggers on page 69897: the open, Next; then, after the walk to O10, the walk back to H1 (First),
    // Next, the walk to H2, Last and First. Each cell is the move's return value, the code of the row landed on and the triggers.
    [Test]
    procedure AgcrFlatStored_WalkLog_TriggersOfLandedRow()
    var
        P: TestPage "TP RE Agcr Flat Stored";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('next log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        WalkToAgcrFlatStored(P, 'O10');
        TriggerLog.Take();
        Observer.Observe('walkH1 log', WalkToAgcrFlatStored(P, 'H1') + '|' + TriggerLog.Take());
        Observer.Observe('next after walk log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('walkH2 log', WalkToAgcrFlatStored(P, 'H2') + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('next log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH1 log', 'H1,|RH1;RH1;CH1;');
        Observer.Expect('next after walk log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH2 log', 'H1,O1,C1,H2,|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // The page triggers on page 69898: the open, Expand(true) on H1 and Next; then, after the walk to O10, the walk back to H1 (First),
    // Next, the walk to H2, Last and First. Each cell is the move's return value, the code of the row landed on and the triggers.
    [Test]
    procedure AgcrCollapsedTemp_WalkLog_TriggersOfLandedRow()
    var
        P: TestPage "TP RE Agcr Collapsed Temp";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Expand(true);
        Observer.Observe('expand log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('next log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        WalkToAgcrCollapsedTemp(P, 'O10');
        TriggerLog.Take();
        Observer.Observe('walkH1 log', WalkToAgcrCollapsedTemp(P, 'H1') + '|' + TriggerLog.Take());
        Observer.Observe('next after walk log', Format(P.Next()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('walkH2 log', WalkToAgcrCollapsedTemp(P, 'H2') + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('expand log', 'H1|');
        Observer.Expect('next log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH1 log', 'H1,|RH1;RH1;CH1;');
        Observer.Expect('next after walk log', 'Yes|O1|RO1;RO1;CO1;');
        Observer.Expect('walkH2 log', 'H1,O1,C1,H2,|RH1;RH1;CH1;RO1;RO1;CO1;RC1;RC1;CC1;RH2;RH2;CH2;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of page 69871, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenByTest_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open By Test";
        Row: Record "TP RE Agcr Row";
    begin
        TriggerLog.Reset();
        Initialize();
        Row.FillProbeGroups(10);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of page 69872, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenList_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open List";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of page 69873, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenAside_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open Aside";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of page 69874, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenNoAgcrFlat_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open NoAgcr Flat";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('last log', 'Yes|C10|');
        Observer.Expect('first log', 'Yes|H1|');
        Observer.Verify();
    end;

    // OpenEdit of page 69875, then Last and First, with the page triggers each runs.
    [Test]
    procedure Open60Rows_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open 60 Rows";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('last log', 'Yes|C20|RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RC20;CC20;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of page 69876, then Last and First, with the page triggers each runs.
    [Test]
    procedure Open102Rows_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open 102 Rows";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RH1;RH1;CH1;');
        Observer.Expect('last log', 'Yes|C34|RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;RH21;RO21;RC21;RH22;RO22;RC22;RH23;RO23;RC23;RH24;RO24;RC24;RH25;RO25;RC25;RH26;RO26;RC26;RH27;RO27;RC27;RH28;RO28;RC28;RH29;RO29;RC29;RH30;RO30;RC30;RH31;RO31;RC31;RH32;RO32;RC32;RH33;RO33;RC33;RH34;RO34;RC34;RC34;CC34;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of page 69877, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenByTestTree_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open By Test Tree";
        Row: Record "TP RE Agcr Row";
    begin
        TriggerLog.Reset();
        Initialize();
        Row.FillProbeGroups(10);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('last log', 'Yes|H10|RH10;RH10;CH10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenEdit of page 69878, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenBare_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open Bare";
        Row: Record "TP RE Agcr Row";
    begin
        TriggerLog.Reset();
        Initialize();
        Row.FillProbeGroups(10);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('last log', 'Yes|C10|');
        Observer.Expect('first log', 'Yes|H1|');
        Observer.Verify();
    end;

    // OpenEdit of page 69879, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenBareInsert_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open Bare Insert";
        Row: Record "TP RE Agcr Row";
    begin
        TriggerLog.Reset();
        Initialize();
        Row.FillProbeGroups(10);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('last log', 'Yes|C10|');
        Observer.Expect('first log', 'Yes|H1|');
        Observer.Verify();
    end;

    // OpenEdit of page 69887, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenBarePlain_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open Bare Plain";
        Row: Record "TP RE Agcr Row";
    begin
        TriggerLog.Reset();
        Initialize();
        Row.FillProbeGroups(10);
        TriggerLog.Take();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;');
        Observer.Expect('last log', 'Yes|C10|RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('first log', 'Yes|H1|');
        Observer.Verify();
    end;

    // OpenView of page 69888, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenBareList_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open Bare List";
        Row: Record "TP RE Agcr Row";
    begin
        TriggerLog.Reset();
        Initialize();
        Row.FillProbeGroups(10);
        TriggerLog.Take();
        P.OpenView();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;');
        Observer.Expect('last log', 'Yes|C10|RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;');
        Observer.Expect('first log', 'Yes|H1|');
        Observer.Verify();
    end;

    // OpenEdit of page 69869, then Last and First, with the page triggers each runs.
    [Test]
    procedure OpenTree60Rows_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Open Tree 60 Rows";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RH1;CH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH11;RO11;RC11;RH12;RO12;RC12;RH13;RO13;RC13;RH14;RO14;RC14;RH15;RO15;RC15;RH16;RO16;RC16;RH17;RO17;RC17;RH18;RO18;RC18;RH19;RO19;RC19;RH20;RO20;RC20;');
        Observer.Expect('last log', 'Yes|H20|RH20;RH20;CH20;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;

    // OpenView of page 69897, then Last and First, with the page triggers each runs.
    [Test]
    procedure AgcrFlatStoredView_OpenLog_ReadsOfTheOpen()
    var
        P: TestPage "TP RE Agcr Flat Stored";
    begin
        TriggerLog.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open log', P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('last log', Format(P.Last()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        Observer.Observe('first log', Format(P.First()) + '|' + P.CodeCtl.Value() + '|' + TriggerLog.Take());
        P.Close();
        Initialize();
        Observer.Expect('open log', 'H1|RH1;RO1;RC1;RH2;RO2;RC2;RH3;RO3;RC3;RH4;RO4;RC4;RH5;RO5;RC5;RH6;RO6;RC6;RH7;RO7;RH1;RO7;RC7;RH8;RO8;RC8;RH9;RO9;RC9;RH10;RO10;RC10;RH1;RH1;CH1;');
        Observer.Expect('last log', 'Yes|C10|RC10;RC10;CC10;');
        Observer.Expect('first log', 'Yes|H1|RH1;RH1;CH1;');
        Observer.Verify();
    end;
}
