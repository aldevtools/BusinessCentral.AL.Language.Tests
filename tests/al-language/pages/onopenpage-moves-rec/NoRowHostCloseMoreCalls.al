// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 82110, 82113, 82116 and 82119, codeunits 82111, 82114, 82117 and 82120
//   (logs), pages 82112, 82115, 82118, 82121 - 82133, test codeunit 82109 (writer NCQ)
// local object: the parts' own OnOpenPage, OnFindRecord, OnNextRecord, OnAfterGetRecord and OnAfterGetCurrRecord are under test;
//   each log must be a SingleInstance codeunit of its own, so the parts and logs are copies with own ids
// Probe: al-runner issue 10682 (PR 10724): the host's Close and OK after the calls that NoRowHostClosePartKinds.al (corpus PR 2231)
//   does not cover, on the parts of NoRowHostNeighbors.al, NoRowHostNeighborsMore.al, NoRowHostCalls.al and OpenFirstRowWhich.al: a
//   call then First, Next then the part's filter, the part with an OnAfterGetCurrRecord, and the stored parts after the call sequence.
// Facts: four self-filled parts, each with its row table and its log, copied line for line from corpus PR 2231's copies (OFR is
//   table 68770, codeunit 68771 and page 68773 of OpenFirstRowWhich.al; NRH 68787, 68788 and 68789 of NoRowHostNeighbors.al; NRX
//   68581, 68582 and 68583 of NoRowHostNeighborsMore.al; NRC 67227, 67228 and 67229 of NoRowHostCalls.al). Each is a ListPart over a
//   temporary table whose OnOpenPage inserts R1 alpha, R2 bravo, R3 charlie and calls Rec.FindFirst() (the OFR log in mode
//   FirstRow); OnFindRecord logs F:<Which>=<found>, OnNextRecord N:<steps>=<moved>, OnAfterGetRecord R:<No.>. Three stored parts over
//   the normal row tables, copied line for line from 68793 (NRH log), 68584 (NRX log) and 67230 (NRC log), with no OnOpenPage; the
//   test inserts R1, R2, R3 into the table. The part with an OnAfterGetCurrRecord that logs C:<No.>, copied from 68591 (NRX log).
//   Each part is unlinked on a Card host with no row and no trigger over a temporary table of the part's row table (82122 - 82125,
//   82127, 82129, 82131, 82133).
//   Each cell opens its host, closes it, takes the log as 'pre', opens it again ('open', the log of the open; 'current', the part's
//   No.), makes its calls, then ends with the host's Close (observed as 'close' and 'close_log') or with its OK action
//   (H.OK().Invoke(), 'ok' and 'ok_log'). A call observes its answer (or its error) and its log as <name> and <name>_log, then the
//   part's No. as <name>_cur. The calls of the self-filled parts: Filter.SetFilter("No.", 'R2..R3') then First
//   (PartFilterMovesThenFirst); Filter.SetFilter("No.", 'R2') then First (PartFilterOneThenFirst); Filter.SetCurrentKey("No.") then
//   First (CurrentKeyThenFirst); Filter.Ascending(false) then First (DescendingThenFirst); the host's Filter.SetFilter("No.", 'H')
//   then First (HostFilterThenFirst); Next then Filter.SetFilter("No.", 'R2..R3') (NextThenPartFilter). The stored parts: the first
//   1 to 7 calls of First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.", 'R2..R3'), First (Sequence1 - Sequence7).
//   The part with an OnAfterGetCurrRecord: no call (ReadsOnly), Filter.SetFilter("No.", 'R2..R3') (PartFilterMoves), ('R1|R2')
//   (PartFilterStays), Filter.SetFilter(Name, 'bravo|charlie') (PartFilterName). Every call and read runs in a TryFunction: an error
//   is observed with ObserveError and the cell goes on.
// Not measured (kept fixed by every cell): hosts other than the Card host with no row; a linked part; opens other than OpenView; the
//   first open of a page in the session; a Close or OK with no earlier open and close; the end of a test that leaves the host open;
//   calls other than these; part types other than ListPart; stored tables with other rows.
// Result (27.5, 28.5, 29.0 alike): the host's Close and its OK action answer ok and log the same in every cell, at most one
//   R:<No.> with no find and no step. The four self-filled parts read the same: R:R2; after the part filter 'R2..R3' then First and
//   after Next then the part filter, R:R1; after SetCurrentKey then First, R:R3; after Ascending(false) then First, nothing after
//   the filter 'R2' then First and after the host's filter then First. The three stored parts read the same: nothing after First,
//   R:R2; after First, Next, R:R3; after First, Next, Last, and R:R2; after each longer sequence. The part with an
//   OnAfterGetCurrRecord reads nothing at the Close or the OK in its four cells.
// Each cell also asserts the log of the open and each call's answer, log and row: they are kept on purpose as the context of
//   'close_log' and 'ok_log', the values under test.
// BC versions: 27, 28, 29

table 82110 "LT NCQ OFR Row"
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

codeunit 82111 "LT NCQ OFR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        FirstRowId: Guid;
        Mode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared;

    procedure SetMode(NewMode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared)
    begin
        Mode := NewMode;
    end;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure FindsInOpen(): Boolean
    begin
        exit(Mode = Mode::FirstRow);
    end;

    procedure Fill(var Row: Record "LT NCQ OFR Row")
    var
        Buffer: Record "LT NCQ OFR Row" temporary;
    begin
        if Mode = Mode::CopyShared then begin
            Insert(Buffer, 'R1', 'alpha');
            Insert(Buffer, 'R2', 'bravo');
            Insert(Buffer, 'R3', 'charlie');
            Buffer.FindFirst();
            Row.Copy(Buffer, true);
            exit;
        end;
        case Mode of
            Mode::OneRow, Mode::OneRowFirst:
                Insert(Row, 'R1', 'alpha');
            Mode::Reverse, Mode::ReverseFindEq:
                begin
                    Insert(Row, 'R3', 'charlie');
                    Insert(Row, 'R2', 'bravo');
                    Insert(Row, 'R1', 'alpha');
                end;
            else begin
                Insert(Row, 'R1', 'alpha');
                Insert(Row, 'R2', 'bravo');
                Insert(Row, 'R3', 'charlie');
            end;
        end;
        Position(Row);
    end;

    procedure Position(var Row: Record "LT NCQ OFR Row")
    begin
        case Mode of
            Mode::FirstRow, Mode::OneRowFirst:
                Row.FindFirst();
            Mode::SecondRow:
                Row.Get('R2');
            Mode::GetFirst:
                Row.Get('R1');
            Mode::Filtered:
                begin
                    Row.SetRange("No.", 'R2', 'R3');
                    Row.FindFirst();
                end;
            Mode::FindMinus:
                Row.Find('-');
            Mode::FindSetFirst:
                Row.FindSet();
            Mode::LastBack:
                begin
                    Row.FindLast();
                    Row.Next(-1);
                    Row.Next(-1);
                end;
            Mode::BySystemId:
                Row.GetBySystemId(FirstRowId);
            Mode::ReverseFindEq:
                Row.Find('=');
        end;
    end;

    procedure InsertRows(var Row: Record "LT NCQ OFR Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT NCQ OFR Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
        if No = 'R1' then
            FirstRowId := Row.SystemId;
    end;

    procedure Find(var Row: Record "LT NCQ OFR Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NCQ OFR Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// OpenFirstRowWhich.al's part 68773, line for line.
page 82112 "LT NCQ OFR Part"
{
    PageType = ListPart;
    SourceTable = "LT NCQ OFR Row";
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
        Log: Codeunit "LT NCQ OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCQ OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCQ OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCQ OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT NCQ OFR Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure UpdateNoSave()
    var
        Log: Codeunit "LT NCQ OFR Log";
    begin
        Log.Add('P:Update');
        CurrPage.Update(false);
    end;
}

table 82113 "LT NCQ NRH Row"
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

codeunit 82114 "LT NCQ NRH Log"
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

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries;
        Entries := '';
    end;

    procedure InsertRows(var Row: Record "LT NCQ NRH Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT NCQ NRH Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NCQ NRH Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NCQ NRH Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// NoRowHostNeighbors.al's part 68789, line for line.
page 82115 "LT NCQ NRH Part"
{
    PageType = ListPart;
    SourceTable = "LT NCQ NRH Row";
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
        Log: Codeunit "LT NCQ NRH Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCQ NRH Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCQ NRH Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCQ NRH Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

table 82116 "LT NCQ NRX Row"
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

codeunit 82117 "LT NCQ NRX Log"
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

    procedure InsertRows(var Row: Record "LT NCQ NRX Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    procedure InsertOne(var Row: Record "LT NCQ NRX Row")
    begin
        Insert(Row, 'R1', 'alpha');
    end;

    procedure InsertSixty(var Row: Record "LT NCQ NRX Row")
    var
        i: Integer;
    begin
        for i := 1 to 60 do
            Insert(Row, 'R' + Format(i, 0, '<Integer,2><Filler Character,0>'), 'n' + Format(i));
    end;

    local procedure Insert(var Row: Record "LT NCQ NRX Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NCQ NRX Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NCQ NRX Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// NoRowHostNeighborsMore.al's part 68583, line for line.
page 82118 "LT NCQ NRX Part"
{
    PageType = ListPart;
    SourceTable = "LT NCQ NRX Row";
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
        Log: Codeunit "LT NCQ NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

table 82119 "LT NCQ NRC Row"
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

codeunit 82120 "LT NCQ NRC Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        OneRow: Boolean;

    procedure Clear()
    begin
        Entries := '';
        OneRow := false;
    end;

    procedure SetOneRow(NewOneRow: Boolean)
    begin
        OneRow := NewOneRow;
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

    // The self-filled part's OnOpenPage: R1, R2, R3 and FindFirst, or R1 only and no find.
    procedure Fill(var Row: Record "LT NCQ NRC Row")
    begin
        if OneRow then begin
            Insert(Row, 'R1', 'alpha');
            exit;
        end;
        InsertRows(Row);
        Row.FindFirst();
    end;

    procedure InsertRows(var Row: Record "LT NCQ NRC Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    procedure Insert(var Row: Record "LT NCQ NRC Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NCQ NRC Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NCQ NRC Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// NoRowHostCalls.al's part 67229, line for line.
page 82121 "LT NCQ NRC Part"
{
    PageType = ListPart;
    SourceTable = "LT NCQ NRC Row";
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
        Log: Codeunit "LT NCQ NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCQ NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCQ NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCQ NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A Card host with no row and no trigger, with the OFR part unlinked.
page 82122 "LT NCQ OFR CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NCQ OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCQ OFR Part") { ApplicationArea = All; }
        }
    }
}

// A Card host with no row and no trigger, with the NRH part unlinked.
page 82123 "LT NCQ NRH CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NCQ NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCQ NRH Part") { ApplicationArea = All; }
        }
    }
}

// A Card host with no row and no trigger, with the NRX part unlinked.
page 82124 "LT NCQ NRX CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NCQ NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCQ NRX Part") { ApplicationArea = All; }
        }
    }
}

// A Card host with no row and no trigger, with the NRC part unlinked.
page 82125 "LT NCQ NRC CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NCQ NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCQ NRC Part") { ApplicationArea = All; }
        }
    }
}

// NoRowHostNeighbors.al's stored part 68793, line for line: a ListPart over the stored table with no OnOpenPage; OnNewRecord logs W.
page 82126 "LT NCQ NRH Stored Part"
{
    PageType = ListPart;
    SourceTable = "LT NCQ NRH Row";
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
        Log: Codeunit "LT NCQ NRH Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCQ NRH Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCQ NRH Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NCQ NRH Log";
    begin
        Log.Add('W');
    end;
}

// A Card host with no row and no trigger, over the stored part, line for line as the host of NoRowHostNeighbors.al's stored part 68793.
page 82127 "LT NCQ NRH CardStored"
{
    PageType = Card;
    SourceTable = "LT NCQ NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCQ NRH Stored Part") { ApplicationArea = All; }
        }
    }
}

// NoRowHostNeighborsMore.al's stored part 68584, line for line: a ListPart over the stored table with no OnOpenPage; OnNewRecord logs W.
page 82128 "LT NCQ NRX Stored Part"
{
    PageType = ListPart;
    SourceTable = "LT NCQ NRX Row";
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
        Log: Codeunit "LT NCQ NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        Log.Add('W');
    end;
}

// A Card host with no row and no trigger, over the stored part, line for line as the host of NoRowHostNeighborsMore.al's stored part 68584.
page 82129 "LT NCQ NRX CardStored"
{
    PageType = Card;
    SourceTable = "LT NCQ NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCQ NRX Stored Part") { ApplicationArea = All; }
        }
    }
}

// NoRowHostCalls.al's stored part 67230, line for line: a ListPart over the stored table with no OnOpenPage; OnNewRecord logs W.
page 82130 "LT NCQ NRC Stored Part"
{
    PageType = ListPart;
    SourceTable = "LT NCQ NRC Row";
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
        Log: Codeunit "LT NCQ NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCQ NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCQ NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NCQ NRC Log";
    begin
        Log.Add('W');
    end;
}

// A Card host with no row and no trigger, over the stored part, line for line as the host of NoRowHostCalls.al's stored part 67230.
page 82131 "LT NCQ NRC CardStored"
{
    PageType = Card;
    SourceTable = "LT NCQ NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCQ NRC Stored Part") { ApplicationArea = All; }
        }
    }
}

// NoRowHostNeighborsMore.al's part 68591, line for line: the NRX part with an OnAfterGetCurrRecord that logs C:<No.>.
page 82132 "LT NCQ NRX Cur Part"
{
    PageType = ListPart;
    SourceTable = "LT NCQ NRX Row";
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
        Log: Codeunit "LT NCQ NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT NCQ NRX Log";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

// A Card host with no row and no trigger, over the part with OnAfterGetCurrRecord, line for line as 68592.
page 82133 "LT NCQ NRX CardCur"
{
    PageType = Card;
    SourceTable = "LT NCQ NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCQ NRX Cur Part") { ApplicationArea = All; }
        }
    }
}

codeunit 82109 "LT NCQ Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        OfrLog: Codeunit "LT NCQ OFR Log";
        NrhLog: Codeunit "LT NCQ NRH Log";
        NrxLog: Codeunit "LT NCQ NRX Log";
        NrcLog: Codeunit "LT NCQ NRC Log";
        OfrMode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared;
        Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction;

    // The row tables are emptied: the self-filled parts are over temporary tables, the stored parts over these tables.
    local procedure Initialize()
    var
        OfrRow: Record "LT NCQ OFR Row";
        NrhRow: Record "LT NCQ NRH Row";
        NrxRow: Record "LT NCQ NRX Row";
        NrcRow: Record "LT NCQ NRC Row";
    begin
        OfrRow.DeleteAll();
        NrhRow.DeleteAll();
        NrxRow.DeleteAll();
        NrcRow.DeleteAll();
        Clear(Observer);
    end;

    // Clears the four logs, the OFR log in mode FirstRow.
    local procedure ClearLogs()
    begin
        OfrLog.Clear();
        OfrLog.SetMode(OfrMode::FirstRow);
        NrhLog.Clear();
        NrxLog.Clear();
        NrcLog.Clear();
    end;

    // R1 alpha, R2 bravo, R3 charlie in the stored tables of the three stored parts.
    local procedure InsertStoredRows()
    var
        NrhRow: Record "LT NCQ NRH Row";
        NrxRow: Record "LT NCQ NRX Row";
        NrcRow: Record "LT NCQ NRC Row";
    begin
        NrhLog.InsertRows(NrhRow);
        NrxLog.InsertRows(NrxRow);
        NrcLog.InsertRows(NrcRow);
    end;

    local procedure TakeOfr() Taken: Text
    begin
        Taken := OfrLog.Dump();
        OfrLog.Clear();
    end;

    [TryFunction]
    local procedure TryStep82122(var H: TestPage "LT NCQ OFR CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text; var Result: Text)
    begin
        Result := 'ok';
        case Act of
            Act::Current:
                Result := H.Lines.NoCtl.Value();
            Act::First:
                Result := Format(H.Lines.First());
            Act::Next:
                Result := Format(H.Lines.Next());
            Act::Last:
                Result := Format(H.Lines.Last());
            Act::Previous:
                Result := Format(H.Lines.Previous());
            Act::GoToKey:
                Result := Format(H.Lines.GoToKey(Arg));
            Act::PartFilterNo:
                H.Lines.Filter.SetFilter("No.", Arg);
            Act::PartFilterName:
                H.Lines.Filter.SetFilter(Name, Arg);
            Act::PartCurrentKey:
                H.Lines.Filter.SetCurrentKey("No.");
            Act::PartDescending:
                H.Lines.Filter.Ascending(false);
            Act::HostFilterNo:
                H.Filter.SetFilter("No.", Arg);
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call82122(Name: Text; var H: TestPage "LT NCQ OFR CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82122(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', TakeOfr());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read82122(Name: Text; var H: TestPage "LT NCQ OFR CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82122(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep82123(var H: TestPage "LT NCQ NRH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text; var Result: Text)
    begin
        Result := 'ok';
        case Act of
            Act::Current:
                Result := H.Lines.NoCtl.Value();
            Act::First:
                Result := Format(H.Lines.First());
            Act::Next:
                Result := Format(H.Lines.Next());
            Act::Last:
                Result := Format(H.Lines.Last());
            Act::Previous:
                Result := Format(H.Lines.Previous());
            Act::GoToKey:
                Result := Format(H.Lines.GoToKey(Arg));
            Act::PartFilterNo:
                H.Lines.Filter.SetFilter("No.", Arg);
            Act::PartFilterName:
                H.Lines.Filter.SetFilter(Name, Arg);
            Act::PartCurrentKey:
                H.Lines.Filter.SetCurrentKey("No.");
            Act::PartDescending:
                H.Lines.Filter.Ascending(false);
            Act::HostFilterNo:
                H.Filter.SetFilter("No.", Arg);
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call82123(Name: Text; var H: TestPage "LT NCQ NRH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82123(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrhLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read82123(Name: Text; var H: TestPage "LT NCQ NRH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82123(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep82124(var H: TestPage "LT NCQ NRX CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text; var Result: Text)
    begin
        Result := 'ok';
        case Act of
            Act::Current:
                Result := H.Lines.NoCtl.Value();
            Act::First:
                Result := Format(H.Lines.First());
            Act::Next:
                Result := Format(H.Lines.Next());
            Act::Last:
                Result := Format(H.Lines.Last());
            Act::Previous:
                Result := Format(H.Lines.Previous());
            Act::GoToKey:
                Result := Format(H.Lines.GoToKey(Arg));
            Act::PartFilterNo:
                H.Lines.Filter.SetFilter("No.", Arg);
            Act::PartFilterName:
                H.Lines.Filter.SetFilter(Name, Arg);
            Act::PartCurrentKey:
                H.Lines.Filter.SetCurrentKey("No.");
            Act::PartDescending:
                H.Lines.Filter.Ascending(false);
            Act::HostFilterNo:
                H.Filter.SetFilter("No.", Arg);
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call82124(Name: Text; var H: TestPage "LT NCQ NRX CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82124(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrxLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read82124(Name: Text; var H: TestPage "LT NCQ NRX CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82124(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep82125(var H: TestPage "LT NCQ NRC CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text; var Result: Text)
    begin
        Result := 'ok';
        case Act of
            Act::Current:
                Result := H.Lines.NoCtl.Value();
            Act::First:
                Result := Format(H.Lines.First());
            Act::Next:
                Result := Format(H.Lines.Next());
            Act::Last:
                Result := Format(H.Lines.Last());
            Act::Previous:
                Result := Format(H.Lines.Previous());
            Act::GoToKey:
                Result := Format(H.Lines.GoToKey(Arg));
            Act::PartFilterNo:
                H.Lines.Filter.SetFilter("No.", Arg);
            Act::PartFilterName:
                H.Lines.Filter.SetFilter(Name, Arg);
            Act::PartCurrentKey:
                H.Lines.Filter.SetCurrentKey("No.");
            Act::PartDescending:
                H.Lines.Filter.Ascending(false);
            Act::HostFilterNo:
                H.Filter.SetFilter("No.", Arg);
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call82125(Name: Text; var H: TestPage "LT NCQ NRC CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82125(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrcLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read82125(Name: Text; var H: TestPage "LT NCQ NRC CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82125(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep82127(var H: TestPage "LT NCQ NRH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text; var Result: Text)
    begin
        Result := 'ok';
        case Act of
            Act::Current:
                Result := H.Lines.NoCtl.Value();
            Act::First:
                Result := Format(H.Lines.First());
            Act::Next:
                Result := Format(H.Lines.Next());
            Act::Last:
                Result := Format(H.Lines.Last());
            Act::Previous:
                Result := Format(H.Lines.Previous());
            Act::GoToKey:
                Result := Format(H.Lines.GoToKey(Arg));
            Act::PartFilterNo:
                H.Lines.Filter.SetFilter("No.", Arg);
            Act::PartFilterName:
                H.Lines.Filter.SetFilter(Name, Arg);
            Act::PartCurrentKey:
                H.Lines.Filter.SetCurrentKey("No.");
            Act::PartDescending:
                H.Lines.Filter.Ascending(false);
            Act::HostFilterNo:
                H.Filter.SetFilter("No.", Arg);
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call82127(Name: Text; var H: TestPage "LT NCQ NRH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82127(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrhLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read82127(Name: Text; var H: TestPage "LT NCQ NRH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82127(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep82129(var H: TestPage "LT NCQ NRX CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text; var Result: Text)
    begin
        Result := 'ok';
        case Act of
            Act::Current:
                Result := H.Lines.NoCtl.Value();
            Act::First:
                Result := Format(H.Lines.First());
            Act::Next:
                Result := Format(H.Lines.Next());
            Act::Last:
                Result := Format(H.Lines.Last());
            Act::Previous:
                Result := Format(H.Lines.Previous());
            Act::GoToKey:
                Result := Format(H.Lines.GoToKey(Arg));
            Act::PartFilterNo:
                H.Lines.Filter.SetFilter("No.", Arg);
            Act::PartFilterName:
                H.Lines.Filter.SetFilter(Name, Arg);
            Act::PartCurrentKey:
                H.Lines.Filter.SetCurrentKey("No.");
            Act::PartDescending:
                H.Lines.Filter.Ascending(false);
            Act::HostFilterNo:
                H.Filter.SetFilter("No.", Arg);
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call82129(Name: Text; var H: TestPage "LT NCQ NRX CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82129(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrxLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read82129(Name: Text; var H: TestPage "LT NCQ NRX CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82129(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep82131(var H: TestPage "LT NCQ NRC CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text; var Result: Text)
    begin
        Result := 'ok';
        case Act of
            Act::Current:
                Result := H.Lines.NoCtl.Value();
            Act::First:
                Result := Format(H.Lines.First());
            Act::Next:
                Result := Format(H.Lines.Next());
            Act::Last:
                Result := Format(H.Lines.Last());
            Act::Previous:
                Result := Format(H.Lines.Previous());
            Act::GoToKey:
                Result := Format(H.Lines.GoToKey(Arg));
            Act::PartFilterNo:
                H.Lines.Filter.SetFilter("No.", Arg);
            Act::PartFilterName:
                H.Lines.Filter.SetFilter(Name, Arg);
            Act::PartCurrentKey:
                H.Lines.Filter.SetCurrentKey("No.");
            Act::PartDescending:
                H.Lines.Filter.Ascending(false);
            Act::HostFilterNo:
                H.Filter.SetFilter("No.", Arg);
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call82131(Name: Text; var H: TestPage "LT NCQ NRC CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82131(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrcLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read82131(Name: Text; var H: TestPage "LT NCQ NRC CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82131(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep82133(var H: TestPage "LT NCQ NRX CardCur"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text; var Result: Text)
    begin
        Result := 'ok';
        case Act of
            Act::Current:
                Result := H.Lines.NoCtl.Value();
            Act::First:
                Result := Format(H.Lines.First());
            Act::Next:
                Result := Format(H.Lines.Next());
            Act::Last:
                Result := Format(H.Lines.Last());
            Act::Previous:
                Result := Format(H.Lines.Previous());
            Act::GoToKey:
                Result := Format(H.Lines.GoToKey(Arg));
            Act::PartFilterNo:
                H.Lines.Filter.SetFilter("No.", Arg);
            Act::PartFilterName:
                H.Lines.Filter.SetFilter(Name, Arg);
            Act::PartCurrentKey:
                H.Lines.Filter.SetCurrentKey("No.");
            Act::PartDescending:
                H.Lines.Filter.Ascending(false);
            Act::HostFilterNo:
                H.Filter.SetFilter("No.", Arg);
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call82133(Name: Text; var H: TestPage "LT NCQ NRX CardCur"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82133(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrxLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read82133(Name: Text; var H: TestPage "LT NCQ NRX CardCur"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep82133(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') then First on the OFR self-filled
    //   part, the host's Close logs 'R:R2;'.
    [Test]
    procedure OFR_CardNoRow_PartFilterMovesThenFirst_Close()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82122('filter_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') then First on the OFR self-filled
    //   part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure OFR_CardNoRow_PartFilterMovesThenFirst_OK()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82122('filter_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2') then First on the OFR self-filled
    //   part, the host's Close logs nothing.
    [Test]
    procedure OFR_CardNoRow_PartFilterOneThenFirst_Close()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('filter', H, Act::PartFilterNo, 'R2');
        Read82122('filter_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2') then First on the OFR self-filled
    //   part, the host's OK action logs nothing.
    [Test]
    procedure OFR_CardNoRow_PartFilterOneThenFirst_OK()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('filter', H, Act::PartFilterNo, 'R2');
        Read82122('filter_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetCurrentKey("No.") then First on the OFR self-filled part,
    //   the host's Close logs 'R:R1;'.
    [Test]
    procedure OFR_CardNoRow_CurrentKeyThenFirst_Close()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('key', H, Act::PartCurrentKey, '');
        Read82122('key_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('key', 'ok');
        Observer.Expect('key_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('key_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetCurrentKey("No.") then First on the OFR self-filled part,
    //   the host's OK action logs 'R:R1;'.
    [Test]
    procedure OFR_CardNoRow_CurrentKeyThenFirst_OK()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('key', H, Act::PartCurrentKey, '');
        Read82122('key_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('key', 'ok');
        Observer.Expect('key_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('key_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.Ascending(false) then First on the OFR self-filled part, the
    //   host's Close logs 'R:R3;'.
    [Test]
    procedure OFR_CardNoRow_DescendingThenFirst_Close()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('descending', H, Act::PartDescending, '');
        Read82122('descending_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('descending', 'ok');
        Observer.Expect('descending_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('descending_cur', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.Ascending(false) then First on the OFR self-filled part, the
    //   host's OK action logs 'R:R3;'.
    [Test]
    procedure OFR_CardNoRow_DescendingThenFirst_OK()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('descending', H, Act::PartDescending, '');
        Read82122('descending_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('descending', 'ok');
        Observer.Expect('descending_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('descending_cur', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the host's Filter.SetFilter("No.", 'H') then the part's First on the OFR
    //   self-filled part, the host's Close logs nothing.
    [Test]
    procedure OFR_CardNoRow_HostFilterThenFirst_Close()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('hostfilter', H, Act::HostFilterNo, 'H');
        Read82122('hostfilter_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('hostfilter', 'ok');
        Observer.Expect('hostfilter_log', '');
        Observer.Expect('hostfilter_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the host's Filter.SetFilter("No.", 'H') then the part's First on the OFR
    //   self-filled part, the host's OK action logs nothing.
    [Test]
    procedure OFR_CardNoRow_HostFilterThenFirst_OK()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('hostfilter', H, Act::HostFilterNo, 'H');
        Read82122('hostfilter_cur', H, Act::Current);
        Call82122('first', H, Act::First, '');
        Read82122('first_cur', H, Act::Current);
        Call82122('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('hostfilter', 'ok');
        Observer.Expect('hostfilter_log', '');
        Observer.Expect('hostfilter_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Next then Filter.SetFilter("No.", 'R2..R3') on the OFR self-filled
    //   part, the host's Close logs 'R:R2;'.
    [Test]
    procedure OFR_CardNoRow_NextThenPartFilter_Close()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('next', H, Act::Next, '');
        Read82122('next_cur', H, Act::Current);
        Call82122('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82122('filter_cur', H, Act::Current);
        Call82122('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Next then Filter.SetFilter("No.", 'R2..R3') on the OFR self-filled
    //   part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure OFR_CardNoRow_NextThenPartFilter_OK()
    var
        H: TestPage "LT NCQ OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read82122('current', H, Act::Current);
        Call82122('next', H, Act::Next, '');
        Read82122('next_cur', H, Act::Current);
        Call82122('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82122('filter_cur', H, Act::Current);
        Call82122('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') then First on the NRH self-filled
    //   part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRH_CardNoRow_PartFilterMovesThenFirst_Close()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82123('filter_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') then First on the NRH self-filled
    //   part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRH_CardNoRow_PartFilterMovesThenFirst_OK()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82123('filter_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2') then First on the NRH self-filled
    //   part, the host's Close logs nothing.
    [Test]
    procedure NRH_CardNoRow_PartFilterOneThenFirst_Close()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('filter', H, Act::PartFilterNo, 'R2');
        Read82123('filter_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2') then First on the NRH self-filled
    //   part, the host's OK action logs nothing.
    [Test]
    procedure NRH_CardNoRow_PartFilterOneThenFirst_OK()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('filter', H, Act::PartFilterNo, 'R2');
        Read82123('filter_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetCurrentKey("No.") then First on the NRH self-filled part,
    //   the host's Close logs 'R:R1;'.
    [Test]
    procedure NRH_CardNoRow_CurrentKeyThenFirst_Close()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('key', H, Act::PartCurrentKey, '');
        Read82123('key_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('key', 'ok');
        Observer.Expect('key_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('key_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetCurrentKey("No.") then First on the NRH self-filled part,
    //   the host's OK action logs 'R:R1;'.
    [Test]
    procedure NRH_CardNoRow_CurrentKeyThenFirst_OK()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('key', H, Act::PartCurrentKey, '');
        Read82123('key_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('key', 'ok');
        Observer.Expect('key_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('key_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.Ascending(false) then First on the NRH self-filled part, the
    //   host's Close logs 'R:R3;'.
    [Test]
    procedure NRH_CardNoRow_DescendingThenFirst_Close()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('descending', H, Act::PartDescending, '');
        Read82123('descending_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('descending', 'ok');
        Observer.Expect('descending_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('descending_cur', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.Ascending(false) then First on the NRH self-filled part, the
    //   host's OK action logs 'R:R3;'.
    [Test]
    procedure NRH_CardNoRow_DescendingThenFirst_OK()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('descending', H, Act::PartDescending, '');
        Read82123('descending_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('descending', 'ok');
        Observer.Expect('descending_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('descending_cur', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the host's Filter.SetFilter("No.", 'H') then the part's First on the NRH
    //   self-filled part, the host's Close logs nothing.
    [Test]
    procedure NRH_CardNoRow_HostFilterThenFirst_Close()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('hostfilter', H, Act::HostFilterNo, 'H');
        Read82123('hostfilter_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('hostfilter', 'ok');
        Observer.Expect('hostfilter_log', '');
        Observer.Expect('hostfilter_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the host's Filter.SetFilter("No.", 'H') then the part's First on the NRH
    //   self-filled part, the host's OK action logs nothing.
    [Test]
    procedure NRH_CardNoRow_HostFilterThenFirst_OK()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('hostfilter', H, Act::HostFilterNo, 'H');
        Read82123('hostfilter_cur', H, Act::Current);
        Call82123('first', H, Act::First, '');
        Read82123('first_cur', H, Act::Current);
        Call82123('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('hostfilter', 'ok');
        Observer.Expect('hostfilter_log', '');
        Observer.Expect('hostfilter_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Next then Filter.SetFilter("No.", 'R2..R3') on the NRH self-filled
    //   part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRH_CardNoRow_NextThenPartFilter_Close()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('next', H, Act::Next, '');
        Read82123('next_cur', H, Act::Current);
        Call82123('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82123('filter_cur', H, Act::Current);
        Call82123('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Next then Filter.SetFilter("No.", 'R2..R3') on the NRH self-filled
    //   part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRH_CardNoRow_NextThenPartFilter_OK()
    var
        H: TestPage "LT NCQ NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82123('current', H, Act::Current);
        Call82123('next', H, Act::Next, '');
        Read82123('next_cur', H, Act::Current);
        Call82123('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82123('filter_cur', H, Act::Current);
        Call82123('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') then First on the NRX self-filled
    //   part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRX_CardNoRow_PartFilterMovesThenFirst_Close()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82124('filter_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') then First on the NRX self-filled
    //   part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRX_CardNoRow_PartFilterMovesThenFirst_OK()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82124('filter_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2') then First on the NRX self-filled
    //   part, the host's Close logs nothing.
    [Test]
    procedure NRX_CardNoRow_PartFilterOneThenFirst_Close()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('filter', H, Act::PartFilterNo, 'R2');
        Read82124('filter_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2') then First on the NRX self-filled
    //   part, the host's OK action logs nothing.
    [Test]
    procedure NRX_CardNoRow_PartFilterOneThenFirst_OK()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('filter', H, Act::PartFilterNo, 'R2');
        Read82124('filter_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetCurrentKey("No.") then First on the NRX self-filled part,
    //   the host's Close logs 'R:R1;'.
    [Test]
    procedure NRX_CardNoRow_CurrentKeyThenFirst_Close()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('key', H, Act::PartCurrentKey, '');
        Read82124('key_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('key', 'ok');
        Observer.Expect('key_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('key_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetCurrentKey("No.") then First on the NRX self-filled part,
    //   the host's OK action logs 'R:R1;'.
    [Test]
    procedure NRX_CardNoRow_CurrentKeyThenFirst_OK()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('key', H, Act::PartCurrentKey, '');
        Read82124('key_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('key', 'ok');
        Observer.Expect('key_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('key_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.Ascending(false) then First on the NRX self-filled part, the
    //   host's Close logs 'R:R3;'.
    [Test]
    procedure NRX_CardNoRow_DescendingThenFirst_Close()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('descending', H, Act::PartDescending, '');
        Read82124('descending_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('descending', 'ok');
        Observer.Expect('descending_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('descending_cur', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.Ascending(false) then First on the NRX self-filled part, the
    //   host's OK action logs 'R:R3;'.
    [Test]
    procedure NRX_CardNoRow_DescendingThenFirst_OK()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('descending', H, Act::PartDescending, '');
        Read82124('descending_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('descending', 'ok');
        Observer.Expect('descending_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('descending_cur', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the host's Filter.SetFilter("No.", 'H') then the part's First on the NRX
    //   self-filled part, the host's Close logs nothing.
    [Test]
    procedure NRX_CardNoRow_HostFilterThenFirst_Close()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('hostfilter', H, Act::HostFilterNo, 'H');
        Read82124('hostfilter_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('hostfilter', 'ok');
        Observer.Expect('hostfilter_log', '');
        Observer.Expect('hostfilter_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the host's Filter.SetFilter("No.", 'H') then the part's First on the NRX
    //   self-filled part, the host's OK action logs nothing.
    [Test]
    procedure NRX_CardNoRow_HostFilterThenFirst_OK()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('hostfilter', H, Act::HostFilterNo, 'H');
        Read82124('hostfilter_cur', H, Act::Current);
        Call82124('first', H, Act::First, '');
        Read82124('first_cur', H, Act::Current);
        Call82124('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('hostfilter', 'ok');
        Observer.Expect('hostfilter_log', '');
        Observer.Expect('hostfilter_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Next then Filter.SetFilter("No.", 'R2..R3') on the NRX self-filled
    //   part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRX_CardNoRow_NextThenPartFilter_Close()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('next', H, Act::Next, '');
        Read82124('next_cur', H, Act::Current);
        Call82124('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82124('filter_cur', H, Act::Current);
        Call82124('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Next then Filter.SetFilter("No.", 'R2..R3') on the NRX self-filled
    //   part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRX_CardNoRow_NextThenPartFilter_OK()
    var
        H: TestPage "LT NCQ NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82124('current', H, Act::Current);
        Call82124('next', H, Act::Next, '');
        Read82124('next_cur', H, Act::Current);
        Call82124('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82124('filter_cur', H, Act::Current);
        Call82124('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') then First on the NRC self-filled
    //   part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRC_CardNoRow_PartFilterMovesThenFirst_Close()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82125('filter_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') then First on the NRC self-filled
    //   part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRC_CardNoRow_PartFilterMovesThenFirst_OK()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82125('filter_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2') then First on the NRC self-filled
    //   part, the host's Close logs nothing.
    [Test]
    procedure NRC_CardNoRow_PartFilterOneThenFirst_Close()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('filter', H, Act::PartFilterNo, 'R2');
        Read82125('filter_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2') then First on the NRC self-filled
    //   part, the host's OK action logs nothing.
    [Test]
    procedure NRC_CardNoRow_PartFilterOneThenFirst_OK()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('filter', H, Act::PartFilterNo, 'R2');
        Read82125('filter_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetCurrentKey("No.") then First on the NRC self-filled part,
    //   the host's Close logs 'R:R1;'.
    [Test]
    procedure NRC_CardNoRow_CurrentKeyThenFirst_Close()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('key', H, Act::PartCurrentKey, '');
        Read82125('key_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('key', 'ok');
        Observer.Expect('key_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('key_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetCurrentKey("No.") then First on the NRC self-filled part,
    //   the host's OK action logs 'R:R1;'.
    [Test]
    procedure NRC_CardNoRow_CurrentKeyThenFirst_OK()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('key', H, Act::PartCurrentKey, '');
        Read82125('key_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('key', 'ok');
        Observer.Expect('key_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('key_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.Ascending(false) then First on the NRC self-filled part, the
    //   host's Close logs 'R:R3;'.
    [Test]
    procedure NRC_CardNoRow_DescendingThenFirst_Close()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('descending', H, Act::PartDescending, '');
        Read82125('descending_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('descending', 'ok');
        Observer.Expect('descending_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('descending_cur', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.Ascending(false) then First on the NRC self-filled part, the
    //   host's OK action logs 'R:R3;'.
    [Test]
    procedure NRC_CardNoRow_DescendingThenFirst_OK()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('descending', H, Act::PartDescending, '');
        Read82125('descending_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('descending', 'ok');
        Observer.Expect('descending_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('descending_cur', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the host's Filter.SetFilter("No.", 'H') then the part's First on the NRC
    //   self-filled part, the host's Close logs nothing.
    [Test]
    procedure NRC_CardNoRow_HostFilterThenFirst_Close()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('hostfilter', H, Act::HostFilterNo, 'H');
        Read82125('hostfilter_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('hostfilter', 'ok');
        Observer.Expect('hostfilter_log', '');
        Observer.Expect('hostfilter_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the host's Filter.SetFilter("No.", 'H') then the part's First on the NRC
    //   self-filled part, the host's OK action logs nothing.
    [Test]
    procedure NRC_CardNoRow_HostFilterThenFirst_OK()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('hostfilter', H, Act::HostFilterNo, 'H');
        Read82125('hostfilter_cur', H, Act::Current);
        Call82125('first', H, Act::First, '');
        Read82125('first_cur', H, Act::Current);
        Call82125('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('hostfilter', 'ok');
        Observer.Expect('hostfilter_log', '');
        Observer.Expect('hostfilter_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Next then Filter.SetFilter("No.", 'R2..R3') on the NRC self-filled
    //   part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRC_CardNoRow_NextThenPartFilter_Close()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('next', H, Act::Next, '');
        Read82125('next_cur', H, Act::Current);
        Call82125('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82125('filter_cur', H, Act::Current);
        Call82125('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Next then Filter.SetFilter("No.", 'R2..R3') on the NRC self-filled
    //   part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRC_CardNoRow_NextThenPartFilter_OK()
    var
        H: TestPage "LT NCQ NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82125('current', H, Act::Current);
        Call82125('next', H, Act::Next, '');
        Read82125('next_cur', H, Act::Current);
        Call82125('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82125('filter_cur', H, Act::Current);
        Call82125('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First on the NRH stored part, the host's Close logs nothing.
    [Test]
    procedure NRHStored_CardNoRow_Sequence1_Close()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First on the NRH stored part, the host's OK action logs nothing.
    [Test]
    procedure NRHStored_CardNoRow_Sequence1_OK()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next on the NRH stored part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence2_Close()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next on the NRH stored part, the host's OK action logs
    //   'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence2_OK()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last on the NRH stored part, the host's Close logs
    //   'R:R3;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence3_Close()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last on the NRH stored part, the host's OK action logs
    //   'R:R3;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence3_OK()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous on the NRH stored part, the host's
    //   Close logs 'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence4_Close()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('previous', H, Act::Previous, '');
        Read82127('previous_cur', H, Act::Current);
        Call82127('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous on the NRH stored part, the host's OK
    //   action logs 'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence4_OK()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('previous', H, Act::Previous, '');
        Read82127('previous_cur', H, Act::Current);
        Call82127('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2') on the NRH stored part,
    //   the host's Close logs 'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence5_Close()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('previous', H, Act::Previous, '');
        Read82127('previous_cur', H, Act::Current);
        Call82127('gotokey', H, Act::GoToKey, 'R2');
        Read82127('gotokey_cur', H, Act::Current);
        Call82127('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2') on the NRH stored part,
    //   the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence5_OK()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('previous', H, Act::Previous, '');
        Read82127('previous_cur', H, Act::Current);
        Call82127('gotokey', H, Act::GoToKey, 'R2');
        Read82127('gotokey_cur', H, Act::Current);
        Call82127('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3') on the NRH stored part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence6_Close()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('previous', H, Act::Previous, '');
        Read82127('previous_cur', H, Act::Current);
        Call82127('gotokey', H, Act::GoToKey, 'R2');
        Read82127('gotokey_cur', H, Act::Current);
        Call82127('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82127('filter_cur', H, Act::Current);
        Call82127('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3') on the NRH stored part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence6_OK()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('previous', H, Act::Previous, '');
        Read82127('previous_cur', H, Act::Current);
        Call82127('gotokey', H, Act::GoToKey, 'R2');
        Read82127('gotokey_cur', H, Act::Current);
        Call82127('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82127('filter_cur', H, Act::Current);
        Call82127('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3'), First on the NRH stored part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence7_Close()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('previous', H, Act::Previous, '');
        Read82127('previous_cur', H, Act::Current);
        Call82127('gotokey', H, Act::GoToKey, 'R2');
        Read82127('gotokey_cur', H, Act::Current);
        Call82127('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82127('filter_cur', H, Act::Current);
        Call82127('first2', H, Act::First, '');
        Read82127('first2_cur', H, Act::Current);
        Call82127('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first2', 'Yes');
        Observer.Expect('first2_log', '');
        Observer.Expect('first2_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3'), First on the NRH stored part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRHStored_CardNoRow_Sequence7_OK()
    var
        H: TestPage "LT NCQ NRH CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read82127('current', H, Act::Current);
        Call82127('first', H, Act::First, '');
        Read82127('first_cur', H, Act::Current);
        Call82127('next', H, Act::Next, '');
        Read82127('next_cur', H, Act::Current);
        Call82127('last', H, Act::Last, '');
        Read82127('last_cur', H, Act::Current);
        Call82127('previous', H, Act::Previous, '');
        Read82127('previous_cur', H, Act::Current);
        Call82127('gotokey', H, Act::GoToKey, 'R2');
        Read82127('gotokey_cur', H, Act::Current);
        Call82127('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82127('filter_cur', H, Act::Current);
        Call82127('first2', H, Act::First, '');
        Read82127('first2_cur', H, Act::Current);
        Call82127('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first2', 'Yes');
        Observer.Expect('first2_log', '');
        Observer.Expect('first2_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First on the NRX stored part, the host's Close logs nothing.
    [Test]
    procedure NRXStored_CardNoRow_Sequence1_Close()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First on the NRX stored part, the host's OK action logs nothing.
    [Test]
    procedure NRXStored_CardNoRow_Sequence1_OK()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next on the NRX stored part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence2_Close()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next on the NRX stored part, the host's OK action logs
    //   'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence2_OK()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last on the NRX stored part, the host's Close logs
    //   'R:R3;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence3_Close()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last on the NRX stored part, the host's OK action logs
    //   'R:R3;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence3_OK()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous on the NRX stored part, the host's
    //   Close logs 'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence4_Close()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('previous', H, Act::Previous, '');
        Read82129('previous_cur', H, Act::Current);
        Call82129('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous on the NRX stored part, the host's OK
    //   action logs 'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence4_OK()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('previous', H, Act::Previous, '');
        Read82129('previous_cur', H, Act::Current);
        Call82129('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2') on the NRX stored part,
    //   the host's Close logs 'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence5_Close()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('previous', H, Act::Previous, '');
        Read82129('previous_cur', H, Act::Current);
        Call82129('gotokey', H, Act::GoToKey, 'R2');
        Read82129('gotokey_cur', H, Act::Current);
        Call82129('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2') on the NRX stored part,
    //   the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence5_OK()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('previous', H, Act::Previous, '');
        Read82129('previous_cur', H, Act::Current);
        Call82129('gotokey', H, Act::GoToKey, 'R2');
        Read82129('gotokey_cur', H, Act::Current);
        Call82129('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3') on the NRX stored part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence6_Close()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('previous', H, Act::Previous, '');
        Read82129('previous_cur', H, Act::Current);
        Call82129('gotokey', H, Act::GoToKey, 'R2');
        Read82129('gotokey_cur', H, Act::Current);
        Call82129('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82129('filter_cur', H, Act::Current);
        Call82129('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3') on the NRX stored part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence6_OK()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('previous', H, Act::Previous, '');
        Read82129('previous_cur', H, Act::Current);
        Call82129('gotokey', H, Act::GoToKey, 'R2');
        Read82129('gotokey_cur', H, Act::Current);
        Call82129('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82129('filter_cur', H, Act::Current);
        Call82129('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3'), First on the NRX stored part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence7_Close()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('previous', H, Act::Previous, '');
        Read82129('previous_cur', H, Act::Current);
        Call82129('gotokey', H, Act::GoToKey, 'R2');
        Read82129('gotokey_cur', H, Act::Current);
        Call82129('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82129('filter_cur', H, Act::Current);
        Call82129('first2', H, Act::First, '');
        Read82129('first2_cur', H, Act::Current);
        Call82129('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first2', 'Yes');
        Observer.Expect('first2_log', '');
        Observer.Expect('first2_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3'), First on the NRX stored part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRXStored_CardNoRow_Sequence7_OK()
    var
        H: TestPage "LT NCQ NRX CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82129('current', H, Act::Current);
        Call82129('first', H, Act::First, '');
        Read82129('first_cur', H, Act::Current);
        Call82129('next', H, Act::Next, '');
        Read82129('next_cur', H, Act::Current);
        Call82129('last', H, Act::Last, '');
        Read82129('last_cur', H, Act::Current);
        Call82129('previous', H, Act::Previous, '');
        Read82129('previous_cur', H, Act::Current);
        Call82129('gotokey', H, Act::GoToKey, 'R2');
        Read82129('gotokey_cur', H, Act::Current);
        Call82129('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82129('filter_cur', H, Act::Current);
        Call82129('first2', H, Act::First, '');
        Read82129('first2_cur', H, Act::Current);
        Call82129('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first2', 'Yes');
        Observer.Expect('first2_log', '');
        Observer.Expect('first2_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First on the NRC stored part, the host's Close logs nothing.
    [Test]
    procedure NRCStored_CardNoRow_Sequence1_Close()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First on the NRC stored part, the host's OK action logs nothing.
    [Test]
    procedure NRCStored_CardNoRow_Sequence1_OK()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next on the NRC stored part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence2_Close()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next on the NRC stored part, the host's OK action logs
    //   'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence2_OK()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last on the NRC stored part, the host's Close logs
    //   'R:R3;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence3_Close()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last on the NRC stored part, the host's OK action logs
    //   'R:R3;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence3_OK()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous on the NRC stored part, the host's
    //   Close logs 'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence4_Close()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('previous', H, Act::Previous, '');
        Read82131('previous_cur', H, Act::Current);
        Call82131('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous on the NRC stored part, the host's OK
    //   action logs 'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence4_OK()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('previous', H, Act::Previous, '');
        Read82131('previous_cur', H, Act::Current);
        Call82131('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2') on the NRC stored part,
    //   the host's Close logs 'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence5_Close()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('previous', H, Act::Previous, '');
        Read82131('previous_cur', H, Act::Current);
        Call82131('gotokey', H, Act::GoToKey, 'R2');
        Read82131('gotokey_cur', H, Act::Current);
        Call82131('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2') on the NRC stored part,
    //   the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence5_OK()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('previous', H, Act::Previous, '');
        Read82131('previous_cur', H, Act::Current);
        Call82131('gotokey', H, Act::GoToKey, 'R2');
        Read82131('gotokey_cur', H, Act::Current);
        Call82131('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3') on the NRC stored part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence6_Close()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('previous', H, Act::Previous, '');
        Read82131('previous_cur', H, Act::Current);
        Call82131('gotokey', H, Act::GoToKey, 'R2');
        Read82131('gotokey_cur', H, Act::Current);
        Call82131('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82131('filter_cur', H, Act::Current);
        Call82131('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3') on the NRC stored part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence6_OK()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('previous', H, Act::Previous, '');
        Read82131('previous_cur', H, Act::Current);
        Call82131('gotokey', H, Act::GoToKey, 'R2');
        Read82131('gotokey_cur', H, Act::Current);
        Call82131('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82131('filter_cur', H, Act::Current);
        Call82131('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3'), First on the NRC stored part, the host's Close logs 'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence7_Close()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('previous', H, Act::Previous, '');
        Read82131('previous_cur', H, Act::Current);
        Call82131('gotokey', H, Act::GoToKey, 'R2');
        Read82131('gotokey_cur', H, Act::Current);
        Call82131('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82131('filter_cur', H, Act::Current);
        Call82131('first2', H, Act::First, '');
        Read82131('first2_cur', H, Act::Current);
        Call82131('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first2', 'Yes');
        Observer.Expect('first2_log', '');
        Observer.Expect('first2_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.",
    //   'R2..R3'), First on the NRC stored part, the host's OK action logs 'R:R2;'.
    [Test]
    procedure NRCStored_CardNoRow_Sequence7_OK()
    var
        H: TestPage "LT NCQ NRC CardStored";
    begin
        Initialize();
        ClearLogs();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read82131('current', H, Act::Current);
        Call82131('first', H, Act::First, '');
        Read82131('first_cur', H, Act::Current);
        Call82131('next', H, Act::Next, '');
        Read82131('next_cur', H, Act::Current);
        Call82131('last', H, Act::Last, '');
        Read82131('last_cur', H, Act::Current);
        Call82131('previous', H, Act::Previous, '');
        Read82131('previous_cur', H, Act::Current);
        Call82131('gotokey', H, Act::GoToKey, 'R2');
        Read82131('gotokey_cur', H, Act::Current);
        Call82131('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82131('filter_cur', H, Act::Current);
        Call82131('first2', H, Act::First, '');
        Read82131('first2_cur', H, Act::Current);
        Call82131('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R2');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('gotokey_log', '');
        Observer.Expect('gotokey_cur', 'R2');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('first2', 'Yes');
        Observer.Expect('first2_log', '');
        Observer.Expect('first2_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after no call on the part with an OnAfterGetCurrRecord, the host's Close logs
    //   nothing.
    [Test]
    procedure NRXCur_CardNoRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCQ NRX CardCur";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82133('current', H, Act::Current);
        Call82133('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after no call on the part with an OnAfterGetCurrRecord, the host's OK action logs
    //   nothing.
    [Test]
    procedure NRXCur_CardNoRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCQ NRX CardCur";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82133('current', H, Act::Current);
        Call82133('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') on the part with an
    //   OnAfterGetCurrRecord, the host's Close logs nothing.
    [Test]
    procedure NRXCur_CardNoRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCQ NRX CardCur";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82133('current', H, Act::Current);
        Call82133('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82133('filter_cur', H, Act::Current);
        Call82133('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;F:==Yes;R:R2;C:R2;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R2..R3') on the part with an
    //   OnAfterGetCurrRecord, the host's OK action logs nothing.
    [Test]
    procedure NRXCur_CardNoRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCQ NRX CardCur";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82133('current', H, Act::Current);
        Call82133('filter', H, Act::PartFilterNo, 'R2..R3');
        Read82133('filter_cur', H, Act::Current);
        Call82133('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;F:==Yes;R:R2;C:R2;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R1|R2') on the part with an
    //   OnAfterGetCurrRecord, the host's Close logs nothing.
    [Test]
    procedure NRXCur_CardNoRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCQ NRX CardCur";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82133('current', H, Act::Current);
        Call82133('filter', H, Act::PartFilterNo, 'R1|R2');
        Read82133('filter_cur', H, Act::Current);
        Call82133('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;R:R1;F:==Yes;R:R1;C:R1;');
        Observer.Expect('filter_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter("No.", 'R1|R2') on the part with an
    //   OnAfterGetCurrRecord, the host's OK action logs nothing.
    [Test]
    procedure NRXCur_CardNoRow_PartFilterStays_OK()
    var
        H: TestPage "LT NCQ NRX CardCur";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82133('current', H, Act::Current);
        Call82133('filter', H, Act::PartFilterNo, 'R1|R2');
        Read82133('filter_cur', H, Act::Current);
        Call82133('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;R:R1;F:==Yes;R:R1;C:R1;');
        Observer.Expect('filter_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter(Name, 'bravo|charlie') on the part with an
    //   OnAfterGetCurrRecord, the host's Close logs nothing.
    [Test]
    procedure NRXCur_CardNoRow_PartFilterName_Close()
    var
        H: TestPage "LT NCQ NRX CardCur";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82133('current', H, Act::Current);
        Call82133('filter', H, Act::PartFilterName, 'bravo|charlie');
        Read82133('filter_cur', H, Act::Current);
        Call82133('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;F:==Yes;R:R2;C:R2;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    // CLAIM: on the Card host with no row, after the part's Filter.SetFilter(Name, 'bravo|charlie') on the part with an
    //   OnAfterGetCurrRecord, the host's OK action logs nothing.
    [Test]
    procedure NRXCur_CardNoRow_PartFilterName_OK()
    var
        H: TestPage "LT NCQ NRX CardCur";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read82133('current', H, Act::Current);
        Call82133('filter', H, Act::PartFilterName, 'bravo|charlie');
        Read82133('filter_cur', H, Act::Current);
        Call82133('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:==Yes;R:R1;C:R1;');
        Observer.Expect('current', 'R1');
        Observer.Expect('filter', 'ok');
        Observer.Expect('filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;F:==Yes;R:R2;C:R2;');
        Observer.Expect('filter_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;
}
