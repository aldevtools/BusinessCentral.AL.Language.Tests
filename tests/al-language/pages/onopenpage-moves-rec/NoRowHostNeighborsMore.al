// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects table 68581, codeunit 68582 (log), pages 68583 - 68594 and 68623 - 68640, test
//   codeunit 68641 (writer NRX); from OpenFirstRowWhich.al the page 68779 "LT OFR Host No Row" with its part 68773 "LT OFR Part", the
//   log codeunit 68771 and table 68770 (a change to them changes the cells of (5))
// local object: the parts' own OnOpenPage, OnFindRecord, OnNextRecord, OnAfterGetRecord, OnAfterGetCurrRecord and OnNewRecord are under
//   test; the log must be a SingleInstance codeunit of its own
// Probe: al-runner issue 10682 (PR 10724): more neighbors of NoRowHostNeighbors.al and OpenFirstRowWhich.al
//   HostNoRow_OpenView_PartFirstRow, an unlinked part on a host that shows no row, opened with OpenView.
// Facts: the pages are those of NoRowHostNeighbors.al with own ids. The self-filled part (68583) is a ListPart over a temporary table
//   whose OnOpenPage inserts R1 alpha, R2 bravo, R3 charlie and calls Rec.FindFirst(); OnFindRecord logs F:<Which>=<found> and returns
//   Rec.Find(Which); OnNextRecord logs N:<steps>=<moved> and returns Rec.Next(Steps); OnAfterGetRecord logs R:<No.>. The stored part
//   (68584) is a ListPart over the normal table with no OnOpenPage, the same three triggers and an OnNewRecord that logs W. 68591 is
//   the self-filled part with an OnAfterGetCurrRecord that logs C:<No.>. Each host is over a temporary table and has its part unlinked;
//   a host "with a row" inserts H in its OnOpenPage, a host "with no row" inserts nothing.
//   (1) A first open: each cell opens its own copy of a host and of its part (68623 - 68640) that no other test opens, so the open
//   it observes is the first one of both pages in the session: the self-filled part on Document, ListPlus and Card hosts with no row
//   and a Card host with no row and an empty OnOpenPage; the stored part with R1, R2, R3 and with no rows on a Card host with no row;
//   controls on Document, ListPlus and Card hosts with a row. (2) The self-filled part on a Document and a ListPlus host with no row
//   whose only trigger is an empty OnOpenPage; control: the Card one. (3) The stored part with one row (R1) and with sixty rows (R01 -
//   R60) on a Card host with no row and on one with a row. (4) After the open on the Card host with no row and on the Document host
//   with a row: First and then Filter.SetFilter("No.", 'R2..R3'); Filter.SetFilter(Name, 'bravo|charlie') (a field outside the key);
//   Filter.SetFilter("No.", 'R2..R3') in the part with OnAfterGetCurrRecord; control: Filter.SetFilter("No.", 'R2..R3').
//   (5) The cell OpenFirstRowWhich.al HostNoRow_OpenView_PartFirstRow (host 68779 with no row, part 68773, log mode FirstRow), then
//   as the first call after the second open: the part's Filter.SetFilter("No.", 'R2..R3'), Filter.SetFilter("No.", 'R2'),
//   Filter.SetCurrentKey("No."), Filter.Ascending(false), or the host's Filter.SetFilter("No.", 'H'), each followed by the part's
//   First; and the part's First alone. Observed: 'call' (ok or its error), 'call_log', 'after', and 'first', 'first_log',
//   'first_current' for the First.
//   Every cell but those of (1) opens and closes its host once first, so the open it observes is not the first one of the page.
//   A cell observes 'open' (the log of the open), 'current' (the part's No. after the open) and, in (4), 'first' and 'first_log'
//   (First's answer and log), 'call' (ok, or the error of the SetFilter), 'call_log' (the log of the SetFilter) and 'after' (the
//   part's No. after it). Each read of the part and each call runs in a TryFunction: an error is observed (ObserveError) and the
//   cell goes on.
// Result (27.5, 28.5, 29.0 alike, cells (1) to (4)): the first open of a host and its part reads as a later one. On every host, with
//   no row or with one, the self-filled part reads F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0; and shows R1; the stored
//   part reads from '=><' and shows R1, and with no rows gives F:=><=No;W;. A Document and a ListPlus host with no row and an empty
//   OnOpenPage read as the Card one. The stored part with one row reads F:=><=Yes;R:R1;N:1=0;N:-1=0;; with sixty rows it reads
//   one window of twenty rows (R01 to R20, then back to R01, R01 shown), on a host with no row as on one with a row. After the open,
//   on both hosts: First answers Yes with no read; Filter.SetFilter then reads the new view from '-' with no step back
//   (F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;, R2 shown), on the key and on Name alike; in the part with OnAfterGetCurrRecord the same read is
//   followed by R:R2;F:==Yes;R:R2;C:R2; (F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;F:==Yes;R:R2;C:R2;), and its open ends with
//   F:==Yes;R:R1;C:R1;. Cells (5): observe round.
// BC versions: 27, 28, 29

table 68581 "LT NRX Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 68582 "LT NRX Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries;
        Entries := '';
    end;

    procedure InsertRows(var Row: Record "LT NRX Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    procedure InsertOne(var Row: Record "LT NRX Row")
    begin
        Insert(Row, 'R1', 'alpha');
    end;

    procedure InsertSixty(var Row: Record "LT NRX Row")
    var
        i: Integer;
    begin
        for i := 1 to 60 do
            Insert(Row, 'R' + Format(i, 0, '<Integer,2><Filler Character,0>'), 'n' + Format(i));
    end;

    local procedure Insert(var Row: Record "LT NRX Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NRX Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NRX Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// The self-filled part (as "LT NRH Part").
page 68583 "LT NRX Part"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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
        Log: Codeunit "LT NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The part over the normal table (as "LT NRH Stored Part"): the test inserts the rows.
page 68584 "LT NRX Stored Part"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('W');
    end;
}

// A Card host with no row and no trigger.
page 68585 "LT NRX Card Host No Row"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX Part") { ApplicationArea = All; }
        }
    }
}

// A Document host with a row.
page 68586 "LT NRX Doc Host Row"
{
    PageType = Document;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A Card host with no row and no trigger, over the stored part.
page 68587 "LT NRX Card Host Stored"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX Stored Part") { ApplicationArea = All; }
        }
    }
}

// A Card host with a row, over the stored part.
page 68588 "LT NRX Card Host Stored Row"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX Stored Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A Document host with no row whose only trigger is an empty OnOpenPage.
page 68589 "LT NRX Doc Host Open"
{
    PageType = Document;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

// A ListPlus host with no row whose only trigger is an empty OnOpenPage.
page 68590 "LT NRX ListPlus Host Open"
{
    PageType = ListPlus;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

// The self-filled part with an OnAfterGetCurrRecord.
page 68591 "LT NRX Cur Part"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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
        Log: Codeunit "LT NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

// A Card host with no row and no trigger, over the part with OnAfterGetCurrRecord.
page 68592 "LT NRX Card Host Cur"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX Cur Part") { ApplicationArea = All; }
        }
    }
}

// A Document host with a row, over the part with OnAfterGetCurrRecord.
page 68593 "LT NRX Doc Host Cur Row"
{
    PageType = Document;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX Cur Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A Card host with no row whose only trigger is an empty OnOpenPage.
page 68594 "LT NRX Card Host Open"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

// A copy of the self-filled part that only the first-open cell of a Document host with no row opens.
page 68623 "LT NRX CP DocNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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
        Log: Codeunit "LT NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The first-open host: a Document host with no row.
page 68624 "LT NRX CH DocNoRow"
{
    PageType = Document;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX CP DocNoRow") { ApplicationArea = All; }
        }
    }
}

// A copy of the self-filled part that only the first-open cell of a ListPlus host with no row opens.
page 68625 "LT NRX CP ListPlusNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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
        Log: Codeunit "LT NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The first-open host: a ListPlus host with no row.
page 68626 "LT NRX CH ListPlusNoRow"
{
    PageType = ListPlus;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX CP ListPlusNoRow") { ApplicationArea = All; }
        }
    }
}

// A copy of the self-filled part that only the first-open cell of a Card host with no row opens.
page 68627 "LT NRX CP CardNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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
        Log: Codeunit "LT NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The first-open host: a Card host with no row.
page 68628 "LT NRX CH CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX CP CardNoRow") { ApplicationArea = All; }
        }
    }
}

// A copy of the self-filled part that only the first-open cell of a Card host with no row and an empty OnOpenPage opens.
page 68629 "LT NRX CP CardOpenNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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
        Log: Codeunit "LT NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The first-open host: a Card host with no row and an empty OnOpenPage.
page 68630 "LT NRX CH CardOpenNoRow"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX CP CardOpenNoRow") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

// A copy of the stored part that only the first-open cell of a Card host with no row, over the stored part (R1, R2, R3) opens.
page 68631 "LT NRX CP CardStoredRows"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('W');
    end;
}

// The first-open host: a Card host with no row, over the stored part (R1, R2, R3).
page 68632 "LT NRX CH CardStoredRows"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX CP CardStoredRows") { ApplicationArea = All; }
        }
    }
}

// A copy of the stored part that only the first-open cell of a Card host with no row, over the stored part (no rows) opens.
page 68633 "LT NRX CP CardStoredEmpty"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('W');
    end;
}

// The first-open host: a Card host with no row, over the stored part (no rows).
page 68634 "LT NRX CH CardStoredEmpty"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX CP CardStoredEmpty") { ApplicationArea = All; }
        }
    }
}

// A copy of the self-filled part that only the first-open cell of a Document host with a row opens.
page 68635 "LT NRX CP DocRow"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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
        Log: Codeunit "LT NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The first-open host: a Document host with a row.
page 68636 "LT NRX CH DocRow"
{
    PageType = Document;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX CP DocRow") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A copy of the self-filled part that only the first-open cell of a ListPlus host with a row opens.
page 68637 "LT NRX CP ListPlusRow"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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
        Log: Codeunit "LT NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The first-open host: a ListPlus host with a row.
page 68638 "LT NRX CH ListPlusRow"
{
    PageType = ListPlus;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX CP ListPlusRow") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A copy of the stored part that only the first-open cell of a Card host with a row, over the stored part (R1, R2, R3) opens.
page 68639 "LT NRX CP CardStoredRow"
{
    PageType = ListPart;
    SourceTable = "LT NRX Row";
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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NRX Log";
    begin
        Log.Add('W');
    end;
}

// The first-open host: a Card host with a row, over the stored part (R1, R2, R3).
page 68640 "LT NRX CH CardStoredRow"
{
    PageType = Card;
    SourceTable = "LT NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRX CP CardStoredRow") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

codeunit 68641 "LT NRX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NRX Log";
        OfrLog: Codeunit "LT OFR Log";
        OfrMode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared;

    // The rows of the temporary parts are their own (each fills them in its OnOpenPage); the normal table's are deleted.
    local procedure Initialize()
    var
        Row: Record "LT NRX Row";
    begin
        Row.DeleteAll();
        Log.Clear();
        OfrLog.Clear();
        Clear(Observer);
    end;

    [TryFunction]
    local procedure TryCurrent68585(var H: TestPage "LT NRX Card Host No Row"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68585(Name: Text; var H: TestPage "LT NRX Card Host No Row")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68585(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryFirst68585(var H: TestPage "LT NRX Card Host No Row"; var Found: Boolean)
    begin
        Found := H.Lines.First();
    end;

    local procedure ObserveFirst68585(Name: Text; var H: TestPage "LT NRX Card Host No Row")
    var
        Found: Boolean;
    begin
        ClearLastError();
        if TryFirst68585(H, Found) then
            Observer.Observe(Name, Format(Found))
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TrySetFilterKey68585(var H: TestPage "LT NRX Card Host No Row")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
    end;

    local procedure ObserveSetFilterKey68585(Name: Text; var H: TestPage "LT NRX Card Host No Row")
    begin
        ClearLastError();
        if TrySetFilterKey68585(H) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TrySetFilterName68585(var H: TestPage "LT NRX Card Host No Row")
    begin
        H.Lines.Filter.SetFilter(Name, 'bravo|charlie');
    end;

    local procedure ObserveSetFilterName68585(Name: Text; var H: TestPage "LT NRX Card Host No Row")
    begin
        ClearLastError();
        if TrySetFilterName68585(H) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68586(var H: TestPage "LT NRX Doc Host Row"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68586(Name: Text; var H: TestPage "LT NRX Doc Host Row")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68586(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryFirst68586(var H: TestPage "LT NRX Doc Host Row"; var Found: Boolean)
    begin
        Found := H.Lines.First();
    end;

    local procedure ObserveFirst68586(Name: Text; var H: TestPage "LT NRX Doc Host Row")
    var
        Found: Boolean;
    begin
        ClearLastError();
        if TryFirst68586(H, Found) then
            Observer.Observe(Name, Format(Found))
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TrySetFilterKey68586(var H: TestPage "LT NRX Doc Host Row")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
    end;

    local procedure ObserveSetFilterKey68586(Name: Text; var H: TestPage "LT NRX Doc Host Row")
    begin
        ClearLastError();
        if TrySetFilterKey68586(H) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TrySetFilterName68586(var H: TestPage "LT NRX Doc Host Row")
    begin
        H.Lines.Filter.SetFilter(Name, 'bravo|charlie');
    end;

    local procedure ObserveSetFilterName68586(Name: Text; var H: TestPage "LT NRX Doc Host Row")
    begin
        ClearLastError();
        if TrySetFilterName68586(H) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68587(var H: TestPage "LT NRX Card Host Stored"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68587(Name: Text; var H: TestPage "LT NRX Card Host Stored")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68587(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68588(var H: TestPage "LT NRX Card Host Stored Row"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68588(Name: Text; var H: TestPage "LT NRX Card Host Stored Row")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68588(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68589(var H: TestPage "LT NRX Doc Host Open"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68589(Name: Text; var H: TestPage "LT NRX Doc Host Open")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68589(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68590(var H: TestPage "LT NRX ListPlus Host Open"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68590(Name: Text; var H: TestPage "LT NRX ListPlus Host Open")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68590(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68592(var H: TestPage "LT NRX Card Host Cur"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68592(Name: Text; var H: TestPage "LT NRX Card Host Cur")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68592(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TrySetFilterKey68592(var H: TestPage "LT NRX Card Host Cur")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
    end;

    local procedure ObserveSetFilterKey68592(Name: Text; var H: TestPage "LT NRX Card Host Cur")
    begin
        ClearLastError();
        if TrySetFilterKey68592(H) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68593(var H: TestPage "LT NRX Doc Host Cur Row"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68593(Name: Text; var H: TestPage "LT NRX Doc Host Cur Row")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68593(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TrySetFilterKey68593(var H: TestPage "LT NRX Doc Host Cur Row")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
    end;

    local procedure ObserveSetFilterKey68593(Name: Text; var H: TestPage "LT NRX Doc Host Cur Row")
    begin
        ClearLastError();
        if TrySetFilterKey68593(H) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68594(var H: TestPage "LT NRX Card Host Open"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68594(Name: Text; var H: TestPage "LT NRX Card Host Open")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68594(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68624(var H: TestPage "LT NRX CH DocNoRow"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68624(Name: Text; var H: TestPage "LT NRX CH DocNoRow")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68624(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68626(var H: TestPage "LT NRX CH ListPlusNoRow"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68626(Name: Text; var H: TestPage "LT NRX CH ListPlusNoRow")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68626(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68628(var H: TestPage "LT NRX CH CardNoRow"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68628(Name: Text; var H: TestPage "LT NRX CH CardNoRow")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68628(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68630(var H: TestPage "LT NRX CH CardOpenNoRow"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68630(Name: Text; var H: TestPage "LT NRX CH CardOpenNoRow")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68630(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68632(var H: TestPage "LT NRX CH CardStoredRows"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68632(Name: Text; var H: TestPage "LT NRX CH CardStoredRows")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68632(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68634(var H: TestPage "LT NRX CH CardStoredEmpty"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68634(Name: Text; var H: TestPage "LT NRX CH CardStoredEmpty")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68634(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68636(var H: TestPage "LT NRX CH DocRow"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68636(Name: Text; var H: TestPage "LT NRX CH DocRow")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68636(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68638(var H: TestPage "LT NRX CH ListPlusRow"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68638(Name: Text; var H: TestPage "LT NRX CH ListPlusRow")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68638(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent68640(var H: TestPage "LT NRX CH CardStoredRow"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent68640(Name: Text; var H: TestPage "LT NRX CH CardStoredRow")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent68640(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryOfrCurrent(var H: TestPage "LT OFR Host No Row"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveOfrCurrent(Name: Text; var H: TestPage "LT OFR Host No Row")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryOfrCurrent(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryOfrFirst(var H: TestPage "LT OFR Host No Row"; var Found: Boolean)
    begin
        Found := H.Lines.First();
    end;

    // The part's First, its log and the row it shows after it.
    local procedure ObserveOfrFirst(Prefix: Text; var H: TestPage "LT OFR Host No Row")
    var
        Found: Boolean;
    begin
        ClearLastError();
        if TryOfrFirst(H, Found) then
            Observer.Observe(Prefix, Format(Found))
        else
            Observer.ObserveError(Prefix);
        Observer.Observe(Prefix + '_log', TakeOfrLog());
        ObserveOfrCurrent(Prefix + '_current', H);
    end;

    local procedure TakeOfrLog() Taken: Text
    begin
        Taken := OfrLog.Dump();
        OfrLog.Clear();
    end;

    [TryFunction]
    local procedure TryOfrSetFilterRange(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
    end;

    [TryFunction]
    local procedure TryOfrSetFilterOne(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2');
    end;

    [TryFunction]
    local procedure TryOfrSetCurrentKey(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.SetCurrentKey("No.");
    end;

    [TryFunction]
    local procedure TryOfrDescending(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.Ascending(false);
    end;

    [TryFunction]
    local procedure TryOfrHostFilter(var H: TestPage "LT OFR Host No Row")
    begin
        H.Filter.SetFilter("No.", 'H');
    end;

    // (1) The first open of the host and of its part in the session.
    [Test]
    procedure FirstOpen_DocHostNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRX CH DocNoRow";
    begin
        Initialize();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68624('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_ListPlusHostNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRX CH ListPlusNoRow";
    begin
        Initialize();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68626('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_CardHostNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRX CH CardNoRow";
    begin
        Initialize();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68628('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_CardHostOpenPageNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRX CH CardOpenNoRow";
    begin
        Initialize();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68630('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_CardHostNoRow_OpenView_StoredPartRows()
    var
        H: TestPage "LT NRX CH CardStoredRows";
        Row: Record "LT NRX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68632('current', H);
        H.Close();
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_CardHostNoRow_OpenView_StoredPartEmpty()
    var
        H: TestPage "LT NRX CH CardStoredEmpty";
    begin
        Initialize();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68634('current', H);
        H.Close();
        Observer.Expect('open', 'F:=><=No;W;');
        Observer.Expect('current', '');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_DocHostRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRX CH DocRow";
    begin
        Initialize();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68636('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_ListPlusHostRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRX CH ListPlusRow";
    begin
        Initialize();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68638('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_CardHostRow_OpenView_StoredPartRows()
    var
        H: TestPage "LT NRX CH CardStoredRow";
        Row: Record "LT NRX Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68640('current', H);
        H.Close();
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // (2) A Document and a ListPlus host with no row whose only trigger is an empty OnOpenPage; the Card one as control.
    [Test]
    procedure DocHostOpenPageNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRX Doc Host Open";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68589('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusHostOpenPageNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRX ListPlus Host Open";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68590('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostOpenPageNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRX Card Host Open";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68594('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // (3) The stored part with one row and with sixty rows, on a Card host with no row and with a row.
    [Test]
    procedure CardHostNoRow_OpenView_StoredPartOneRow()
    var
        H: TestPage "LT NRX Card Host Stored";
        Row: Record "LT NRX Row";
    begin
        Initialize();
        Log.InsertOne(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68587('current', H);
        H.Close();
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostNoRow_OpenView_StoredPartSixtyRows()
    var
        H: TestPage "LT NRX Card Host Stored";
        Row: Record "LT NRX Row";
    begin
        Initialize();
        Log.InsertSixty(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68587('current', H);
        H.Close();
        Observer.Expect('open', 'F:=><=Yes;R:R01;N:1=1;R:R02;N:1=1;R:R03;N:1=1;R:R04;N:1=1;R:R05;N:1=1;R:R06;N:1=1;R:R07;N:1=1;R:R08;N:1=1;R:R09;N:1=1;R:R10;N:1=1;R:R11;N:1=1;R:R12;N:1=1;R:R13;N:1=1;R:R14;N:1=1;R:R15;N:1=1;R:R16;N:1=1;R:R17;N:1=1;R:R18;N:1=1;R:R19;N:1=1;R:R20;R:R01;N:-1=0;');
        Observer.Expect('current', 'R01');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostRow_OpenView_StoredPartOneRow()
    var
        H: TestPage "LT NRX Card Host Stored Row";
        Row: Record "LT NRX Row";
    begin
        Initialize();
        Log.InsertOne(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68588('current', H);
        H.Close();
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostRow_OpenView_StoredPartSixtyRows()
    var
        H: TestPage "LT NRX Card Host Stored Row";
        Row: Record "LT NRX Row";
    begin
        Initialize();
        Log.InsertSixty(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68588('current', H);
        H.Close();
        Observer.Expect('open', 'F:=><=Yes;R:R01;N:1=1;R:R02;N:1=1;R:R03;N:1=1;R:R04;N:1=1;R:R05;N:1=1;R:R06;N:1=1;R:R07;N:1=1;R:R08;N:1=1;R:R09;N:1=1;R:R10;N:1=1;R:R11;N:1=1;R:R12;N:1=1;R:R13;N:1=1;R:R14;N:1=1;R:R15;N:1=1;R:R16;N:1=1;R:R17;N:1=1;R:R18;N:1=1;R:R19;N:1=1;R:R20;R:R01;N:-1=0;');
        Observer.Expect('current', 'R01');
        Observer.Verify();
    end;

    // (4) The part's Filter.SetFilter after the open: after First, on a field outside the key, in a part with OnAfterGetCurrRecord.
    [Test]
    procedure CardHostNoRow_OpenView_SelfFilledPart_ThenSetFilter()
    var
        H: TestPage "LT NRX Card Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68585('current', H);
        ObserveSetFilterKey68585('call', H);
        Observer.Observe('call_log', Log.Take());
        ObserveCurrent68585('after', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostNoRow_OpenView_SelfFilledPart_ThenFirstThenSetFilter()
    var
        H: TestPage "LT NRX Card Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68585('current', H);
        ObserveFirst68585('first', H);
        Observer.Observe('first_log', Log.Take());
        ObserveSetFilterKey68585('call', H);
        Observer.Observe('call_log', Log.Take());
        ObserveCurrent68585('after', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostNoRow_OpenView_SelfFilledPart_ThenSetFilterName()
    var
        H: TestPage "LT NRX Card Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68585('current', H);
        ObserveSetFilterName68585('call', H);
        Observer.Observe('call_log', Log.Take());
        ObserveCurrent68585('after', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostNoRow_OpenView_CurrRecordPart_ThenSetFilter()
    var
        H: TestPage "LT NRX Card Host Cur";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68592('current', H);
        ObserveSetFilterKey68592('call', H);
        Observer.Observe('call_log', Log.Take());
        ObserveCurrent68592('after', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;F:==Yes;R:R2;C:R2;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure DocHostRow_OpenView_SelfFilledPart_ThenSetFilter()
    var
        H: TestPage "LT NRX Doc Host Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68586('current', H);
        ObserveSetFilterKey68586('call', H);
        Observer.Observe('call_log', Log.Take());
        ObserveCurrent68586('after', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure DocHostRow_OpenView_SelfFilledPart_ThenFirstThenSetFilter()
    var
        H: TestPage "LT NRX Doc Host Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68586('current', H);
        ObserveFirst68586('first', H);
        Observer.Observe('first_log', Log.Take());
        ObserveSetFilterKey68586('call', H);
        Observer.Observe('call_log', Log.Take());
        ObserveCurrent68586('after', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure DocHostRow_OpenView_SelfFilledPart_ThenSetFilterName()
    var
        H: TestPage "LT NRX Doc Host Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68586('current', H);
        ObserveSetFilterName68586('call', H);
        Observer.Observe('call_log', Log.Take());
        ObserveCurrent68586('after', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure DocHostRow_OpenView_CurrRecordPart_ThenSetFilter()
    var
        H: TestPage "LT NRX Doc Host Cur Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ObserveCurrent68593('current', H);
        ObserveSetFilterKey68593('call', H);
        Observer.Observe('call_log', Log.Take());
        ObserveCurrent68593('after', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;F:==Yes;R:R2;C:R2;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    // (5) OpenFirstRowWhich.al HostNoRow_OpenView_PartFirstRow (host 68779, part 68773): the first call on the part after the open.

    [Test]
    procedure OfrHostNoRow_OpenView_ThenSetFilterRange()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        H.Close();
        OfrLog.Clear();
        H.OpenView();
        Observer.Observe('open', TakeOfrLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrSetFilterRange(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeOfrLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenSetFilterOne()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        H.Close();
        OfrLog.Clear();
        H.OpenView();
        Observer.Observe('open', TakeOfrLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrSetFilterOne(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeOfrLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenSetCurrentKey()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        H.Close();
        OfrLog.Clear();
        H.OpenView();
        Observer.Observe('open', TakeOfrLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrSetCurrentKey(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeOfrLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenDescending()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        H.Close();
        OfrLog.Clear();
        H.OpenView();
        Observer.Observe('open', TakeOfrLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrDescending(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeOfrLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenHostFilter()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        H.Close();
        OfrLog.Clear();
        H.OpenView();
        Observer.Observe('open', TakeOfrLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrHostFilter(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeOfrLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenFirst()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        H.Close();
        OfrLog.Clear();
        H.OpenView();
        Observer.Observe('open', TakeOfrLog());
        ObserveOfrCurrent('current', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Finish();
    end;
}
