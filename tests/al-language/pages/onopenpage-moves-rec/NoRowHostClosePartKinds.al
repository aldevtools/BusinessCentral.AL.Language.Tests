// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 84250, 84253, 84256 and 84259, codeunits 84251, 84254, 84257 and 84260
//   (logs), pages 84252, 84255, 84258 and 84261 - 84269, test codeunit 84201 (writer NCP)
// local object: the parts' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord are under test; each log must be a
//   SingleInstance codeunit of its own, so the parts and logs are copies with own ids
// singleinstance-shared-on-purpose: each Scope_..._A test leaves its host open as it ends, so its TestPage leaves scope and the part
//   logs into "LT NCP <part> Log"; the next test, Scope_..._B, reads that log. That is the measurement: each A and its B must stay
//   together and in this order. Every other test clears the four logs right after Initialize().
// Probe: al-runner issues 10655 and 10682 (PR 10724): NoRowHostClose.al's Close, OK and end-of-test cells on the four parts that
//   NoRowHostNeighbors.al, NoRowHostNeighborsMore.al, NoRowHostCalls.al and OpenFirstRowWhich.al use, after the calls of the cells
//   of NoRowHostNeighbors.al and NoRowHostNeighborsMore.al that close their host after a call on the part.
// Facts: four parts, each with its row table and its log, copied line for line with own ids and names: OFR (84250 - 84252) is table
//   68770, codeunit 68771 and page 68773 of OpenFirstRowWhich.al; NRH (84253 - 84255) is 68787, 68788 and 68789 of
//   NoRowHostNeighbors.al; NRX (84256 - 84258) is 68581, 68582 and 68583 of NoRowHostNeighborsMore.al; NRC (84259 - 84261) is 67227,
//   67228 and 67229 of NoRowHostCalls.al. Each part is a ListPart over a temporary table whose OnOpenPage inserts R1 alpha, R2 bravo,
//   R3 charlie and calls Rec.FindFirst() (the OFR log in mode FirstRow); OnFindRecord logs F:<Which>=<found>, OnNextRecord
//   N:<steps>=<moved>, OnAfterGetRecord R:<No.>. For each part, two hosts over a temporary table of the part's row table, each with
//   a field HostNo and the part unlinked: a Card host with no row and no trigger (CardNoRow), and a Document host whose OnOpenPage
//   inserts H (DocRow) (84262 - 84269).
//   Each cell opens its host, closes it, takes the log as 'pre', opens it again ('open', the log of the open; 'current', the part's
//   No.), makes its calls, then ends. A call observes its answer (or its error) and its log as <name> and <name>_log, and most then
//   read the part's No. as <name>_cur (as the cells of NoRowHostNeighbors.al read 'after'). The calls: none (ReadsOnly);
//   Filter.SetFilter("No.", 'R2..R3') (PartFilterMoves), ('R1|R2') (PartFilterStays); Filter.SetFilter(Name, 'bravo|charlie')
//   (PartFilterName); First; Next; Last; Previous; GoToKey('R2'); Filter.SetCurrentKey("No.") then Last; Filter.Ascending(false)
//   (Descending); the host's Filter.SetFilter("No.", 'H') (HostFilter); First then Filter.SetFilter("No.", 'R2..R3')
//   (FirstThenPartFilter, with no read between them). The cell ends with the host's Close (observed as 'close' and 'close_log') or
//   with its OK action (H.OK().Invoke(), 'ok' and 'ok_log'). Every call and read runs in a TryFunction: an error is observed with
//   ObserveError and the cell goes on.
//   Scope_<part>_<host>_<calls>_A makes the same opens and calls with no observation, then clears its part's log, adds A:end and
//   ends with the host open; Scope_<part>_<host>_<calls>_B, the next test, observes that log as 'log'.
// Not measured (kept fixed by every cell): hosts other than these two (NoRowHostClose.al has the others with the NRC part); a part
//   over the normal table; a linked part; opens other than OpenView; the first open of a page in the session; a Close or OK with
//   no earlier open and close; calls other than these; part types other than ListPart.
// Result (27.5, 28.5, 29.0 alike): the four parts read the same in every cell, on the Card host with no row as on the Document
//   host with a row, and the OK action logs what the Close logs. Each open reads
//   F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0; and shows R1. After the calls, the Close (or OK) answers ok and logs at
//   most one R:<No.>, with no find and no step: nothing after no call, First, Previous, Filter.SetCurrentKey then Last, or the
//   host's filter; R:R2; after Next, GoToKey('R2'), the filter 'R2..R3', the filter on Name and First then the filter 'R2..R3';
//   R:R1; after the filter 'R1|R2'; R:R3; after Last and Ascending(false). A test that ends with its host open logs the same as it
//   ends: the next test reads A:end; then that R:<No.> (nothing more after no call or First).
// BC versions: 27, 28, 29

table 84250 "LT NCP OFR Row"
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

codeunit 84251 "LT NCP OFR Log"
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

    procedure Fill(var Row: Record "LT NCP OFR Row")
    var
        Buffer: Record "LT NCP OFR Row" temporary;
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

    procedure Position(var Row: Record "LT NCP OFR Row")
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

    procedure InsertRows(var Row: Record "LT NCP OFR Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT NCP OFR Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
        if No = 'R1' then
            FirstRowId := Row.SystemId;
    end;

    procedure Find(var Row: Record "LT NCP OFR Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NCP OFR Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// OpenFirstRowWhich.al's part 68773, line for line.
page 84252 "LT NCP OFR Part"
{
    PageType = ListPart;
    SourceTable = "LT NCP OFR Row";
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
        Log: Codeunit "LT NCP OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCP OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCP OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCP OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT NCP OFR Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure UpdateNoSave()
    var
        Log: Codeunit "LT NCP OFR Log";
    begin
        Log.Add('P:Update');
        CurrPage.Update(false);
    end;
}

table 84253 "LT NCP NRH Row"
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

codeunit 84254 "LT NCP NRH Log"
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

    procedure InsertRows(var Row: Record "LT NCP NRH Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT NCP NRH Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NCP NRH Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NCP NRH Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// NoRowHostNeighbors.al's part 68789, line for line.
page 84255 "LT NCP NRH Part"
{
    PageType = ListPart;
    SourceTable = "LT NCP NRH Row";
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
        Log: Codeunit "LT NCP NRH Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCP NRH Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCP NRH Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCP NRH Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

table 84256 "LT NCP NRX Row"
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

codeunit 84257 "LT NCP NRX Log"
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

    procedure InsertRows(var Row: Record "LT NCP NRX Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    procedure InsertOne(var Row: Record "LT NCP NRX Row")
    begin
        Insert(Row, 'R1', 'alpha');
    end;

    procedure InsertSixty(var Row: Record "LT NCP NRX Row")
    var
        i: Integer;
    begin
        for i := 1 to 60 do
            Insert(Row, 'R' + Format(i, 0, '<Integer,2><Filler Character,0>'), 'n' + Format(i));
    end;

    local procedure Insert(var Row: Record "LT NCP NRX Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NCP NRX Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NCP NRX Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// NoRowHostNeighborsMore.al's part 68583, line for line.
page 84258 "LT NCP NRX Part"
{
    PageType = ListPart;
    SourceTable = "LT NCP NRX Row";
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
        Log: Codeunit "LT NCP NRX Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCP NRX Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCP NRX Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCP NRX Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

table 84259 "LT NCP NRC Row"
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

codeunit 84260 "LT NCP NRC Log"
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
    procedure Fill(var Row: Record "LT NCP NRC Row")
    begin
        if OneRow then begin
            Insert(Row, 'R1', 'alpha');
            exit;
        end;
        InsertRows(Row);
        Row.FindFirst();
    end;

    procedure InsertRows(var Row: Record "LT NCP NRC Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    procedure Insert(var Row: Record "LT NCP NRC Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NCP NRC Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NCP NRC Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// NoRowHostCalls.al's part 67229, line for line.
page 84261 "LT NCP NRC Part"
{
    PageType = ListPart;
    SourceTable = "LT NCP NRC Row";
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
        Log: Codeunit "LT NCP NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCP NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCP NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCP NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A Card host with no row and no trigger, with the OFR part unlinked.
page 84262 "LT NCP OFR CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NCP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCP OFR Part") { ApplicationArea = All; }
        }
    }
}

// A Document host with a row (its OnOpenPage inserts H), with the OFR part unlinked.
page 84263 "LT NCP OFR DocRow"
{
    PageType = Document;
    SourceTable = "LT NCP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCP OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A Card host with no row and no trigger, with the NRH part unlinked.
page 84264 "LT NCP NRH CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NCP NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCP NRH Part") { ApplicationArea = All; }
        }
    }
}

// A Document host with a row (its OnOpenPage inserts H), with the NRH part unlinked.
page 84265 "LT NCP NRH DocRow"
{
    PageType = Document;
    SourceTable = "LT NCP NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCP NRH Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A Card host with no row and no trigger, with the NRX part unlinked.
page 84266 "LT NCP NRX CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NCP NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCP NRX Part") { ApplicationArea = All; }
        }
    }
}

// A Document host with a row (its OnOpenPage inserts H), with the NRX part unlinked.
page 84267 "LT NCP NRX DocRow"
{
    PageType = Document;
    SourceTable = "LT NCP NRX Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCP NRX Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A Card host with no row and no trigger, with the NRC part unlinked.
page 84268 "LT NCP NRC CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NCP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCP NRC Part") { ApplicationArea = All; }
        }
    }
}

// A Document host with a row (its OnOpenPage inserts H), with the NRC part unlinked.
page 84269 "LT NCP NRC DocRow"
{
    PageType = Document;
    SourceTable = "LT NCP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCP NRC Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

codeunit 84201 "LT NCP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        OfrLog: Codeunit "LT NCP OFR Log";
        NrhLog: Codeunit "LT NCP NRH Log";
        NrxLog: Codeunit "LT NCP NRX Log";
        NrcLog: Codeunit "LT NCP NRC Log";
        OfrMode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared;
        Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction;

    // Keeps the logs: a Scope_..._B test reads what the test before it left. The row tables are temporary in every page; they are
    // emptied here as well.
    local procedure Initialize()
    var
        OfrRow: Record "LT NCP OFR Row";
        NrhRow: Record "LT NCP NRH Row";
        NrxRow: Record "LT NCP NRX Row";
        NrcRow: Record "LT NCP NRC Row";
    begin
        OfrRow.DeleteAll();
        NrhRow.DeleteAll();
        NrxRow.DeleteAll();
        NrcRow.DeleteAll();
        Clear(Observer);
    end;

    // Clears the four logs; every test but the Scope_..._B ones calls it right after Initialize().
    local procedure ClearLogs()
    begin
        OfrLog.Clear();
        OfrLog.SetMode(OfrMode::FirstRow);
        NrhLog.Clear();
        NrxLog.Clear();
        NrcLog.Clear();
    end;

    local procedure TakeOfr() Taken: Text
    begin
        Taken := OfrLog.Dump();
        OfrLog.Clear();
    end;

    [TryFunction]
    local procedure TryStep84262(var H: TestPage "LT NCP OFR CardNoRow"; Act: Option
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
    local procedure Call84262(Name: Text; var H: TestPage "LT NCP OFR CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84262(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', TakeOfr());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read84262(Name: Text; var H: TestPage "LT NCP OFR CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84262(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call of a Scope_..._A test: no observation; an error is added to the log as A:error.
    local procedure Act84262(var H: TestPage "LT NCP OFR CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        if not TryStep84262(H, Act, Arg, Result) then
            OfrLog.Add('A:error');
    end;

    [TryFunction]
    local procedure TryStep84263(var H: TestPage "LT NCP OFR DocRow"; Act: Option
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
    local procedure Call84263(Name: Text; var H: TestPage "LT NCP OFR DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84263(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', TakeOfr());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read84263(Name: Text; var H: TestPage "LT NCP OFR DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84263(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call of a Scope_..._A test: no observation; an error is added to the log as A:error.
    local procedure Act84263(var H: TestPage "LT NCP OFR DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        if not TryStep84263(H, Act, Arg, Result) then
            OfrLog.Add('A:error');
    end;

    [TryFunction]
    local procedure TryStep84264(var H: TestPage "LT NCP NRH CardNoRow"; Act: Option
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
    local procedure Call84264(Name: Text; var H: TestPage "LT NCP NRH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84264(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrhLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read84264(Name: Text; var H: TestPage "LT NCP NRH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84264(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call of a Scope_..._A test: no observation; an error is added to the log as A:error.
    local procedure Act84264(var H: TestPage "LT NCP NRH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        if not TryStep84264(H, Act, Arg, Result) then
            NrhLog.Add('A:error');
    end;

    [TryFunction]
    local procedure TryStep84265(var H: TestPage "LT NCP NRH DocRow"; Act: Option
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
    local procedure Call84265(Name: Text; var H: TestPage "LT NCP NRH DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84265(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrhLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read84265(Name: Text; var H: TestPage "LT NCP NRH DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84265(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call of a Scope_..._A test: no observation; an error is added to the log as A:error.
    local procedure Act84265(var H: TestPage "LT NCP NRH DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        if not TryStep84265(H, Act, Arg, Result) then
            NrhLog.Add('A:error');
    end;

    [TryFunction]
    local procedure TryStep84266(var H: TestPage "LT NCP NRX CardNoRow"; Act: Option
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
    local procedure Call84266(Name: Text; var H: TestPage "LT NCP NRX CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84266(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrxLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read84266(Name: Text; var H: TestPage "LT NCP NRX CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84266(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call of a Scope_..._A test: no observation; an error is added to the log as A:error.
    local procedure Act84266(var H: TestPage "LT NCP NRX CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        if not TryStep84266(H, Act, Arg, Result) then
            NrxLog.Add('A:error');
    end;

    [TryFunction]
    local procedure TryStep84267(var H: TestPage "LT NCP NRX DocRow"; Act: Option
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
    local procedure Call84267(Name: Text; var H: TestPage "LT NCP NRX DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84267(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrxLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read84267(Name: Text; var H: TestPage "LT NCP NRX DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84267(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call of a Scope_..._A test: no observation; an error is added to the log as A:error.
    local procedure Act84267(var H: TestPage "LT NCP NRX DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        if not TryStep84267(H, Act, Arg, Result) then
            NrxLog.Add('A:error');
    end;

    [TryFunction]
    local procedure TryStep84268(var H: TestPage "LT NCP NRC CardNoRow"; Act: Option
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
    local procedure Call84268(Name: Text; var H: TestPage "LT NCP NRC CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84268(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrcLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read84268(Name: Text; var H: TestPage "LT NCP NRC CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84268(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call of a Scope_..._A test: no observation; an error is added to the log as A:error.
    local procedure Act84268(var H: TestPage "LT NCP NRC CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        if not TryStep84268(H, Act, Arg, Result) then
            NrcLog.Add('A:error');
    end;

    [TryFunction]
    local procedure TryStep84269(var H: TestPage "LT NCP NRC DocRow"; Act: Option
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
    local procedure Call84269(Name: Text; var H: TestPage "LT NCP NRC DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84269(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', NrcLog.Take());
    end;

    // Observes a read with no log of its own (the part's current row).
    local procedure Read84269(Name: Text; var H: TestPage "LT NCP NRC DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84269(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call of a Scope_..._A test: no observation; an error is added to the log as A:error.
    local procedure Act84269(var H: TestPage "LT NCP NRC DocRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,Close,OKAction; Arg: Text)
    var
        Result: Text;
    begin
        if not TryStep84269(H, Act, Arg, Result) then
            NrcLog.Add('A:error');
    end;

    [Test]
    procedure OFR_CardNoRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartFilterNo, 'R2..R3');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartFilterNo, 'R2..R3');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartFilterNo, 'R1|R2');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_PartFilterStays_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartFilterNo, 'R1|R2');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_PartFilterName_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_PartFilterName_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_First_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::First, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_First_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::First, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_Next_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::Next, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_Next_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::Next, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_Last_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::Last, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_Last_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::Last, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_Previous_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::Previous, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_Previous_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::Previous, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_GoToKey_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::GoToKey, 'R2');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_GoToKey_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::GoToKey, 'R2');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartCurrentKey, '');
        Call84262('call2', H, Act::Last, '');
        Read84262('call2_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_SetCurrentKeyThenLast_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartCurrentKey, '');
        Call84262('call2', H, Act::Last, '');
        Read84262('call2_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_Descending_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartDescending, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_Descending_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::PartDescending, '');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_HostFilter_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::HostFilterNo, 'H');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_HostFilter_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('call', H, Act::HostFilterNo, 'H');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_FirstThenPartFilter_Close()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('first', H, Act::First, '');
        Call84262('call', H, Act::PartFilterNo, 'R2..R3');
        Read84262('call_cur', H, Act::Current);
        Call84262('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardNoRow_FirstThenPartFilter_OK()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84262('current', H, Act::Current);
        Call84262('first', H, Act::First, '');
        Call84262('call', H, Act::PartFilterNo, 'R2..R3');
        Read84262('call_cur', H, Act::Current);
        Call84262('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartFilterNo, 'R2..R3');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartFilterNo, 'R2..R3');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartFilterNo, 'R1|R2');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_PartFilterStays_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartFilterNo, 'R1|R2');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_PartFilterName_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_PartFilterName_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_First_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::First, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_First_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::First, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_Next_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::Next, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_Next_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::Next, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_Last_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::Last, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_Last_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::Last, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_Previous_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::Previous, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_Previous_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::Previous, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_GoToKey_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::GoToKey, 'R2');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_GoToKey_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::GoToKey, 'R2');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartCurrentKey, '');
        Call84263('call2', H, Act::Last, '');
        Read84263('call2_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_SetCurrentKeyThenLast_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartCurrentKey, '');
        Call84263('call2', H, Act::Last, '');
        Read84263('call2_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_Descending_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartDescending, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_Descending_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::PartDescending, '');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_HostFilter_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::HostFilterNo, 'H');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_HostFilter_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('call', H, Act::HostFilterNo, 'H');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_FirstThenPartFilter_Close()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('first', H, Act::First, '');
        Call84263('call', H, Act::PartFilterNo, 'R2..R3');
        Read84263('call_cur', H, Act::Current);
        Call84263('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_DocRow_FirstThenPartFilter_OK()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        Read84263('current', H, Act::Current);
        Call84263('first', H, Act::First, '');
        Call84263('call', H, Act::PartFilterNo, 'R2..R3');
        Read84263('call_cur', H, Act::Current);
        Call84263('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartFilterNo, 'R2..R3');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartFilterNo, 'R2..R3');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartFilterNo, 'R1|R2');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_PartFilterStays_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartFilterNo, 'R1|R2');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_PartFilterName_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_PartFilterName_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_First_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::First, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_First_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::First, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_Next_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::Next, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_Next_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::Next, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_Last_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::Last, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_Last_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::Last, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_Previous_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::Previous, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_Previous_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::Previous, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_GoToKey_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::GoToKey, 'R2');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_GoToKey_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::GoToKey, 'R2');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartCurrentKey, '');
        Call84264('call2', H, Act::Last, '');
        Read84264('call2_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_SetCurrentKeyThenLast_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartCurrentKey, '');
        Call84264('call2', H, Act::Last, '');
        Read84264('call2_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_Descending_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartDescending, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_Descending_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::PartDescending, '');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_HostFilter_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::HostFilterNo, 'H');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_HostFilter_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('call', H, Act::HostFilterNo, 'H');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_FirstThenPartFilter_Close()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('first', H, Act::First, '');
        Call84264('call', H, Act::PartFilterNo, 'R2..R3');
        Read84264('call_cur', H, Act::Current);
        Call84264('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_CardNoRow_FirstThenPartFilter_OK()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84264('current', H, Act::Current);
        Call84264('first', H, Act::First, '');
        Call84264('call', H, Act::PartFilterNo, 'R2..R3');
        Read84264('call_cur', H, Act::Current);
        Call84264('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartFilterNo, 'R2..R3');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartFilterNo, 'R2..R3');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartFilterNo, 'R1|R2');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_PartFilterStays_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartFilterNo, 'R1|R2');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_PartFilterName_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_PartFilterName_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_First_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::First, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_First_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::First, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_Next_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::Next, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_Next_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::Next, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_Last_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::Last, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_Last_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::Last, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_Previous_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::Previous, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_Previous_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::Previous, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_GoToKey_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::GoToKey, 'R2');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_GoToKey_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::GoToKey, 'R2');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartCurrentKey, '');
        Call84265('call2', H, Act::Last, '');
        Read84265('call2_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_SetCurrentKeyThenLast_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartCurrentKey, '');
        Call84265('call2', H, Act::Last, '');
        Read84265('call2_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_Descending_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartDescending, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_Descending_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::PartDescending, '');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_HostFilter_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::HostFilterNo, 'H');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_HostFilter_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('call', H, Act::HostFilterNo, 'H');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_FirstThenPartFilter_Close()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('first', H, Act::First, '');
        Call84265('call', H, Act::PartFilterNo, 'R2..R3');
        Read84265('call_cur', H, Act::Current);
        Call84265('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRH_DocRow_FirstThenPartFilter_OK()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrhLog.Take());
        H.OpenView();
        Observer.Observe('open', NrhLog.Take());
        Read84265('current', H, Act::Current);
        Call84265('first', H, Act::First, '');
        Call84265('call', H, Act::PartFilterNo, 'R2..R3');
        Read84265('call_cur', H, Act::Current);
        Call84265('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartFilterNo, 'R2..R3');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartFilterNo, 'R2..R3');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartFilterNo, 'R1|R2');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_PartFilterStays_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartFilterNo, 'R1|R2');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_PartFilterName_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_PartFilterName_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_First_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::First, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_First_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::First, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_Next_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::Next, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_Next_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::Next, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_Last_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::Last, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_Last_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::Last, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_Previous_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::Previous, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_Previous_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::Previous, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_GoToKey_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::GoToKey, 'R2');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_GoToKey_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::GoToKey, 'R2');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartCurrentKey, '');
        Call84266('call2', H, Act::Last, '');
        Read84266('call2_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_SetCurrentKeyThenLast_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartCurrentKey, '');
        Call84266('call2', H, Act::Last, '');
        Read84266('call2_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_Descending_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartDescending, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_Descending_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::PartDescending, '');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_HostFilter_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::HostFilterNo, 'H');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_HostFilter_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('call', H, Act::HostFilterNo, 'H');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_FirstThenPartFilter_Close()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('first', H, Act::First, '');
        Call84266('call', H, Act::PartFilterNo, 'R2..R3');
        Read84266('call_cur', H, Act::Current);
        Call84266('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_CardNoRow_FirstThenPartFilter_OK()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84266('current', H, Act::Current);
        Call84266('first', H, Act::First, '');
        Call84266('call', H, Act::PartFilterNo, 'R2..R3');
        Read84266('call_cur', H, Act::Current);
        Call84266('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartFilterNo, 'R2..R3');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartFilterNo, 'R2..R3');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartFilterNo, 'R1|R2');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_PartFilterStays_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartFilterNo, 'R1|R2');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_PartFilterName_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_PartFilterName_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_First_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::First, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_First_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::First, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_Next_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::Next, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_Next_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::Next, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_Last_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::Last, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_Last_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::Last, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_Previous_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::Previous, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_Previous_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::Previous, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_GoToKey_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::GoToKey, 'R2');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_GoToKey_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::GoToKey, 'R2');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartCurrentKey, '');
        Call84267('call2', H, Act::Last, '');
        Read84267('call2_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_SetCurrentKeyThenLast_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartCurrentKey, '');
        Call84267('call2', H, Act::Last, '');
        Read84267('call2_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_Descending_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartDescending, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_Descending_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::PartDescending, '');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_HostFilter_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::HostFilterNo, 'H');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_HostFilter_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('call', H, Act::HostFilterNo, 'H');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_FirstThenPartFilter_Close()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('first', H, Act::First, '');
        Call84267('call', H, Act::PartFilterNo, 'R2..R3');
        Read84267('call_cur', H, Act::Current);
        Call84267('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRX_DocRow_FirstThenPartFilter_OK()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrxLog.Take());
        H.OpenView();
        Observer.Observe('open', NrxLog.Take());
        Read84267('current', H, Act::Current);
        Call84267('first', H, Act::First, '');
        Call84267('call', H, Act::PartFilterNo, 'R2..R3');
        Read84267('call_cur', H, Act::Current);
        Call84267('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartFilterNo, 'R2..R3');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartFilterNo, 'R2..R3');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartFilterNo, 'R1|R2');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_PartFilterStays_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartFilterNo, 'R1|R2');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_PartFilterName_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_PartFilterName_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_First_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::First, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_First_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::First, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_Next_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::Next, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_Next_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::Next, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_Last_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::Last, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_Last_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::Last, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_Previous_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::Previous, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_Previous_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::Previous, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_GoToKey_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::GoToKey, 'R2');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_GoToKey_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::GoToKey, 'R2');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartCurrentKey, '');
        Call84268('call2', H, Act::Last, '');
        Read84268('call2_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_SetCurrentKeyThenLast_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartCurrentKey, '');
        Call84268('call2', H, Act::Last, '');
        Read84268('call2_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_Descending_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartDescending, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_Descending_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::PartDescending, '');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_HostFilter_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::HostFilterNo, 'H');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_HostFilter_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('call', H, Act::HostFilterNo, 'H');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_FirstThenPartFilter_Close()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('first', H, Act::First, '');
        Call84268('call', H, Act::PartFilterNo, 'R2..R3');
        Read84268('call_cur', H, Act::Current);
        Call84268('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardNoRow_FirstThenPartFilter_OK()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84268('current', H, Act::Current);
        Call84268('first', H, Act::First, '');
        Call84268('call', H, Act::PartFilterNo, 'R2..R3');
        Read84268('call_cur', H, Act::Current);
        Call84268('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartFilterNo, 'R2..R3');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartFilterNo, 'R2..R3');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartFilterNo, 'R1|R2');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_PartFilterStays_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartFilterNo, 'R1|R2');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_PartFilterName_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_PartFilterName_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartFilterName, 'bravo|charlie');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_First_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::First, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_First_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::First, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_Next_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::Next, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_Next_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::Next, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_Last_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::Last, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_Last_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::Last, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_Previous_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::Previous, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_Previous_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::Previous, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_GoToKey_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::GoToKey, 'R2');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_GoToKey_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::GoToKey, 'R2');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartCurrentKey, '');
        Call84269('call2', H, Act::Last, '');
        Read84269('call2_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_SetCurrentKeyThenLast_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartCurrentKey, '');
        Call84269('call2', H, Act::Last, '');
        Read84269('call2_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_Descending_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartDescending, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_Descending_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::PartDescending, '');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_HostFilter_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::HostFilterNo, 'H');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_HostFilter_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('call', H, Act::HostFilterNo, 'H');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_FirstThenPartFilter_Close()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('first', H, Act::First, '');
        Call84269('call', H, Act::PartFilterNo, 'R2..R3');
        Read84269('call_cur', H, Act::Current);
        Call84269('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_DocRow_FirstThenPartFilter_OK()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        Read84269('current', H, Act::Current);
        Call84269('first', H, Act::First, '');
        Call84269('call', H, Act::PartFilterNo, 'R2..R3');
        Read84269('call_cur', H, Act::Current);
        Call84269('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_ReadsOnly_A()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_ReadsOnly_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_PartFilterMoves_A()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84262(H, Act::PartFilterNo, 'R2..R3');
        Act84262(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_PartFilterMoves_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_PartFilterName_A()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84262(H, Act::PartFilterName, 'bravo|charlie');
        Act84262(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_PartFilterName_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_First_A()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84262(H, Act::First, '');
        Act84262(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_First_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_Next_A()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84262(H, Act::Next, '');
        Act84262(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_Next_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_Last_A()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84262(H, Act::Last, '');
        Act84262(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_Last_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_FirstThenPartFilter_A()
    var
        H: TestPage "LT NCP OFR CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84262(H, Act::First, '');
        Act84262(H, Act::PartFilterNo, 'R2..R3');
        Act84262(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_CardNoRow_FirstThenPartFilter_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_DocRow_ReadsOnly_A()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_DocRow_ReadsOnly_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_DocRow_PartFilterMoves_A()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84263(H, Act::PartFilterNo, 'R2..R3');
        Act84263(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_DocRow_PartFilterMoves_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_DocRow_PartFilterName_A()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84263(H, Act::PartFilterName, 'bravo|charlie');
        Act84263(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_DocRow_PartFilterName_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_DocRow_First_A()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84263(H, Act::First, '');
        Act84263(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_DocRow_First_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_DocRow_Next_A()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84263(H, Act::Next, '');
        Act84263(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_DocRow_Next_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_DocRow_Last_A()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84263(H, Act::Last, '');
        Act84263(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_DocRow_Last_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_OFR_DocRow_FirstThenPartFilter_A()
    var
        H: TestPage "LT NCP OFR DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84263(H, Act::First, '');
        Act84263(H, Act::PartFilterNo, 'R2..R3');
        Act84263(H, Act::Current, '');
        OfrLog.Clear();
        OfrLog.Add('A:end');
    end;

    [Test]
    procedure Scope_OFR_DocRow_FirstThenPartFilter_B()
    begin
        Initialize();
        Observer.Observe('log', TakeOfr());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_ReadsOnly_A()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_ReadsOnly_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_PartFilterMoves_A()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84264(H, Act::PartFilterNo, 'R2..R3');
        Act84264(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_PartFilterMoves_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_PartFilterName_A()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84264(H, Act::PartFilterName, 'bravo|charlie');
        Act84264(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_PartFilterName_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_First_A()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84264(H, Act::First, '');
        Act84264(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_First_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_Next_A()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84264(H, Act::Next, '');
        Act84264(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_Next_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_Last_A()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84264(H, Act::Last, '');
        Act84264(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_Last_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_FirstThenPartFilter_A()
    var
        H: TestPage "LT NCP NRH CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84264(H, Act::First, '');
        Act84264(H, Act::PartFilterNo, 'R2..R3');
        Act84264(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_CardNoRow_FirstThenPartFilter_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_DocRow_ReadsOnly_A()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_DocRow_ReadsOnly_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_DocRow_PartFilterMoves_A()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84265(H, Act::PartFilterNo, 'R2..R3');
        Act84265(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_DocRow_PartFilterMoves_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_DocRow_PartFilterName_A()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84265(H, Act::PartFilterName, 'bravo|charlie');
        Act84265(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_DocRow_PartFilterName_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_DocRow_First_A()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84265(H, Act::First, '');
        Act84265(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_DocRow_First_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_DocRow_Next_A()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84265(H, Act::Next, '');
        Act84265(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_DocRow_Next_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_DocRow_Last_A()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84265(H, Act::Last, '');
        Act84265(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_DocRow_Last_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRH_DocRow_FirstThenPartFilter_A()
    var
        H: TestPage "LT NCP NRH DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84265(H, Act::First, '');
        Act84265(H, Act::PartFilterNo, 'R2..R3');
        Act84265(H, Act::Current, '');
        NrhLog.Clear();
        NrhLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRH_DocRow_FirstThenPartFilter_B()
    begin
        Initialize();
        Observer.Observe('log', NrhLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_ReadsOnly_A()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_ReadsOnly_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_PartFilterMoves_A()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84266(H, Act::PartFilterNo, 'R2..R3');
        Act84266(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_PartFilterMoves_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_PartFilterName_A()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84266(H, Act::PartFilterName, 'bravo|charlie');
        Act84266(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_PartFilterName_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_First_A()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84266(H, Act::First, '');
        Act84266(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_First_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_Next_A()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84266(H, Act::Next, '');
        Act84266(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_Next_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_Last_A()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84266(H, Act::Last, '');
        Act84266(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_Last_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_FirstThenPartFilter_A()
    var
        H: TestPage "LT NCP NRX CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84266(H, Act::First, '');
        Act84266(H, Act::PartFilterNo, 'R2..R3');
        Act84266(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_CardNoRow_FirstThenPartFilter_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_DocRow_ReadsOnly_A()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_DocRow_ReadsOnly_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_DocRow_PartFilterMoves_A()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84267(H, Act::PartFilterNo, 'R2..R3');
        Act84267(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_DocRow_PartFilterMoves_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_DocRow_PartFilterName_A()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84267(H, Act::PartFilterName, 'bravo|charlie');
        Act84267(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_DocRow_PartFilterName_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_DocRow_First_A()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84267(H, Act::First, '');
        Act84267(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_DocRow_First_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_DocRow_Next_A()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84267(H, Act::Next, '');
        Act84267(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_DocRow_Next_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_DocRow_Last_A()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84267(H, Act::Last, '');
        Act84267(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_DocRow_Last_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRX_DocRow_FirstThenPartFilter_A()
    var
        H: TestPage "LT NCP NRX DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84267(H, Act::First, '');
        Act84267(H, Act::PartFilterNo, 'R2..R3');
        Act84267(H, Act::Current, '');
        NrxLog.Clear();
        NrxLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRX_DocRow_FirstThenPartFilter_B()
    begin
        Initialize();
        Observer.Observe('log', NrxLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_ReadsOnly_A()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_ReadsOnly_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_PartFilterMoves_A()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84268(H, Act::PartFilterNo, 'R2..R3');
        Act84268(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_PartFilterMoves_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_PartFilterName_A()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84268(H, Act::PartFilterName, 'bravo|charlie');
        Act84268(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_PartFilterName_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_First_A()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84268(H, Act::First, '');
        Act84268(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_First_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_Next_A()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84268(H, Act::Next, '');
        Act84268(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_Next_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_Last_A()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84268(H, Act::Last, '');
        Act84268(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_Last_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_FirstThenPartFilter_A()
    var
        H: TestPage "LT NCP NRC CardNoRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84268(H, Act::First, '');
        Act84268(H, Act::PartFilterNo, 'R2..R3');
        Act84268(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_CardNoRow_FirstThenPartFilter_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_DocRow_ReadsOnly_A()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_DocRow_ReadsOnly_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_DocRow_PartFilterMoves_A()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84269(H, Act::PartFilterNo, 'R2..R3');
        Act84269(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_DocRow_PartFilterMoves_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_DocRow_PartFilterName_A()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84269(H, Act::PartFilterName, 'bravo|charlie');
        Act84269(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_DocRow_PartFilterName_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_DocRow_First_A()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84269(H, Act::First, '');
        Act84269(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_DocRow_First_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_DocRow_Next_A()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84269(H, Act::Next, '');
        Act84269(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_DocRow_Next_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_DocRow_Last_A()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84269(H, Act::Last, '');
        Act84269(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_DocRow_Last_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Scope_NRC_DocRow_FirstThenPartFilter_A()
    var
        H: TestPage "LT NCP NRC DocRow";
    begin
        Initialize();
        ClearLogs();
        H.OpenView();
        H.Close();
        H.OpenView();
        Act84269(H, Act::First, '');
        Act84269(H, Act::PartFilterNo, 'R2..R3');
        Act84269(H, Act::Current, '');
        NrcLog.Clear();
        NrcLog.Add('A:end');
    end;

    [Test]
    procedure Scope_NRC_DocRow_FirstThenPartFilter_B()
    begin
        Initialize();
        Observer.Observe('log', NrcLog.Take());
        Observer.Expect('log', 'A:end;R:R2;');
        Observer.Verify();
    end;
}
