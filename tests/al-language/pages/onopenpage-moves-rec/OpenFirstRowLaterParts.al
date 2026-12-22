// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 67427 - 67429, codeunit 67430 (log), pages 67431 - 67449, 67386 - 67396 and
//   68642 - 68648 (with page extensions 67440, 67441, 67443 - 67445 and 67447), test codeunit 67397 (writer OFX)
// local object: the pages' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord, later parts' OnOpenPage and page
//   extensions' OnOpenPage are under test; the log must be a SingleInstance codeunit of its own
// Probe: al-runner issue 10481 (PR 10506, review round 5): what a later part of the host and the state of Rec on the first row do to
//   the Which of the first OnFindRecord. Variations of OpenFirstRowCopyAndMoves.al HostTwoParts_OpenView_PlainSecondPart.
// Facts: OnFindRecord logs F:<Which>=<found>, followed by @<flag> when the log's flag is set, and returns Rec.Find(Which);
//   OnNextRecord logs N:<steps>=<moved> and returns Rec.Next(Steps); OnAfterGetRecord logs R:<No.>. Every cell opens and closes its
//   page once first, then clears the log (and the flag) and opens it again with OpenView. A cell observes 'open' (the log of the
//   open), 'current' (the row the page or its first part shows), 'flag' (the flag after the open) and, where a later part writes to
//   the database, 'rows' (the rows of that table after the open; the rows the first open wrote are deleted before the second).
//   The hosts are Card pages over a temporary table (one row H) with the part `Lines` and a later part `LinesB`, both unlinked.
//   `Lines` is the temporary part (67431; OnOpenPage inserts R1, R2, R3 and calls Rec.FindFirst()) or the part over the normal table
//   (67432; the test inserts R1, R2, R3, OnOpenPage calls Rec.FindFirst()). `LinesB` is a temporary ListPart whose OnOpenPage inserts
//   B1 into its own Rec: plain (67433); also inserting R4 into the normal table of `Lines` (67434); also inserting a row into another
//   normal table (67435); also calling CurrPage.Update(false) (67436); a CardPart (67437); a ListPart over another normal table with no
//   trigger (67438); plain with two page extensions (67439; 67440, 67441) or three (67442; 67443 - 67445) whose OnOpenPage writes
//   flag letters a, b, c; plain with one page extension (67446; 67447) that adds a control and writes flag letter c.
//   The List over the normal table (67448; the test inserts R1, R2, R3 and two rows of the other table for R1) moves Rec in
//   OnOpenPage by Rec.FindFirst() and then, by the mode: nothing (FirstRow), Rec.CalcFields(Lines) on the FlowField that counts the
//   other table's rows of the row, 2 for R1 (CalcFields), Rec.Lines := 7 (SetFlowField), Rec."Date Filter" := 2030-01-01 on a
//   FlowFilter field (SetFlowFilter), Rec.SystemId := CreateGuid() (SetSystemId). 67449 is a List over a normal table with a Blob
//   field (R1 holds a text in it), its OnOpenPage calls Rec.FindFirst().
//   Review round 1: the later parts that ran next to the temporary first part only (Update, CardPart, a part over a normal table, two
//   and three extensions, an extension that adds a control) also next to the first part over the normal table (68642 - 68647); the
//   five modes also on a List over a temporary table (68648), whose OnOpenPage inserts R1, R2, R3 into Rec first.
// Result (27.5, 28.5, 29.0 alike): in every cell the first OnFindRecord of the open gets '=>', reads R1, R2, R3 and back up to R1
//   (F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;), and the page or its first part shows R1. The same with either kind of
//   first part next to every later part: plain, inserting into another normal table (rows: 1), calling CurrPage.Update(false) (the
//   first part's log does not change), a CardPart, and a ListPart over another normal table. The page extensions of the later part
//   run their OnOpenPage before the first part's first find: F:=>=Yes@ab with two, @abc with three, @c with the one that adds a
//   control, and the flag holds the same letters after the open. When the later part inserts R4 into the first part's normal table,
//   R4 is there before the first find: F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=1;R:R4;N:1=0;R:R1;N:-1=0; (rows: R1;R2;R3;R4;).
//   The Lists over the normal and over the temporary table read the same in all five modes (nothing, CalcFields, an assigned
//   FlowField, an assigned FlowFilter, an assigned SystemId), and so does the List with a Blob field.
// BC versions: 27, 28, 29

table 67427 "LT OFX Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Lines; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFX Other" where("Row No." = field("No.")));
        }
        field(4; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 67428 "LT OFX Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Row No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
    }
    keys
    {
        key(PK; "Row No.", "Line No.") { Clustered = true; }
    }
}

table 67429 "LT OFX Blob Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Data; Blob) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 67430 "LT OFX Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Flag: Text;
        Mode: Option FirstRow,CalcFields,SetFlowField,SetFlowFilter,SetSystemId;

    procedure SetMode(NewMode: Option FirstRow,CalcFields,SetFlowField,SetFlowFilter,SetSystemId)
    begin
        Mode := NewMode;
    end;

    procedure Clear()
    begin
        Entries := '';
        Flag := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure AddFlag(Letter: Text)
    begin
        Flag += Letter;
    end;

    procedure GetFlag(): Text
    begin
        exit(Flag);
    end;

    procedure Fill(var Row: Record "LT OFX Row")
    begin
        InsertRows(Row);
        Row.FindFirst();
    end;

    procedure InsertRows(var Row: Record "LT OFX Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    procedure Insert(var Row: Record "LT OFX Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure InsertOther(RowNo: Code[10]; LineNo: Integer)
    var
        Other: Record "LT OFX Other";
    begin
        Other.Init();
        Other."Row No." := RowNo;
        Other."Line No." := LineNo;
        Other.Insert();
    end;

    // The List over a temporary table: its own rows, then as Position.
    procedure FillPositioned(var Row: Record "LT OFX Row")
    begin
        InsertRows(Row);
        Position(Row);
    end;

    // The List over the normal table: Rec on R1, then the mode's change.
    procedure Position(var Row: Record "LT OFX Row")
    begin
        Row.FindFirst();
        case Mode of
            Mode::CalcFields:
                Row.CalcFields(Lines);
            Mode::SetFlowField:
                Row.Lines := 7;
            Mode::SetFlowFilter:
                Row."Date Filter" := DMY2Date(1, 1, 2030);
            Mode::SetSystemId:
                Row.SystemId := CreateGuid();
        end;
    end;

    procedure Find(var Row: Record "LT OFX Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        LogFind(Which, Found);
    end;

    procedure Next(var Row: Record "LT OFX Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;

    procedure FindBlob(var Row: Record "LT OFX Blob Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        LogFind(Which, Found);
    end;

    procedure NextBlob(var Row: Record "LT OFX Blob Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;

    local procedure LogFind(Which: Text; Found: Boolean)
    begin
        if Flag = '' then
            Add('F:' + Which + '=' + Format(Found))
        else
            Add('F:' + Which + '=' + Format(Found) + '@' + Flag);
    end;
}

// The first part over a temporary table (as "LT OFC Part" in mode FirstRow).
page 67431 "LT OFX Part"
{
    PageType = ListPart;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The first part over the normal table: the test inserts the rows.
page 67432 "LT OFX Real Part"
{
    PageType = ListPart;
    SourceTable = "LT OFX Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The plain later part.
page 67433 "LT OFX Later"
{
    PageType = ListPart;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
    end;
}

// The later part that also inserts R4 into the first part's normal table.
page 67434 "LT OFX Later Insert Own"
{
    PageType = ListPart;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Own: Record "LT OFX Row";
        Log: Codeunit "LT OFX Log";
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
        Log.Insert(Own, 'R4', 'delta');
    end;
}

// The later part that also inserts a row into another normal table.
page 67435 "LT OFX Later Insert Other"
{
    PageType = ListPart;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
        Log.InsertOther('B1', 10);
    end;
}

// The later part that also calls CurrPage.Update(false).
page 67436 "LT OFX Later Update"
{
    PageType = ListPart;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
        CurrPage.Update(false);
    end;
}

// A later CardPart.
page 67437 "LT OFX Later Card"
{
    PageType = CardPart;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
    end;
}

// A later ListPart over another normal table, with no trigger.
page 67438 "LT OFX Later Real"
{
    PageType = ListPart;
    SourceTable = "LT OFX Other";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNoCtl; Rec."Row No.") { ApplicationArea = All; }
                field(LineNoCtl; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }
}

// The plain later part with two page extensions.
page 67439 "LT OFX Later Two Ext"
{
    PageType = ListPart;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
    end;
}

pageextension 67440 "LT OFX Two Ext A" extends "LT OFX Later Two Ext"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.AddFlag('a');
    end;
}

pageextension 67441 "LT OFX Two Ext B" extends "LT OFX Later Two Ext"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.AddFlag('b');
    end;
}

// The plain later part with three page extensions.
page 67442 "LT OFX Later Three Ext"
{
    PageType = ListPart;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
    end;
}

pageextension 67443 "LT OFX Three Ext A" extends "LT OFX Later Three Ext"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.AddFlag('a');
    end;
}

pageextension 67444 "LT OFX Three Ext B" extends "LT OFX Later Three Ext"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.AddFlag('b');
    end;
}

pageextension 67445 "LT OFX Three Ext C" extends "LT OFX Later Three Ext"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.AddFlag('c');
    end;
}

// The plain later part with one page extension that adds a control.
page 67446 "LT OFX Later Ctl Ext"
{
    PageType = ListPart;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
    end;
}

pageextension 67447 "LT OFX Ctl Ext" extends "LT OFX Later Ctl Ext"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtNameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.AddFlag('c');
    end;
}

// The List over the normal table: the test inserts the rows; OnOpenPage moves Rec to R1, then the mode's change.
page 67448 "LT OFX Real List"
{
    PageType = List;
    SourceTable = "LT OFX Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A List over a normal table with a Blob field.
page 67449 "LT OFX Blob List"
{
    PageType = List;
    SourceTable = "LT OFX Blob Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.FindBlob(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.NextBlob(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The List over a temporary table: OnOpenPage inserts R1, R2, R3 into Rec, moves Rec to R1, then the mode's change.
page 68648 "LT OFX List"
{
    PageType = List;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The plain later part (control).
page 67386 "LT OFX Host"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The first part over the normal table, the plain later part (control).
page 67387 "LT OFX Host Real"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Real Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The later part inserts R4 into the first part's normal table.
page 67388 "LT OFX Host Real Insert Own"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Real Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Insert Own") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The later part inserts into another normal table.
page 67389 "LT OFX Host Insert Other"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Insert Other") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The first part over the normal table; the later part inserts into another normal table.
page 67390 "LT OFX Host Real Insert Other"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Real Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Insert Other") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The later part calls CurrPage.Update(false).
page 67391 "LT OFX Host Update"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Update") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A later CardPart.
page 67392 "LT OFX Host Card Part"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Card") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A later part over another normal table.
page 67393 "LT OFX Host Real Later"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Real") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A later part with two page extensions.
page 67394 "LT OFX Host Two Ext"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Two Ext") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A later part with three page extensions.
page 67395 "LT OFX Host Three Ext"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Three Ext") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A later part with a page extension that adds a control.
page 67396 "LT OFX Host Ctl Ext"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Ctl Ext") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The first part over the normal table; the later part calls CurrPage.Update(false).
page 68642 "LT OFX Host Real Update"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Real Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Update") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The first part over the normal table; a later CardPart.
page 68643 "LT OFX Host Real Card Part"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Real Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Card") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The first part over the normal table; a later part over another normal table.
page 68644 "LT OFX Host Real Real Later"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Real Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Real") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The first part over the normal table; a later part with two page extensions.
page 68645 "LT OFX Host Real Two Ext"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Real Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Two Ext") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The first part over the normal table; a later part with three page extensions.
page 68646 "LT OFX Host Real Three Ext"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Real Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Three Ext") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The first part over the normal table; a later part with a page extension that adds a control.
page 68647 "LT OFX Host Real Ctl Ext"
{
    PageType = Card;
    SourceTable = "LT OFX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFX Real Part") { ApplicationArea = All; }
            part(LinesB; "LT OFX Later Ctl Ext") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

codeunit 67397 "LT OFX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFX Log";
        Mode: Option FirstRow,CalcFields,SetFlowField,SetFlowFilter,SetSystemId;

    // The rows of the temporary pages are their own (each fills them in OnOpenPage); the normal tables' are deleted.
    local procedure Initialize()
    var
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
        BlobRow: Record "LT OFX Blob Row";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        BlobRow.DeleteAll();
        Log.Clear();
        Log.SetMode(Mode::FirstRow);
        Clear(Observer);
    end;

    local procedure RowNos(var Row: Record "LT OFX Row") Nos: Text
    begin
        Row.Reset();
        if Row.FindSet() then
            repeat
                Nos += Row."No." + ';';
            until Row.Next() = 0;
    end;

    local procedure InsertBlobRows()
    var
        BlobRow: Record "LT OFX Blob Row";
        OutS: OutStream;
    begin
        BlobRow.Init();
        BlobRow."No." := 'R1';
        BlobRow.Name := 'alpha';
        BlobRow.Data.CreateOutStream(OutS);
        OutS.WriteText('blob of R1');
        BlobRow.Insert();
        BlobRow.Init();
        BlobRow."No." := 'R2';
        BlobRow.Name := 'bravo';
        BlobRow.Insert();
        BlobRow.Init();
        BlobRow."No." := 'R3';
        BlobRow.Name := 'charlie';
        BlobRow.Insert();
    end;

    // Later parts of the host.
    [Test]
    procedure HostTwoParts_OpenView_PlainLaterPart()
    var
        H: TestPage "LT OFX Host";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Verify();
    end;

    [Test]
    procedure RealPartHostTwoParts_OpenView_PlainLaterPart()
    var
        H: TestPage "LT OFX Host Real";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Verify();
    end;

    [Test]
    procedure RealPartHostTwoParts_OpenView_LaterPartInsertsIntoFirstPartTable()
    var
        H: TestPage "LT OFX Host Real Insert Own";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Row.SetFilter("No.", '>R3');
        Row.DeleteAll();
        Row.Reset();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        Observer.Observe('rows', RowNos(Row));
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=1;R:R4;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Expect('rows', 'R1;R2;R3;R4;');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_LaterPartInsertsIntoOtherTable()
    var
        H: TestPage "LT OFX Host Insert Other";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Other.DeleteAll();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        Observer.Observe('rows', Format(Other.Count()));
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure RealPartHostTwoParts_OpenView_LaterPartInsertsIntoOtherTable()
    var
        H: TestPage "LT OFX Host Real Insert Other";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Other.DeleteAll();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        Observer.Observe('rows', Format(Other.Count()));
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_LaterPartUpdates()
    var
        H: TestPage "LT OFX Host Update";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_LaterCardPart()
    var
        H: TestPage "LT OFX Host Card Part";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_LaterPartOverNormalTable()
    var
        H: TestPage "LT OFX Host Real Later";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_LaterPartTwoExtensions()
    var
        H: TestPage "LT OFX Host Two Ext";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes@ab;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', 'ab');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_LaterPartThreeExtensions()
    var
        H: TestPage "LT OFX Host Three Ext";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes@abc;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', 'abc');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_LaterPartExtensionAddsControl()
    var
        H: TestPage "LT OFX Host Ctl Ext";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes@c;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', 'c');
        Observer.Verify();
    end;

    // The state of Rec on the first row of the List over the normal table.
    [Test]
    procedure RealList_OpenView_FirstRow()
    var
        P: TestPage "LT OFX Real List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::FirstRow);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FirstRowCalcFields()
    var
        P: TestPage "LT OFX Real List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::CalcFields);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FirstRowAssignedFlowField()
    var
        P: TestPage "LT OFX Real List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::SetFlowField);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FirstRowAssignedFlowFilter()
    var
        P: TestPage "LT OFX Real List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::SetFlowFilter);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FirstRowAssignedSystemId()
    var
        P: TestPage "LT OFX Real List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::SetSystemId);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure BlobList_OpenView_FirstRow()
    var
        P: TestPage "LT OFX Blob List";
    begin
        Initialize();
        InsertBlobRows();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // Review round 1 (LOW 1, LOW 2): the later parts next to the first part over the normal table; the modes on the temporary List.
    [Test]
    procedure RealPartHostTwoParts_OpenView_LaterPartUpdates()
    var
        H: TestPage "LT OFX Host Real Update";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Verify();
    end;

    [Test]
    procedure RealPartHostTwoParts_OpenView_LaterCardPart()
    var
        H: TestPage "LT OFX Host Real Card Part";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Verify();
    end;

    [Test]
    procedure RealPartHostTwoParts_OpenView_LaterPartOverNormalTable()
    var
        H: TestPage "LT OFX Host Real Real Later";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Verify();
    end;

    [Test]
    procedure RealPartHostTwoParts_OpenView_LaterPartTwoExtensions()
    var
        H: TestPage "LT OFX Host Real Two Ext";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes@ab;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', 'ab');
        Observer.Verify();
    end;

    [Test]
    procedure RealPartHostTwoParts_OpenView_LaterPartThreeExtensions()
    var
        H: TestPage "LT OFX Host Real Three Ext";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes@abc;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', 'abc');
        Observer.Verify();
    end;

    [Test]
    procedure RealPartHostTwoParts_OpenView_LaterPartExtensionAddsControl()
    var
        H: TestPage "LT OFX Host Real Ctl Ext";
        Row: Record "LT OFX Row";
        Other: Record "LT OFX Other";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes@c;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FirstRow()
    var
        P: TestPage "LT OFX List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::FirstRow);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FirstRowCalcFields()
    var
        P: TestPage "LT OFX List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::CalcFields);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FirstRowAssignedFlowField()
    var
        P: TestPage "LT OFX List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::SetFlowField);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FirstRowAssignedFlowFilter()
    var
        P: TestPage "LT OFX List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::SetFlowFilter);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FirstRowAssignedSystemId()
    var
        P: TestPage "LT OFX List";
        Row: Record "LT OFX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.InsertOther('R1', 10);
        Log.InsertOther('R1', 20);
        Log.SetMode(Mode::SetSystemId);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;
}
